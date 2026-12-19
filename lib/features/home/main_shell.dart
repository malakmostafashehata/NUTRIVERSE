
import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/features/community/community_page.dart';

import 'package:nutriverse/features/home/home_page.dart';
import 'package:nutriverse/features/coach/nutri_assistant.dart';
import 'package:nutriverse/features/coach/chat_page.dart';
import 'package:nutriverse/features/orders/order_page.dart';
import 'package:nutriverse/features/profile/profile_page.dart';
import 'package:nutriverse/features/cart/cart_store.dart';
import 'package:nutriverse/features/home/shell.dart';
import 'package:nutriverse/core/theme/app_colors.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (context, index, _) => Scaffold(
        body: Stack(
          children: [
            IndexedStack(
              index: index,
              children: [
                const HomePage(),

                ProfileHubPage(
                  isDarkMode:
                      Theme.of(context).brightness == Brightness.dark,
                  onToggleDarkMode: (dark) {
                    appThemeMode.value = dark
                        ? ThemeMode.dark
                        : ThemeMode.light;
                  },
                ),

                const DietChatPage(),

                const CommunityPage(),

                const OrderPage(),
              ],
            ),

            // One shared Nutri assistant above all app pages.
            Positioned(
              right: 12,
              bottom: 8,
              child: NutriAssistant(
                currentTabIndex: index,
              ),
            ),
          ],
        ),

        bottomNavigationBar: ListenableBuilder(
          listenable: Listenable.merge([cart, appLocale]),
          builder: (context, _) => NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) {
              tabIndex.value = i;
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: tr('Home'),
              ),

              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: tr('Profile'),
              ),

              NavigationDestination(
                icon: const Icon(Icons.chat_bubble_outline),
                selectedIcon: const Icon(Icons.chat_bubble),
                label: tr('Chat'),
              ),

              NavigationDestination(
                icon: const Icon(Icons.people_outline),
                selectedIcon: const Icon(Icons.people),
                label: tr('Community'),
              ),

              NavigationDestination(
                icon: Badge.count(
                  count: cart.count,
                  isLabelVisible: cart.count > 0,
                  backgroundColor: Citrus.tangerine,
                  textColor: Colors.white,
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: const Icon(Icons.shopping_bag),
                label: tr('Cart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
