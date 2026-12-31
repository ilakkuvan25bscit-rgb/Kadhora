import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../data/stories_data.dart';
import '../models/reading_progress.dart';
import '../models/story_quiz.dart';

/// Immutable summary of locally persisted offline reader state.
class OfflineSnapshotSummary {
  const OfflineSnapshotSummary({
    required this.schemaVersion,
    required this.bookmarkCount,
    required this.completedCount,
    required this.progressCount,
    required this.quizCount,
    required this.recentCount,
    required this.lastSyncedAt,
  });

  final int schemaVersion;
  final int bookmarkCount;
  final int completedCount;
  final int progressCount;
  final int quizCount;
  final int recentCount;
  final DateTime? lastSyncedAt;
}

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static final Set<String> _validStoryIds =
      StoriesData.all.map((s) => s.id).toSet();

  /// Initializes or upgrades the local storage schema safely without losing
  /// valid reader data.
  Future<void> ensureSchema() async {
    final current = _prefs.getInt(AppConstants.keyStorageSchemaVersion) ?? 0;
    if (current < AppConstants.storageSchemaVersion) {
      await _prefs.setInt(
        AppConstants.keyStorageSchemaVersion,
        AppConstants.storageSchemaVersion,
      );
    }
  }

  int get schemaVersion =>
      _prefs.getInt(AppConstants.keyStorageSchemaVersion) ??
      AppConstants.storageSchemaVersion;

  Set<String> _sanitizeIds(Iterable<String> raw) {
    return raw.where(_validStoryIds.contains).toSet();
  }

  String loadLanguageCode() {
    const supported = {'en', 'ta', 'hi', 'te', 'kn', 'ml', 'bn', 'mr'};
    final code = _prefs.getString(AppConstants.keyLanguageCode) ?? 'en';
    return supported.contains(code) ? code : 'en';
  }

  Future<void> saveLanguageCode(String code) async {
    await _prefs.setString(AppConstants.keyLanguageCode, code);
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(AppConstants.keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(AppConstants.keyThemeMode, value);
  }

  double loadFontScale() {
    final raw = _prefs.getDouble(AppConstants.keyFontScale);
    if (raw == null || raw.isNaN || raw.isInfinite) {
      return AppConstants.defaultFontScale;
    }
    return raw.clamp(AppConstants.minFontScale, AppConstants.maxFontScale);
  }

  Future<void> saveFontScale(double scale) async {
    await _prefs.setDouble(
      AppConstants.keyFontScale,
      scale.clamp(AppConstants.minFontScale, AppConstants.maxFontScale),
    );
  }

  Set<String> loadBookmarks() {
    return _sanitizeIds(_prefs.getStringList(AppConstants.keyBookmarks) ?? const []);
  }

  Future<void> saveBookmarks(Set<String> ids) async {
    await _prefs.setStringList(
      AppConstants.keyBookmarks,
      _sanitizeIds(ids).toList(),
    );
  }

  Set<String> loadCompletedStories() {
    return _sanitizeIds(
      _prefs.getStringList(AppConstants.keyCompletedStories) ?? const [],
    );
  }

  Future<void> saveCompletedStories(Set<String> ids) async {
    await _prefs.setStringList(
      AppConstants.keyCompletedStories,
      _sanitizeIds(ids).toList(),
    );
  }

  List<String> loadRecentStories() {
    final seen = <String>{};
    final result = <String>[];
    for (final id in _prefs.getStringList(AppConstants.keyRecentStories) ?? const []) {
      if (_validStoryIds.contains(id) && seen.add(id)) {
        result.add(id);
      }
    }
    return result;
  }

  Future<void> saveRecentStories(List<String> ids) async {
    final seen = <String>{};
    final cleaned = <String>[];
    for (final id in ids) {
      if (_validStoryIds.contains(id) && seen.add(id)) {
        cleaned.add(id);
      }
    }
    await _prefs.setStringList(AppConstants.keyRecentStories, cleaned);
  }

  Map<String, ReadingProgress> loadReadingProgress() {
    final raw = _prefs.getString(AppConstants.keyReadingProgress);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, ReadingProgress>{};
      decoded.forEach((key, value) {
        if (_validStoryIds.contains(key) && value is Map<String, dynamic>) {
          result[key] = ReadingProgress.fromJson(value);
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveReadingProgress(Map<String, ReadingProgress> map) async {
    final encoded = <String, dynamic>{};
    map.forEach((key, value) {
      if (_validStoryIds.contains(key)) {
        encoded[key] = value.toJson();
      }
    });
    await _prefs.setString(AppConstants.keyReadingProgress, jsonEncode(encoded));
  }

  Map<String, QuizResult> loadQuizResults() {
    final raw = _prefs.getString(AppConstants.keyQuizResults);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, QuizResult>{};
      decoded.forEach((key, value) {
        if (_validStoryIds.contains(key) && value is Map<String, dynamic>) {
          result[key] = QuizResult.fromJson(value);
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveQuizResults(Map<String, QuizResult> map) async {
    final encoded = <String, dynamic>{};
    map.forEach((key, value) {
      if (_validStoryIds.contains(key)) {
        encoded[key] = value.toJson();
      }
    });
    await _prefs.setString(AppConstants.keyQuizResults, jsonEncode(encoded));
  }

  DateTime? loadLastSyncedAt() {
    final raw = _prefs.getString(AppConstants.keyLastSyncedAt);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveLastSyncedAt(DateTime timestamp) async {
    await _prefs.setString(
      AppConstants.keyLastSyncedAt,
      timestamp.toIso8601String(),
    );
  }

  OfflineSnapshotSummary createSnapshotSummary() {
    return OfflineSnapshotSummary(
      schemaVersion: schemaVersion,
      bookmarkCount: loadBookmarks().length,
      completedCount: loadCompletedStories().length,
      progressCount: loadReadingProgress().length,
      quizCount: loadQuizResults().length,
      recentCount: loadRecentStories().length,
      lastSyncedAt: loadLastSyncedAt(),
    );
  }

  /// Exports non-sensitive local reader progress and preferences as JSON.
  String exportBackupJson() {
    final progressJson = <String, dynamic>{};
    loadReadingProgress().forEach((k, v) => progressJson[k] = v.toJson());
    final quizJson = <String, dynamic>{};
    loadQuizResults().forEach((k, v) => quizJson[k] = v.toJson());

    return jsonEncode({
      'app': AppConstants.applicationId,
      'schemaVersion': schemaVersion,
      'languageCode': loadLanguageCode(),
      'fontScale': loadFontScale(),
      'bookmarks': loadBookmarks().toList(),
      'completedStories': loadCompletedStories().toList(),
      'recentStories': loadRecentStories(),
      'readingProgress': progressJson,
      'quizResults': quizJson,
      'lastSyncedAt': loadLastSyncedAt()?.toIso8601String(),
    });
  }

  Future<void> clearReadingData() async {
    await _prefs.remove(AppConstants.keyBookmarks);
    await _prefs.remove(AppConstants.keyCompletedStories);
    await _prefs.remove(AppConstants.keyReadingProgress);
    await _prefs.remove(AppConstants.keyRecentStories);
    await _prefs.remove(AppConstants.keyQuizResults);
  }
}
