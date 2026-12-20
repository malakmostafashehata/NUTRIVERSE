import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/features/admin/admin_articles_tab.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  bool _checkingAdmin = true;
  bool _isAdmin = false;

  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging && mounted) setState(() {});
    });
    _checkAdmin();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _checkAdmin() async {
    final user = _auth.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _checkingAdmin = false;
        _isAdmin = false;
      });

      return;
    }

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      final data = snapshot.data();

      final role = data?['role']
          ?.toString()
          .trim()
          .toLowerCase();

      if (!mounted) return;

      setState(() {
        _isAdmin = role == 'admin';
        _checkingAdmin = false;
      });
    } catch (e) {
      debugPrint('ADMIN CHECK ERROR: $e');

      if (!mounted) return;

      setState(() {
        _checkingAdmin = false;
        _isAdmin = false;
      });
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
      (route) => false,
    );
  }

  String _categoryPrefix(String categoryId) {
    switch (categoryId) {
      case 'healthy_meals':
        return 'meal';

      case 'healthy_snacks':
        return 'snack';

      case 'smoothies_juices':
        return 'drink';

      default:
        return 'product';
    }
  }

  String _categoryName(String categoryId) {
    switch (categoryId) {
      case 'healthy_meals':
        return 'Healthy Meals';

      case 'healthy_snacks':
        return 'Healthy Snacks';

      case 'smoothies_juices':
        return 'Smoothies & Juices';

      default:
        return categoryId;
    }
  }

  Future<String> _generateProductId(
    String categoryId,
  ) async {
    final prefix =
        _categoryPrefix(categoryId);

    final snapshot = await _firestore
        .collection('products')
        .get();

    int highestNumber = 0;

    for (final doc in snapshot.docs) {
      final id = doc.id;

      if (!id.startsWith('${prefix}_')) {
        continue;
      }

      final numberText = id.substring(
        '${prefix}_'.length,
      );

      final number = int.tryParse(numberText);

      if (number != null &&
          number > highestNumber) {
        highestNumber = number;
      }
    }

    int nextNumber = highestNumber + 1;

    while (true) {
      final candidate =
          '${prefix}_${nextNumber.toString().padLeft(3, '0')}';

      final existing = await _firestore
          .collection('products')
          .doc(candidate)
          .get();

      if (!existing.exists) {
        return candidate;
      }

      nextNumber++;
    }
  }

  List<String> _textToList(String text) {
    return text
        .split(',')
        .map((item) => item.trim())
        .where(
          (item) => item.isNotEmpty,
        )
        .toList();
  }

  String _listToText(dynamic value) {
    if (value is! List) {
      return '';
    }

    return value
        .map((item) => item.toString())
        .join(', ');
  }

  Widget _imagePreview(String url) {
    if (url.trim().isEmpty) {
      return Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Citrus.cream,
          borderRadius:
              BorderRadius.circular(12),
          border: Border.all(
            color: Citrus.border,
          ),
        ),
        alignment: Alignment.center,
        child: const Text(
          'No image',
          style: TextStyle(
            color: Citrus.secondaryText,
          ),
        ),
      );
    }

    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Citrus.cream,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: Citrus.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        url.trim(),
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return const Center(
            child: Text(
              'Image could not be loaded',
              style: TextStyle(
                color: Citrus.secondaryText,
              ),
            ),
          );
        },
        loadingBuilder: (
          context,
          child,
          loadingProgress,
        ) {
          if (loadingProgress == null) {
            return child;
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }

  Future<void> _addProduct() async {
    final nameController =
        TextEditingController();

    final descriptionController =
        TextEditingController();

    final priceController =
        TextEditingController();

    final stockController =
        TextEditingController();

    final imageController =
        TextEditingController();

    final caloriesController =
        TextEditingController();

    final proteinController =
        TextEditingController();

    final carbsController =
        TextEditingController();

    final fatsController =
        TextEditingController();

    final ingredientsController =
        TextEditingController();

    final tagsController =
        TextEditingController();

    String categoryId =
        'healthy_meals';

    bool isAvailable = true;
    bool saving = false;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (
              context,
              setDialogState,
            ) {
              return AlertDialog(
                title: const Text(
                  'Add Product',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 500,
                  child:
                      SingleChildScrollView(
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min,
                      children: [
                        TextField(
                          controller:
                              nameController,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Product name *',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              descriptionController,
                          maxLines: 3,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Description *',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        DropdownButtonFormField<
                            String>(
                          initialValue: categoryId,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Category',
                            border:
                                OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value:
                                  'healthy_meals',
                              child: Text(
                                'Healthy Meals',
                              ),
                            ),
                            DropdownMenuItem(
                              value:
                                  'healthy_snacks',
                              child: Text(
                                'Healthy Snacks',
                              ),
                            ),
                            DropdownMenuItem(
                              value:
                                  'smoothies_juices',
                              child: Text(
                                'Smoothies & Juices',
                              ),
                            ),
                          ],
                          onChanged: saving
                              ? null
                              : (value) {
                                  if (value ==
                                      null) {
                                    return;
                                  }

                                  setDialogState(
                                    () {
                                      categoryId =
                                          value;
                                    },
                                  );
                                },
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller:
                                    priceController,
                                keyboardType:
                                    const TextInputType
                                        .numberWithOptions(
                                  decimal: true,
                                ),
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Price *',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 12,
                            ),

                            Expanded(
                              child: TextField(
                                controller:
                                    stockController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Stock *',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              imageController,
                          keyboardType:
                              TextInputType.url,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Image URL',
                            hintText:
                                'https://...',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        ValueListenableBuilder<
                            TextEditingValue>(
                          valueListenable:
                              imageController,
                          builder: (
                            context,
                            value,
                            child,
                          ) {
                            return _imagePreview(
                              value.text,
                            );
                          },
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller:
                                    caloriesController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Calories',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            Expanded(
                              child: TextField(
                                controller:
                                    proteinController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Protein',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller:
                                    carbsController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Carbs',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            Expanded(
                              child: TextField(
                                controller:
                                    fatsController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Fats',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              ingredientsController,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Ingredients',
                            hintText:
                                'chicken, rice, avocado',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              tagsController,
                          decoration:
                              const InputDecoration(
                            labelText: 'Tags',
                            hintText:
                                'healthy, high protein',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        SwitchListTile(
                          contentPadding:
                              EdgeInsets.zero,
                          title: const Text(
                            'Available',
                          ),
                          value: isAvailable,
                          onChanged: saving
                              ? null
                              : (value) {
                                  setDialogState(
                                    () {
                                      isAvailable =
                                          value;
                                    },
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () {
                            Navigator.pop(
                              dialogContext,
                            );
                          },
                    child:
                        const Text('Cancel'),
                  ),

                  ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Citrus.forest,
                      foregroundColor:
                          Colors.white,
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            final name =
                                nameController
                                    .text
                                    .trim();

                            final description =
                                descriptionController
                                    .text
                                    .trim();

                            final price =
                                double.tryParse(
                              priceController
                                  .text
                                  .trim(),
                            );

                            final stock =
                                int.tryParse(
                              stockController
                                  .text
                                  .trim(),
                            );

                            if (name.isEmpty ||
                                description
                                    .isEmpty ||
                                price == null ||
                                stock == null ||
                                price < 0 ||
                                stock < 0) {
                              ScaffoldMessenger
                                  .of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter a valid name, description, price and stock.',
                                  ),
                                ),
                              );

                              return;
                            }

                            setDialogState(
                              () {
                                saving = true;
                              },
                            );

                            try {
                              final productId =
                                  await _generateProductId(
                                categoryId,
                              );

                              await _firestore
                                  .collection(
                                    'products',
                                  )
                                  .doc(productId)
                                  .set({
                                'name': name,
                                'description':
                                    description,
                                'categoryId':
                                    categoryId,
                                'price': price,
                                'stock': stock,
                                'imageUrl':
                                    imageController
                                        .text
                                        .trim(),
                                'calories':
                                    int.tryParse(
                                          caloriesController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'protein':
                                    int.tryParse(
                                          proteinController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'carbs':
                                    int.tryParse(
                                          carbsController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'fats':
                                    int.tryParse(
                                          fatsController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'ingredients':
                                    _textToList(
                                  ingredientsController
                                      .text,
                                ),
                                'tags':
                                    _textToList(
                                  tagsController
                                      .text,
                                ),
                                'isAvailable':
                                    isAvailable,
                                'createdAt':
                                    FieldValue
                                        .serverTimestamp(),
                                'updatedAt':
                                    FieldValue
                                        .serverTimestamp(),
                              });

                              if (!dialogContext
                                  .mounted) {
                                return;
                              }

                              Navigator.pop(
                                dialogContext,
                              );

                              if (!mounted) {
                                return;
                              }

                              ScaffoldMessenger
                                  .of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Product added: $productId',
                                  ),
                                ),
                              );
                            } catch (e) {
                              debugPrint(
                                'ADD PRODUCT ERROR: $e',
                              );

                              if (!dialogContext
                                  .mounted) {
                                return;
                              }

                              setDialogState(
                                () {
                                  saving = false;
                                },
                              );

                              ScaffoldMessenger
                                  .of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Could not add product: $e',
                                  ),
                                ),
                              );
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Text(
                            'Add Product',
                          ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();
      stockController.dispose();
      imageController.dispose();
      caloriesController.dispose();
      proteinController.dispose();
      carbsController.dispose();
      fatsController.dispose();
      ingredientsController.dispose();
      tagsController.dispose();
    }
  }

  Future<void> _editProduct(
    DocumentSnapshot<Map<String, dynamic>>
        document,
  ) async {
    final data = document.data();

    if (data == null) return;

    final nameController =
        TextEditingController(
      text: data['name']?.toString() ?? '',
    );

    final descriptionController =
        TextEditingController(
      text:
          data['description']?.toString() ?? '',
    );

    final priceController =
        TextEditingController(
      text: data['price']?.toString() ?? '0',
    );

    final stockController =
        TextEditingController(
      text: data['stock']?.toString() ?? '0',
    );

    final imageController =
        TextEditingController(
      text:
          data['imageUrl']?.toString() ?? '',
    );

    final caloriesController =
        TextEditingController(
      text:
          data['calories']?.toString() ?? '0',
    );

    final proteinController =
        TextEditingController(
      text:
          data['protein']?.toString() ?? '0',
    );

    final carbsController =
        TextEditingController(
      text:
          data['carbs']?.toString() ?? '0',
    );

    final fatsController =
        TextEditingController(
      text:
          data['fats']?.toString() ?? '0',
    );

    final ingredientsController =
        TextEditingController(
      text: _listToText(
        data['ingredients'],
      ),
    );

    final tagsController =
        TextEditingController(
      text: _listToText(
        data['tags'],
      ),
    );

    String categoryId =
        data['categoryId']?.toString() ??
            'healthy_meals';

    if (![
      'healthy_meals',
      'healthy_snacks',
      'smoothies_juices',
    ].contains(categoryId)) {
      categoryId = 'healthy_meals';
    }

    bool isAvailable =
        data['isAvailable'] != false;

    bool saving = false;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (
              context,
              setDialogState,
            ) {
              return AlertDialog(
                title: Text(
                  'Edit ${document.id}',
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 500,
                  child:
                      SingleChildScrollView(
                    child: Column(
                      mainAxisSize:
                          MainAxisSize.min,
                      children: [
                        TextField(
                          controller:
                              nameController,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Product name',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              descriptionController,
                          maxLines: 3,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Description',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        DropdownButtonFormField<
                            String>(
                          initialValue: categoryId,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Category',
                            border:
                                OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value:
                                  'healthy_meals',
                              child: Text(
                                'Healthy Meals',
                              ),
                            ),
                            DropdownMenuItem(
                              value:
                                  'healthy_snacks',
                              child: Text(
                                'Healthy Snacks',
                              ),
                            ),
                            DropdownMenuItem(
                              value:
                                  'smoothies_juices',
                              child: Text(
                                'Smoothies & Juices',
                              ),
                            ),
                          ],
                          onChanged: saving
                              ? null
                              : (value) {
                                  if (value ==
                                      null) {
                                    return;
                                  }

                                  setDialogState(
                                    () {
                                      categoryId =
                                          value;
                                    },
                                  );
                                },
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller:
                                    priceController,
                                keyboardType:
                                    const TextInputType
                                        .numberWithOptions(
                                  decimal: true,
                                ),
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Price',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 12,
                            ),

                            Expanded(
                              child: TextField(
                                controller:
                                    stockController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Stock',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              imageController,
                          keyboardType:
                              TextInputType.url,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Image URL',
                            hintText:
                                'https://...',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        ValueListenableBuilder<
                            TextEditingValue>(
                          valueListenable:
                              imageController,
                          builder: (
                            context,
                            value,
                            child,
                          ) {
                            return _imagePreview(
                              value.text,
                            );
                          },
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller:
                                    caloriesController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Calories',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            Expanded(
                              child: TextField(
                                controller:
                                    proteinController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Protein',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller:
                                    carbsController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Carbs',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            Expanded(
                              child: TextField(
                                controller:
                                    fatsController,
                                keyboardType:
                                    TextInputType
                                        .number,
                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      'Fats',
                                  border:
                                      OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              ingredientsController,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Ingredients',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        TextField(
                          controller:
                              tagsController,
                          decoration:
                              const InputDecoration(
                            labelText: 'Tags',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        SwitchListTile(
                          contentPadding:
                              EdgeInsets.zero,
                          title: const Text(
                            'Available',
                          ),
                          value: isAvailable,
                          onChanged: saving
                              ? null
                              : (value) {
                                  setDialogState(
                                    () {
                                      isAvailable =
                                          value;
                                    },
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () {
                            Navigator.pop(
                              dialogContext,
                            );
                          },
                    child:
                        const Text('Cancel'),
                  ),

                  ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Citrus.forest,
                      foregroundColor:
                          Colors.white,
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            final name =
                                nameController
                                    .text
                                    .trim();

                            final price =
                                double.tryParse(
                              priceController
                                  .text
                                  .trim(),
                            );

                            final stock =
                                int.tryParse(
                              stockController
                                  .text
                                  .trim(),
                            );

                            if (name.isEmpty ||
                                price == null ||
                                stock == null ||
                                price < 0 ||
                                stock < 0) {
                              ScaffoldMessenger
                                  .of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter a valid name, price and stock.',
                                  ),
                                ),
                              );

                              return;
                            }

                            setDialogState(
                              () {
                                saving = true;
                              },
                            );

                            try {
                              await document
                                  .reference
                                  .update({
                                'name': name,
                                'description':
                                    descriptionController
                                        .text
                                        .trim(),
                                'categoryId':
                                    categoryId,
                                'price': price,
                                'stock': stock,
                                'imageUrl':
                                    imageController
                                        .text
                                        .trim(),
                                'calories':
                                    int.tryParse(
                                          caloriesController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'protein':
                                    int.tryParse(
                                          proteinController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'carbs':
                                    int.tryParse(
                                          carbsController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'fats':
                                    int.tryParse(
                                          fatsController
                                              .text
                                              .trim(),
                                        ) ??
                                        0,
                                'ingredients':
                                    _textToList(
                                  ingredientsController
                                      .text,
                                ),
                                'tags':
                                    _textToList(
                                  tagsController
                                      .text,
                                ),
                                'isAvailable':
                                    isAvailable,
                                'updatedAt':
                                    FieldValue
                                        .serverTimestamp(),
                              });

                              if (!dialogContext
                                  .mounted) {
                                return;
                              }

                              Navigator.pop(
                                dialogContext,
                              );

                              if (!mounted) {
                                return;
                              }

                              ScaffoldMessenger
                                  .of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Product updated successfully.',
                                  ),
                                ),
                              );
                            } catch (e) {
                              debugPrint(
                                'EDIT PRODUCT ERROR: $e',
                              );

                              if (!dialogContext
                                  .mounted) {
                                return;
                              }

                              setDialogState(
                                () {
                                  saving = false;
                                },
                              );

                              ScaffoldMessenger
                                  .of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Could not update product: $e',
                                  ),
                                ),
                              );
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color:
                                  Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Changes',
                          ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();
      stockController.dispose();
      imageController.dispose();
      caloriesController.dispose();
      proteinController.dispose();
      carbsController.dispose();
      fatsController.dispose();
      ingredientsController.dispose();
      tagsController.dispose();
    }
  }

  Future<void> _deleteProduct(
    DocumentSnapshot<Map<String, dynamic>>
        document,
  ) async {
    final data = document.data();

    final productName =
        data?['name']?.toString() ??
            document.id;

    final confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title:
              const Text('Delete product?'),
          content: Text(
            'Are you sure you want to delete "$productName"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child:
                  const Text('Cancel'),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Citrus.bloodOrange,
                foregroundColor:
                    Colors.white,
              ),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child:
                  const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await document.reference.delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text('Product deleted.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Could not delete product: $e',
          ),
        ),
      );
    }
  }

  Widget _productImage(
    String imageUrl,
  ) {
    if (imageUrl.trim().isEmpty) {
      return Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          color: Citrus.lightGreen,
          borderRadius:
              BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.fastfood,
          size: 45,
          color: Citrus.forest,
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(12),
      child: SizedBox(
        width: 110,
        height: 110,
        child: Image.network(
          imageUrl.trim(),
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) {
            return Container(
              color: Citrus.lightGreen,
              alignment: Alignment.center,
              child: const Icon(
                Icons.broken_image,
                size: 40,
                color:
                    Citrus.secondaryText,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductCard(
    DocumentSnapshot<Map<String, dynamic>>
        document,
  ) {
    final data =
        document.data() ?? {};

    final name =
        data['name']?.toString() ??
            document.id;

    final price =
        data['price'] is num
            ? (data['price'] as num)
                .toDouble()
            : 0.0;

    final stock =
        data['stock'] is num
            ? (data['stock'] as num).toInt()
            : 0;

    final categoryId =
        data['categoryId']
                ?.toString() ??
            '';

    final imageUrl =
        data['imageUrl']
                ?.toString() ??
            '';

    final isAvailable =
        data['isAvailable'] != false;

    return Card(
      elevation: 2,
      color: Colors.white,
      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _productImage(imageUrl),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                      color: Citrus.ink,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    document.id,
                    style:
                        const TextStyle(
                      fontSize: 12,
                      color:
                          Citrus.secondaryText,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(
                    _categoryName(
                      categoryId,
                    ),
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      color:
                          Citrus.forest,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      Text(
                        '${price.toStringAsFixed(0)} EGP',
                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Citrus.bloodOrange,
                        ),
                      ),

                      Text(
                        'Stock: $stock',
                        style: TextStyle(
                          fontWeight:
                              FontWeight.w600,
                          color: stock == 0
                              ? Citrus
                                  .bloodOrange
                              : Citrus.ink,
                        ),
                      ),

                      Text(
                        isAvailable
                            ? 'Available'
                            : 'Unavailable',
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight.w600,
                          color: isAvailable
                              ? Citrus.forest
                              : Citrus
                                  .secondaryText,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          _editProduct(
                            document,
                          );
                        },
                        icon: const Icon(
                          Icons.edit,
                          size: 18,
                        ),
                        label:
                            const Text(
                          'Edit',
                        ),
                      ),

                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () {
                          _deleteProduct(
                            document,
                          );
                        },
                        icon:
                            const Icon(
                          Icons
                              .delete_outline,
                          color: Citrus
                              .bloodOrange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_checkingAdmin) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'NUTRIVERSE',
          ),
        ),
        body: const Center(
          child: Text(
            'You do not have admin access.',
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          Citrus.cream,

      appBar: AppBar(
        backgroundColor:
            Citrus.forest,
        foregroundColor:
            Colors.white,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon:
                const Icon(
              Icons.logout,
            ),
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Citrus.tangerine,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Products'),
            Tab(icon: Icon(Icons.article_outlined), text: 'Articles'),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabs,
        children: [
      StreamBuilder<
          QuerySnapshot<
              Map<String, dynamic>>>(
        stream: _firestore
            .collection('products')
            .snapshots(),

        builder:
            (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  24,
                ),
                child: Text(
                  'Error loading products:\n${snapshot.error}',
                  textAlign:
                      TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot
                  .connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final documents =
              snapshot.data?.docs ??
                  [];

          if (documents.isEmpty) {
            return const Center(
              child: Text(
                'No products found.',
                style: TextStyle(
                  fontSize: 18,
                  color:
                      Citrus.secondaryText,
                ),
              ),
            );
          }

          return Padding(
            padding:
                const EdgeInsets.all(
              16,
            ),
            child:
                ListView.builder(
              itemCount:
                  documents.length,
              itemBuilder:
                  (context, index) {
                return _buildProductCard(
                  documents[index],
                );
              },
            ),
          );
        },
      ),
      const AdminArticlesTab(),
        ],
      ),

      floatingActionButton: _tabs.index == 1
          ? null
          : FloatingActionButton.extended(
        backgroundColor:
            Citrus.forest,
        foregroundColor:
            Colors.white,
        onPressed:
            _addProduct,
        icon:
            const Icon(Icons.add),
        label: const Text(
          'Add Product',
        ),
      ),
    );
  }
}