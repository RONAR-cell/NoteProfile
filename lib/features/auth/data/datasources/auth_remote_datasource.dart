import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/error_messages.dart';
import '../../../../core/sanitizers/input_sanitizer.dart';
import '../../../../core/validators/auth_validators.dart';
import '../../domain/entities/user_entity.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._supabase);

  final supabase.SupabaseClient _supabase;

  Stream<UserEntity?> get authStateChanges async* {
    yield currentUser;
    await for (final event in _supabase.auth.onAuthStateChange) {
      yield _mapUser(event.session?.user);
    }
  }

  UserEntity? get currentUser => _mapUser(_supabase.auth.currentUser);

  Future<UserEntity> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final sanitizedEmail = InputSanitizer.sanitizeEmail(email);
    final sanitizedName = InputSanitizer.sanitize(displayName);

    final validation = AuthValidators.validateRegisterForm(
      email: sanitizedEmail,
      password: password,
      confirmPassword: password,
    );
    if (!validation.isValid) {
      throw AuthDataSourceException(
        validation.error ?? ErrorMessages.registrationFailed,
      );
    }

    if (InputSanitizer.containsMaliciousPayload(displayName)) {
      throw AuthDataSourceException(ErrorMessages.registrationFailed);
    }

    late final supabase.AuthResponse response;
    try {
      response = await _supabase.auth.signUp(
        email: sanitizedEmail,
        password: password,
        data: {'full_name': sanitizedName},
      );
    } on supabase.AuthException catch (error) {
      throw AuthDataSourceException(
        _mapSupabaseAuthError(error, ErrorMessages.registrationFailed),
        isRateLimited: _isRateLimited(error),
      );
    }

    final user = response.user;
    if (user == null) {
      throw AuthDataSourceException(ErrorMessages.registrationFailed);
    }

    if (response.session != null) {
      try {
        final now = DateTime.now().toUtc().toIso8601String();
        await _supabase.from(AppConstants.profilesTable).upsert({
          'id': user.id,
          'full_name': sanitizedName,
          'email': sanitizedEmail,
          'photo_url': null,
          'created_at': now,
          'updated_at': now,
        });
      } catch (_) {
        // Profile trigger may already have created the row.
      }
      return _mapUser(user)!;
    }

    // Account created; email confirmation may be required before sign-in.
    throw AuthDataSourceException(
      AuthDataSourceException.emailConfirmationRequired,
    );
  }

  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final sanitizedEmail = InputSanitizer.sanitizeEmail(email);

    final validation = AuthValidators.validateLoginForm(
      email: sanitizedEmail,
      password: password,
    );
    if (!validation.isValid) {
      throw AuthDataSourceException(
        validation.error ?? ErrorMessages.loginFailed,
      );
    }

    late final supabase.AuthResponse response;
    try {
      response = await _supabase.auth.signInWithPassword(
        email: sanitizedEmail,
        password: password,
      );
    } on supabase.AuthException catch (error) {
      throw AuthDataSourceException(
        _mapSupabaseAuthError(error, ErrorMessages.loginFailed),
        isRateLimited: _isRateLimited(error),
      );
    }
    final user = response.user;
    if (user == null) {
      throw AuthDataSourceException(ErrorMessages.loginFailed);
    }
    return _mapUser(user)!;
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  UserEntity? _mapUser(supabase.User? user) {
    if (user == null) return null;
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    return UserEntity(
      uid: user.id,
      email: user.email ?? '',
      displayName: metadata['full_name'] as String?,
      photoUrl: metadata['photo_url'] as String?,
      emailVerified: user.emailConfirmedAt != null,
    );
  }

  bool _isRateLimited(supabase.AuthException error) {
    final code = error.code?.toLowerCase() ?? '';
    final status = error.statusCode ?? '';
    final message = error.message.toLowerCase();
    return status == '429' ||
        code == 'over_request_rate_limit' ||
        code == 'over_email_send_rate_limit' ||
        code == 'over_sms_send_rate_limit' ||
        message.contains('rate limit');
  }

  String _mapSupabaseAuthError(
    supabase.AuthException error,
    String fallback,
  ) {
    if (_isRateLimited(error)) {
      return ErrorMessages.authRateLimited;
    }

    final code = error.code?.toLowerCase() ?? '';
    final message = error.message.trim();
    final normalized = message.toLowerCase();

    if (code == 'weak_password' || normalized.contains('weak password')) {
      return 'Password is too weak. Use at least 8 characters with uppercase, lowercase, a number, and a special character.';
    }
    if (code == 'email_address_invalid' ||
        normalized.contains('invalid email')) {
      return 'Enter a valid email address.';
    }
    if (code == 'signup_disabled') {
      return 'Registration is currently disabled. Please try again later.';
    }
    if (normalized.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (normalized.contains('invalid login credentials')) {
      return 'Invalid email or password. If you just signed up, confirm your email first.';
    }
    if (code == 'user_already_exists' ||
        normalized.contains('user already registered') ||
        normalized.contains('already registered') ||
        normalized.contains('already been registered')) {
      return 'An account with this email already exists. Sign in instead.';
    }
    if (message.isNotEmpty && !normalized.contains('statuscode')) {
      return message;
    }
    return fallback;
  }
}

class AuthDataSourceException implements Exception {
  AuthDataSourceException(this.message, {this.isRateLimited = false});

  static const emailConfirmationRequired =
      'Account created. Check your email to confirm, then sign in.';

  final String message;
  final bool isRateLimited;

  bool get isEmailConfirmationRequired =>
      message == emailConfirmationRequired;
}
