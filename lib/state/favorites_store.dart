import 'package:flutter/foundation.dart';
import 'package:nutriverse/data/products.dart';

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
  }

  void remove(Product product) {
    _items.remove(product.id);
    notifyListeners();
  }
}

final favorites = FavoritesStore();