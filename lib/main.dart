import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SuccessProApp());
}

class AppColors {
  static const navy = Color(0xFF172B4D);
  static const teal = Color(0xFF2C8C83);
  static const background = Color(0xFFF7F8FA);
  static const text = Color(0xFF252B36);
  static const amber = Color(0xFFE9B65A);
}

class SuccessProApp extends StatelessWidget {
  const SuccessProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Success Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          primary: AppColors.navy,
          secondary: AppColors.teal,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const StartScreen(),
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.trending_up, size: 54, color: AppColors.navy),
            ),
            const SizedBox(height: 22),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                children: [
                  TextSpan(text: 'Success ', style: TextStyle(color: Colors.white)),
                  TextSpan(text: 'Pro', style: TextStyle(color: AppColors.amber)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Prepare smart. Succeed with confidence.',
              style: TextStyle(fontSize: 15, color: Color(0xFFC5CEDD)),
            ),
          ],
        ),
      ),
    );
  }
}
