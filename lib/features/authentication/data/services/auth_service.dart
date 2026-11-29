import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    // Save the name in Firebase Authentication too.
    await user.updateDisplayName(name.trim());

    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    final userDocument = _firestore.collection('users').doc(user.uid);

    final documentSnapshot = await userDocument.get();

    // Create the Firestore document if it doesn't exist yet.
    if (!documentSnapshot.exists) {
      final temporaryName =
          user.displayName ?? (user.email?.split('@').first ?? 'User');

      await userDocument.set({
        'uid': user.uid,
        'name': temporaryName,
        'email': user.email ?? email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
