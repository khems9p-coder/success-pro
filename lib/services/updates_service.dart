import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/sample_updates.dart';
import '../models/update.dart';
import '../utils/dates.dart';

class UpdatesService {
  UpdatesService._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _updates =>
      _db.collection('updates');

  /// All published items, newest date first.
  static Future<List<Update>> loadAll() async {
    final snapshot =
        await _updates.orderBy('createdAt', descending: true).limit(200).get();
    final items = snapshot.docs.map(Update.fromDoc).where((u) => u.published).toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  /// True if this user has a document in the "admins" collection.
  static Future<bool> isAdmin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      final doc = await _db.collection('admins').doc(uid).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  static Future<void> add(Map<String, Object> data) async {
    await _updates.add({
      ...data,
      'published': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> uploadSamples() async {
    final today = dayKey(DateTime.now());
    final batch = _db.batch();
    for (final sample in sampleUpdates) {
      final data = Map<String, Object>.of(sample)..remove('id');
      batch.set(_updates.doc(sample['id'] as String), {
        ...data,
        'date': today,
        'published': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
