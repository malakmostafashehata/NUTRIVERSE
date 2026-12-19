import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/validators.dart';
import 'package:nutriverse/features/auth/screens/register_screen.dart';
import 'package:nutriverse/features/auth/widgets/auth_widgets.dart';
import 'package:nutriverse/features/admin/admin_dashboard.dart';
import 'package:nutriverse/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _loading = false;
  String? _error;

  bool _submitted = false;

  String? Function(String?) _v(
    String? Function(String?) f,
  ) =>
      (v) => (!_submitted && (v ?? '').isEmpty)
          ? null
          : f(v);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_loading) return;

    _submitted = true;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Sign in normally.
      await AuthService.instance.signIn(
        email: _email.text.trim(),
        password: _password.text,
      );

      // Get the Firebase user that just signed in.
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw AuthException(
          'Login failed. Please try again.',
        );
      }

      // Check the user's Firestore profile.
      final userSnapshot = await FirebaseFirestore
          .instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userSnapshot.data();

      final role =
          userData?['role']
              ?.toString()
              .trim()
              .toLowerCase();

      if (!mounted) return;

      TextInput.finishAutofillContext();

      // ADMIN
      if (role == 'admin') {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => const AdminDashboard(),
          ),
          (route) => false,
        );

        return;
      }

      // NORMAL USER
      goToHome(context);
    } on AuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _error =
            'Could not check your account: '
            '${e.message ?? e.code}';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _forgotPassword() async {
    FocusScope.of(context).unfocus();

    await showDialog<void>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        initialEmail:
            Validators.email(_email.text) == null
                ? _email.text.trim()
                : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Welcome back',
      subtitle:
          'Log in to order healthy meals and track your macros.',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('New to NutriVerse?'),
          TextButton(
            onPressed: _loading
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const RegisterScreen(),
                      ),
                    ),
            child: const Text('Create account'),
          ),
        ],
      ),
      children: [
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  autovalidateMode:
                      AutovalidateMode.onUserInteraction,
                  controller: _email,
                  keyboardType:
                      TextInputType.emailAddress,
                  textInputAction:
                      TextInputAction.next,
                  autofillHints: const [
                    AutofillHints.email,
                  ],
                  autocorrect: false,
                  validator: _v(Validators.email),
                  onFieldSubmitted: (_) =>
                      _passwordFocus.requestFocus(),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon:
                        Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _password,
                  focusNode: _passwordFocus,
                  label: 'Password',
                  validator:
                      _v(Validators.loginPassword),
                  textInputAction:
                      TextInputAction.done,
                  autofillHints: const [
                    AutofillHints.password,
                  ],
                  onSubmitted: (_) => _submit(),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : _forgotPassword,
                    child: const Text(
                      'Forgot password?',
                    ),
                  ),
                ),
                if (_error != null) ...[
                  ErrorBanner(_error!),
                  const SizedBox(height: 14),
                ],
                LoadingButton(
                  label: 'Log in',
                  loading: _loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.initialEmail,
  });

  final String initialEmail;

  @override
  State<_ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState
    extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _email =
      TextEditingController(
    text: widget.initialEmail,
  );

  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();

    if (_loading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await AuthService.instance.sendPasswordReset(
        _email.text,
      );

      if (!mounted) return;

      setState(() {
        _sent = true;
      });
    } on AuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_sent) {
      return AlertDialog(
        title: const Text('Check your inbox'),
        content: Text(
          'If an account exists for '
          '${_email.text.trim()}, a reset link is on its way. '
          'Check your spam folder too.',
          style: TextStyle(
            color: cs.onSurface.withAlpha(180),
            height: 1.4,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('Reset your password'),
      content: Form(
        key: _formKey,
        autovalidateMode:
            AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            Text(
              "Enter your account email and we'll send you "
              'a link to set a new password.',
              style: TextStyle(
                color: cs.onSurface.withAlpha(180),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              autofocus: true,
              keyboardType:
                  TextInputType.emailAddress,
              textInputAction:
                  TextInputAction.done,
              autocorrect: false,
              validator: Validators.email,
              onFieldSubmitted: (_) => _send(),
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon:
                    Icon(Icons.mail_outline),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(_error!),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading
              ? null
              : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _loading ? null : _send,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2.4,
                  ),
                )
              : const Text('Send reset link'),
        ),
      ],
    );
  }
}