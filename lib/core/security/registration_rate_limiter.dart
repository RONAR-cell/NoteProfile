/// Prevents hammering Supabase /auth/v1/signup (IP + email-send rate limits).
class RegistrationRateLimiter {
  RegistrationRateLimiter({
    this.minInterval = const Duration(seconds: 15),
    this.serverRateLimitLockout = const Duration(minutes: 5),
  });

  final Duration minInterval;
  final Duration serverRateLimitLockout;

  DateTime? _lastAttemptAt;
  DateTime? _blockedUntil;

  bool get isBlocked =>
      _blockedUntil != null && DateTime.now().isBefore(_blockedUntil!);

  Duration? get remainingBlock {
    if (!isBlocked || _blockedUntil == null) return null;
    final remaining = _blockedUntil!.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool canAttempt() {
    if (isBlocked) return false;
    if (_lastAttemptAt == null) return true;
    return DateTime.now().difference(_lastAttemptAt!) >= minInterval;
  }

  Duration? get remainingCooldown {
    if (_lastAttemptAt == null || isBlocked) return null;
    final elapsed = DateTime.now().difference(_lastAttemptAt!);
    if (elapsed >= minInterval) return null;
    return minInterval - elapsed;
  }

  void recordAttempt() {
    _lastAttemptAt = DateTime.now();
  }

  void recordServerRateLimit() {
    final until = DateTime.now().add(serverRateLimitLockout);
    if (_blockedUntil == null || until.isAfter(_blockedUntil!)) {
      _blockedUntil = until;
    }
    _lastAttemptAt = DateTime.now();
  }

  void reset() {
    _lastAttemptAt = null;
    _blockedUntil = null;
  }
}
