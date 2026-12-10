import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/language_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lang.t('home_greeting'), style: AppTheme.heading(22)),
              const SizedBox(height: 8),
              Text(
                lang.t('coming_soon'),
                style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const SizedBox(height: 28),
              Text(
                lang.t('language'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 10),
              SegmentedButton<AppLanguage>(
                segments: const [
                  ButtonSegment(
                    value: AppLanguage.english,
                    label: Text('English'),
                  ),
                  ButtonSegment(
                    value: AppLanguage.assamese,
                    label: Text('অসমীয়া'),
                  ),
                ],
                selected: {lang.language},
                onSelectionChanged: (choice) =>
                    LanguageScope.read(context).setLanguage(choice.first),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
