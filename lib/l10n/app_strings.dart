import 'app_strings_updates.dart';
import 'app_strings_settings.dart';
import 'app_strings_progress.dart';
import 'app_strings_quiz.dart';
import 'app_strings_courses.dart';
import 'app_strings_more.dart';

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
    'skip': {
      AppLanguage.english: 'Skip',
      AppLanguage.assamese: 'এৰি দিয়ক',
    },
    'onboarding_title': {
      AppLanguage.english: 'Everything for your exam, in one place',
      AppLanguage.assamese: 'আপোনাৰ পৰীক্ষাৰ বাবে সকলো, একে ঠাইতে',
    },
    'onboarding_body': {
      AppLanguage.english:
          'Courses, mock tests, current affairs and notes for APSC, ADRE, Assam Police, UPSC, SSC and more.',
      AppLanguage.assamese:
          'APSC, ADRE, অসম আৰক্ষী, UPSC, SSC আদিৰ বাবে পাঠ্যক্ৰম, মক টেষ্ট, সাম্প্ৰতিক ঘটনাৱলী আৰু টোকা।',
    },
    'get_started': {
      AppLanguage.english: 'Get started',
      AppLanguage.assamese: 'আৰম্ভ কৰক',
    },
    'log_in': {
      AppLanguage.english: 'Log in',
      AppLanguage.assamese: 'লগ ইন কৰক',
    },
    'welcome_back': {
      AppLanguage.english: 'Welcome back',
      AppLanguage.assamese: 'পুনৰ স্বাগতম',
    },
    'login_subtitle': {
      AppLanguage.english: 'Log in to continue your preparation.',
      AppLanguage.assamese: 'আপোনাৰ প্ৰস্তুতি অব্যাহত ৰাখিবলৈ লগ ইন কৰক।',
    },
    'email': {
      AppLanguage.english: 'Email',
      AppLanguage.assamese: 'ইমেইল',
    },
    'password': {
      AppLanguage.english: 'Password',
      AppLanguage.assamese: 'পাছৱৰ্ড',
    },
    'forgot_password': {
      AppLanguage.english: 'Forgot password?',
      AppLanguage.assamese: 'পাছৱৰ্ড পাহৰিলে নেকি?',
    },
    'new_here': {
      AppLanguage.english: 'New to Success Pro?',
      AppLanguage.assamese: 'Success Pro-ত নতুন নেকি?',
    },
    'create_account': {
      AppLanguage.english: 'Create an account',
      AppLanguage.assamese: 'একাউণ্ট খোলক',
    },
    'register_title': {
      AppLanguage.english: 'Create your account',
      AppLanguage.assamese: 'আপোনাৰ একাউণ্ট খোলক',
    },
    'register_subtitle': {
      AppLanguage.english: 'Free to join. Takes less than a minute.',
      AppLanguage.assamese: 'বিনামূলীয়া। এক মিনিটতকৈও কম সময় লাগে।',
    },
    'full_name': {
      AppLanguage.english: 'Full name',
      AppLanguage.assamese: 'সম্পূৰ্ণ নাম',
    },
    'mobile': {
      AppLanguage.english: 'Mobile number',
      AppLanguage.assamese: 'মোবাইল নম্বৰ',
    },
    'password_hint': {
      AppLanguage.english: 'At least 8 characters',
      AppLanguage.assamese: 'কমেও ৮টা আখৰ',
    },
    'agree_terms': {
      AppLanguage.english: 'I agree to the Terms & Conditions and Privacy Policy',
      AppLanguage.assamese: 'মই চৰ্তাৱলী আৰু গোপনীয়তা নীতিত সন্মত',
    },
    'already_registered': {
      AppLanguage.english: 'Already registered?',
      AppLanguage.assamese: 'ইতিমধ্যে পঞ্জীয়ন কৰিছে নেকি?',
    },
    'reset_sent': {
      AppLanguage.english: 'Password reset link sent. Check your email.',
      AppLanguage.assamese: 'পাছৱৰ্ড সলনি কৰাৰ লিংক পঠিওৱা হৈছে। আপোনাৰ ইমেইল চাওক।',
    },
    'enter_email_first': {
      AppLanguage.english: 'Enter your email first.',
      AppLanguage.assamese: 'প্ৰথমে আপোনাৰ ইমেইল লিখক।',
    },
    'err_required': {
      AppLanguage.english: 'This field is required.',
      AppLanguage.assamese: 'এই ঘৰটো পূৰণ কৰাটো বাধ্যতামূলক।',
    },
    'err_email': {
      AppLanguage.english: 'Enter a valid email.',
      AppLanguage.assamese: 'এটা শুদ্ধ ইমেইল লিখক।',
    },
    'err_password': {
      AppLanguage.english: 'Password must be at least 8 characters.',
      AppLanguage.assamese: 'পাছৱৰ্ড কমেও ৮টা আখৰৰ হ’ব লাগিব।',
    },
    'err_mobile': {
      AppLanguage.english: 'Enter a 10-digit mobile number.',
      AppLanguage.assamese: '১০টা অংকৰ মোবাইল নম্বৰ লিখক।',
    },
    'err_terms': {
      AppLanguage.english: 'Please accept the terms to continue.',
      AppLanguage.assamese: 'আগবাঢ়িবলৈ চৰ্তাৱলী গ্ৰহণ কৰক।',
    },
    'err_login': {
      AppLanguage.english: 'Wrong email or password.',
      AppLanguage.assamese: 'ইমেইল বা পাছৱৰ্ড ভুল।',
    },
    'err_email_in_use': {
      AppLanguage.english: 'An account with this email already exists.',
      AppLanguage.assamese: 'এই ইমেইলৰ একাউণ্ট ইতিমধ্যে আছে।',
    },
    'err_network': {
      AppLanguage.english: 'No internet connection. Please try again.',
      AppLanguage.assamese: 'ইণ্টাৰনেট সংযোগ নাই। পুনৰ চেষ্টা কৰক।',
    },
    'err_generic': {
      AppLanguage.english: 'Something went wrong. Please try again.',
      AppLanguage.assamese: 'কিবা ভুল হ’ল। পুনৰ চেষ্টা কৰক।',
    },
    'log_out': {
      AppLanguage.english: 'Log out',
      AppLanguage.assamese: 'লগ আউট',
    },
    'signed_in_as': {
      AppLanguage.english: 'Signed in as',
      AppLanguage.assamese: 'লগ ইন কৰা হৈছে:',
    },
  };

  /// Returns the text for [key] in [language]. Falls back to English,
  /// then to the key itself, so a missing word never crashes the app.
  static String get(String key, AppLanguage language) {
    final entry = _values[key] ?? moreStrings[key] ?? courseStrings[key] ?? quizStrings[key] ?? progressStrings[key] ?? settingsStrings[key] ?? updateStrings[key];
    if (entry == null) return key;
    return entry[language] ?? entry[AppLanguage.english] ?? key;
  }
}
