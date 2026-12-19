import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/widgets.dart' as flutter_widgets;

import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';
import 'package:nutriverse/data/products.dart';
import 'package:nutriverse/state/cart_store.dart';
import 'package:nutriverse/state/shell.dart';
import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/state/favorites_store.dart';
import 'package:nutriverse/pages/favorites_page.dart';
import 'package:nutriverse/features/shop/screens/product_details_page.dart';

typedef FlutterText = flutter_widgets.Text;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _search = TextEditingController();

  String _query = '';
  String _category = 'all';

  static const _categories = <(String, String, IconData)>[
    ('all', 'All', Icons.apps_rounded),
    ('healthy_meals', 'Meals', Icons.lunch_dining),
    ('healthy_snacks', 'Snacks', Icons.cookie_outlined),
    ('smoothies_juices', 'Drinks', Icons.local_drink_outlined),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;

    if (h < 12) {
      return 'Good morning';
    }

    if (h < 17) {
      return 'Good afternoon';
    }

    return 'Good evening';
  }

  void _onSearchSubmitted(String value) {
    setState(() {
      _query = value.trim();
    });
  }

  void _clearSearch() {
    _search.clear();

    setState(() {
      _query = '';
    });
  }

  List<Product> _filtered(
    List<Product> firestoreProducts,
  ) {
    final q = _query.toLowerCase();

    return firestoreProducts.where((p) {
      final inCategory =
          _category == 'all' ||
          p.categoryId == _category;

      final inSearch =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.tags.any(
            (tag) => tag.toLowerCase().contains(q),
          );

      return inCategory && inSearch;
    }).toList();
  }

  void _handleNavigation(int index) {
    tabIndex.value = index;
  }

  void _add(Product p) {
    if (p.stock <= 0) {
      return;
    }

    cart.add(p);
  }

  void _openProduct(Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: p,
        ),
      ),
    );
  }

  Widget _favoriteButton(Product p) {
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final isFavorite = favorites.isFavorite(p);

        return IconButton.filledTonal(
          tooltip: isFavorite
              ? 'Remove from favourites'
              : 'Add to favourites',
          onPressed: () => favorites.toggle(p),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Citrus.bloodOrange,
          ),
          icon: Icon(
            isFavorite
                ? Icons.favorite
                : Icons.favorite_border,
          ),
        );
      },
    );
  }

  Product _productFromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return Product.fromMap(
      doc.id,
      doc.data(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    cs.primary,
                    Citrus.leaf,
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.eco,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const FlutterText(
              'NutriVerse',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
          ],
        ),
        actions: [
          ThemeToggleButton(),

          IconButton(
            tooltip: 'Favourites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesPage(),
                ),
              );
            },
            icon: const Icon(
              Icons.favorite_border,
              color: Citrus.bloodOrange,
            ),
          ),

          ListenableBuilder(
            listenable: cart,
            builder: (_, _) => IconButton(
              tooltip: 'Cart',
              onPressed: () => _handleNavigation(4),
              icon: Badge(
                isLabelVisible: cart.count > 0,
                label: FlutterText('${cart.count}'),
                backgroundColor: Citrus.tangerine,
                child: const Icon(
                  Icons.shopping_bag_outlined,
                ),
              ),
            ),
          ),

          const SizedBox(width: 4),
        ],
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FlutterText(
                  'Could not load products.\n\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.darkText,
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Citrus.forest,
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          final firestoreProducts = <Product>[];

          for (final doc in documents) {
            final data = doc.data();

            final isAvailable = data['isAvailable'];

            if (isAvailable == false) {
              continue;
            }

            try {
              firestoreProducts.add(
                _productFromFirestore(doc),
              );
            } catch (_) {
              // Ignore invalid product documents.
            }
          }

          return _buildHomeContent(
            context,
            firestoreProducts,
          );
        },
      ),

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) {
              if (cart.items.isEmpty) {
                return const SizedBox.shrink();
              }

              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    8,
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Citrus.bloodOrange,
                      foregroundColor: Colors.white,
                      minimumSize:
                          const Size.fromHeight(56),
                    ),
                    onPressed: () =>
                        _handleNavigation(4),
                    child: FlutterText(
                      '${cart.count} '
                      '${cart.count == 1 ? 'item' : 'items'}'
                      '  •  View cart  •  '
                      '${cart.total.round()} EGP',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(
    BuildContext context,
    List<Product> firestoreProducts,
  ) {
    final browsing =
        _query.isEmpty && _category == 'all';

    final list = _filtered(firestoreProducts);

    final proteinPicks = [...firestoreProducts]
      ..sort(
        (a, b) => b.protein.compareTo(a.protein),
      );

    final topProteinPicks =
        proteinPicks.take(6).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 540,
        ),
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24,
              ),
              children: [
                FlutterText(
                  _greeting,
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withAlpha(150),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 2),

                const FlutterText(
                  'What are you eating today?',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),

                const SizedBox(height: 16),

                _HomeSearchBar(
                  controller: _search,
                  onSubmitted: _onSearchSubmitted,
                  onClear: _clearSearch,
                ),

                const SizedBox(height: 16),

                if (browsing) ...[
                  _hero(),
                  const SizedBox(height: 16),
                ],

                _chips(),

                if (browsing) ...[
                  const SizedBox(height: 22),

                  _title(
                    'High-protein picks',
                    'Top macros on the menu',
                  ),

                  const SizedBox(height: 10),

                  if (topProteinPicks.isEmpty)
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(
                        vertical: 20,
                      ),
                      child: FlutterText(
                        'No products available yet.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    SizedBox(
                      height: 232,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            topProteinPicks.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: 12),
                        itemBuilder: (_, i) =>
                            _pickCard(
                          topProteinPicks[i],
                        ),
                      ),
                    ),
                ],

                const SizedBox(height: 22),

                _title(
                  browsing
                      ? 'Popular right now'
                      : 'Results',
                  '${list.length} '
                  '${list.length == 1 ? 'item' : 'items'}',
                ),

                const SizedBox(height: 10),

                if (list.isEmpty)
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(
                      vertical: 36,
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor:
                              Citrus.lemon,
                          child: Icon(
                            Icons.search_off,
                            size: 40,
                            color: Citrus.ink,
                          ),
                        ),

                        SizedBox(height: 14),

                        FlutterText(
                          'Nothing found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),

                        SizedBox(height: 6),

                        FlutterText(
                          'Try another dish or category.',
                        ),
                      ],
                    ),
                  )
                else
                  for (final p in list) _row(p),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Citrus.lemon,
            Citrus.tangerine,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Citrus.tangerine.withAlpha(70),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Citrus.ink,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const FlutterText(
                    'FRESH & HIGH PROTEIN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const FlutterText(
                    'Fuel your day\n'
                    'the smart way',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const FlutterText(
                    'Macro-tracked meals, snacks and drinks.',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 16),

                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Citrus.ink,
                      foregroundColor: Colors.white,
                      minimumSize:
                          const Size(0, 44),
                    ),
                    onPressed: () {
                      setState(() {
                        _category =
                            'healthy_meals';
                      });
                    },
                    icon: const Icon(
                      Icons.arrow_forward,
                      size: 18,
                    ),
                    iconAlignment:
                        IconAlignment.end,
                    label: const FlutterText(
                      'Order a meal',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white24,
              child: Icon(
                Icons.eco,
                size: 44,
                color: Citrus.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (id, label, icon) =
              _categories[i];

          final selected = _category == id;

          return ChoiceChip(
            showCheckmark: false,
            selected: selected,
            selectedColor: Citrus.tangerine,
            avatar: Icon(
              icon,
              size: 18,
              color: selected
                  ? Citrus.ink
                  : null,
            ),
            label: FlutterText(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? Citrus.ink
                    : null,
              ),
            ),
            onSelected: (_) {
              setState(() {
                _category = id;
              });
            },
          );
        },
      ),
    );
  }

  Widget _title(
    String text,
    String sub,
  ) {
    final muted = Theme.of(context)
        .colorScheme
        .onSurface
        .withAlpha(140);

    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.end,
      children: [
        Expanded(
          child: FlutterText(
            text,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        FlutterText(
          sub,
          style: TextStyle(
            fontSize: 12,
            color: muted,
          ),
        ),
      ],
    );
  }

  Widget _image(
    String url,
    double w,
    double h, {
    double radius = 20,
  }) {
    if (url.isEmpty) {
      return ClipRRect(
        borderRadius:
            BorderRadius.circular(radius),
        child: Container(
          width: w,
          height: h,
          color: Citrus.lime,
          child: const Icon(
            Icons.restaurant,
            color: Citrus.ink,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return Container(
            width: w,
            height: h,
            color: Citrus.lime,
            child: const Icon(
              Icons.restaurant,
              color: Citrus.ink,
            ),
          );
        },
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest,
        borderRadius:
            BorderRadius.circular(10),
      ),
      child: FlutterText(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _pickCard(Product p) {
    return SizedBox(
      width: 180,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProduct(p),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 130,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    p.imageUrl.isNotEmpty
                        ? Image.network(
                            p.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, _, _) {
                              return Container(
                                color: Citrus.lime,
                                child:
                                    const Icon(
                                  Icons.restaurant,
                                  color: Citrus.ink,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: Citrus.lime,
                            child: const Icon(
                              Icons.restaurant,
                              color: Citrus.ink,
                            ),
                          ),

                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration:
                            BoxDecoration(
                          color: Citrus.lemon,
                          borderRadius:
                              BorderRadius.circular(
                            10,
                          ),
                        ),
                        child: FlutterText(
                          '${p.protein} g protein',
                          style:
                              const TextStyle(
                            color: Citrus.ink,
                            fontSize: 11,
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      right: 6,
                      top: 6,
                      child:
                          _favoriteButton(p),
                    ),

                    Positioned(
                      right: 6,
                      bottom: 6,
                      child:
                          IconButton.filled(
                        tooltip:
                            'Add ${p.name}',
                        style:
                            IconButton.styleFrom(
                          backgroundColor:
                              Citrus.forest,
                          foregroundColor:
                              Colors.white,
                        ),
                        onPressed:
                            p.stock > 0
                                ? () => _add(p)
                                : null,
                        icon: const Icon(
                          Icons.add,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding:
                    const EdgeInsets.fromLTRB(
                  12,
                  10,
                  12,
                  10,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    FlutterText(
                      p.name,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    FlutterText(
                      '${p.calories} kcal',
                      style:
                          const TextStyle(
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 4),

                    FlutterText(
                      '${p.price.round()} EGP',
                      style:
                          const TextStyle(
                        color: Citrus.tangerine,
                        fontWeight:
                            FontWeight.w900,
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

  Widget _row(Product p) {
    final qty = cart.items[p] ?? 0;

    final muted = Theme.of(context)
        .colorScheme
        .onSurface
        .withAlpha(150);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openProduct(p),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _image(
                p.imageUrl,
                88,
                88,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FlutterText(
                            p.name,
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.w800,
                            ),
                          ),
                        ),
                        _favoriteButton(p),
                      ],
                    ),

                    const SizedBox(height: 2),

                    FlutterText(
                      p.description,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _pill(
                          '${p.calories} kcal',
                        ),
                        _pill(
                          '${p.protein} g protein',
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        Expanded(
                          child: FlutterText(
                            '${p.price.round()} EGP',
                            style:
                                const TextStyle(
                              color:
                                  Citrus.tangerine,
                              fontWeight:
                                  FontWeight.w900,
                            ),
                          ),
                        ),

                        if (qty > 0) ...[
                          IconButton(
                            tooltip: 'Decrease',
                            onPressed: () =>
                                cart.decrease(p),
                            icon: const Icon(
                              Icons
                                  .remove_circle_outline,
                            ),
                          ),

                          FlutterText(
                            '$qty',
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.w900,
                            ),
                          ),

                          IconButton(
                            tooltip: 'Increase',
                            onPressed:
                                qty < p.stock
                                    ? () => _add(p)
                                    : null,
                            icon: const Icon(
                              Icons.add_circle,
                            ),
                          ),
                        ] else
                          IconButton.filled(
                            tooltip:
                                'Add ${p.name}',
                            style:
                                IconButton.styleFrom(
                              backgroundColor:
                                  Citrus.forest,
                              foregroundColor:
                                  Colors.white,
                            ),
                            onPressed:
                                p.stock > 0
                                    ? () => _add(p)
                                    : null,
                            icon: const Icon(
                              Icons.add,
                              size: 22,
                              color: Colors.white,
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
      ),
    );
  }
}

class _HomeSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _HomeSearchBar({
    required this.controller,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  State<_HomeSearchBar> createState() =>
      _HomeSearchBarState();
}

class _HomeSearchBarState
    extends State<_HomeSearchBar> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        return TextField(
          controller: widget.controller,

          // Search only when the user presses
          // Enter/Search instead of every character.
          onSubmitted: widget.onSubmitted,

          textInputAction: TextInputAction.search,

          decoration: InputDecoration(
            hintText:
                'Search meals, snacks, drinks',

            prefixIcon: const Icon(
              Icons.search,
            ),

            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(
                      Icons.close,
                    ),
                    onPressed:
                        widget.onClear,
                  ),
          ),
        );
      },
    );
  }
}