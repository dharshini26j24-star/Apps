/// Individual password policy rule evaluation for live UI feedback.
class PasswordValidationResult {
  const PasswordValidationResult({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasNumber,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasSpecialChar;

  bool get isValid =>
      hasMinLength &&
      hasUppercase &&
      hasLowercase &&
      hasNumber &&
      hasSpecialChar;
}

/// Validation helpers for registration, login, and password reset forms.
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _upperRegex = RegExp(r'[A-Z]');
  static final RegExp _lowerRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _specialRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\]');

  static String? validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Full name is required';
    if (text.length < 2) return 'Enter at least 2 characters';
    return null;
  }

  static String? validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email address is required';
    if (!_emailRegex.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static PasswordValidationResult evaluatePassword(String value) {
    return PasswordValidationResult(
      hasMinLength: value.length >= 8,
      hasUppercase: _upperRegex.hasMatch(value),
      hasLowercase: _lowerRegex.hasMatch(value),
      hasNumber: _digitRegex.hasMatch(value),
      hasSpecialChar: _specialRegex.hasMatch(value),
    );
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    final result = evaluatePassword(text);
    if (!result.hasMinLength) return 'Password must be at least 8 characters';
    if (!result.hasUppercase) return 'Include at least one uppercase letter';
    if (!result.hasLowercase) return 'Include at least one lowercase letter';
    if (!result.hasNumber) return 'Include at least one number';
    if (!result.hasSpecialChar) {
      return 'Include at least one special character (e.g. @, #, !)';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please confirm your password';
    if (text != password) return 'Passwords do not match';
    return null;
  }
}
