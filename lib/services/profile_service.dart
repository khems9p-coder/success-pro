import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.targetExams,
  });

  final String name;
  final String email;
  final List<String> targetExams;

  List<String> get _words =>
      name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  String get firstName => _words.isEmpty ? '' : _words.first;

  String get initials {
    final words = _words;
    if (words.isEmpty) return '?';
    final first = words.first[0];
    final last = words.length > 1 ? words.last[0] : '';
    return (first + last).toUpperCase();
  }
}

class ProfileService {
  ProfileService._();

  static DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  static Future<UserProfile?> load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final snapshot = await _doc(user.uid).get();
    final data = snapshot.data() ?? <String, dynamic>{};
    final exams = (data['targetExams'] as List<dynamic>?) ?? const [];
    return UserProfile(
      name: (data['name'] as String?) ?? user.displayName ?? '',
      email: user.email ?? '',
      targetExams: exams.whereType<String>().toList(),
    );
  }

  static Future<void> saveExams(List<String> examIds) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await _doc(user.uid).set(
      {'targetExams': examIds},
      SetOptions(merge: true),
    );
  }
}
