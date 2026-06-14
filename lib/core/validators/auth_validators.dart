import '../constants/app_constants.dart';
import 'validation_result.dart';

class AuthValidators {
  AuthValidators._();

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static ValidationResult validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return const ValidationResult(isValid: false, error: 'Email is required');
    }
    final email = normalizeEmail(trimmed);
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) {
      return const ValidationResult(
        isValid: false,
        error: 'Enter a valid email address',
      );
    }
    return const ValidationResult(isValid: true);
  }

  static PasswordRequirements checkPasswordRequirements(String password) {
    return PasswordRequirements(
      hasMinLength: password.length >= AppConstants.passwordMinLength,
      hasMaxLength: password.length <= AppConstants.passwordMaxLength,
      hasUppercase: RegExp(r'[A-Z]').hasMatch(password),
      hasLowercase: RegExp(r'[a-z]').hasMatch(password),
      hasNumber: RegExp(r'[0-9]').hasMatch(password),
      hasSpecialChar: RegExp(r'[!@#$%^&*(),.?":{}|<>_\-\[\]\\;/+=`~]').hasMatch(password),
    );
  }

  static ValidationResult validatePassword(String password) {
    if (password.isEmpty) {
      return const ValidationResult(isValid: false, error: 'Password is required');
    }
    final reqs = checkPasswordRequirements(password);
    if (!reqs.isAllMet) {
      return const ValidationResult(
        isValid: false,
        error: 'Password does not meet all requirements',
      );
    }
    return const ValidationResult(isValid: true);
  }

  static ValidationResult validateConfirmPassword(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword.isEmpty) {
      return const ValidationResult(
        isValid: false,
        error: 'Please confirm your password',
      );
    }
    if (password != confirmPassword) {
      return const ValidationResult(
        isValid: false,
        error: 'Passwords do not match',
      );
    }
    return const ValidationResult(isValid: true);
  }

  static ValidationResult validateLoginForm({
    required String email,
    required String password,
  }) {
    final emailResult = validateEmail(email);
    if (!emailResult.isValid) return emailResult;
    if (password.isEmpty) {
      return const ValidationResult(isValid: false, error: 'Password is required');
    }
    return const ValidationResult(isValid: true);
  }

  static ValidationResult validateRegisterForm({
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final emailResult = validateEmail(email);
    if (!emailResult.isValid) return emailResult;
    final passwordResult = validatePassword(password);
    if (!passwordResult.isValid) return passwordResult;
    return validateConfirmPassword(password, confirmPassword);
  }
}

class PasswordRequirements {
  const PasswordRequirements({
    required this.hasMinLength,
    required this.hasMaxLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasNumber,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasMaxLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasSpecialChar;

  bool get isAllMet =>
      hasMinLength &&
      hasMaxLength &&
      hasUppercase &&
      hasLowercase &&
      hasNumber &&
      hasSpecialChar;
}
