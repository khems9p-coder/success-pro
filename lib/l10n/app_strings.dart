enum AppLanguage { english, assamese }

class AppStrings {
  static const Map<String, Map<AppLanguage, String>> _values = {
    'tagline': {
      AppLanguage.english: 'Prepare smart. Succeed with confidence.',
      AppLanguage.assamese: 'বুদ্ধিমত্তাৰে প্ৰস্তুতি লওক। আত্মবিশ্বাসেৰে সফল হওক।',
    },
    'choose_language_hint': {
      AppLanguage.english: 'You can change this later in Settings.',
      AppLanguage.assamese: 'আপুনি পিছত ছেটিংছত এইটো সলনি কৰিব পাৰিব।',
    },
    'continue': {
      AppLanguage.english: 'Continue',
      AppLanguage.assamese: 'আগবাঢ়ক',
    },
    'home_greeting': {
      AppLanguage.english: 'Good Morning, Aspirant!',
      AppLanguage.assamese: 'শুভ প্ৰভাত, প্ৰাৰ্থী!',
    },
    'coming_soon': {
      AppLanguage.english: 'Your dashboard is coming in the next phase.',
      AppLanguage.assamese: 'আপোনাৰ ডেশ্বব’ৰ্ড পৰৱৰ্তী পৰ্যায়ত আহিব।',
    },
    'language': {
      AppLanguage.english: 'Language',
      AppLanguage.assamese: 'ভাষা',
    },
  };

  /// Returns the text for [key] in [language]. Falls back to English,
  /// then to the key itself, so a missing word never crashes the app.
  static String get(String key, AppLanguage language) {
    final entry = _values[key];
    if (entry == null) return key;
    return entry[language] ?? entry[AppLanguage.english] ?? key;
  }
}
