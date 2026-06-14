import '../../core/constants/app_constants.dart';

/// Prevents rapid login spam attempts with cooldown and lockout.
class LoginRateLimiter {
  LoginRateLimiter({
    this.maxAttempts = AppConstants.maxLoginAttempts,
    this.lockoutDuration = const Duration(
      seconds: AppConstants.loginLockoutSeconds,
    ),
    this.cooldownDuration = const Duration(
      seconds: 2,
    ),
  });

  final int maxAttempts;
  final Duration lockoutDuration;
  final Duration cooldownDuration;

  int _failedAttempts = 0;
  DateTime? _lockedUntil;
  DateTime? _lastAttemptAt;

  bool get isLocked =>
      _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!);

  Duration? get remainingLockout {
    if (!isLocked || _lockedUntil == null) return null;
    return _lockedUntil!.difference(DateTime.now());
  }

  bool canAttempt() {
    if (isLocked) return false;
    if (_lastAttemptAt != null) {
      final elapsed = DateTime.now().difference(_lastAttemptAt!);
      if (elapsed < cooldownDuration) return false;
    }
    return true;
  }

  void recordFailedAttempt() {
    _lastAttemptAt = DateTime.now();
    _failedAttempts++;
    if (_failedAttempts >= maxAttempts) {
      _lockedUntil = DateTime.now().add(lockoutDuration);
      _failedAttempts = 0;
    }
  }

  void recordServerRateLimit() {
    _lockedUntil = DateTime.now().add(const Duration(minutes: 2));
    _lastAttemptAt = DateTime.now();
  }

  void recordSuccess() {
    _failedAttempts = 0;
    _lockedUntil = null;
    _lastAttemptAt = null;
  }

  void reset() {
    _failedAttempts = 0;
    _lockedUntil = null;
    _lastAttemptAt = null;
  }
}
