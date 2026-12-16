import 'package:flutter/material.dart';

class ProductDetailsPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailsPage({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final String name = product['name'] ?? '';
    final String description = product['description'] ?? '';
    final String imageUrl = product['imageUrl'] ?? '';
    final double price = (product['price'] ?? 0).toDouble();
    final int calories = product['calories'] ?? 0;
    final int protein = product['protein'] ?? 0;
    final int carbs = product['carbs'] ?? 0;
    final int fats = product['fats'] ?? 0;
    final int stock = product['stock'] ?? 0;

    final List ingredients =
        product['ingredients'] is List ? product['ingredients'] : [];

    final List tags = product['tags'] is List ? product['tags'] : [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3E9),
        elevation: 0,
        foregroundColor: const Color(0xFF557A46),
        title: const Text(
          'Product Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PRODUCT IMAGE
            SizedBox(
              width: double.infinity,
              height: 300,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFA9B99A),
                          child: const Icon(
                            Icons.restaurant,
                            size: 80,
                            color: Colors.white,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFFA9B99A),
                      child: const Icon(
                        Icons.restaurant,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAME + PRICE
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF557A46),
                          ),
                        ),
                      ),
                      Text(
                        '${price.toStringAsFixed(0)} EGP',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE7A36D),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // TAGS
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
                            color: const Color(0xFFA9B99A).withOpacity(0.35),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            tag.toString(),
                            style: const TextStyle(
                              color: Color(0xFF557A46),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 20),

                  // DESCRIPTION
                  const Text(
                    'About this meal',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF557A46),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // NUTRITION
                  const Text(
                    'Nutrition',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF557A46),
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
                      _NutritionCard(
                        title: 'Fats',
                        value: '$fats',
                        unit: 'g',
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // INGREDIENTS
                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF557A46),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ingredients.map((ingredient) {
                      return Chip(
                        label: Text(ingredient.toString()),
                        backgroundColor: Colors.white,
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 25),

                  // STOCK
                  Row(
                    children: [
                      Icon(
                        stock > 0 ? Icons.check_circle : Icons.cancel,
                        color: stock > 0 ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stock > 0
                            ? '$stock available'
                            : 'Currently unavailable',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // ORDER BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: stock > 0
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Added to cart!',
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF557A46),
                        foregroundColor: Colors.white,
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
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF557A46),
              ),
            ),
            Text(
              unit,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}