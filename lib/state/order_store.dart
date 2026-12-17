import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../data/products.dart';

class OrderLine {
  final Product product;
  final int qty;
  const OrderLine(this.product, this.qty);
  double get total => product.price * qty;
}

/// One placed order, kept in memory as a record.
class OrderRecord {
  final String id;
  final DateTime placedAt;
  final List<OrderLine> lines;
  final bool delivery;
  final String when;
  final String name;
  final String phone;
  final String address; // empty for pickup
  final LatLng? point;
  final String notes;
  final double subtotal;
  final double fee;
  final double total;
  final double paidWith;
  final bool visa;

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
  });

  double get change => paidWith - total;
  int get itemCount => lines.fold(0, (a, l) => a + l.qty);
}

class OrderStore extends ChangeNotifier {
  final List<OrderRecord> orders = [];
  int _next = 1001;

  String nextId() => 'NV-${_next++}';

  void add(OrderRecord o) {
    orders.insert(0, o); // newest first
    notifyListeners();
  }

  void remove(OrderRecord o) {
    orders.remove(o);
    notifyListeners();
  }

  void clear() {
    orders.clear();
    notifyListeners();
  }

  void restore(int index, OrderRecord o) {
    orders.insert(index.clamp(0, orders.length), o);
    notifyListeners();
  }
}

final orderStore = OrderStore();
