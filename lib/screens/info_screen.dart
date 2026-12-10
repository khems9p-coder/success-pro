import 'package:material_ui/material_ui.dart';

import '../data/info_pages.dart';
import '../l10n/app_strings.dart';
import '../l10n/language_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/lesson_body.dart';

/// Shows Help, Privacy policy, Terms or About ([page] is the key).
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.page});

  final String page;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final texts = infoPages[page] ?? const <String, String>{};
    final text = lang.language == AppLanguage.assamese
        ? (texts['as'] ?? texts['en'] ?? '')
        : (texts['en'] ?? '');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.navy,
        title: Text(
          lang.t(page),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: LessonBody(text: text),
            ),
          ),
        ],
      ),
    );
  }
}
