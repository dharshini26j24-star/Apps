/// Centralized input validation and sanitization utilities for LICENSIA forms,
/// admin records, personal notes, and Firebase Storage paths.
abstract final class LicensiaValidators {
  static final RegExp _emailRegex =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');
  static final RegExp _safeFileNameRegex = RegExp(r'^[A-Za-z0-9._\-]{1,120}$');
  static final RegExp _scriptTagRegex =
      RegExp(r'<\s*/?\s*script[^>]*>', caseSensitive: false);

  /// Strips script tags and trims excess whitespace safely.
  static String sanitizeText(String raw) {
    return raw
        .replaceAll(_scriptTagRegex, '')
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
        .trim();
  }

  static String? validateEmail(String? value) {
    final clean = (value ?? '').trim();
    if (clean.isEmpty) return 'Email address is required.';
    if (!_emailRegex.hasMatch(clean)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validateStrongPassword(String? value) {
    final raw = value ?? '';
    if (raw.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'[A-Z]').hasMatch(raw)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[a-z]').hasMatch(raw)) {
      return 'Include at least one lowercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(raw)) {
      return 'Include at least one number.';
    }
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(raw)) {
      return 'Include at least one special character.';
    }
    return null;
  }

  static String? validateBoundedText(
    String? value, {
    required String fieldName,
    int minLength = 1,
    int maxLength = 200,
  }) {
    final clean = sanitizeText(value ?? '');
    if (clean.length < minLength) {
      return '$fieldName must be at least $minLength character${minLength == 1 ? '' : 's'}.';
    }
    if (clean.length > maxLength) {
      return '$fieldName must be at most $maxLength characters.';
    }
    return null;
  }

  /// Validates a Firebase Storage filename, blocking path traversal (`..`, `/`, `\`).
  static String? validateStorageFileName(String fileName) {
    final clean = fileName.trim();
    if (clean.isEmpty ||
        clean.contains('..') ||
        clean.contains('/') ||
        clean.contains('\\') ||
        !_safeFileNameRegex.hasMatch(clean)) {
      return 'Invalid filename: avoid path separators or special characters.';
    }
    return null;
  }
}
