import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_switch_line.dart';
import 'home_placeholder.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _agreed = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _tr(String? key) => key == null ? null : LanguageScope.read(context).t(key);

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      _showMessage(_tr('err_terms')!);
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthService.register(
        name: _name.text,
        email: _email.text,
        mobile: _mobile.text,
        password: _password.text,
        language: LanguageScope.read(context).language.name,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const HomePlaceholder()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(_tr(AuthService.errorKey(error))!);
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
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(lang.t('register_title'), style: AppTheme.heading(26)),
                const SizedBox(height: 6),
                Text(
                  lang.t('register_subtitle'),
                  style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                ),
                const SizedBox(height: 24),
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
                  validator: (v) => _tr(Validators.mobile(v)),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: lang.t('email'),
                  controller: _email,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => _tr(Validators.email(v)),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: lang.t('password'),
                  controller: _password,
                  hint: lang.t('password_hint'),
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  validator: (v) => _tr(Validators.password(v)),
                  suffix: IconButton(
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: _agreed,
                      activeColor: AppColors.teal,
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        lang.t('agree_terms'),
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _register,
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Text(lang.t('create_account')),
                ),
                const SizedBox(height: 20),
                AuthSwitchLine(
                  question: lang.t('already_registered'),
                  action: lang.t('log_in'),
                  onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
