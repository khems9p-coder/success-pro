import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _open(context, const LoginScreen()),
                  child: Text(
                    lang.t('skip'),
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
              ),
              const Expanded(child: Center(child: _Illustration())),
              Text(
                lang.t('onboarding_title'),
                textAlign: TextAlign.center,
                style: AppTheme.heading(26),
              ),
              const SizedBox(height: 14),
              Text(
                lang.t('onboarding_body'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => _open(context, const RegisterScreen()),
                child: Text(lang.t('get_started')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _open(context, const LoginScreen()),
                child: Text(lang.t('log_in')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 250,
            height: 250,
            decoration: const BoxDecoration(
              color: AppColors.tealSoft,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 170,
            height: 130,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              size: 64,
              color: AppColors.navy,
            ),
          ),
          Positioned(
            right: 14,
            bottom: 40,
            child: Container(
              width: 84,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.bar_chart_rounded, color: AppColors.amber, size: 34),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 30,
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.amber,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.navy, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
