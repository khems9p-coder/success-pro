import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Shows lesson text. Lines starting with "## " become headings,
/// lines starting with "- " become bullet points.
class LessonBody extends StatelessWidget {
  const LessonBody({super.key, required this.text});

  final String text;

  static const _bodyStyle = TextStyle(fontSize: 15.5, height: 1.65, color: AppColors.text);

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final raw in text.trim().split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        children.add(const SizedBox(height: 8));
      } else if (line.startsWith('## ')) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Text(line.substring(3), style: AppTheme.heading(17, weight: FontWeight.w700)),
        ));
      } else if (line.startsWith('- ')) {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(top: 10),
                decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(line.substring(2), style: _bodyStyle)),
            ],
          ),
        ));
      } else {
        children.add(Text(line, style: _bodyStyle));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
