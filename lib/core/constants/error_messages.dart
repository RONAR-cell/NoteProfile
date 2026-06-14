class ErrorMessages {
  ErrorMessages._();

  static const String generic = 'Something went wrong.';
  static const String loginFailed = 'Login failed. Please try again.';
  static const String registrationFailed = 'Registration failed. Please try again.';
  static const String logoutFailed = 'Unable to sign out. Please try again.';
  static const String saveNoteFailed = 'Unable to save note.';
  static const String deleteNoteFailed = 'Unable to delete note.';
  static const String loadNotesFailed = 'Unable to load notes.';
  static const String profileUpdateFailed = 'Profile update failed.';
  static const String imageUploadFailed = 'Unable to upload profile picture.';
  static const String tooManyLoginAttempts =
      'Too many login attempts. Please wait and try again.';
  static const String authRateLimited =
      'Too many sign-up attempts. Please wait a few minutes, then try again.';
  static const String registrationCooldown =
      'Please wait a moment before trying to register again.';
  static const String notificationPermissionDenied =
      'Notification permission is required for reminders.';
}
