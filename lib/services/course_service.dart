import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/course.dart';
import '../utils/dates.dart';

class CourseService {
  CourseService._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference<Map<String, dynamic>> get _courses =>
      _db.collection('courses');

  static CollectionReference<Map<String, dynamic>> _mine(String uid, String name) =>
      _db.collection('users').doc(uid).collection(name);

  static Future<List<Course>> loadCourses() async {
    final snapshot = await _courses.get();
    final courses = snapshot.docs.map(Course.fromDoc).where((c) => c.published).toList();
    courses.sort((a, b) => a.order.compareTo(b.order));
    return courses;
  }

  static Future<Course?> loadCourse(String courseId) async {
    final doc = await _courses.doc(courseId).get();
    return doc.exists ? Course.fromDoc(doc) : null;
  }

  static Future<List<Lesson>> loadLessons(String courseId) async {
    final snapshot =
        await _courses.doc(courseId).collection('lessons').orderBy('order').get();
    return snapshot.docs.map(Lesson.fromDoc).toList();
  }

  static Future<Map<String, CourseProgress>> loadProgress() async {
    final uid = _uid;
    if (uid == null) return {};
    final snapshot = await _mine(uid, 'progress').get();
    return {for (final doc in snapshot.docs) doc.id: CourseProgress.fromDoc(doc)};
  }

  /// Remembers the lesson the student is reading (for "Continue learning").
  static Future<void> openLesson(String courseId, String lessonId) async {
    final uid = _uid;
    if (uid == null) return;
    await _mine(uid, 'progress').doc(courseId).set({
      'lastLessonId': lessonId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Marks a lesson done and adds its minutes to today's study time.
  static Future<void> completeLesson(String courseId, Lesson lesson) async {
    final uid = _uid;
    if (uid == null) return;
    final batch = _db.batch();
    batch.set(_mine(uid, 'progress').doc(courseId), {
      'completed': FieldValue.arrayUnion([lesson.id]),
      'lastLessonId': lesson.id,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(_mine(uid, 'daily').doc(dayKey(DateTime.now())), {
      'minutes': FieldValue.increment(lesson.minutes),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  static Future<StudyStats> loadStats() async {
    final uid = _uid;
    if (uid == null) return const StudyStats();
    final today = DateTime.now();

    final daily = await _mine(uid, 'daily').get();
    final minutesByDay = {
      for (final doc in daily.docs)
        doc.id: ((doc.data()['minutes'] as num?) ?? 0).toInt(),
    };

    final last = await _mine(uid, 'progress')
        .orderBy('updatedAt', descending: true)
        .limit(1)
        .get();
    CourseProgress? lastProgress;
    Course? lastCourse;
    if (last.docs.isNotEmpty) {
      lastProgress = CourseProgress.fromDoc(last.docs.first);
      lastCourse = await loadCourse(lastProgress.courseId);
    }

    return StudyStats(
      todayMinutes: minutesByDay[dayKey(today)] ?? 0,
      streak: streakFrom(minutesByDay.keys.toSet(), today),
      lastCourse: lastCourse,
      lastProgress: lastProgress,
    );
  }
}
