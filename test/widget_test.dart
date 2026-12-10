import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/l10n/app_strings.dart';
import 'package:successpro/models/exam.dart';
import 'package:successpro/utils/greeting.dart';
import 'package:successpro/utils/validators.dart';

void main() {
  test('English and Assamese words are returned', () {
    expect(AppStrings.get('continue', AppLanguage.english), 'Continue');
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
    expect(AppStrings.get('nav_home', AppLanguage.assamese), 'ঘৰ');
    expect(AppStrings.get('missing_word', AppLanguage.assamese), 'missing_word');
  });

  test('Form checks', () {
    expect(Validators.email('student@gmail.com'), isNull);
    expect(Validators.email('student.gmail.com'), 'err_email');
    expect(Validators.mobile('9876543210'), isNull);
    expect(Validators.mobile('12345'), 'err_mobile');
    expect(Validators.password('abc12345'), isNull);
  });

  test('Greeting changes with the time of day', () {
    expect(greetingKey(8), 'greet_morning');
    expect(greetingKey(14), 'greet_afternoon');
    expect(greetingKey(20), 'greet_evening');
  });

  test('Exams can be found by id', () {
    expect(examById('apsc')?.name, 'APSC CCE');
    expect(examById('unknown'), isNull);
  });
}
