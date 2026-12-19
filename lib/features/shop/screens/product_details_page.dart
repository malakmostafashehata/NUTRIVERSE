import 'package:flutter/material.dart';

import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/data/products.dart';
import 'package:nutriverse/features/cart/cart_store.dart';

class ProductDetailsPage extends StatefulWidget {
  final Product product;

  const ProductDetailsPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;

  Product get product => widget.product;

  void _increaseQuantity() {
    if (quantity < product.stock) {
      setState(() {
        quantity++;
      });
    }
  }

  void _decreaseQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  void _addToCart() {
    if (product.stock <= 0) {
      return;
    }

    // Use the shared global cart.
    for (int i = 0; i < quantity; i++) {
      cart.add(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double total = product.price * quantity;

    return Scaffold(
      backgroundColor: Citrus.cream,
      appBar: AppBar(
        backgroundColor: Citrus.cream,
        foregroundColor: Citrus.ink,
        elevation: 0,
        title: const Text(
          'Product Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1.2,
                  child: product.imageUrl.isNotEmpty
                      ? Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return Container(
                              color: Citrus.lightGreen,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                size: 60,
                                color: Citrus.forest,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: Citrus.lightGreen,
                          child: const Icon(
                            Icons.restaurant,
                            size: 60,
                            color: Citrus.forest,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                product.name,
                style: const TextStyle(
                  color: Citrus.ink,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${product.price.toStringAsFixed(0)} EGP',
                style: const TextStyle(
                  color: Citrus.forest,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Icon(
                    product.stock > 0
                        ? Icons.check_circle
                        : Icons.cancel,
                    size: 18,
                    color: product.stock > 0
                        ? Citrus.forest
                        : Citrus.bloodOrange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    product.stock > 0
                        ? '${product.stock} available'
                        : 'Out of stock',
                    style: TextStyle(
                      color: product.stock > 0
                          ? Citrus.forest
                          : Citrus.bloodOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              if (product.description.isNotEmpty) ...[
                const Text(
                  'Description',
                  style: TextStyle(
                    color: Citrus.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(
                    color: Citrus.secondaryText,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const Text(
                'Nutrition',
                style: TextStyle(
                  color: Citrus.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _NutritionCard(
                      label: 'Calories',
                      value: '${product.calories}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NutritionCard(
                      label: 'Protein',
                      value: '${product.protein}g',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NutritionCard(
                      label: 'Carbs',
                      value: '${product.carbs}g',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NutritionCard(
                      label: 'Fats',
                      value: '${product.fats}g',
                    ),
                  ),
                ],
              ),

              if (product.ingredients.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Ingredients',
                  style: TextStyle(
                    color: Citrus.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: product.ingredients.map((ingredient) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Citrus.lightGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        ingredient,
                        style: const TextStyle(
                          color: Citrus.forest,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              if (product.tags.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Tags',
                  style: TextStyle(
                    color: Citrus.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: product.tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Citrus.lightOrange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Citrus.bloodOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 28),

              const Text(
                'Quantity',
                style: TextStyle(
                  color: Citrus.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Citrus.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Citrus.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _decreaseQuantity,
                          icon: const Icon(Icons.remove),
                          color: Citrus.forest,
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(
                            color: Citrus.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          onPressed: _increaseQuantity,
                          icon: const Icon(Icons.add),
                          color: Citrus.forest,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${total.toStringAsFixed(0)} EGP',
                    style: const TextStyle(
                      color: Citrus.forest,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: product.stock > 0 ? _addToCart : null,
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text(
                    'Add to Cart',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Citrus.forest,
                    foregroundColor: Citrus.white,
                    disabledBackgroundColor: Citrus.border,
                    disabledForegroundColor: Citrus.secondaryText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  final String label;
  final String value;

  const _NutritionCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Citrus.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Citrus.border,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Citrus.forest,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Citrus.secondaryText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}