import 'package:cloud_firestore/cloud_firestore.dart';

import '../l10n/app_strings.dart';

/// Reads `<field>_as` in Assamese mode (if filled), otherwise `<field>_en`.
String pickText(Map<String, dynamic> data, String field, AppLanguage language) {
  final english = (data['${field}_en'] as String?) ?? '';
  final assamese = (data['${field}_as'] as String?) ?? '';
  if (language == AppLanguage.assamese && assamese.isNotEmpty) return assamese;
  return english;
}

int _int(Object? value) => value is num ? value.toInt() : 0;

class Course {
  Course(this.id, this._data);

  factory Course.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Course(doc.id, doc.data() ?? <String, dynamic>{});

  final String id;
  final Map<String, dynamic> _data;

  String title(AppLanguage language) => pickText(_data, 'title', language);
  String description(AppLanguage language) => pickText(_data, 'description', language);
  String get subject => (_data['subject'] as String?) ?? '';
  List<String> get exams =>
      ((_data['exams'] as List<dynamic>?) ?? const []).whereType<String>().toList();
  int get order => _int(_data['order']);
  int get lessonCount => _int(_data['lessonCount']);
  int get totalMinutes => _int(_data['totalMinutes']);
  bool get published => _data['published'] != false;
}

class Lesson {
  Lesson(this.id, this._data);

  factory Lesson.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Lesson(doc.id, doc.data() ?? <String, dynamic>{});

  final String id;
  final Map<String, dynamic> _data;

  String module(AppLanguage language) => pickText(_data, 'module', language);
  String title(AppLanguage language) => pickText(_data, 'title', language);
  String body(AppLanguage language) => pickText(_data, 'body', language);
  int get minutes => _int(_data['minutes']);
  int get order => _int(_data['order']);
}

class CourseProgress {
  const CourseProgress({
    required this.courseId,
    required this.completed,
    this.lastLessonId,
  });

  factory CourseProgress.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return CourseProgress(
      courseId: doc.id,
      completed:
          ((data['completed'] as List<dynamic>?) ?? const []).whereType<String>().toSet(),
      lastLessonId: data['lastLessonId'] as String?,
    );
  }

  final String courseId;
  final Set<String> completed;
  final String? lastLessonId;

  double percentOf(int lessonCount) =>
      lessonCount == 0 ? 0 : (completed.length / lessonCount).clamp(0, 1).toDouble();
}

const int dailyGoalMinutes = 30;

class StudyStats {
  const StudyStats({
    this.todayMinutes = 0,
    this.streak = 0,
    this.lastCourse,
    this.lastProgress,
  });

  final int todayMinutes;
  final int streak;
  final Course? lastCourse;
  final CourseProgress? lastProgress;
}
