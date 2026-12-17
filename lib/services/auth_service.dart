import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// A user-facing error. `message` is always safe to show on screen.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thin wrapper around Firebase Authentication (+ the `users` profile doc).
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _timeout = Duration(seconds: 20);

  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// Waits for Firebase to restore a saved session, then returns the user
  /// (or `null` when nobody is logged in). Used by the welcome screen.
  Future<User?> restoreSession() async {
    try {
      return await _auth.authStateChanges().first.timeout(
        const Duration(seconds: 5),
      );
    } catch (_) {
      return _auth.currentUser;
    }
  }

  Future<User> signIn({required String email, required String password}) async {
    try {
      final cred = await _auth
          .signInWithEmailAndPassword(
            email: email.trim().toLowerCase(),
            password: password,
          )
          .timeout(_timeout);
      final user = cred.user;
      if (user == null) throw const AuthException(_generic);
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    } on TimeoutException {
      throw const AuthException(_slow);
    }
  }

  Future<User> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanName = fullName.trim().replaceAll(RegExp(r'\s+'), ' ');
    final cleanEmail = email.trim().toLowerCase();

    final User user;
    try {
      final cred = await _auth
          .createUserWithEmailAndPassword(email: cleanEmail, password: password)
          .timeout(_timeout);
      final created = cred.user;
      if (created == null) throw const AuthException(_generic);
      user = created;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    } on TimeoutException {
      throw const AuthException(_slow);
    }

    // The account exists at this point. Anything below must never make the
    // sign-up look like it failed.
    try {
      await user
          .updateDisplayName(cleanName)
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('updateDisplayName failed: $e');
    }

    // Not awaited on purpose: Firestore queues writes while offline and only
    // completes the Future once the server confirms.
    FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
          'uid': user.uid,
          'fullName': cleanName,
          'email': cleanEmail,
          'phone': phone,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .catchError((Object e) {
          debugPrint('Saving user profile failed: $e');
        });

    return user;
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth
          .sendPasswordResetEmail(email: email.trim().toLowerCase())
          .timeout(_timeout);
    } on FirebaseAuthException catch (e) {
      // Do not reveal whether an account exists for this email.
      if (e.code == 'user-not-found') return;
      throw AuthException(_message(e.code));
    } on TimeoutException {
      throw const AuthException(_slow);
    }
  }

  Future<void> signOut() => _auth.signOut();

  // ------------------------------------------------------------- messages
  static const _generic = 'Something went wrong. Please try again.';
  static const _slow =
      'This is taking too long. Check your connection and try again.';

  static String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-login-credentials':
        return 'Email or password is incorrect.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in instead.';
      case 'weak-password':
        return 'That password is too weak. Use a stronger one.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support for help.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a few minutes and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'operation-not-allowed':
        return 'Email sign-in is not enabled for this app yet.';
      default:
        return _generic;
    }
  }
}
