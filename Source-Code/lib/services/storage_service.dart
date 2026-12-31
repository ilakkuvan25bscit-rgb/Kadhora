import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/reading_progress.dart';
import '../models/story_quiz.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  String loadLanguageCode() {
    return _prefs.getString(AppConstants.keyLanguageCode) ?? 'en';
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
    if (raw == null) return AppConstants.defaultFontScale;
    return raw.clamp(AppConstants.minFontScale, AppConstants.maxFontScale);
  }

  Future<void> saveFontScale(double scale) async {
    await _prefs.setDouble(
      AppConstants.keyFontScale,
      scale.clamp(AppConstants.minFontScale, AppConstants.maxFontScale),
    );
  }

  Set<String> loadBookmarks() {
    return (_prefs.getStringList(AppConstants.keyBookmarks) ?? const []).toSet();
  }

  Future<void> saveBookmarks(Set<String> ids) async {
    await _prefs.setStringList(AppConstants.keyBookmarks, ids.toList());
  }

  Set<String> loadCompletedStories() {
    return (_prefs.getStringList(AppConstants.keyCompletedStories) ?? const [])
        .toSet();
  }

  Future<void> saveCompletedStories(Set<String> ids) async {
    await _prefs.setStringList(AppConstants.keyCompletedStories, ids.toList());
  }

  List<String> loadRecentStories() {
    return List<String>.from(
      _prefs.getStringList(AppConstants.keyRecentStories) ?? const [],
    );
  }

  Future<void> saveRecentStories(List<String> ids) async {
    await _prefs.setStringList(AppConstants.keyRecentStories, ids);
  }

  Map<String, ReadingProgress> loadReadingProgress() {
    final raw = _prefs.getString(AppConstants.keyReadingProgress);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, ReadingProgress>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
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
      encoded[key] = value.toJson();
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
        if (value is Map<String, dynamic>) {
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
      encoded[key] = value.toJson();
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

  Future<void> clearReadingData() async {
    await _prefs.remove(AppConstants.keyBookmarks);
    await _prefs.remove(AppConstants.keyCompletedStories);
    await _prefs.remove(AppConstants.keyReadingProgress);
    await _prefs.remove(AppConstants.keyRecentStories);
    await _prefs.remove(AppConstants.keyQuizResults);
  }
}
