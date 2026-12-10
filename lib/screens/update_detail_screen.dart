import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/update.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/lesson_body.dart';

String updateLabel(Update update, LanguageController lang) => update.kind == 'notice'
    ? lang.t('kind_notice')
    : lang.t('cat_${update.category}');

class UpdateDetailScreen extends StatelessWidget {
  const UpdateDetailScreen({super.key, required this.update});

  final Update update;

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final summary = update.summary(lang.language);
    final body = update.body(lang.language);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.navy,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  updateLabel(update, lang),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.amberText,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                prettyDate(update.date, lang.t),
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(update.title(lang.language), style: AppTheme.heading(22)),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              summary,
              style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.textMuted),
            ),
          ],
          if (body.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: LessonBody(text: body),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
