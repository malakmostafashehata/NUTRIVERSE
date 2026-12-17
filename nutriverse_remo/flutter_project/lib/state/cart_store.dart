import 'package:flutter/foundation.dart';

import '../data/products.dart';

/// In-memory cart shared by all pages.
class CartStore extends ChangeNotifier {
  final Map<Product, int> items = {};

  int get count => items.values.fold(0, (a, b) => a + b);
  double get total => items.entries.fold(0, (a, e) => a + e.key.price * e.value);
  int get calories => items.entries.fold(0, (a, e) => a + e.key.calories * e.value);
  int get protein => items.entries.fold(0, (a, e) => a + e.key.protein * e.value);

  bool add(Product p) {
    final qty = items[p] ?? 0;
    if (qty >= p.stock) return false;
    items[p] = qty + 1;
    notifyListeners();
    return true;
  }

  void decrease(Product p) {
    final qty = items[p] ?? 0;
    if (qty <= 1) return remove(p);
    items[p] = qty - 1;
    notifyListeners();
  }

  void remove(Product p) {
    items.remove(p);
    notifyListeners();
  }

  void restore(Product p, int qty) {
    items[p] = qty;
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

final cart = CartStore();
