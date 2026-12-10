import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/sample_quizzes.dart';
import '../models/quiz.dart';
import '../utils/dates.dart';
import '../utils/scoring.dart';

class QuizService {
  QuizService._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference<Map<String, dynamic>> get _quizzes =>
      _db.collection('quizzes');

  static CollectionReference<Map<String, dynamic>> _mine(String uid, String name) =>
      _db.collection('users').doc(uid).collection(name);

  static Future<List<Quiz>> loadQuizzes() async {
    final snapshot = await _quizzes.get();
    final quizzes = snapshot.docs.map(Quiz.fromDoc).where((q) => q.published).toList();
    quizzes.sort((a, b) => a.order.compareTo(b.order));
    return quizzes;
  }

  static Future<List<Question>> loadQuestions(String quizId) async {
    final snapshot =
        await _quizzes.doc(quizId).collection('questions').orderBy('order').get();
    return snapshot.docs.map(Question.fromDoc).toList();
  }

  static Future<List<QuizAttempt>> loadAttempts() async {
    final uid = _uid;
    if (uid == null) return [];
    final snapshot = await _mine(uid, 'attempts')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    return snapshot.docs.map(QuizAttempt.fromDoc).toList();
  }

  /// Saves the attempt and adds the time spent to today's study minutes.
  static Future<void> saveAttempt({
    required Quiz quiz,
    required QuizScore result,
    required int seconds,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    final batch = _db.batch();
    batch.set(_mine(uid, 'attempts').doc(), {
      'quizId': quiz.id,
      ...quiz.titles,
      'correct': result.correct,
      'wrong': result.wrong,
      'skipped': result.skipped,
      'total': result.total,
      'score': result.score,
      'seconds': seconds,
      'createdAt': FieldValue.serverTimestamp(),
    });
    final minutes = (seconds / 60).round();
    if (minutes > 0) {
      batch.set(_mine(uid, 'daily').doc(dayKey(DateTime.now())), {
        'minutes': FieldValue.increment(minutes),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  /// Uploads the sample tests. Only works for the admin (see Firestore rules).
  static Future<void> uploadSamples() async {
    final batch = _db.batch();
    for (final sample in sampleQuizzes) {
      final quizRef = _quizzes.doc(sample['id'] as String);
      final data = sample['data'] as Map<String, Object>;
      final questions = sample['questions'] as List<Map<String, Object>>;
      for (var i = 0; i < questions.length; i++) {
        batch.set(
          quizRef.collection('questions').doc('q${i + 1}'),
          {...questions[i], 'order': i + 1},
        );
      }
      batch.set(quizRef, {
        ...data,
        'questionCount': questions.length,
        'published': true,
      });
    }
    await batch.commit();
  }
}
