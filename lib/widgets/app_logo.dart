import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(size * 0.29),
      ),
      child: Icon(Icons.trending_up, size: size * 0.57, color: AppColors.amber),
    );
  }
}
