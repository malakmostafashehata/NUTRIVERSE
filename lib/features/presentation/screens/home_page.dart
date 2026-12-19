import 'package:flutter/material.dart';

import 'package:nutriverse/data/products.dart';
import 'package:nutriverse/state/cart_store.dart';
import 'package:nutriverse/state/shell.dart';
import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/state/favorites_store.dart';
import 'package:nutriverse/pages/favorites_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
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

  List<Product> get _filtered {
    final q = _query.toLowerCase();

    return products.where((p) {
      final inCategory =
          _category == 'all' || p.categoryId == _category;

      final inSearch =
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);

      return inCategory && inSearch;
    }).toList();
  }

  void _handleNavigation(int index) {
    tabIndex.value = index;
  }

  void _add(Product p) {
    cart.add(p);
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
          isFavorite ? Icons.favorite : Icons.favorite_border,
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final browsing = _query.isEmpty && _category == 'all';
    final list = _filtered;

    final proteinPicks = ([...products]
          ..sort((a, b) => b.protein.compareTo(a.protein)))
        .take(6)
        .toList();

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
            const Text(
              'NutriVerse',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
          ],
        ),
        actions: [
        IconButton(tooltip: 'Favourites', onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage())); }, icon: const Icon(Icons.favorite_border, color: Citrus.bloodOrange)),
          ListenableBuilder(
            listenable: cart,
            builder: (_, _) => IconButton(
              tooltip: 'Cart',
              onPressed: () => _handleNavigation(4),
              icon: Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 540,
          ),
          child: ListenableBuilder(
            listenable: cart,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24,
              ),
              children: [
                Text(
                  _greeting,
                  style: TextStyle(
                    color: cs.onSurface.withAlpha(150),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'What are you eating today?',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _search,
                  onChanged: (v) {
                    setState(() => _query = v.trim());
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Search meals, snacks, drinks',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _search.clear();
                                _query = '';
                              });
                            },
                          ),
                  ),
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
                  SizedBox(
                    height: 232,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: proteinPicks.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: 12),
                      itemBuilder: (_, i) =>
                          _pickCard(proteinPicks[i]),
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
                        EdgeInsets.symmetric(vertical: 36),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Citrus.lemon,
                          child: Icon(
                            Icons.search_off,
                            size: 40,
                            color: Citrus.ink,
                          ),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Nothing found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Try another dish or category.',
                        ),
                      ],
                    ),
                  )
                else
                  for (final p in list) _row(p),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) => cart.items.isEmpty
                ? const SizedBox.shrink()
                : SafeArea(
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
                          backgroundColor:
                              Citrus.bloodOrange,
                          foregroundColor: Colors.white,
                          minimumSize:
                              const Size.fromHeight(56),
                        ),
                        onPressed: () =>
                            _handleNavigation(4),
                        child: Text(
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
                  ),
          ),
        ],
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
                  const Text(
                    'FRESH & HIGH PROTEIN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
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
                  const Text(
                    'Macro-tracked meals, snacks and drinks.',
                    style: TextStyle(fontSize: 13),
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
                      setState(
                        () => _category = 'healthy_meals',
                      );
                    },
                    icon: const Icon(
                      Icons.arrow_forward,
                      size: 18,
                    ),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Order a meal'),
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
            label: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? Citrus.ink
                    : null,
              ),
            ),
            onSelected: (_) {
              setState(() => _category = id);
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
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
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
    return ClipRRect(
      borderRadius:
          BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: w,
          height: h,
          color: Citrus.lime,
          child: const Icon(
            Icons.restaurant,
            color: Citrus.ink,
          ),
        ),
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
      child: Text(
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
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 130,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    p.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Container(
                      color: Citrus.lime,
                      child: const Icon(
                        Icons.restaurant,
                        color: Citrus.ink,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Citrus.lemon,
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${p.protein} g protein',
                        style: const TextStyle(
                          color: Citrus.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                                    Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Citrus.lemon,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${p.protein} g protein',
                        style: const TextStyle(
                          color: Citrus.ink,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),

                  
                  Positioned(
                    right: 6,
                    top: 6,
                    child: _favoriteButton(p),
                  ),

              
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: IconButton.filled(
                      tooltip: 'Add ${p.name}',
                      style: IconButton.styleFrom(
                        backgroundColor: Citrus.forest,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _add(p),
                      icon: const Icon(Icons.add, size: 22),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: IconButton.filled(
                      tooltip: 'Add ${p.name}',
                       style: IconButton.styleFrom(
                         backgroundColor: Citrus.forest,
                         foregroundColor: Colors.white,
                       ),
                      onPressed: () => _add(p),
                      icon: const Icon(Icons.add, size: 22),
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
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${p.calories} kcal',
                    style:
                        const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${p.price.round()} EGP',
                    style: const TextStyle(
                      color: Citrus.tangerine,
                      fontWeight: FontWeight.w900,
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

  Widget _row(Product p) {
    final qty = cart.items[p] ?? 0;

    final muted = Theme.of(context)
        .colorScheme
        .onSurface
        .withAlpha(150);

    return Card(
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
                  Row(children: [Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800))), _favoriteButton(p)]),
                  const SizedBox(height: 2),
                  Text(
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
                        child: Text(
                          '${p.price.round()} EGP',
                          style: const TextStyle(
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
                        Text(
                          '$qty',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.w900,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Increase',
                          onPressed: qty < p.stock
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
                          style: IconButton.styleFrom(
                            backgroundColor: Citrus.forest,
                            foregroundColor: Colors.white,
                         ),
                          onPressed: () => _add(p),
                          icon: const Icon(
                            Icons.add,
                            size: 22,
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
}