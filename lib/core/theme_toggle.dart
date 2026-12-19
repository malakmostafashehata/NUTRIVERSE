import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide Text;

import 'package:nutriverse/services/profile_service.dart';
import 'package:nutriverse/features/home/shell.dart';
import 'package:nutriverse/core/l10n.dart';

/// Switches between dark and light mode and remembers the choice in the
/// user's profile (when somebody is signed in).
void setDarkMode(bool dark) {
  appThemeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
  if (FirebaseAuth.instance.currentUser != null) {
    ProfileService.instance.saveProfile({'darkMode': dark}).catchError((Object e) {
      debugPrint('Could not save dark mode: $e');
    });
  }
}

/// The sun / moon button that sits in the top bar of every page.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: tr(dark ? 'Switch to light mode' : 'Switch to dark mode'),
      onPressed: () => setDarkMode(!dark),
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}
