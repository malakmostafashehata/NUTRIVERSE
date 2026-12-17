
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'state/shell.dart';
import 'core/theme/app_theme.dart';
import 'features/presentation/screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const NutriverseApp());
}

class NutriverseApp extends StatelessWidget {
  const NutriverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NUTRIVERSE',

      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,

      home: const WelcomeScreen(),
    ),
    );
  }
}
