import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/l10n/app_strings.dart';
import 'package:successpro/utils/validators.dart';

void main() {
  test('English and Assamese words are returned', () {
    expect(AppStrings.get('continue', AppLanguage.english), 'Continue');
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
    expect(AppStrings.get('missing_word', AppLanguage.assamese), 'missing_word');
  });

  test('Email check', () {
    expect(Validators.email('student@gmail.com'), isNull);
    expect(Validators.email('student.gmail.com'), 'err_email');
    expect(Validators.email(''), 'err_required');
  });

  test('Mobile check', () {
    expect(Validators.mobile('9876543210'), isNull);
    expect(Validators.mobile('12345'), 'err_mobile');
  });

  test('Password check', () {
    expect(Validators.password('abc12345'), isNull);
    expect(Validators.password('abc'), 'err_password');
  });
}
