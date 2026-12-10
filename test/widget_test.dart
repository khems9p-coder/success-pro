import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/data/sample_courses.dart';
import 'package:successpro/l10n/app_strings.dart';
import 'package:successpro/models/exam.dart';
import 'package:successpro/utils/dates.dart';
import 'package:successpro/utils/greeting.dart';
import 'package:successpro/utils/validators.dart';

void main() {
  test('Words in both languages', () {
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
    expect(AppStrings.get('nav_home', AppLanguage.assamese), 'ঘৰ');
    expect(AppStrings.get('resume', AppLanguage.english), 'Resume');
    expect(AppStrings.get('missing_word', AppLanguage.english), 'missing_word');
  });

  test('Form checks', () {
    expect(Validators.email('student@gmail.com'), isNull);
    expect(Validators.mobile('12345'), 'err_mobile');
  });

  test('Greeting and exams', () {
    expect(greetingKey(8), 'greet_morning');
    expect(examById('apsc')?.name, 'APSC CCE');
  });

  test('Day keys and streaks', () {
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
    final today = DateTime(2026, 12, 10);
    expect(streakFrom({'2026-12-10', '2026-12-09', '2026-12-07'}, today), 2);
    expect(streakFrom({'2026-12-09', '2026-12-08'}, today), 2);
    expect(streakFrom(<String>{}, today), 0);
  });

  test('Sample courses have lessons in both languages', () {
    for (final course in sampleCourses) {
      final lessons = course['lessons'] as List<Map<String, Object>>;
      expect(lessons, isNotEmpty);
      for (final lesson in lessons) {
        expect((lesson['body_en'] as String).trim(), isNotEmpty);
        expect((lesson['body_as'] as String).trim(), isNotEmpty);
      }
    }
  });
}
