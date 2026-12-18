import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import '../data/products.dart';
import '../state/cart_store.dart';
import '../state/order_store.dart';
import '../state/shell.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/app_colors.dart';
import 'location_picker_page.dart';

const double _deliveryFee = 30;
const _times = [
  'As soon as possible',
  'In 30 minutes',
  'In 1 hour',
  'In 2 hours',
];

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _form = GlobalKey<FormState>();

  bool _delivery = true;
  String _when = _times.first;
  LatLng? _point;
  bool _pointError = false;
  bool _savingOrder = false;

  int? _preset;
  bool _other = false;
  bool _visa = false;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _area = TextEditingController();
  final _street = TextEditingController();
  final _building = TextEditingController();
  final _floor = TextEditingController();
  final _apt = TextEditingController();
  final _landmark = TextEditingController();
  final _notes = TextEditingController();
  final _cash = TextEditingController();

  @override
  void initState() {
    super.initState();

    orderStore.loadOrders();
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _area,
      _street,
      _building,
      _floor,
      _apt,
      _landmark,
      _notes,
      _cash,
    ]) {
      c.dispose();
    }

    super.dispose();
  }

  double get _fee => _delivery ? _deliveryFee : 0;

  double get _total => cart.total + _fee;

  List<int> _cashOptions(double total) {
    final t = total.ceil();
    final out = <int>{};

    for (final step in [50, 100, 200, 500, 1000]) {
      final v = ((t + step - 1) ~/ step) * step;

      if (v > t) {
        out.add(v);
      }
    }

    return out.take(3).toList();
  }

  int? _activePreset(double total) {
    return _cashOptions(total).contains(_preset) ? _preset : null;
  }

  double _paidWith(double total) {
    if (_other) {
      return double.tryParse(_cash.text.trim()) ?? total;
    }

    return (_activePreset(total) ?? total).toDouble();
  }

  String _egp(num v) => '${v.round()} EGP';

  String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');

    return '${d.day}/${d.month}/${d.year}  '
        '${two(d.hour)}:${two(d.minute)}';
  }

  void _say(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text)),
      );
  }

  String? _required(String? v, String what) {
    if (v == null || v.trim().isEmpty) {
      return 'Enter $what';
    }

    return null;
  }

  String? _vName(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Enter your full name';
    }

    if (!RegExp(
      r"^[\p{L} .'-]{3,}$",
      unicode: true,
    ).hasMatch(v.trim())) {
      return 'Use letters only (at least 3)';
    }

    return null;
  }

  String _normalizePhone(String raw) {
    var p = raw.replaceAll(RegExp(r'[\s-]'), '');

    if (p.startsWith('+20')) {
      p = '0${p.substring(3)}';
    }

    if (p.startsWith('0020')) {
      p = '0${p.substring(4)}';
    }

    return p;
  }

  String? _vPhone(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Enter your phone number';
    }

    if (!RegExp(r'^01[0125]\d{8}$').hasMatch(
      _normalizePhone(v),
    )) {
      return 'Enter a valid Egyptian mobile (01XXXXXXXXX)';
    }

    return null;
  }

  String? _vCash(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Enter the amount you will pay';
    }

    final n = double.tryParse(v.trim());

    if (n == null) {
      return 'Enter a valid number';
    }

    if (n < _total) {
      return 'Must cover the total (${_egp(_total)})';
    }

    if (n > 100000) {
      return 'Amount is too large';
    }

    return null;
  }

  Future<void> _pick() async {
    final point = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initial: _point,
        ),
      ),
    );

    if (point != null && mounted) {
      setState(() {
        _point = point;
        _pointError = false;
      });
    }
  }

  // Adds the previous order's items to the cart silently.
  void _reorder(OrderRecord o) {
    for (final l in o.lines) {
      for (var i = 0; i < l.qty; i++) {
        cart.add(l.product);
      }
    }
  }

  Future<void> _deleteRecord(OrderRecord o) async {
    final index = orderStore.orders.indexOf(o);

    final deleted = await orderStore.remove(o);

    if (!mounted) return;

    if (!deleted) {
      _say('Could not delete this order.');
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${o.id} removed from your records'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await orderStore.restore(index, o);

              if (!restored && mounted) {
                _say('Could not restore this order.');
              }
            },
          ),
        ),
      );
  }

  Future<void> _clearCart() async {
    final snapshot = Map<Product, int>.from(cart.items);

    cart.clear();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Cart cleared'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              snapshot.forEach(cart.restore);
            },
          ),
        ),
      );
  }

  Future<void> _confirm() async {
    if (_savingOrder) return;

    FocusScope.of(context).unfocus();

    final formOk = _form.currentState?.validate() ?? false;
    final pointOk = !_delivery || _point != null;

    setState(() {
      _pointError = !pointOk;
    });

    if (!formOk || !pointOk) {
      _say('Please fix the highlighted fields');
      return;
    }

    if (cart.items.isEmpty) {
      _say('Your cart is empty.');
      return;
    }

    final total = _total;
    final paid = _visa ? total : _paidWith(total);

    if (!_visa && paid < total) {
      _say('The payment amount must cover the total.');
      return;
    }

    final address = !_delivery
        ? ''
        : [
            _street.text.trim(),
            'Building ${_building.text.trim()}',
            'Floor ${_floor.text.trim()}',
            'Apartment ${_apt.text.trim()}',
            _area.text.trim(),
            if (_landmark.text.trim().isNotEmpty)
              'Near ${_landmark.text.trim()}',
          ].join(', ');

    final record = OrderRecord(
      id: orderStore.nextId(),
      placedAt: DateTime.now(),
      lines: [
        for (final e in cart.items.entries)
          OrderLine(e.key, e.value),
      ],
      delivery: _delivery,
      when: _when,
      name: _name.text.trim(),
      phone: _normalizePhone(_phone.text),
      address: address,
      point: _delivery ? _point : null,
      notes: _notes.text.trim(),
      subtotal: cart.total,
      fee: _fee,
      total: total,
      paidWith: paid,
      visa: _visa,
    );

    setState(() {
      _savingOrder = true;
    });

    try {
      final saved = await orderStore.add(record);

      if (!mounted) return;

      if (!saved) {
        setState(() {
          _savingOrder = false;
        });

        _say(
          'Order could not be saved. Please check your connection and try again.',
        );

        return;
      }

      cart.clear();

      setState(() {
        _savingOrder = false;
        _preset = null;
        _other = false;
        _visa = false;
        _cash.clear();
        _notes.clear();
      });

      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const CircleAvatar(
            radius: 28,
            backgroundColor: Citrus.lemon,
            child: Icon(
              Icons.check,
              size: 32,
              color: Citrus.ink,
            ),
          ),
          title: Text('Order ${record.id} placed'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${record.itemCount} items, ${_egp(record.total)}',
              ),
              const SizedBox(height: 6),
              Text(
                record.delivery
                    ? 'Delivering to ${record.address}'
                    : 'Pickup: ${record.when.toLowerCase()}',
              ),
              const SizedBox(height: 6),
              Text(
                record.visa
                    ? 'Pay ${_egp(record.total)} by Visa '
                        '${record.delivery ? 'on delivery' : 'at pickup'}.'
                    : record.change > 0
                        ? 'Pay ${_egp(record.paidWith)} in cash. '
                            'Change due: ${_egp(record.change)}.'
                        : 'Pay ${_egp(record.total)} in cash.',
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _savingOrder = false;
      });

      _say('Could not save order. Please try again.');
    }
  }

  Widget _section(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: Citrus.tangerine,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    IconData? icon,
    String? Function(String?)? validator,
    TextInputType? type,
    int? maxLength,
    int maxLines = 1,
    List<TextInputFormatter>? formatters,
    TextInputAction action = TextInputAction.next,
    String? hint,
    TextCapitalization caps = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: c,
      keyboardType: type,
      maxLength: maxLength,
      maxLines: maxLines,
      inputFormatters: formatters,
      textInputAction: action,
      textCapitalization: caps,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        prefixIcon: icon == null ? null : Icon(icon),
      ),
    );
  }

  Widget _gap([double h = 12]) {
    return SizedBox(height: h);
  }

  Widget _itemRow(Product p, int qty) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              p.imageUrl,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 52,
                height: 52,
                color: Citrus.lime,
                child: const Icon(
                  Icons.restaurant,
                  color: Citrus.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$qty x ${_egp(p.price)} = ${_egp(p.price * qty)}',
                  style: const TextStyle(fontSize: 12.5),
                ),
                if (qty >= p.stock)
                  const Text(
                    'Max available',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Citrus.bloodOrange,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Decrease',
            onPressed: () => cart.decrease(p),
            icon: const Icon(
              Icons.remove_circle_outline,
            ),
          ),
          Text(
            '$qty',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
          IconButton(
            tooltip: 'Increase',
            onPressed: qty < p.stock
                ? () => cart.add(p)
                : null,
            icon: const Icon(Icons.add_circle),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: () => cart.remove(p),
            icon: const Icon(
              Icons.delete_outline,
              color: Citrus.bloodOrange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    String label,
    String value, {
    bool big = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight:
                    big ? FontWeight.w900 : FontWeight.w600,
                fontSize: big ? 17 : 14.5,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: big ? 24 : 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsSection() {
    return _section(
      'Order details',
      Icons.receipt_long,
      [
        for (final e in cart.items.entries)
          _itemRow(e.key, e.value),
        const Divider(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [
                Citrus.lemon,
                Citrus.tangerine,
              ],
            ),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              color: Citrus.ink,
            ),
            child: Column(
              children: [
                _totalRow(
                  'Items (${cart.count})',
                  _egp(cart.total),
                ),
                _totalRow(
                  _delivery
                      ? 'Delivery fee'
                      : 'Pickup',
                  _delivery ? _egp(_fee) : 'Free',
                ),
                const Divider(
                  color: Citrus.ink,
                  height: 16,
                ),
                _totalRow(
                  'Total',
                  _egp(_total),
                  big: true,
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${cart.calories} kcal, '
                    '${cart.protein} g protein',
                    style: const TextStyle(
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton.icon(
              onPressed: () => tabIndex.value = 1,
              icon: const Icon(Icons.add),
              label: const Text('Add more'),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _clearCart,
              icon: const Icon(
                Icons.delete_sweep_outlined,
              ),
              label: const Text('Clear cart'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _typeSection() {
    return _section(
      'Delivery or pickup',
      Icons.delivery_dining,
      [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Delivery'),
                icon: Icon(
                  Icons.delivery_dining,
                ),
              ),
              ButtonSegment(
                value: false,
                label: Text('Pickup'),
                icon: Icon(
                  Icons.storefront,
                ),
              ),
            ],
            selected: {_delivery},
            onSelectionChanged: (v) {
              setState(() {
                _delivery = v.first;
                _pointError = false;
              });
            },
          ),
        ),
        _gap(),
        Text(
          _delivery ? 'Delivery time' : 'Pickup time',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final t in _times)
              ChoiceChip(
                label: Text(t),
                selected: _when == t,
                onSelected: (_) {
                  setState(() {
                    _when = t;
                  });
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _contactSection() {
    return _section(
      'Contact',
      Icons.person_outline,
      [
        _field(
          _name,
          'Full name',
          icon: Icons.badge_outlined,
          validator: _vName,
          maxLength: 60,
          caps: TextCapitalization.words,
        ),
        _gap(),
        _field(
          _phone,
          'Phone number',
          icon: Icons.phone_outlined,
          hint: '01XXXXXXXXX',
          type: TextInputType.phone,
          maxLength: 16,
          validator: _vPhone,
          formatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'[0-9+\s-]'),
            ),
          ],
          action: _delivery
              ? TextInputAction.next
              : TextInputAction.done,
        ),
      ],
    );
  }

  Widget _addressSection() {
    return _section(
      'Delivery address',
      Icons.location_on_outlined,
      [
        OutlinedButton.icon(
          onPressed: _pick,
          style: _pointError
              ? OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Citrus.bloodOrange,
                    width: 1.5,
                  ),
                )
              : null,
          icon: Icon(
            _point == null
                ? Icons.map_outlined
                : Icons.check_circle,
            color: _point == null
                ? null
                : Citrus.leaf,
          ),
          label: Text(
            _point == null
                ? 'Choose location on map'
                : '${_point!.latitude.toStringAsFixed(5)}, '
                    '${_point!.longitude.toStringAsFixed(5)} '
                    '(change)',
          ),
        ),
        if (_pointError)
          const Padding(
            padding: EdgeInsets.only(
              top: 6,
              left: 4,
            ),
            child: Text(
              'Pick your location on the map',
              style: TextStyle(
                color: Citrus.bloodOrange,
                fontSize: 12.5,
              ),
            ),
          ),
        _gap(),
        _field(
          _area,
          'Area / district',
          icon: Icons.location_city_outlined,
          maxLength: 50,
          caps: TextCapitalization.words,
          validator: (v) => _required(
            v,
            'your area',
          ),
        ),
        _gap(),
        _field(
          _street,
          'Street name',
          icon: Icons.signpost_outlined,
          maxLength: 80,
          caps: TextCapitalization.words,
          validator: (v) => _required(
            v,
            'the street name',
          ),
        ),
        _gap(),
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _field(
                _building,
                'Building',
                icon: Icons.apartment,
                maxLength: 10,
                validator: (v) => _required(
                  v,
                  'building',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                _floor,
                'Floor',
                maxLength: 6,
                validator: (v) => _required(
                  v,
                  'floor',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                _apt,
                'Apt',
                maxLength: 6,
                validator: (v) => _required(
                  v,
                  'apt',
                ),
              ),
            ),
          ],
        ),
        _gap(),
        _field(
          _landmark,
          'Nearby landmark (optional)',
          icon: Icons.flag_outlined,
          maxLength: 80,
        ),
        _gap(),
        _field(
          _notes,
          'Notes for the courier (optional)',
          icon: Icons.sticky_note_2_outlined,
          maxLength: 140,
          maxLines: 2,
          action: TextInputAction.done,
        ),
      ],
    );
  }

  Widget _paymentSection() {
    final total = _total;
    final presets = _cashOptions(total);
    final active = _activePreset(total);
    final exact = !_other && active == null;
    final paid = _paidWith(total);
    final changeOk = paid >= total;

    return _section(
      'Payment',
      Icons.payments_outlined,
      [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              avatar: const Icon(Icons.money),
              label: const Text('Cash'),
              selected: !_visa,
              onSelected: (_) {
                setState(() {
                  _visa = false;
                });
              },
            ),
            ChoiceChip(
              avatar: const Icon(Icons.credit_card),
              label: const Text('Visa'),
              selected: _visa,
              onSelected: (_) {
                setState(() {
                  _visa = true;
                });
              },
            ),
          ],
        ),
        _gap(),
        if (_visa)
          Text(
            'Pay ${_egp(total)} by card '
            '${_delivery ? 'when your order arrives' : 'at pickup'}.',
          )
        else ...[
          const Text(
            'I will pay with',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoiceChip(
                label: Text(
                  'Exact ${_egp(total)}',
                ),
                selected: exact,
                onSelected: (_) {
                  setState(() {
                    _preset = null;
                    _other = false;
                  });
                },
              ),
              for (final v in presets)
                ChoiceChip(
                  label: Text('$v EGP'),
                  selected: active == v,
                  onSelected: (_) {
                    setState(() {
                      _preset = v;
                      _other = false;
                    });
                  },
                ),
              ChoiceChip(
                label: const Text(
                  'Other amount',
                ),
                selected: _other,
                onSelected: (_) {
                  setState(() {
                    _other = true;
                    _preset = null;
                  });
                },
              ),
            ],
          ),
          if (_other) ...[
            _gap(),
            _field(
              _cash,
              'Amount (EGP)',
              icon: Icons.attach_money,
              type: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _vCash,
              maxLength: 8,
              formatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9.]'),
                ),
              ],
              action: TextInputAction.done,
            ),
          ],
          _gap(),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Change you get back',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                changeOk
                    ? _egp(paid - total)
                    : '-',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _recordsSection() {
    final list = orderStore.orders;

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history,
                color: Citrus.tangerine,
              ),
              const SizedBox(width: 8),
              const Text(
                'Order records',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const Spacer(),
              if (list.isNotEmpty)
                Text(
                  '${list.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (list.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No orders yet. Your placed orders '
                  'will be recorded here.',
                ),
              ),
            )
          else
            for (final o in list)
              _record(o),
        ],
      ),
    );
  }

  Widget _record(OrderRecord o) {
    Widget line(String k, String v) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 2,
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 78,
              child: Text(
                k,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Text(
                v,
                style: const TextStyle(
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          childrenPadding:
              const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            14,
          ),
          expandedCrossAxisAlignment:
              CrossAxisAlignment.start,
          title: Text(
            '${o.id}  ·  ${_egp(o.total)}',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
          subtitle: Text(
            '${_date(o.placedAt)}  ·  '
            '${o.delivery ? 'Delivery' : 'Pickup'}  ·  '
            '${o.itemCount} items',
          ),
          children: [
            for (final l in o.lines)
              Padding(
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l.qty} x ${l.product.name}',
                        style: const TextStyle(
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Text(
                      _egp(l.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 18),
            line(
              'Subtotal',
              _egp(o.subtotal),
            ),
            line(
              o.delivery
                  ? 'Delivery fee'
                  : 'Pickup',
              o.delivery
                  ? _egp(o.fee)
                  : 'Free',
            ),
            line(
              'Total',
              _egp(o.total),
            ),
            const Divider(height: 18),
            line('Name', o.name),
            line('Phone', o.phone),
            if (o.delivery)
              line('Address', o.address),
            if (o.point != null)
              line(
                'Map pin',
                '${o.point!.latitude.toStringAsFixed(5)}, '
                '${o.point!.longitude.toStringAsFixed(5)}',
              ),
            line(
              o.delivery ? 'Delivery' : 'Pickup',
              o.when,
            ),
            if (o.notes.isNotEmpty)
              line('Notes', o.notes),
            line(
              'Payment',
              o.visa
                  ? 'Visa'
                  : o.change > 0
                      ? 'Cash, paying '
                          '${_egp(o.paidWith)} '
                          '(change ${_egp(o.change)})'
                      : 'Cash, exact amount',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => _reorder(o),
                  icon: const Icon(Icons.replay),
                  label: const Text('Order again'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteRecord(o),
                  icon: const Icon(
                    Icons.delete_outline,
                  ),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 52,
            backgroundColor: Citrus.lemon,
            child: Icon(
              Icons.delivery_dining,
              size: 56,
              color: Citrus.ink,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add a meal from your profile to '
            'start an order.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => tabIndex.value = 1,
            child: const Text('Go to profile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order',
          style: TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          cart,
          orderStore,
        ]),
        builder: (context, _) {
          final hasItems =
              cart.items.isNotEmpty;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 540,
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  24,
                ),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior
                        .onDrag,
                children: [
                  if (!hasItems)
                    _empty()
                  else
                    Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                        children: [
                          _itemsSection(),
                          _typeSection(),
                          _contactSection(),
                          if (_delivery)
                            _addressSection(),
                          _paymentSection(),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize:
                                  const Size.fromHeight(
                                56,
                              ),
                            ),
                            onPressed:
                                _savingOrder
                                    ? null
                                    : _confirm,
                            icon: _savingOrder
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Icon(
                                    Icons
                                        .check_circle_outline,
                                  ),
                            label: Text(
                              _savingOrder
                                  ? 'Saving order...'
                                  : 'Confirm order, '
                                      '${_egp(_total)}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  _recordsSection(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}