import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:flutter/services.dart';

import 'package:nutriverse/core/theme/app_theme.dart';
import 'package:nutriverse/features/auth/screens/login_screen.dart';
import 'package:nutriverse/features/presentation/screens/main_shell.dart';
import 'package:nutriverse/services/auth_service.dart';

/// Splash: a plain brand-colour screen with the NUTRIVERSE wordmark.
/// After a short pause it opens Home (already logged in) or Login.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const _minimumShow = Duration(milliseconds: 2500);

  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    final pause = Future<void>.delayed(_minimumShow);
    final user = await AuthService.instance.restoreSession();
    await pause;
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) =>
            user == null ? const LoginScreen() : const MainShell(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF09130A),
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            builder: (_, t, child) => Opacity(opacity: t, child: child),
            child: const Text(
              'NUTRIVERSE',
              style: TextStyle(
                color: Color(0xFFFF8B00),
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
