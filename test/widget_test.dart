import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/data/sample_courses.dart';
import 'package:successpro/data/sample_quizzes.dart';
import 'package:successpro/l10n/app_strings.dart';
import 'package:successpro/models/exam.dart';
import 'package:successpro/utils/dates.dart';
import 'package:successpro/utils/greeting.dart';
import 'package:successpro/utils/scoring.dart';
import 'package:successpro/utils/validators.dart';

void main() {
  test('Words in both languages', () {
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
    expect(AppStrings.get('resume', AppLanguage.english), 'Resume');
    expect(AppStrings.get('submit', AppLanguage.assamese), 'দাখিল কৰক');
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
    expect(result.percent, closeTo(0.4375, 0.0001));
    expect(formatNumber(1.75), '1.75');
    expect(formatNumber(2), '2');
    expect(formatSeconds(125), '02:05');
  });

  test('Sample courses have lessons in both languages', () {
    for (final course in sampleCourses) {
      final lessons = course['lessons'] as List<Map<String, Object>>;
      for (final lesson in lessons) {
        expect((lesson['body_en'] as String).trim(), isNotEmpty);
        expect((lesson['body_as'] as String).trim(), isNotEmpty);
      }
    }
  });

  test('Sample questions are valid', () {
    for (final quiz in sampleQuizzes) {
      final questions = quiz['questions'] as List<Map<String, Object>>;
      expect(questions, isNotEmpty);
      for (final q in questions) {
        final en = q['options_en'] as List<String>;
        final asm = q['options_as'] as List<String>;
        final answer = q['answer'] as int;
        expect(en.length, asm.length);
        expect(answer, inInclusiveRange(0, en.length - 1));
      }
    }
  });
}
