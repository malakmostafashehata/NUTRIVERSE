import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';
import 'package:nutriverse/state/favorites_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/products.dart';
import '../../../state/cart_store.dart';

class ProductDetailsPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final String name = product['name'] ?? '';
    final String description = product['description'] ?? '';
    final String imageUrl = product['imageUrl'] ?? '';

    final double price = (product['price'] ?? 0).toDouble();

    final int calories = (product['calories'] ?? 0).toInt();

    final int protein = (product['protein'] ?? 0).toInt();

    final int carbs = (product['carbs'] ?? 0).toInt();

    final int fats = (product['fats'] ?? 0).toInt();

    final int stock = (product['stock'] ?? 0).toInt();

    final List ingredients = product['ingredients'] is List
        ? product['ingredients']
        : [];

    final List tags = product['tags'] is List ? product['tags'] : [];

    Product createProduct() {
      return Product.fromMap(
        (product['id'] ?? '').toString(),
        {
          ...product,
          'name': name,
          'price': price,
          'imageUrl': imageUrl,
          'description': description,
          'stock': stock,
        },
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        actions: [ThemeToggleButton(), ListenableBuilder(listenable: favorites, builder: (context, _) { final favoriteProduct = createProduct(); final isFavorite = favorites.isFavorite(favoriteProduct); return IconButton(tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites', onPressed: () => favorites.toggle(favoriteProduct), icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: AppColors.orange)); }),],
        backgroundColor: AppColors.cream,
        elevation: 0,
        foregroundColor: AppColors.forest,
        title: const Text(
          'Product Details',
          style: TextStyle(
            color: AppColors.forest,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: 300,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColors.sage,
                          child: const Icon(
                            Icons.restaurant,
                            size: 80,
                            color: AppColors.forest,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: AppColors.sage,
                      child: const Icon(
                        Icons.restaurant,
                        size: 80,
                        color: AppColors.forest,
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.forest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${price.toStringAsFixed(0)} EGP',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (tags.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            tag.toString(),
                            style: const TextStyle(
                              color: AppColors.forest,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 20),
                  const Text(
                    'About this product',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Nutrition',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _NutritionCard(
                        title: 'Calories',
                        value: '$calories',
                        unit: 'kcal',
                      ),
                      const SizedBox(width: 10),
                      _NutritionCard(
                        title: 'Protein',
                        value: '$protein',
                        unit: 'g',
                      ),
                      const SizedBox(width: 10),
                      _NutritionCard(
                        title: 'Carbs',
                        value: '$carbs',
                        unit: 'g',
                      ),
                      const SizedBox(width: 10),
                      _NutritionCard(title: 'Fats', value: '$fats', unit: 'g'),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ingredients.map((ingredient) {
                      return Chip(
                        label: Text(ingredient.toString()),
                        backgroundColor: AppColors.white,
                        side: const BorderSide(color: AppColors.border),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      Icon(
                        stock > 0 ? Icons.check_circle : Icons.cancel,
                        color: stock > 0 ? AppColors.forest : AppColors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stock > 0
                            ? '$stock available'
                            : 'Currently unavailable',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: stock > 0
                          ? () {
                              final added = cart.add(createProduct());
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      added
                                          ? '$name added to your cart'
                                          : 'No more $name in stock',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.forest,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Add to Cart',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;

  const _NutritionCard({
    required this.title,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.forest,
              ),
            ),
            Text(
              unit,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.darkText),
            ),
          ],
        ),
      ),
    );
  }
}
