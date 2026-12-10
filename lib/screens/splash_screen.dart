import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'home_placeholder.dart';
import 'language_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _goNext);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _goNext() {
    if (!mounted) return;
    final language = LanguageScope.read(context);
    final Widget next;
    if (!language.hasChosen) {
      next = const LanguageScreen();
    } else if (AuthService.currentUser == null) {
      next = const OnboardingScreen();
    } else {
      next = const HomePlaceholder();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
          child: Column(
            children: [
              const Spacer(),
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
              Text.rich(
                TextSpan(
                  style: AppTheme.heading(36, color: Colors.white),
                  children: const [
                    TextSpan(text: 'Success '),
                    TextSpan(text: 'Pro', style: TextStyle(color: AppColors.amber)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                lang.t('tagline'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.onNavyMuted,
                ),
              ),
              const Spacer(),
              const Text(
                'BY KBX STUDIOS',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.2,
                  color: Color(0xFF9FAAC0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
