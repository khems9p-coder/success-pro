import 'package:material_ui/material_ui.dart';

import '../l10n/language_controller.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_switch_line.dart';
import 'home_placeholder.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _tr(String? key) => key == null ? null : LanguageScope.read(context).t(key);

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.logIn(_email.text, _password.text);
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

  Future<void> _forgotPassword() async {
    if (Validators.email(_email.text) != null) {
      _showMessage(_tr('enter_email_first')!);
      return;
    }
    try {
      await AuthService.sendPasswordReset(_email.text);
      if (!mounted) return;
      _showMessage(_tr('reset_sent')!);
    } catch (error) {
      if (!mounted) return;
      _showMessage(_tr(AuthService.errorKey(error))!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: Alignment.centerLeft, child: AppLogo()),
                const SizedBox(height: 20),
                Text(lang.t('welcome_back'), style: AppTheme.heading(28)),
                const SizedBox(height: 8),
                Text(
                  lang.t('login_subtitle'),
                  style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
                ),
                const SizedBox(height: 28),
                AppTextField(
                  label: lang.t('email'),
                  controller: _email,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => _tr(Validators.email(v)),
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: lang.t('password'),
                  controller: _password,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  validator: (v) => _tr(Validators.required(v)),
                  suffix: IconButton(
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: Text(
                      lang.t('forgot_password'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.tealDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _busy ? null : _logIn,
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Text(lang.t('log_in')),
                ),
                const SizedBox(height: 24),
                AuthSwitchLine(
                  question: lang.t('new_here'),
                  action: lang.t('create_account'),
                  onTap: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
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
