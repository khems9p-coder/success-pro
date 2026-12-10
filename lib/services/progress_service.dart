import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/dates.dart';
import '../utils/progress_math.dart';
import 'course_service.dart';
import 'quiz_service.dart';

class ProgressData {
  const ProgressData({
    required this.overall,
    required this.totalMinutes,
    required this.lessonsDone,
    required this.testsTaken,
    required this.averageScore,
    required this.week,
    required this.weekdays,
    required this.subjectScores,
    required this.studiedDays,
    required this.streak,
  });

  final double overall;
  final int totalMinutes;
  final int lessonsDone;
  final int testsTaken;
  final double? averageScore;
  final List<int> week;
  final List<int> weekdays;
  final Map<String, double> subjectScores;
  final Set<String> studiedDays;
  final int streak;
}

class ProgressService {
  ProgressService._();

  static Future<Map<String, int>> _dailyMinutes() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {};
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('daily')
        .get();
    return {
      for (final doc in snapshot.docs)
        doc.id: ((doc.data()['minutes'] as num?) ?? 0).toInt(),
    };
  }

  static Future<ProgressData> load(List<String> myExams) async {
    final courses = await CourseService.loadCourses();
    final progress = await CourseService.loadProgress();
    final quizzes = await QuizService.loadQuizzes();
    final attempts = await QuizService.loadAttempts();
    final minutesByDay = await _dailyMinutes();
    final today = DateTime.now();

    final mine = myExams.isEmpty
        ? courses
        : courses.where((c) => c.exams.any(myExams.contains)).toList();
    final counted = mine.isEmpty ? courses : mine;
    var totalLessons = 0;
    var doneLessons = 0;
    for (final course in counted) {
      totalLessons += course.lessonCount;
      final done = progress[course.id]?.completed.length ?? 0;
      doneLessons += math.min(done, course.lessonCount);
    }

    final quizSubject = {for (final quiz in quizzes) quiz.id: quiz.subject};
    final subjectScores = averageBySubject([
      for (final attempt in attempts)
        if (quizSubject[attempt.quizId] != null)
          MapEntry(quizSubject[attempt.quizId]!, attempt.percent),
    ]);

    final studiedDays = {
      for (final entry in minutesByDay.entries)
        if (entry.value > 0) entry.key,
    };

    return ProgressData(
      overall: totalLessons == 0 ? 0 : doneLessons / totalLessons,
      totalMinutes: minutesByDay.values.fold(0, (sum, m) => sum + m),
      lessonsDone: progress.values.fold(0, (sum, p) => sum + p.completed.length),
      testsTaken: attempts.length,
      averageScore: attempts.isEmpty ? null : average(attempts.map((a) => a.percent)),
      week: lastSevenDays(minutesByDay, today),
      weekdays: lastSevenWeekdays(today),
      subjectScores: subjectScores,
      studiedDays: studiedDays,
      streak: streakFrom(studiedDays, today),
    );
  }
}
