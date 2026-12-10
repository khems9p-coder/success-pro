import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/data/info_pages.dart';
import 'package:successpro/data/sample_courses.dart';
import 'package:successpro/data/sample_quizzes.dart';
import 'package:successpro/data/sample_updates.dart';
import 'package:successpro/l10n/app_strings.dart';
import 'package:successpro/models/exam.dart';
import 'package:successpro/utils/date_format.dart';
import 'package:successpro/utils/dates.dart';
import 'package:successpro/utils/greeting.dart';
import 'package:successpro/utils/progress_math.dart';
import 'package:successpro/utils/scoring.dart';
import 'package:successpro/utils/validators.dart';

void main() {
  test('Words in both languages', () {
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
    expect(AppStrings.get('settings', AppLanguage.assamese), 'ছেটিংছ');
    expect(AppStrings.get('cat_assam', AppLanguage.assamese), 'অসম');
    expect(AppStrings.get('publish', AppLanguage.english), 'Publish');
    expect(AppStrings.get('missing_word', AppLanguage.english), 'missing_word');
  });

  test('Form checks, greeting and exams', () {
    expect(Validators.email('student@gmail.com'), isNull);
    expect(greetingKey(8), 'greet_morning');
    expect(examById('apsc')?.name, 'APSC CCE');
  });

  test('Dates, scoring and progress maths', () {
    final today = DateTime(2026, 12, 10);
    expect(streakFrom({'2026-12-10', '2026-12-09'}, today), 2);
    expect(scoreQuiz([1, 2, -1, 0], [1, 0, 2, 0], 0.25).score, 1.75);
    expect(lastSevenDays({'2026-12-10': 20}, today).last, 20);
    expect(formatStudyTime(130, 'h', 'min'), '2 h 10 min');
  });

  test('Date checks and pretty dates', () {
    expect(isDayKey('2026-12-10'), isTrue);
    expect(isDayKey('2026-02-30'), isFalse);
    expect(isDayKey('10-12-2026'), isFalse);
    expect(isDayKey(dayKey(DateTime.now())), isTrue);
    expect(prettyDate('2026-12-10', (k) => k == 'm_12' ? 'December' : k), '10 December 2026');
  });

  test('Info pages and sample content are valid', () {
    for (final page in ['help', 'privacy', 'terms', 'about']) {
      expect(infoPages[page]?['as']?.trim(), isNotEmpty);
    }
    for (final course in sampleCourses) {
      for (final lesson in course['lessons'] as List<Map<String, Object>>) {
        expect((lesson['body_as'] as String).trim(), isNotEmpty);
      }
    }
    for (final quiz in sampleQuizzes) {
      for (final q in quiz['questions'] as List<Map<String, Object>>) {
        final en = q['options_en'] as List<String>;
        expect((q['options_as'] as List<String>).length, en.length);
        expect(q['answer'] as int, inInclusiveRange(0, en.length - 1));
      }
    }
    for (final update in sampleUpdates) {
      expect(['news', 'notice'], contains(update['kind']));
      expect((update['title_as'] as String).trim(), isNotEmpty);
      expect((update['body_as'] as String).trim(), isNotEmpty);
    }
  });
}
