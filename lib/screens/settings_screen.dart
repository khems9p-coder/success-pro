import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/language_controller.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'info_screen.dart';
import 'onboarding_screen.dart';

const _red = Color(0xFFA8362E);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
  });

  final UserProfile? profile;
  final Future<void> Function() onProfileChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _editProfile() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: widget.profile)),
    );
    if (changed == true) await widget.onProfileChanged();
  }

  Future<void> _changePassword() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final email = widget.profile?.email ?? '';
    if (email.isEmpty) return;
    try {
      await AuthService.sendPasswordReset(email);
      messenger.showSnackBar(SnackBar(content: Text(lang.t('reset_sent'))));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(lang.t(AuthService.errorKey(error)))));
    }
  }

  Future<void> _logOut() async {
    final navigator = Navigator.of(context);
    await AuthService.logOut();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      (_) => false,
    );
  }

  Future<void> _deleteAccount() async {
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(lang.t('delete_account')),
        content: Text(lang.t('delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(lang.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: _red,
              minimumSize: const Size(0, 44),
            ),
            child: Text(lang.t('delete')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ProfileService.deleteAccount();
      messenger.showSnackBar(SnackBar(content: Text(lang.t('account_deleted'))));
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
        (_) => false,
      );
    } on FirebaseAuthException catch (error) {
      final key = error.code == 'requires-recent-login' ? 'err_recent_login' : 'err_generic';
      messenger.showSnackBar(SnackBar(content: Text(lang.t(key))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(lang.t('err_generic'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        foregroundColor: AppColors.navy,
        title: Text(
          lang.t('settings'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _Group(title: lang.t('account')),
            _RowsCard(children: [
              _SettingsRow(
                icon: Icons.person_outline,
                title: lang.t('personal_info'),
                subtitle: lang.t('personal_info_hint'),
                onTap: _editProfile,
              ),
              _SettingsRow(
                icon: Icons.lock_outline,
                title: lang.t('change_password'),
                subtitle: lang.t('change_password_hint'),
                onTap: _changePassword,
              ),
            ]),
            _Group(title: lang.t('preferences')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _RowIcon(icon: Icons.translate),
                        const SizedBox(width: 14),
                        Text(
                          lang.t('language'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<AppLanguage>(
                        segments: const [
                          ButtonSegment(value: AppLanguage.english, label: Text('English')),
                          ButtonSegment(value: AppLanguage.assamese, label: Text('অসমীয়া')),
                        ],
                        selected: {lang.language},
                        onSelectionChanged: (choice) =>
                            LanguageScope.read(context).setLanguage(choice.first),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Group(title: lang.t('support_legal')),
            _RowsCard(children: [
              _SettingsRow(
                icon: Icons.help_outline,
                title: lang.t('help'),
                onTap: () => _open(const InfoScreen(page: 'help')),
              ),
              _SettingsRow(
                icon: Icons.shield_outlined,
                title: lang.t('privacy'),
                onTap: () => _open(const InfoScreen(page: 'privacy')),
              ),
              _SettingsRow(
                icon: Icons.description_outlined,
                title: lang.t('terms'),
                onTap: () => _open(const InfoScreen(page: 'terms')),
              ),
              _SettingsRow(
                icon: Icons.info_outline,
                title: lang.t('about'),
                subtitle: '${lang.t('version')} 1.0.0 · KBX Studios',
                onTap: () => _open(const InfoScreen(page: 'about')),
              ),
            ]),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _logOut,
              icon: const Icon(Icons.logout),
              label: Text(lang.t('log_out')),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _deleteAccount,
              style: TextButton.styleFrom(foregroundColor: _red),
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : Text(lang.t('delete_account')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 64, color: Color(0xFFEEF0F4)),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFEAEEF5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: AppColors.navy),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _RowIcon(icon: icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.heading(15, color: AppColors.text, weight: FontWeight.w600),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
