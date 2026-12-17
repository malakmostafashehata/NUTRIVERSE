
import 'package:flutter/material.dart';

import 'package:nutriverse/features/presentation/screens/home_page.dart';
import 'package:nutriverse/features/presentation/screens/widgets/nutri_assistant.dart';
import 'package:nutriverse/pages/chat_page.dart';
import 'package:nutriverse/pages/order_page.dart';
import 'package:nutriverse/pages/profile_page.dart';
import 'package:nutriverse/state/cart_store.dart';
import 'package:nutriverse/state/shell.dart';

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

                const Center(
                  child: Text('Community page coming soon!'),
                ),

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
          listenable: cart,
          builder: (context, _) => NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) {
              tabIndex.value = i;
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),

              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),

              const NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline),
                selectedIcon: Icon(Icons.chat_bubble),
                label: 'Chat',
              ),

              const NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Community',
              ),

              NavigationDestination(
                icon: Badge.count(
                  count: cart.count,
                  isLabelVisible: cart.count > 0,
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: const Icon(Icons.shopping_bag),
                label: 'Cart',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
