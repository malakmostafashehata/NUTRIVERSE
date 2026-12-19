import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';

import 'package:nutriverse/data/products.dart';
import 'package:nutriverse/features/cart/cart_store.dart';
import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/features/home/shell.dart';

class CartPage extends StatelessWidget {
  final double weeklyBudget;
  const CartPage({super.key, required this.weeklyBudget});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: const [ThemeToggleButton()], title: const Text('Your cart', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          final more = products.where((p) => !cart.items.containsKey(p)).toList();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                if (cart.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Column(children: [
                      Icon(Icons.shopping_basket_outlined, size: 72, color: Citrus.tangerine),
                      SizedBox(height: 12),
                      Text('Your cart is empty. Pick something fresh below.'),
                    ]),
                  )
                else ...[
                  _summary(),
                  const SizedBox(height: 16),
                  for (final e in cart.items.entries) _line(context, e.key, e.value),
                ],
                const SizedBox(height: 16),
                const Text('Add to your order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 210,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: more.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _suggestion(more[i]),
                  ),
                ),
              ]),
            ),
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: cart,
        builder: (context, _) => cart.items.isEmpty
            ? const SizedBox.shrink()
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Citrus.bloodOrange, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(58)),
                    onPressed: () => _checkout(context),
                    child: Text('Checkout, ${cart.total.round()} EGP', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _image(String url, double w, double h) => ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(url, width: w, height: h, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(width: w, height: h, color: Citrus.lime, child: const Icon(Icons.restaurant, color: Citrus.ink))),
      );

  Widget _summary() {
    final over = cart.total > weeklyBudget;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [Citrus.lemon, Citrus.tangerine]),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Citrus.ink),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${cart.total.round()} EGP', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
          Text('${cart.count} items, ${cart.calories} kcal, ${cart.protein} g protein'),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: weeklyBudget > 0 ? (cart.total / weeklyBudget).clamp(0.0, 1.0) : 1,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            color: over ? Citrus.bloodOrange : Citrus.leaf,
            backgroundColor: Colors.white60,
          ),
          const SizedBox(height: 6),
          Text(over ? '${(cart.total - weeklyBudget).round()} EGP over your weekly budget' : '${(weeklyBudget - cart.total).round()} EGP left in your weekly budget'),
        ]),
      ),
    );
  }

  Widget _line(BuildContext context, Product p, int qty) {
    return Dismissible(
      key: ValueKey(p.id),
      direction: DismissDirection.endToStart,
      background: const Align(alignment: Alignment.centerRight, child: Icon(Icons.delete_outline, color: Citrus.bloodOrange)),
      onDismissed: (_) {
        cart.remove(p);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${p.name} removed'),
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: () => cart.restore(p, qty)),
        ));
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            _image(p.imageUrl, 84, 84),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${p.calories} kcal, ${p.protein} g protein', style: const TextStyle(fontSize: 12)),
                Row(children: [
                  Expanded(child: Text('${(p.price * qty).round()} EGP', style: const TextStyle(color: Citrus.tangerine, fontWeight: FontWeight.w900))),
                  IconButton(tooltip: 'Decrease', onPressed: () => cart.decrease(p), icon: const Icon(Icons.remove_circle_outline)),
                  Text('$qty', style: const TextStyle(fontWeight: FontWeight.w900)),
                  IconButton(tooltip: 'Increase', onPressed: qty < p.stock ? () => cart.add(p) : null, icon: const Icon(Icons.add_circle)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _suggestion(Product p) => SizedBox(
        width: 140,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(children: [
            _image(p.imageUrl, 140, 140),
            Positioned(right: 4, bottom: 4, child: IconButton.filled(tooltip: 'Add ${p.name}', style: IconButton.styleFrom(backgroundColor: Citrus.forest, foregroundColor: Colors.white), onPressed: () => cart.add(p), icon: const Icon(Icons.add, color: Colors.white))),
          ]),
          const SizedBox(height: 6),
          Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text('${p.price.round()} EGP'),
        ]),
      );

  void _checkout(BuildContext context) {
    tabIndex.value = 4;
    Navigator.of(context).pop();
  }
}
