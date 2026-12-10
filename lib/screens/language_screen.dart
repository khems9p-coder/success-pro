import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/language_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  AppLanguage? _picked;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final selected = _picked ?? lang.language;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Choose your language\nআপোনাৰ ভাষা বাছনি কৰক',
                style: AppTheme.heading(24),
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.get('choose_language_hint', selected),
                style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const SizedBox(height: 28),
              _LanguageOption(
                letter: 'A',
                title: 'English',
                subtitle: 'Use the app in English',
                selected: selected == AppLanguage.english,
                onTap: () => setState(() => _picked = AppLanguage.english),
              ),
              const SizedBox(height: 12),
              _LanguageOption(
                letter: 'অ',
                title: 'অসমীয়া',
                subtitle: 'এপটো অসমীয়াত ব্যৱহাৰ কৰক',
                selected: selected == AppLanguage.assamese,
                onTap: () => setState(() => _picked = AppLanguage.assamese),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  LanguageScope.read(context).setLanguage(selected);
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const OnboardingScreen(),
                    ),
                  );
                },
                child: Text(AppStrings.get('continue', selected)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.letter,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Material(
      color: selected ? AppColors.selected : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.navy : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: selected ? AppColors.navy : AppColors.tealSoft,
                child: Text(
                  letter,
                  style: AppTheme.heading(
                    18,
                    color: selected ? Colors.white : AppColors.tealDark,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? AppColors.navy : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
