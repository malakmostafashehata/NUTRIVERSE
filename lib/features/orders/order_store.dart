import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'package:nutriverse/data/products.dart';

class OrderLine {
  final Product product;
  final int qty;

  const OrderLine(this.product, this.qty);

  double get total => product.price * qty;
}

class OrderRecord {
  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final bool delivery;
  final String when;
  final String name;
  final String phone;
  final String address;
  final LatLng? point;
  final String notes;
  final double subtotal;
  final double fee;
  final double total;
  final double paidWith;
  final bool visa;
  final String cardBrand;
  final String cardLast4;

  const OrderRecord({
    required this.id,
    required this.placedAt,
    required this.lines,
    required this.delivery,
    required this.when,
    required this.name,
    required this.phone,
    required this.address,
    required this.point,
    required this.notes,
    required this.subtotal,
    required this.fee,
    required this.total,
    required this.paidWith,
    this.visa = false,
    this.cardBrand = '',
    this.cardLast4 = '',
  });

  double get change => paidWith - total;

  int get itemCount {
    return lines.fold(
      0,
      (sum, line) => sum + line.qty,
    );
  }
}

class _OutOfStockException implements Exception {
  final String productName;
  final int available;
  _OutOfStockException(this.productName, this.available);
}

class OrderStore extends ChangeNotifier {
  final List<OrderRecord> orders = [];

  /// Set when the last add() failed for a reason the user should see
  /// (for example not enough stock). Null otherwise.
  String? lastError;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final _random = Random();

  OrderStore() {
    loadOrders();
  }

  /// A new order number. It has to be unique across ALL users because every
  /// order is its own document, so it mixes the clock with random letters.
  String nextId() {
    final ms = DateTime.now().millisecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase();
    final tail = ms.substring(ms.length - 6);
    final salt = _random.nextInt(36 * 36).toRadixString(36).toUpperCase().padLeft(2, '0');
    return 'NV-$tail$salt';
  }

  User? get _currentUser {
    return _auth.currentUser;
  }

  CollectionReference<Map<String, dynamic>>
      get _ordersCollection {
    return _firestore.collection('orders');
  }

  // ============================================================
  // ADD ORDER
  // ============================================================

  Future<bool> add(OrderRecord order) async {
    lastError = null;
    final user = _currentUser;

    if (user == null) {
      debugPrint(
        'ORDER ERROR: No Firebase user is currently signed in.',
      );
      return false;
    }

    try {
      final data = <String, dynamic>{
        'orderId': order.id,
        'userId': user.uid,

        'name': order.name,
        'phone': order.phone,

        'delivery': order.delivery,
        'when': order.when,

        'address': order.address,
        'notes': order.notes,

        'subtotal': order.subtotal,
        'deliveryFee': order.fee,
        'total': order.total,

        'paymentMethod': order.visa ? 'Visa' : 'Cash',
        // Only the card type and last 4 digits. Never the full number or CVV.
        'cardBrand': order.cardBrand,
        'cardLast4': order.cardLast4,
        'paidWith': order.paidWith,
        'change': order.change,

        'status': 'pending',

        'placedAt': Timestamp.fromDate(
          order.placedAt,
        ),

        'latitude': order.point?.latitude,
        'longitude': order.point?.longitude,

        'items': [
          for (final line in order.lines)
            {
              'productId': line.product.id,
              'productName': line.product.name,
              'price': line.product.price,
              'quantity': line.qty,
              'itemTotal': line.total,
            },
        ],
      };

      // Create the order AND deduct the stock in ONE atomic transaction.
      // If any product has not enough stock, nothing is saved.
      await _firestore.runTransaction((tx) async {
        final productRefs = <String, DocumentReference<Map<String, dynamic>>>{};
        final wanted = <String, int>{};

        // Merge duplicate lines of the same product.
        for (final line in order.lines) {
          wanted[line.product.id] =
              (wanted[line.product.id] ?? 0) + line.qty;
          productRefs[line.product.id] =
              _firestore.collection('products').doc(line.product.id);
        }

        // 1) ALL reads first (Firestore requirement).
        final snaps = <String, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final id in wanted.keys) {
          snaps[id] = await tx.get(productRefs[id]!);
        }

        // 2) Validate stock.
        for (final entry in wanted.entries) {
          final snap = snaps[entry.key]!;
          final stockValue = snap.data()?['stock'];
          final stock = stockValue is num ? stockValue.toInt() : 0;

          if (!snap.exists || stock < entry.value) {
            throw _OutOfStockException(
              snap.data()?['name']?.toString() ?? entry.key,
              stock,
            );
          }
        }

        // 3) Deduct stock.
        for (final entry in wanted.entries) {
          tx.update(productRefs[entry.key]!, {
            'stock': FieldValue.increment(-entry.value),
          });
        }

        // 4) Save the order.
        tx.set(_ordersCollection.doc(order.id), data);
      });

      orders.insert(0, order);
      notifyListeners();

      debugPrint(
        'ORDER SAVED SUCCESSFULLY: ${order.id}',
      );

      return true;
    } on _OutOfStockException catch (e) {
      lastError = '${e.productName} only has ${e.available} left in stock.';
      debugPrint('ORDER ERROR: $lastError');
      return false;
    } on FirebaseException catch (e) {
      lastError = null;
      debugPrint(
        'FIREBASE ORDER ERROR\n'
        'Code: ${e.code}\n'
        'Message: ${e.message}',
      );

      return false;
    } catch (e) {
      debugPrint(
        'ORDER ERROR: $e',
      );

      return false;
    }
  }

  // ============================================================
  // LOAD ORDERS
  // ============================================================

  Future<void> loadOrders() async {
    final user = _currentUser;

    if (user == null) {
      debugPrint(
        'LOAD ORDERS: No signed-in user.',
      );
      return;
    }

    try {
      final snapshot = await _ordersCollection
          .where(
            'userId',
            isEqualTo: user.uid,
          )
          .get();

      final loaded = <OrderRecord>[];

      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();

          // ----------------------------------------------------
          // ITEMS
          // ----------------------------------------------------

          final rawItems = data['items'];

          final items = rawItems is List
              ? rawItems
              : <dynamic>[];

          final lines = <OrderLine>[];

          for (final rawItem in items) {
            if (rawItem is! Map) {
              continue;
            }

            final productId =
                rawItem['productId']?.toString();

            if (productId == null ||
                productId.isEmpty) {
              continue;
            }

            final quantity =
                rawItem['quantity'] is num
                    ? (rawItem['quantity'] as num).toInt()
                    : 1;

            Product? product;

            for (final p in products) {
              if (p.id == productId) {
                product = p;
                break;
              }
            }

            // Not in the built-in menu: rebuild it from what the order saved.
            product ??= Product.fromMap(
              productId,
              Map<String, dynamic>.from(rawItem),
            );

            lines.add(
              OrderLine(
                product,
                quantity > 0 ? quantity : 1,
              ),
            );
          }

          // ----------------------------------------------------
          // DATE
          // ----------------------------------------------------

          final timestamp = data['placedAt'];

          DateTime placedAt;

          if (timestamp is Timestamp) {
            placedAt = timestamp.toDate();
          } else if (timestamp is DateTime) {
            placedAt = timestamp;
          } else {
            placedAt = DateTime.now();
          }

          // ----------------------------------------------------
          // LOCATION
          // ----------------------------------------------------

          final latitude =
              data['latitude'] is num
                  ? (data['latitude'] as num).toDouble()
                  : null;

          final longitude =
              data['longitude'] is num
                  ? (data['longitude'] as num).toDouble()
                  : null;

          LatLng? point;

          if (latitude != null &&
              longitude != null) {
            point = LatLng(
              latitude,
              longitude,
            );
          }

          // ----------------------------------------------------
          // SAFE VALUES
          // ----------------------------------------------------

          final delivery =
              data['delivery'] is bool
                  ? data['delivery'] as bool
                  : false;

          final paymentMethod =
              data['paymentMethod']?.toString() ?? 'Cash';

          final visa =
              paymentMethod.toLowerCase() == 'visa';

          final subtotal =
              data['subtotal'] is num
                  ? (data['subtotal'] as num).toDouble()
                  : 0.0;

          final fee =
              data['deliveryFee'] is num
                  ? (data['deliveryFee'] as num).toDouble()
                  : 0.0;

          final total =
              data['total'] is num
                  ? (data['total'] as num).toDouble()
                  : 0.0;

          final paidWith =
              data['paidWith'] is num
                  ? (data['paidWith'] as num).toDouble()
                  : 0.0;

          // ----------------------------------------------------
          // CREATE ORDER
          // ----------------------------------------------------

          final order = OrderRecord(
            id: data['orderId']?.toString() ?? doc.id,
            placedAt: placedAt,
            lines: lines,

            delivery: delivery,

            when:
                data['when']?.toString() ??
                    'As soon as possible',

            name:
                data['name']?.toString() ?? '',

            phone:
                data['phone']?.toString() ?? '',

            address:
                data['address']?.toString() ?? '',

            point: point,

            notes:
                data['notes']?.toString() ?? '',

            subtotal: subtotal,
            fee: fee,
            total: total,
            paidWith: paidWith,
            visa: visa,
            cardBrand: data['cardBrand']?.toString() ?? '',
            cardLast4: data['cardLast4']?.toString() ?? '',
          );

          loaded.add(order);
        } catch (e) {
          debugPrint(
            'SKIPPED INVALID ORDER ${doc.id}: $e',
          );
        }
      }

      // --------------------------------------------------------
      // SORT NEWEST FIRST
      // --------------------------------------------------------

      loaded.sort(
        (a, b) => b.placedAt.compareTo(
          a.placedAt,
        ),
      );

      orders
        ..clear()
        ..addAll(loaded);

      notifyListeners();

      debugPrint(
        'ORDERS LOADED: ${loaded.length}',
      );
    } on FirebaseException catch (e) {
      debugPrint(
        'FIREBASE LOAD ERROR\n'
        'Code: ${e.code}\n'
        'Message: ${e.message}',
      );
    } catch (e) {
      debugPrint(
        'LOAD ORDERS ERROR: $e',
      );
    }
  }

  // ============================================================
  // DELETE ORDER
  // ============================================================

  Future<bool> remove(OrderRecord order) async {
    final user = _currentUser;

    if (user == null) {
      debugPrint(
        'DELETE ORDER ERROR: No signed-in user.',
      );
      return false;
    }

    try {
      await _ordersCollection
          .doc(order.id)
          .delete();

      orders.remove(order);
      notifyListeners();

      debugPrint(
        'ORDER DELETED: ${order.id}',
      );

      return true;
    } on FirebaseException catch (e) {
      debugPrint(
        'FIREBASE DELETE ERROR\n'
        'Code: ${e.code}\n'
        'Message: ${e.message}',
      );

      return false;
    } catch (e) {
      debugPrint(
        'DELETE ORDER ERROR: $e',
      );

      return false;
    }
  }

  // ============================================================
  // RESTORE ORDER
  // ============================================================

  Future<bool> restore(
    int index,
    OrderRecord order,
  ) async {
    final success = await add(order);

    if (!success) {
      return false;
    }

    final currentIndex =
        orders.indexOf(order);

    if (currentIndex != -1 &&
        index >= 0 &&
        index < orders.length &&
        currentIndex != index) {
      orders.removeAt(currentIndex);

      final safeIndex =
          index.clamp(0, orders.length);

      orders.insert(
        safeIndex,
        order,
      );

      notifyListeners();
    }

    return true;
  }

  // ============================================================
  // CLEAR LOCAL ORDERS
  // ============================================================

  void clear() {
    orders.clear();
    notifyListeners();
  }
}

final orderStore = OrderStore();