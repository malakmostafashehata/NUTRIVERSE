import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:nutriverse/data/products.dart';

/// Firestore-persistent cart shared by all pages.
///
/// Firestore is the source of truth for product information.
/// The cart stores product IDs and quantities, then loads the
/// latest product data from Firestore.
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
      (total, quantity) => total + quantity,
    );
  }

  double get total {
    return items.entries.fold(
      0,
      (total, entry) =>
          total + (entry.key.price * entry.value),
    );
  }

  int get calories {
    return items.entries.fold(
      0,
      (total, entry) =>
          total + (entry.key.calories * entry.value),
    );
  }

  int get protein {
    return items.entries.fold(
      0,
      (total, entry) =>
          total + (entry.key.protein * entry.value),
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

          // Always get the latest product information
          // from Firestore.
          final product =
              await _getLatestProduct(productId);

          if (product == null) {
            debugPrint(
              'CART: Product not found or unavailable: '
              '$productId',
            );
            continue;
          }

          // Respect the latest stock set by the admin.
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
  // GET LATEST PRODUCT FROM FIRESTORE
  // ============================================================

  Future<Product?> _getLatestProduct(
    String productId,
  ) async {
    try {
      final document = await _firestore
          .collection('products')
          .doc(productId)
          .get();

      if (!document.exists) {
        return null;
      }

      final data = document.data();

      if (data == null) {
        return null;
      }

      // Do not keep products that the admin disabled.
      if (data['isAvailable'] == false) {
        return null;
      }

      return Product.fromMap(
        document.id,
        data,
      );
    } on FirebaseException catch (e) {
      debugPrint(
        'GET PRODUCT ERROR\n'
        'Product: $productId\n'
        'Code: ${e.code}\n'
        'Message: ${e.message}',
      );

      return null;
    } catch (e) {
      debugPrint(
        'GET PRODUCT ERROR: $e',
      );

      return null;
    }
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
      final cartItems =
          <Map<String, dynamic>>[];

      for (final entry in items.entries) {
        cartItems.add({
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
        });
      }

      await _cartDocument.set({
        'userId': user.uid,
        'items': cartItems,
        'updatedAt':
            FieldValue.serverTimestamp(),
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

  bool add(Product product) {
    final currentQuantity =
        items[product] ?? 0;

    if (product.stock <= 0) {
      return false;
    }

    if (currentQuantity >= product.stock) {
      return false;
    }

    items[product] =
        currentQuantity + 1;

    notifyListeners();

    _saveCart();

    return true;
  }

  // ============================================================
  // DECREASE
  // ============================================================

  void decrease(Product product) {
    final currentQuantity =
        items[product] ?? 0;

    if (currentQuantity <= 1) {
      remove(product);
      return;
    }

    items[product] =
        currentQuantity - 1;

    notifyListeners();

    _saveCart();
  }

  // ============================================================
  // REMOVE
  // ============================================================

  void remove(Product product) {
    items.remove(product);

    notifyListeners();

    _saveCart();
  }

  // ============================================================
  // RESTORE
  // ============================================================

  void restore(
    Product product,
    int quantity,
  ) {
    if (quantity <= 0) {
      items.remove(product);
    } else {
      final safeQuantity =
          quantity > product.stock
              ? product.stock
              : quantity;

      if (safeQuantity > 0) {
        items[product] =
            safeQuantity;
      }
    }

    notifyListeners();

    _saveCart();
  }

  // ============================================================
  // REFRESH PRODUCT DATA
  // ============================================================

  /// Refreshes the product information in the cart from Firestore
  /// while keeping the user's quantities.
  Future<void> refreshProducts() async {
    if (!_loaded || items.isEmpty) {
      return;
    }

    final currentItems =
        Map<Product, int>.from(items);

    final refreshedItems =
        <Product, int>{};

    for (final entry in currentItems.entries) {
      final latestProduct =
          await _getLatestProduct(
        entry.key.id,
      );

      if (latestProduct == null) {
        continue;
      }

      final safeQuantity =
          entry.value > latestProduct.stock
              ? latestProduct.stock
              : entry.value;

      if (safeQuantity > 0) {
        refreshedItems[latestProduct] =
            safeQuantity;
      }
    }

    items
      ..clear()
      ..addAll(refreshedItems);

    notifyListeners();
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