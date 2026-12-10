import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final UserProfile? profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile?.name ?? '');
  late final _mobile = TextEditingController(text: widget.profile?.mobile ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    super.dispose();
  }

  String? _tr(String? key) => key == null ? null : LanguageScope.read(context).t(key);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final lang = LanguageScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await ProfileService.saveDetails(name: _name.text, mobile: _mobile.text);
      messenger.showSnackBar(SnackBar(content: Text(lang.t('saved'))));
      navigator.pop(true);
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
          lang.t('edit_profile'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: lang.t('full_name'),
                  controller: _name,
                  keyboardType: TextInputType.name,
                  validator: (v) => _tr(Validators.required(v)),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: lang.t('mobile'),
                  controller: _mobile,
                  hint: '98XXXXXXXX',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: (v) => _tr(Validators.mobile(v)),
                ),
                const SizedBox(height: 14),
                Text(
                  lang.t('email'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0F4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.profile?.email ?? '',
                    style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lang.t('email_cannot_change'),
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Text(lang.t('save')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
