import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_strings.dart';

class LanguageController extends ChangeNotifier {
  static const _storageKey = 'app_language';

  AppLanguage _language = AppLanguage.english;
  bool _hasChosen = false;

  AppLanguage get language => _language;
  bool get hasChosen => _hasChosen;

  /// Reads the saved language when the app starts.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    for (final option in AppLanguage.values) {
      if (option.name == saved) {
        _language = option;
        _hasChosen = true;
      }
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    _language = language;
    _hasChosen = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, language.name);
  }

  String t(String key) => AppStrings.get(key, _language);
}

/// Makes the language available to every screen.
class LanguageScope extends InheritedNotifier<LanguageController> {
  const LanguageScope({
    super.key,
    required LanguageController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Use inside build(): the widget updates when the language changes.
  static LanguageController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()!.notifier!;

  /// Use inside button taps and timers.
  static LanguageController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LanguageScope>()!.notifier!;
}
