class AppConstants {
  AppConstants._();

  static const String appName = 'Smart Notes';

  // Auth
  static const int passwordMinLength = 8;
  static const int passwordMaxLength = 64;
  static const int loginCooldownSeconds = 3;
  static const int maxLoginAttempts = 5;
  static const int loginLockoutSeconds = 60;

  // Notes
  static const int noteTitleMinLength = 3;
  static const int noteTitleMaxLength = 100;
  static const int noteContentMinLength = 1;
  static const int noteContentMaxLength = 5000;

  // Profile
  static const int fullNameMinLength = 3;
  static const int fullNameMaxLength = 50;
  static const int profileImageMaxBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png'];

  // Supabase tables and buckets
  static const String profilesTable = 'profiles';
  static const String notesTable = 'notes';
  static const String profilePhotosBucket = 'profile-photos';

  // SharedPreferences keys
  static const String themeModeKey = 'theme_mode';
}
