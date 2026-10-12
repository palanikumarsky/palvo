import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/utils/setup_code_formatter.dart';

class Validators {
  Validators._(); // no instances

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Generic "can't be empty" check.
  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter your name';
    if (value.trim().length < 2) return 'Name is too short';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.pleaseEnterEmail;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return AppConstants.enterValidEmail;
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Use letters and at least one number';
    }
    return null;
  }

  /// For sign-in: only checks it's not empty (don't enforce rules on login).
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    return null;
  }

  /// Setup / invite code, XXXX-XXXX-XXXX. Dashes are display-only and
  /// not counted towards [length].
  static String? setupCode(
    String? value, {
    int length = SetupCodeFormatter.length,
  }) {
    if (value == null || value.trim().isEmpty) return 'Enter your setup code';
    final raw = value.replaceAll('-', '').trim();
    if (raw.length != length) return 'Code must be $length characters';
    return null;
  }

  static String? spaceName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.pleaseEnterSpaceName;
    }
    if (value.trim().length < 2) return AppConstants.spaceNameTooShort;
    return null;
  }

  /// Optional email domain, without the `@`.
  static String? emailDomain(String? value) {
    final domain = value?.trim() ?? '';
    if (domain.isEmpty) return null;
    if (!RegExp(
      r'^[a-z0-9-]+(\.[a-z0-9-]+)+$',
      caseSensitive: false,
    ).hasMatch(domain)) {
      return AppConstants.enterValidDomain;
    }
    return null;
  }

  /// Confirm password: pass in the original password's controller text.
  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) return 'Confirm your password';
      if (value != original()) return 'Passwords do not match';
      return null;
    };
  }
}
