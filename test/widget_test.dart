import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/l10n/app_strings.dart';

void main() {
  test('English text is returned', () {
    expect(AppStrings.get('continue', AppLanguage.english), 'Continue');
  });

  test('Assamese text is returned', () {
    expect(AppStrings.get('continue', AppLanguage.assamese), 'আগবাঢ়ক');
  });

  test('A missing word falls back to its key', () {
    expect(AppStrings.get('missing_word', AppLanguage.assamese), 'missing_word');
  });
}
