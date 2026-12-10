import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sample_courses.dart';

class SeedService {
  SeedService._();

  /// Uploads the sample courses. Only works for the admin (see Firestore rules).
  static Future<void> uploadSamples() async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    for (final sample in sampleCourses) {
      final courseRef = db.collection('courses').doc(sample['id'] as String);
      final data = sample['data'] as Map<String, Object>;
      final lessons = sample['lessons'] as List<Map<String, Object>>;
      var totalMinutes = 0;
      for (var i = 0; i < lessons.length; i++) {
        final lesson = lessons[i];
        totalMinutes += lesson['minutes'] as int;
        batch.set(
          courseRef.collection('lessons').doc(lesson['id'] as String),
          {...lesson, 'order': i + 1},
        );
      }
      batch.set(courseRef, {
        ...data,
        'lessonCount': lessons.length,
        'totalMinutes': totalMinutes,
        'published': true,
      });
    }
    await batch.commit();
  }
}
