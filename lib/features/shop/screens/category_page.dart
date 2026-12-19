
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';

import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/data/products.dart';
import 'package:nutriverse/features/favorites/favorites_store.dart';
import 'package:nutriverse/features/shop/screens/product_details_page.dart';

class CategoryPage extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const CategoryPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        actions: const [ThemeToggleButton()],
        backgroundColor: AppColors.cream,
        elevation: 0,
        foregroundColor: AppColors.forest,
        title: Text(
          categoryName,
          style: const TextStyle(
            color: AppColors.forest,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .where('categoryId', isEqualTo: categoryId)
            .where('isAvailable', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Something went wrong:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.orange,
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.forest,
              ),
            );
          }

          final products = snapshot.data?.docs ?? [];

          if (products.isEmpty) {
            return const Center(
              child: Text(
                'No products available yet.',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.secondaryText,
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final doc = products[index];
              final product = {
                ...doc.data(),
                'id': doc.id,
              };

              final String name = product['name'] ?? '';
              final String imageUrl = product['imageUrl'] ?? '';
              final double price =
                  (product['price'] ?? 0).toDouble();
              final int calories =
                  (product['calories'] ?? 0).toInt();

              return _ProductCard(
                product: product,
                name: name,
                imageUrl: imageUrl,
                price: price,
                calories: calories,
              );
            },
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final String name;
  final String imageUrl;
  final double price;
  final int calories;

  const _ProductCard({
    required this.product,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.calories,
  });

  // Convert the Firestore Map into your Product model.
  Product getProduct() {
    return Product(
      id: product['id'] ?? '',
      name: product['name'] ?? '',
      description: product['description'] ?? '',
      price: (product['price'] ?? 0).toDouble(),
      categoryId: product['categoryId'] ?? '',
      calories: (product['calories'] ?? 0).toInt(),
      protein: (product['protein'] ?? 0).toInt(),
      carbs: (product['carbs'] ?? 0).toInt(),
      fats: (product['fats'] ?? 0).toInt(),
      stock: (product['stock'] ?? 0).toInt(),
      imageUrl: product['imageUrl'] ?? '',
      ingredients: List<String>.from(
        product['ingredients'] ?? [],
      ),
      tags: List<String>.from(
        product['tags'] ?? [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsPage(
                product: getProduct(),
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.sage,
                                child: const Icon(
                                  Icons.restaurant,
                                  size: 50,
                                  color: AppColors.forest,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: AppColors.sage,
                            child: const Icon(
                              Icons.restaurant,
                              size: 50,
                              color: AppColors.forest,
                            ),
                          ),

                    // Favourite heart button
                    Positioned(
                      top: 6,
                      right: 6,
                      child: ListenableBuilder(
                        listenable: favorites,
                        builder: (context, _) {
                          final currentProduct = getProduct();
                          final isFavorite =
                              favorites.isFavorite(currentProduct);

                          return IconButton.filled(
                            tooltip: isFavorite
                                ? 'Remove from favourites'
                                : 'Add to favourites',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: AppColors.orange,
                            ),
                            onPressed: () {
                              favorites.toggle(currentProduct);
                            },
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            size: 15,
                            color: AppColors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$calories kcal',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${price.toStringAsFixed(0)} EGP',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.forest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: AppColors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
