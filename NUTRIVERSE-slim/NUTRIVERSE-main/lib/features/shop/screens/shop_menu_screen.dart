import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';
import '../../../data/products.dart';
import '../../../core/theme/app_colors.dart';
import '../../../state/cart_store.dart';
import 'product_details_page.dart';

class ShopMenuScreen extends StatefulWidget {
  const ShopMenuScreen({super.key});

  @override
  State<ShopMenuScreen> createState() => _ShopMenuScreenState();
}

class _ShopMenuScreenState extends State<ShopMenuScreen> {
  String _selectedCategoryId = 'all';

  final List<Map<String, String>> _categories = [
    {
      'id': 'all',
      'name': 'All',
    },
    {
      'id': 'healthy_meals',
      'name': 'Healthy Meals',
    },
    {
      'id': 'healthy_snacks',
      'name': 'Healthy Snacks',
    },
    {
      'id': 'smoothies_juices',
      'name': 'Smoothies & Juices',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,

      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkText,
        elevation: 0,

        title: const Text(
          'Shop',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),

        actions: [ThemeToggleButton(), 
          IconButton(
            onPressed: () {
              // No message.
            },
            tooltip: 'Cart',
            icon: const Icon(
              Icons.shopping_cart_outlined,
              color: AppColors.forest,
              size: 27,
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [
          _buildCategoryNavigation(),

          const SizedBox(height: 8),

          Expanded(
            child: _buildProducts(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryNavigation() {
    return SizedBox(
      height: 52,

      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ),

        scrollDirection: Axis.horizontal,

        itemCount: _categories.length,

        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },

        itemBuilder: (context, index) {
          final category = _categories[index];

          final categoryId = category['id']!;
          final categoryName = category['name']!;

          final isSelected =
              _selectedCategoryId == categoryId;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryId = categoryId;
              });
            },

            child: AnimatedContainer(
              duration: const Duration(
                milliseconds: 200,
              ),

              padding: const EdgeInsets.symmetric(
                horizontal: 17,
              ),

              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.forest
                    : AppColors.white,

                borderRadius:
                    BorderRadius.circular(25),

                border: Border.all(
                  color: isSelected
                      ? AppColors.forest
                      : AppColors.border,
                ),
              ),

              child: Center(
                child: Text(
                  categoryName,

                  style: TextStyle(
                    color: isSelected
                        ? AppColors.white
                        : AppColors.forest,

                    fontSize: 12,

                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProducts() {
    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .where(
            'isAvailable',
            isEqualTo: true,
          )
          .snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Something went wrong.',
              style: TextStyle(
                color: AppColors.darkText,
              ),
            ),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.forest,
            ),
          );
        }

        final documents =
            snapshot.data?.docs ?? [];

        final products = documents.where((doc) {
          final data = doc.data();

          if (_selectedCategoryId == 'all') {
            return true;
          }

          return data['categoryId'] ==
              _selectedCategoryId;
        }).toList();

        if (products.isEmpty) {
          return _buildEmptyState();
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  15,
                ),

                child: Text(
                  _selectedCategoryName,

                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(
                        color:
                            AppColors.darkText,
                        fontWeight:
                            FontWeight.bold,
                      ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                12,
                0,
                12,
                25,
              ),

              sliver: SliverGrid(
                delegate:
                    SliverChildBuilderDelegate(
                  (context, index) {
                    final product =
                        products[index];

                    return _buildProductCard(
                      product,
                    );
                  },

                  childCount: products.length,
                ),

                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String get _selectedCategoryName {
    final category =
        _categories.firstWhere(
      (category) =>
          category['id'] ==
          _selectedCategoryId,
      orElse: () => _categories.first,
    );

    return category['name']!;
  }

  Widget _buildProductCard(
    QueryDocumentSnapshot<
            Map<String, dynamic>>
        product,
  ) {
    final data = product.data();

    final String name =
        data['name'] as String? ?? 'Product';

    final String imageUrl =
        data['imageUrl'] as String? ?? '';

    final String description =
        data['description'] as String? ?? '';

    final double price =
        (data['price'] as num?)?.toDouble() ?? 0;

    final int stock =
        (data['stock'] as num?)?.toInt() ?? 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (context) =>
                ProductDetailsPage(
              product: data,
            ),
          ),
        );
      },

      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,

          borderRadius:
              BorderRadius.circular(14),

          border: Border.all(
            color: AppColors.border,
          ),
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            // PRODUCT IMAGE
            SizedBox(
              height: 125,
              width: double.infinity,

              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),

                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,

                        width:
                            double.infinity,

                        height: 125,

                        fit: BoxFit.cover,

                        errorBuilder:
                            (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return _buildImagePlaceholder();
                        },
                      )
                    : _buildImagePlaceholder(),
              ),
            ),

            // PRODUCT INFORMATION
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  8,
                  8,
                  8,
                  9,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      name,

                      maxLines: 2,

                      overflow:
                          TextOverflow.ellipsis,

                      style:
                          const TextStyle(
                        color:
                            AppColors.darkText,
                        fontSize: 12,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    if (description.isNotEmpty)
                      Text(
                        description,

                        maxLines: 2,

                        overflow:
                            TextOverflow.ellipsis,

                        style:
                            const TextStyle(
                          color: AppColors
                              .secondaryText,
                          fontSize: 9,
                          height: 1.2,
                        ),
                      ),

                    const Spacer(),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,

                      children: [
                        Flexible(
                          child: Text(
                            '${price.toStringAsFixed(0)} EGP',

                            overflow:
                                TextOverflow
                                    .ellipsis,

                            style:
                                const TextStyle(
                              color:
                                  AppColors.forest,
                              fontSize: 11,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 4,
                        ),

                        // ADD TO CART BUTTON
                        GestureDetector(
                          onTap: stock <= 0
                              ? null
                              : () {
                                  final cartProduct =
                                      Product(
                                    id: product.id,
                                    name: name,
                                    price: price,
                                    imageUrl:
                                        imageUrl,
                                    description:
                                        description,
                                    stock: stock,
                                    calories:
                                        (data['calories']
                                                    as num?)
                                                ?.toInt() ??
                                            0,
                                    protein:
                                        (data['protein']
                                                    as num?)
                                                ?.toInt() ??
                                            0,
                                    carbs:
                                        (data['carbs']
                                                    as num?)
                                                ?.toInt() ??
                                            0,
                                    fats:
                                        (data['fats']
                                                    as num?)
                                                ?.toInt() ??
                                            0,
                                    ingredients:
                                        data['ingredients']
                                                is List
                                            ? List<String>.from(
                                                data[
                                                    'ingredients'],
                                              )
                                            : [],
                                    tags:
                                        data['tags']
                                                is List
                                            ? List<String>.from(
                                                data[
                                                    'tags'],
                                              )
                                            : [], categoryId: '',
                                  );

                                  cart.add(
                                    cartProduct,
                                  );
                                },

                          child: Container(
                            height: 25,
                            width: 25,

                            decoration:
                                BoxDecoration(
                              color: AppColors
                                  .lightGreen,

                              borderRadius:
                                  BorderRadius
                                      .circular(8),
                            ),

                            child: Icon(
                              Icons.add_rounded,

                              color:
                                  stock > 0
                                      ? AppColors
                                          .forest
                                      : AppColors
                                          .secondaryText,

                              size: 17,
                            ),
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
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 125,

      color: AppColors.lightGreen,

      child: const Center(
        child: Icon(
          Icons.restaurant_rounded,
          color: AppColors.forest,
          size: 32,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Container(
              padding:
                  const EdgeInsets.all(20),

              decoration:
                  const BoxDecoration(
                color:
                    AppColors.lightGreen,
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.search_off_rounded,
                color: AppColors.forest,
                size: 40,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'No products found',

              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                    color:
                        AppColors.darkText,
                    fontWeight:
                        FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 6),

            const Text(
              'There are no products in this category yet.',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                color:
                    AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}