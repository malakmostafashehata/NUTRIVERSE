import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:nutriverse/features/community/community_models.dart';

/// All Firestore access for Community & Journal lives here, so the UI
/// never touches Firebase directly.
class CommunityRepository {
  CommunityRepository._();
  static final instance = CommunityRepository._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  User get _user {
    final u = _auth.currentUser;
    if (u == null) throw StateError('Please sign in to do that.');
    return u;
  }

  /// Real name from the user's profile document, with safe fallbacks.
  Future<String> _displayName() async {
    final u = _user;
    try {
      final doc = await _db.doc('users/${u.uid}').get();
      final m = doc.data() ?? {};
      for (final k in const [
        'name',
        'fullName',
        'full_name',
        'displayName',
        'username',
        'userName',
      ]) {
        final v = m[k];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
    } catch (_) {}
    final n = u.displayName?.trim();
    if (n != null && n.isNotEmpty) return n;
    return u.email?.split('@').first ?? 'Member';
  }

  /// Current user's display name (public, for the UI).
  Future<String> myName() async {
    if (_auth.currentUser == null) return 'Guest';
    return _displayName();
  }

  // ---------------- Posts ----------------
  Stream<List<Post>> posts() => _db
      .collection('posts')
      .orderBy('createdAt', descending: true)
      .limit(30)
      .snapshots()
      .map((s) => s.docs.map(Post.fromDoc).toList());

  Future<void> createPost(String text) async {
    final u = _user;
    final name = await _displayName();
    await _db.collection('posts').add({
      'authorId': u.uid,
      'authorName': name,
      'text': text.trim(),
      'likeCount': 0,
      'commentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePost(String postId) =>
      _db.doc('posts/$postId').delete();

  // ---------------- Likes ----------------
  Stream<bool> isLiked(String postId) {
    final id = uid;
    if (id == null) return Stream.value(false);
    return _db
        .doc('posts/$postId/likes/$id')
        .snapshots()
        .map((s) => s.exists);
  }

  Future<void> toggleLike(String postId) {
    final u = _user;
    final post = _db.doc('posts/$postId');
    final like = post.collection('likes').doc(u.uid);

    return _db.runTransaction((tx) async {
      final snap = await tx.get(like);
      if (snap.exists) {
        tx.delete(like);
        tx.update(post, {'likeCount': FieldValue.increment(-1)});
      } else {
        tx.set(like, {'createdAt': FieldValue.serverTimestamp()});
        tx.update(post, {'likeCount': FieldValue.increment(1)});
      }
    });
  }

  // ---------------- Comments ----------------
  Stream<List<Comment>> comments(String postId) => _db
      .collection('posts/$postId/comments')
      .orderBy('createdAt')
      .snapshots()
      .map((s) => s.docs.map(Comment.fromDoc).toList());

  Future<void> addComment(String postId, String text) async {
    final u = _user;
    final name = await _displayName();
    final post = _db.doc('posts/$postId');
    final batch = _db.batch();

    batch.set(post.collection('comments').doc(), {
      'authorId': u.uid,
      'authorName': name,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(post, {'commentCount': FieldValue.increment(1)});

    await batch.commit();
  }

  // ---------------- Recipes & Articles ----------------
  Stream<List<Recipe>> recipes() => _db
      .collection('recipes')
      .orderBy('title')
      .snapshots()
      .map((s) => s.docs.map(Recipe.fromDoc).toList());

  Stream<List<Article>> articles() => _db
      .collection('articles')
      .orderBy('publishedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Article.fromDoc).toList());

  // ---------------- Saved recipes ----------------
  Stream<Set<String>> savedIds() {
    final id = uid;
    if (id == null) return Stream.value(<String>{});
    return _db
        .collection('users/$id/savedRecipes')
        .snapshots()
        .map((s) => s.docs.map((d) => d.id).toSet());
  }

  Future<void> toggleSave(String recipeId, {required bool saved}) {
    final ref = _db.doc('users/${_user.uid}/savedRecipes/$recipeId');
    return saved
        ? ref.delete()
        : ref.set({'savedAt': FieldValue.serverTimestamp()});
  }
}