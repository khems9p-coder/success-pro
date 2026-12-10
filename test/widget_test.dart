import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/data/sample_courses.dart';
import 'package:successpro/data/sample_quizzes.dart';
import 'package:successpro/l10n/app_strings.dart';
import 'package:successpro/models/exam.dart';
import 'package:successpro/utils/dates.dart';
import 'package:successpro/utils/greeting.dart';
import 'package:successpro/utils/progress_math.dart';
import 'package:successpro/utils/scoring.dart';
import 'package:successpro/utils/validators.dart';

void main() {
  test('Words in both languages', () {
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
    expect(AppStrings.get('submit', AppLanguage.assamese), 'দাখিল কৰক');
    expect(AppStrings.get('wd_7', AppLanguage.assamese), 'দেও');
    expect(AppStrings.get('m_12', AppLanguage.english), 'December');
    expect(AppStrings.get('missing_word', AppLanguage.english), 'missing_word');
  });

  test('Form checks, greeting and exams', () {
    expect(Validators.email('student@gmail.com'), isNull);
    expect(greetingKey(8), 'greet_morning');
    expect(examById('apsc')?.name, 'APSC CCE');
  });

  test('Day keys and streaks', () {
    final today = DateTime(2026, 12, 10);
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(streakFrom({'2026-12-10', '2026-12-09', '2026-12-07'}, today), 2);
    expect(streakFrom(<String>{}, today), 0);
  });

  test('Quiz scoring with negative marking', () {
    final result = scoreQuiz([1, 2, -1, 0], [1, 0, 2, 0], 0.25);
    expect(result.correct, 2);
    expect(result.wrong, 1);
    expect(result.skipped, 1);
    expect(result.score, 1.75);
    expect(formatSeconds(125), '02:05');
  });

  test('Progress maths', () {
    final today = DateTime(2026, 12, 10);
    final week = lastSevenDays({'2026-12-10': 20, '2026-12-04': 15, '2026-12-01': 99}, today);
    expect(week, [15, 0, 0, 0, 0, 0, 20]);
    expect(lastSevenWeekdays(today).last, DateTime.thursday);
    final avg = averageBySubject(const [
      MapEntry('polity', 1.0),
      MapEntry('polity', 0.5),
      MapEntry('assam_history', 0.4),
    ]);
    expect(avg['polity'], 0.75);
    expect(avg['assam_history'], 0.4);
    expect(daysInMonth(2026, 2), 28);
    expect(daysInMonth(2028, 2), 29);
    expect(formatStudyTime(130, 'h', 'min'), '2 h 10 min');
    expect(formatStudyTime(45, 'h', 'min'), '45 min');
  });

  test('Sample content is valid', () {
    for (final course in sampleCourses) {
      final lessons = course['lessons'] as List<Map<String, Object>>;
      for (final lesson in lessons) {
        expect((lesson['body_as'] as String).trim(), isNotEmpty);
      }
    }
    for (final quiz in sampleQuizzes) {
      final questions = quiz['questions'] as List<Map<String, Object>>;
      for (final q in questions) {
        final en = q['options_en'] as List<String>;
        final asm = q['options_as'] as List<String>;
        expect(en.length, asm.length);
        expect(q['answer'] as int, inInclusiveRange(0, en.length - 1));
      }
    }
  });
}
