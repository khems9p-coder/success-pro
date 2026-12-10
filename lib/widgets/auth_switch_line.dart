import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// "New to Success Pro? Create an account" style line.
class AuthSwitchLine extends StatelessWidget {
  const AuthSwitchLine({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.tealDark,
            ),
          ),
        ),
      ],
    );
  }
}
