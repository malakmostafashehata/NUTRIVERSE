import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/post_model.dart';

class CommunityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  // Current logged-in user
  User? get currentUser => _auth.currentUser;

  // Get all posts in real time
  Stream<List<PostModel>> getPosts() {
    return _posts.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    });
  }

  // Create a new post
  Future<void> createPost(String text) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final cleanText = text.trim();

    if (cleanText.isEmpty) {
      throw Exception('Post cannot be empty.');
    }

    final userName = _getUserName(user);

    await _posts.add({
      'userId': user.uid,
      'userName': userName,
      'text': cleanText,
      'createdAt': FieldValue.serverTimestamp(),
      'likes': <String>[],
    });
  }

  // Like or Unlike a post
  Future<void> toggleLike(PostModel post) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final postRef = _posts.doc(post.id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(postRef);

      if (!snapshot.exists) {
        throw Exception('Post no longer exists.');
      }

      final data = snapshot.data() ?? {};
      final rawLikes = data['likes'];

      final likes = rawLikes is List
          ? rawLikes.whereType<String>().toList()
          : <String>[];

      if (likes.contains(user.uid)) {
        transaction.update(postRef, {
          'likes': FieldValue.arrayRemove([user.uid]),
        });
      } else {
        transaction.update(postRef, {
          'likes': FieldValue.arrayUnion([user.uid]),
        });
      }
    });
  }

  // Add a comment
  Future<void> addComment(String postId, String text) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final cleanText = text.trim();

    if (cleanText.isEmpty) {
      throw Exception('Comment cannot be empty.');
    }

    final userName = _getUserName(user);

    await _posts.doc(postId).collection('comments').add({
      'userId': user.uid,
      'userName': userName,
      'text': cleanText,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get comments in real time
  Stream<QuerySnapshot<Map<String, dynamic>>> getComments(String postId) {
    return _posts
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt')
        .snapshots();
  }

  // Get user name safely
  String _getUserName(User user) {
    final displayName = user.displayName?.trim();

    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }

    final email = user.email;

    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }

    return 'NUTRIVERSE User';
  }
}
