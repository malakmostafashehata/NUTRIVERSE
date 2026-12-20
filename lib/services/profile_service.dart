import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Everything the profile page stores, kept under the signed-in user:
///
///   users/{uid}                  personal data + settings
///   users/{uid}/weights          weight history
///   users/{uid}/measurements     body measurements
///   users/{uid}/conditions       health conditions
///   users/{uid}/medications      medications / supplements
///   users/{uid}/indicators       blood pressure, sugar, ... (latest + history)
///   users/{uid}/foodLogs         food eaten (one doc per item, has a dateKey)
///   users/{uid}/habits           custom habits
///   users/{uid}/days/{yyyy-MM-dd}  water, sleep, steps, what was ticked today
class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String get uid {
    final id = FirebaseAuth.instance.currentUser?.uid;
    if (id == null) throw StateError('Not signed in');
    return id;
  }

  DocumentReference<Map<String, dynamic>> get _user =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> col(String name) =>
      _user.collection(name);

  /// A reference with a fresh id, so the screen can show the new item
  /// immediately and save it in the background.
  DocumentReference<Map<String, dynamic>> newDoc(String collection) =>
      col(collection).doc();

  // -------------------------------------------------------------- reading
  Future<Map<String, dynamic>> getProfile() async {
    final snap = await _user.get();
    return snap.data() ?? <String, dynamic>{};
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> list(
    String collection, {
    String? orderBy,
    bool descending = false,
  }) async {
    Query<Map<String, dynamic>> q = col(collection);
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    return (await q.get()).docs;
  }

  /// Docs whose [field] (a `yyyy-MM-dd` string) is on or after [fromKey].
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> listSince(
    String collection,
    String field,
    String fromKey,
  ) async {
    final q = col(collection).where(field, isGreaterThanOrEqualTo: fromKey);
    return (await q.get()).docs;
  }

  // -------------------------------------------------------------- writing
  Future<void> saveProfile(Map<String, dynamic> data) =>
      _user.set({...data, 'uid': uid}, SetOptions(merge: true));

  Future<void> set(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> data,
  ) => ref.set(data);

  Future<void> update(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) => col(collection).doc(id).set(data, SetOptions(merge: true));

  Future<void> delete(String collection, String id) =>
      col(collection).doc(id).delete();

  /// Deletes everything the profile page saved, but keeps the account
  /// (name, phone, email) and the display settings.
  Future<void> deleteHealthData() async {
    const collections = [
      'weights',
      'measurements',
      'conditions',
      'medications',
      'indicators',
      'foodLogs',
      'habits',
      'days',
    ];
    for (final name in collections) {
      await _deleteDocs((await col(name).get()).docs);
    }
    const fields = [
      'gender',
      'age',
      'heightCm',
      'weightKg',
      'goalWeightKg',
      'primaryGoal',
      'activityLevel',
      'dietaryPref',
      'weeklyBudget',
      'stepGoal',
      'waterGoal',
      'allergies',
      'mealReminders',
      'walkDays',
      'walkWeekIdx',
      'walkWeekStart',
      'language',
    ];
    await _user.set({
      'uid': uid,
      for (final f in fields) f: FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> _deleteDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    for (var i = 0; i < docs.length; i += 400) {
      final batch = _db.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }

  /// Removes EVERYTHING that belongs to the signed-in user: the profile and all
  /// its sub-collections, the cart, saved recipes, orders and community posts.
  /// Call this BEFORE deleting the login itself (the rules need a signed-in user).
  Future<void> deleteAccountData() async {
    final id = uid;

    // Everything stored under users/{uid}
    const subCollections = [
      'weights',
      'measurements',
      'conditions',
      'medications',
      'indicators',
      'foodLogs',
      'habits',
      'days',
      'cart',
      'favorites',
      'savedArticles',
      'savedPosts',
      'savedRecipes', // old data, if any
    ];
    for (final name in subCollections) {
      await _deleteDocs((await col(name).get()).docs);
    }

    // Orders are stored in their own collection, tagged with the user id.
    await _deleteDocs(
      (await _db.collection('orders').where('userId', isEqualTo: id).get()).docs,
    );

    // The user's own community posts.
    await _deleteDocs(
      (await _db.collection('posts').where('authorId', isEqualTo: id).get()).docs,
    );

    // Finally the profile document itself.
    await _user.delete();
  }

  Future<void> saveDay(String key, Map<String, dynamic> data) =>
      col('days').doc(key).set({...data, 'key': key}, SetOptions(merge: true));
}
