import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'l10n/language_controller.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Wait until Firebase has restored a saved sign-in (if any).
  await FirebaseAuth.instance.authStateChanges().first;
  final language = LanguageController();
  await language.load();
  runApp(SuccessProApp(language: language));
}

class SuccessProApp extends StatelessWidget {
  const SuccessProApp({super.key, required this.language});

  final LanguageController language;

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      controller: language,
      child: MaterialApp(
        title: 'Success Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const SplashScreen(),
      ),
    );
  }
}
