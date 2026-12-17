import 'package:flutter/material.dart';

import 'pages/chat_page.dart';
import 'pages/order_page.dart';
import 'pages/profile_page.dart';
import 'state/cart_store.dart';
import 'state/shell.dart';
import 'theme/app_theme.dart';

class NutriVerseApp extends StatefulWidget {
  const NutriVerseApp({super.key});

  @override
  State<NutriVerseApp> createState() => _NutriVerseAppState();
}

class _NutriVerseAppState extends State<NutriVerseApp> {
  ThemeMode _mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriVerse',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: ValueListenableBuilder<int>(
        valueListenable: tabIndex,
        builder: (context, index, _) => Scaffold(
          body: IndexedStack(index: index, children: [
            ProfileHubPage(
              isDarkMode: _mode == ThemeMode.dark,
              onToggleDarkMode: (dark) => setState(() => _mode = dark ? ThemeMode.dark : ThemeMode.light),
            ),
            const DietChatPage(),
            const OrderPage(),
          ]),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: ListenableBuilder(
                    listenable: cart,
                    builder: (context, _) => NavigationBar(
                      selectedIndex: index,
                      onDestinationSelected: (i) => tabIndex.value = i,
                      destinations: [
                        const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
                        const NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
                        NavigationDestination(
                          icon: Badge.count(count: cart.count, isLabelVisible: cart.count > 0, child: const Icon(Icons.receipt_long_outlined)),
                          selectedIcon: Badge.count(count: cart.count, isLabelVisible: cart.count > 0, child: const Icon(Icons.receipt_long)),
                          label: 'Order',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
