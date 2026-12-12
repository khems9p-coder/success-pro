import 'package:successpro/admin/admin_courses.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../models/exam.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'exam_select_screen.dart';
import 'info_screen.dart';
import 'onboarding_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
  });

  final UserProfile? profile;
  final Future<void> Function() onProfileChanged;

  Future<void> _editProfile(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: profile)),
    );
    if (changed == true) await onProfileChanged();
  }

  Future<void> _editExams(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExamSelectScreen(
          initial: profile?.targetExams ?? const [],
          editing: true,
        ),
      ),
    );
    if (changed == true) await onProfileChanged();
  }

  Future<void> _openSettings(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          profile: profile,
          onProfileChanged: onProfileChanged,
        ),
      ),
    );
    await onProfileChanged();
  }

  Future<void> _logOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await AuthService.logOut();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    final exams = [
      for (final id in profile?.targetExams ?? const <String>[]) examById(id),
    ].whereType<Exam>().toList();
    final mobile = profile?.mobile ?? '';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(child: Text(lang.t('nav_profile'), style: AppTheme.heading(24))),
            IconButton(
              tooltip: lang.t('settings'),
              onPressed: () => _openSettings(context),
              icon: const Icon(Icons.settings_outlined, color: AppColors.navy),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.navy,
                  child: Text(
                    profile?.initials ?? '',
                    style: AppTheme.heading(28, color: AppColors.amber),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile?.name ?? '',
                  textAlign: TextAlign.center,
                  style: AppTheme.heading(20),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.email ?? '',
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  mobile.isEmpty ? lang.t('mobile_not_set') : mobile,
                  style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => _editProfile(context),
                  child: Text(lang.t('edit_profile')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lang.t('my_exams'), style: AppTheme.heading(16, weight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final exam in exams)
                      Chip(
                        label: Text(exam.name),
                        backgroundColor: AppColors.tealSoft,
                        side: BorderSide.none,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _editExams(context),
                  child: Text(lang.t('edit_exams')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const AdminCoursesTile(),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: AppColors.navy),
                title: Text(lang.t('settings')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openSettings(context),
              ),
              const Divider(height: 1, color: Color(0xFFEEF0F4)),
              ListTile(
                leading: const Icon(Icons.help_outline, color: AppColors.navy),
                title: Text(lang.t('help')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const InfoScreen(page: 'help')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _logOut(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFA8362E),
            side: const BorderSide(color: Color(0xFFF0C9C5), width: 1.5),
          ),
          icon: const Icon(Icons.logout),
          label: Text(lang.t('log_out')),
        ),
      ],
    );
  }
}
