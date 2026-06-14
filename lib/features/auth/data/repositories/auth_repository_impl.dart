import '../../../../core/constants/error_messages.dart';
import '../../../../core/security/login_rate_limiter.dart';
import '../../../../core/security/registration_rate_limiter.dart';
import '../../../../core/utils/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remote,
    this._loginRateLimiter,
    this._registrationRateLimiter,
  );

  final AuthRemoteDataSource _remote;
  final LoginRateLimiter _loginRateLimiter;
  final RegistrationRateLimiter _registrationRateLimiter;

  @override
  Stream<UserEntity?> get authStateChanges => _remote.authStateChanges;

  @override
  UserEntity? get currentUser => _remote.currentUser;

  @override
  Future<Result<UserEntity>> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!_registrationRateLimiter.canAttempt()) {
      final remaining = _registrationRateLimiter.remainingBlock ??
          _registrationRateLimiter.remainingCooldown;
      if (remaining != null) {
        final seconds = remaining.inSeconds.clamp(1, 9999);
        return ErrorResult(
          Failure(
            _registrationRateLimiter.isBlocked
                ? 'Too many sign-up attempts. Please wait ${seconds}s before trying again.'
                : 'Please wait ${seconds}s before trying to register again.',
          ),
        );
      }
      return const ErrorResult(Failure(ErrorMessages.registrationCooldown));
    }

    _registrationRateLimiter.recordAttempt();

    try {
      final user = await _remote.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      _registrationRateLimiter.reset();
      return Success(user);
    } on AuthDataSourceException catch (e) {
      if (e.isRateLimited) {
        _registrationRateLimiter.recordServerRateLimit();
      }
      return ErrorResult(Failure(e.message));
    } catch (_) {
      return const ErrorResult(Failure(ErrorMessages.registrationFailed));
    }
  }

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    if (!_loginRateLimiter.canAttempt()) {
      if (_loginRateLimiter.isLocked) {
        final remaining = _loginRateLimiter.remainingLockout;
        if (remaining != null) {
          return ErrorResult(
            Failure(
              'Too many login attempts. Please wait ${remaining.inSeconds}s.',
            ),
          );
        }
        return const ErrorResult(Failure(ErrorMessages.tooManyLoginAttempts));
      }
      return const ErrorResult(Failure(ErrorMessages.loginFailed));
    }

    try {
      final user = await _remote.login(email: email, password: password);
      _loginRateLimiter.recordSuccess();
      return Success(user);
    } on AuthDataSourceException catch (e) {
      if (e.isRateLimited) {
        _loginRateLimiter.recordServerRateLimit();
      } else {
        _loginRateLimiter.recordFailedAttempt();
      }
      return ErrorResult(Failure(e.message));
    } catch (_) {
      _loginRateLimiter.recordFailedAttempt();
      return const ErrorResult(Failure(ErrorMessages.loginFailed));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _remote.logout();
      _loginRateLimiter.reset();
      return const Success(null);
    } catch (_) {
      return const ErrorResult(Failure(ErrorMessages.logoutFailed));
    }
  }
}
