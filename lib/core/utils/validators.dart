class Validators {
  const Validators._();

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email is required';
    }
    final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    return isValid ? null : 'Enter a valid email';
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < 8) {
      return 'Use at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(text) || !RegExp(r'\d').hasMatch(text)) {
      return 'Use an uppercase letter and a number';
    }
    return null;
  }

  static String? required(String label, String? value) {
    if ((value ?? '').trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }
}
