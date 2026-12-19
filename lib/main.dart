import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:nutriverse/firebase_options.dart';
import 'package:nutriverse/features/home/shell.dart';
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme/app_theme.dart';
import 'package:nutriverse/features/welcome/welcome_screen.dart';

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
    // Rebuilds when either the light/dark mode or the language changes.
    return ListenableBuilder(
      listenable: Listenable.merge([appThemeMode, appLocale]),
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NUTRIVERSE',

        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: appThemeMode.value,

        // English / Arabic. Arabic switches the whole app to right-to-left.
        locale: appLocale.value,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        home: const WelcomeScreen(),
      ),
    );
  }
}
