import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';

import 'package:nutriverse/features/favorites/favorites_store.dart';
import 'package:nutriverse/core/theme/app_colors.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: const [ThemeToggleButton()], 
        title: const Text(
          'My Favourites',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          final items = favorites.items;

          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 75,
                    color: Citrus.tangerine,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No favourites yet!',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap the heart on a product to save it here.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      product.imageUrl,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 70,
                        height: 70,
                        child: Icon(Icons.restaurant),
                      ),
                    ),
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    '${product.price.round()} EGP • ${product.calories} kcal',
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove from favourites',
                    onPressed: () => favorites.remove(product),
                    icon: const Icon(
                      Icons.favorite,
                      color: Citrus.tangerine,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}