abstract final class AppConstants {
  static const String appName = 'KADHORA';
  static const String appTagline = 'Indian Folk Stories & Cultural Heritage';
  static const String applicationId = 'com.kadhora.folkstories';
  static const String version = '1.0.0';

  // Local storage keys
  static const String keyLanguageCode = 'kadhora_language_code';
  static const String keyThemeMode = 'kadhora_theme_mode';
  static const String keyFontScale = 'kadhora_font_scale';
  static const String keyBookmarks = 'kadhora_bookmarks';
  static const String keyCompletedStories = 'kadhora_completed_stories';
  static const String keyReadingProgress = 'kadhora_reading_progress';
  static const String keyRecentStories = 'kadhora_recent_stories';
  static const String keyAuthUsers = 'kadhora_auth_users';
  static const String keyActiveUser = 'kadhora_active_user';
  static const String keyRememberSession = 'kadhora_remember_session';
  static const String keyQuizResults = 'kadhora_quiz_results';
  static const String keyLastSyncedAt = 'kadhora_last_synced_at';
  static const String keyStorageSchemaVersion = 'kadhora_storage_schema_version';
  static const int storageSchemaVersion = 1;

  // Reader typography bounds
  static const double minFontScale = 0.85;
  static const double maxFontScale = 1.45;
  static const double defaultFontScale = 1.0;
}
