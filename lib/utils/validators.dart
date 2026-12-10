/// Each check returns null when the value is fine,
/// or a word key (from AppStrings) describing the problem.
class Validators {
  static String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'err_required' : null;

  static String? email(String? value) {
    if (required(value) != null) return 'err_required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim());
    return ok ? null : 'err_email';
  }

  static String? password(String? value) =>
      (value == null || value.length < 8) ? 'err_password' : null;

  static String? mobile(String? value) =>
      RegExp(r'^[6-9]\d{9}$').hasMatch((value ?? '').trim()) ? null : 'err_mobile';
}
