typedef Validator = String? Function(String? value);

class Validators {
  Validators._();

  static String? requiredText(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Required';
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)
        ? null
        : 'Invalid email';
  }

  static String? mainlandMobile(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Required';
    return RegExp(r'^1[3-9][0-9]{9}$').hasMatch(text)
        ? null
        : 'Invalid CN mobile';
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.trim().isEmpty) return 'Required';
    return text.runes.length >= 8 ? null : 'At least 8 characters';
  }
}
