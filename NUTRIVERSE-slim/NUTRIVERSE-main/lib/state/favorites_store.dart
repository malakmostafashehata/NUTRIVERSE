import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nutriverse/data/products.dart';

/// The customer's favourite products. They are saved under the account
/// (users/{uid}/favorites/current), so they are still there after logging
/// out or on another phone. Only product ids are saved; the name, price and
/// photo are always read from the shop, like the cart does.
class FavoritesStore extends ChangeNotifier {
  final Map<String, Product> _items = {};

  List<Product> get items => _items.values.toList();

  int get count => _items.length;

  bool isFavorite(Product product) {
    return _items.containsKey(product.id);
  }

  void toggle(Product product) {
    if (isFavorite(product)) {
      _items.remove(product.id);
    } else {
      _items[product.id] = product;
    }

    notifyListeners();
    _save();
  }

  void remove(Product product) {
    _items.remove(product.id);
    notifyListeners();
    _save();
  }

  /// Forget everything on this phone (log out / account deleted). The saved
  /// list in the account is NOT touched.
  void clearLocal() {
    _items.clear();
    notifyListeners();
  }

  DocumentReference<Map<String, dynamic>>? get _doc {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc('current');
  }

  Future<void> load() async {
    final doc = _doc;
    if (doc == null) return;
    try {
      final snap = await doc.get();
      final ids = ((snap.data()?['ids'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList();
      final loaded = <String, Product>{};
      for (final id in ids) {
        final product = await _find(id);
        if (product != null) loaded[id] = product;
      }
      _items
        ..clear()
        ..addAll(loaded);
      notifyListeners();
    } catch (e) {
      debugPrint('FAVORITES LOAD ERROR: $e');
    }
  }

  Future<Product?> _find(String id) async {
    try {
      final d =
          await FirebaseFirestore.instance.collection('products').doc(id).get();
      final data = d.data();
      if (d.exists && data != null && data['isAvailable'] != false) {
        return Product.fromMap(d.id, data);
      }
    } catch (e) {
      debugPrint('FAVORITES: could not read product $id: $e');
    }
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _save() async {
    final doc = _doc;
    if (doc == null) return;
    try {
      await doc.set({
        'ids': _items.keys.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('FAVORITES SAVE ERROR: $e');
    }
  }
}

final favorites = FavoritesStore();
