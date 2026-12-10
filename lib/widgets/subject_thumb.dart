import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class SubjectThumb extends StatelessWidget {
  const SubjectThumb({super.key, required this.subject, this.size = 64});

  final String subject;
  final double size;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color background;
    final Color foreground;
    switch (subject) {
      case 'polity':
        icon = Icons.account_balance_outlined;
        background = AppColors.tealSoft;
        foreground = AppColors.tealDark;
      case 'assam_history':
        icon = Icons.history_edu;
        background = AppColors.amberSoft;
        foreground = AppColors.amberText;
      default:
        icon = Icons.menu_book_outlined;
        background = const Color(0xFFEAEEF5);
        foreground = AppColors.navy;
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.2),
      ),
      child: Icon(icon, color: foreground, size: size * 0.45),
    );
  }
}
