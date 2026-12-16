import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'category_page.dart';

class ShopMenuScreen extends StatelessWidget {
  const ShopMenuScreen({super.key});

  static const Color forestGreen = Color(0xFF557A46);
  static const Color cream = Color(0xFFF7F3E9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        title: const Text(
          'Shop',
          style: TextStyle(
            color: forestGreen,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('categories')
            .where('isActive', isEqualTo: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: forestGreen,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No categories available.',
                style: TextStyle(
                  color: forestGreen,
                  fontSize: 16,
                ),
              ),
            );
          }

          final categories = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: categories.length,

            itemBuilder: (context, index) {
              final category = categories[index];

              final data =
                  category.data() as Map<String, dynamic>;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),

                child: CategoryCard(
                  categoryId: category.id,
                  name: data['name'] ?? '',
                  imageUrl: data['imageUrl'] ?? '',
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String categoryId;
  final String name;
  final String imageUrl;

  const CategoryCard({
    super.key,
    required this.categoryId,
    required this.name,
    required this.imageUrl,
  });

  static const Color forestGreen = Color(0xFF557A46);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryPage(
              categoryId: categoryId,
              categoryName: name,
            ),
          ),
        );
      },

      child: Container(
        height: 190,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),

          child: Stack(
            fit: StackFit.expand,

            children: [
              Image.network(
                imageUrl,
                fit: BoxFit.cover,

                errorBuilder: (
                  context,
                  error,
                  stackTrace,
                ) {
                  return Container(
                    color: const Color(0xFFA9B99A),
                    child: const Icon(
                      Icons.restaurant,
                      size: 60,
                      color: forestGreen,
                    ),
                  );
                },
              ),

              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.65),
                    ],
                  ),
                ),
              ),

              Positioned(
                left: 20,
                right: 20,
                bottom: 18,

                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.all(10),

                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: forestGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}