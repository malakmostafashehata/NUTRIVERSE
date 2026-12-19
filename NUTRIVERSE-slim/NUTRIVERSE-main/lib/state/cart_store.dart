import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/products.dart';

/// Firestore-persistent cart shared by all pages.
class CartStore extends ChangeNotifier {
  final Map<Product, int> items = {};

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  bool _loaded = false;

  CartStore() {
    _initializeCart();
  }

  // ============================================================
  // INITIALIZE
  // ============================================================

  Future<void> _initializeCart() async {
    // Give Firebase Auth a moment to restore the current session.
    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );

    await loadCart();
  }

  // ============================================================
  // CART TOTALS
  // ============================================================

  int get count {
    return items.values.fold(
      0,
      (a, b) => a + b,
    );
  }

  double get total {
    return items.entries.fold(
      0,
      (a, e) => a + e.key.price * e.value,
    );
  }

  int get calories {
    return items.entries.fold(
      0,
      (a, e) => a + e.key.calories * e.value,
    );
  }

  int get protein {
    return items.entries.fold(
      0,
      (a, e) => a + e.key.protein * e.value,
    );
  }

  // ============================================================
  // FIREBASE USER
  // ============================================================

  User? get _currentUser {
    return _auth.currentUser;
  }

  DocumentReference<Map<String, dynamic>>
      get _cartDocument {
    final user = _currentUser;

    if (user == null) {
      throw Exception(
        'No signed-in Firebase user.',
      );
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc('current');
  }

  // ============================================================
  // LOAD CART
  // ============================================================

  Future<void> loadCart() async {
    final user = _currentUser;

    if (user == null) {
      debugPrint(
        'LOAD CART: No signed-in user yet.',
      );
      return;
    }

    try {
      final snapshot = await _cartDocument.get();

      if (!snapshot.exists) {
        _loaded = true;

        items.clear();

        notifyListeners();

        debugPrint(
          'CART LOADED: No saved cart found.',
        );

        return;
      }

      final data = snapshot.data();

      if (data == null) {
        _loaded = true;

        items.clear();

        notifyListeners();

        return;
      }

      final rawItems = data['items'];

      final loadedItems = <Product, int>{};

      if (rawItems is List) {
        for (final rawItem in rawItems) {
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
                  : 0;

          if (quantity <= 0) {
            continue;
          }

          final product = await _resolveProduct(
            productId,
            Map<String, dynamic>.from(rawItem),
          );

          if (product == null) {
            debugPrint(
              'CART: Product not found: $productId',
            );
            continue;
          }

          final safeQuantity =
              quantity > product.stock
                  ? product.stock
                  : quantity;

          if (safeQuantity > 0) {
            loadedItems[product] = safeQuantity;
          }
        }
      }

      items
        ..clear()
        ..addAll(loadedItems);

      _loaded = true;

      notifyListeners();

      debugPrint(
        'CART LOADED SUCCESSFULLY: '
        '${items.length} products, '
        '$count items.',
      );
    } on FirebaseException catch (e) {
      debugPrint(
        'FIREBASE CART LOAD ERROR\n'
        'Code: ${e.code}\n'
        'Message: ${e.message}',
      );
    } catch (e) {
      debugPrint(
        'CART LOAD ERROR: $e',
      );
    }
  }

  // ============================================================
  // FIND THE CURRENT PRODUCT DATA
  // ============================================================

  /// The cart only remembers product ids and quantities. The price, stock and
  /// photo always come from the shop's `products` collection, so the cart can
  /// never disagree with the product pages. If the shop cannot be reached we
  /// fall back to the built-in menu and then to what was saved with the line.
  Future<Product?> _resolveProduct(
    String productId,
    Map<String, dynamic> saved,
  ) async {
    try {
      final doc = await _firestore
          .collection('products')
          .doc(productId)
          .get();
      final data = doc.data();
      if (doc.exists && data != null) {
        if (data['isAvailable'] == false) return null;
        return Product.fromMap(doc.id, data);
      }
    } catch (e) {
      debugPrint('CART: could not read product $productId: $e');
    }

    for (final p in products) {
      if (p.id == productId) return p;
    }

    if (saved['productName'] != null) {
      return Product.fromMap(productId, saved);
    }
    return null;
  }

  // ============================================================
  // SAVE CART
  // ============================================================

  Future<bool> _saveCart() async {
    final user = _currentUser;

    if (user == null) {
      debugPrint(
        'SAVE CART ERROR: No signed-in user.',
      );
      return false;
    }

    try {
      final cartItems = <Map<String, dynamic>>[
        for (final entry in items.entries)
          {
            'productId': entry.key.id,
            'productName': entry.key.name,
            'price': entry.key.price,
            'stock': entry.key.stock,
            'categoryId': entry.key.categoryId,
            'imageUrl': entry.key.imageUrl,
            'calories': entry.key.calories,
            'protein': entry.key.protein,
            'carbs': entry.key.carbs,
            'fats': entry.key.fats,
            'quantity': entry.value,
          },
      ];

      await _cartDocument.set({
        'userId': user.uid,
        'items': cartItems,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint(
        'CART SAVED SUCCESSFULLY: '
        '${cartItems.length} products.',
      );

      return true;
    } on FirebaseException catch (e) {
      debugPrint(
        'FIREBASE CART SAVE ERROR\n'
        'Code: ${e.code}\n'
        'Message: ${e.message}',
      );

      return false;
    } catch (e) {
      debugPrint(
        'CART SAVE ERROR: $e',
      );

      return false;
    }
  }

  // ============================================================
  // ADD
  // ============================================================

  bool add(Product p) {
    final qty = items[p] ?? 0;

    if (qty >= p.stock) {
      return false;
    }

    items[p] = qty + 1;

    notifyListeners();

    _saveCart();

    return true;
  }

  // ============================================================
  // DECREASE
  // ============================================================

  void decrease(Product p) {
    final qty = items[p] ?? 0;

    if (qty <= 1) {
      remove(p);
      return;
    }

    items[p] = qty - 1;

    notifyListeners();

    _saveCart();
  }

  // ============================================================
  // REMOVE
  // ============================================================

  void remove(Product p) {
    items.remove(p);

    notifyListeners();

    _saveCart();
  }

  // ============================================================
  // RESTORE
  // ============================================================

  void restore(
    Product p,
    int qty,
  ) {
    if (qty <= 0) {
      items.remove(p);
    } else {
      final safeQuantity =
          qty > p.stock
              ? p.stock
              : qty;

      if (safeQuantity > 0) {
        items[p] = safeQuantity;
      }
    }

    notifyListeners();

    _saveCart();
  }

  // ============================================================
  // CLEAR CART
  // ============================================================

  void clear() {
    items.clear();

    notifyListeners();

    _saveCart();
  }
}

final cart = CartStore();