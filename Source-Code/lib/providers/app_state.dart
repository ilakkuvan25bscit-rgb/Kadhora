import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../data/stories_data.dart';
import '../models/app_language.dart';
import '../models/auth_user.dart';
import '../models/reading_progress.dart';
import '../models/story.dart';
import '../models/story_quiz.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/sync_merge_service.dart';

class AppState extends ChangeNotifier {
  AppState({this._storage, this._auth}) {
    if (_storage != null) {
      _languageCode = _storage.loadLanguageCode();
      _themeMode = _storage.loadThemeMode();
      _fontScale = _storage.loadFontScale();
      _bookmarks = _storage.loadBookmarks();
      _completedIds = _storage.loadCompletedStories();
      _recentIds = _storage.loadRecentStories();
      _progressMap = _storage.loadReadingProgress();
      _quizResults = _storage.loadQuizResults();
      _lastSyncedAt = _storage.loadLastSyncedAt();
    }
    if (_auth != null) {
      _rememberSession = _auth.loadRememberSession();
      _currentUser = _auth.loadActiveSession();
    }
  }

  final StorageService? _storage;
  final AuthService? _auth;

  AuthUser? _currentUser;
  bool _rememberSession = true;
  bool _isAuthBusy = false;
  String? _authError;

  String _languageCode = 'en';
  ThemeMode _themeMode = ThemeMode.system;
  double _fontScale = AppConstants.defaultFontScale;
  Set<String> _bookmarks = {};
  Set<String> _completedIds = {};
  List<String> _recentIds = [];
  Map<String, ReadingProgress> _progressMap = {};
  Map<String, QuizResult> _quizResults = {};
  DateTime? _lastSyncedAt;
  bool _isSyncing = false;
  String? _lastSyncError;

  // Navigation & filter state
  int _selectedTabIndex = 0;
  String _searchQuery = '';
  StoryCategory? _selectedCategory;
  DiscoveryTheme? _selectedTheme;
  String _selectedRegion = 'all';
  String _filterLanguageCode = 'all';

  // Getters
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get rememberSession => _rememberSession;
  bool get isAuthBusy => _isAuthBusy;
  String? get authError => _authError;
  String get languageCode => _languageCode;
  AppLanguage get activeLanguage => AppLanguage.byCode(_languageCode);
  AppStrings get strings => AppStrings.of(_languageCode);
  ThemeMode get themeMode => _themeMode;
  double get fontScale => _fontScale;
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  Set<String> get completedIds => Set.unmodifiable(_completedIds);
  List<String> get recentIds => List.unmodifiable(_recentIds);
  int get selectedTabIndex => _selectedTabIndex;
  String get searchQuery => _searchQuery;
  StoryCategory? get selectedCategory => _selectedCategory;
  DiscoveryTheme? get selectedTheme => _selectedTheme;
  String get selectedRegion => _selectedRegion;
  String get filterLanguageCode => _filterLanguageCode;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != null ||
      _selectedTheme != null ||
      _selectedRegion != 'all' ||
      _filterLanguageCode != 'all';

  List<String> get availableRegions {
    final regions = allStories.map((s) => s.region).toSet().toList()..sort();
    return regions;
  }

  List<Story> get allStories => StoriesData.all;
  List<Story> get featuredStories => StoriesData.featured;

  List<Story> get bookmarkedStories =>
      allStories.where((s) => _bookmarks.contains(s.id)).toList(growable: false);

  List<Story> get completedStories =>
      allStories.where((s) => _completedIds.contains(s.id)).toList(growable: false);

  Story? get continueReadingStory {
    for (final id in _recentIds) {
      final story = StoriesData.findById(id);
      if (story != null) return story;
    }
    return featuredStories.isNotEmpty ? featuredStories.first : null;
  }

  List<Story> get filteredStories {
    final rawQuery = _searchQuery.trim().toLowerCase();
    final tokens = rawQuery
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList(growable: false);

    final scored = <(Story, int)>[];

    for (final story in allStories) {
      if (_selectedCategory != null && story.category != _selectedCategory) {
        continue;
      }
      if (_selectedTheme != null && !_selectedTheme!.matches(story)) {
        continue;
      }
      if (_selectedRegion != 'all' && story.region != _selectedRegion) {
        continue;
      }
      if (_filterLanguageCode != 'all' &&
          !story.supportsLanguage(_filterLanguageCode)) {
        continue;
      }

      if (tokens.isEmpty) {
        scored.add((story, 0));
        continue;
      }

      final titleLower = story.title.toLowerCase();
      final subtitleLower = story.subtitle.toLowerCase();
      final regionLower = story.region.toLowerCase();
      final stateLower = story.state.toLowerCase();
      final categoryLower = story.category.label.toLowerCase();
      final moralLower = story.moral.toLowerCase();
      final noteLower = story.culturalNote.toLowerCase();
      final tagsLower = story.tags.join(' ').toLowerCase();
      final langNames = {
        ...story.availableLanguageCodes,
        story.originLanguageCode,
        ...story.localizations.keys,
      }.map((c) {
        final l = AppLanguage.byCode(c);
        return '${l.name} ${l.nativeName} ${l.code}'.toLowerCase();
      }).join(' ');
      final localizedTitles = story.localizations.values
          .map((loc) => '${loc.title} ${loc.subtitle} ${loc.moral}'.toLowerCase())
          .join(' ');

      var totalScore = 0;
      var matchedAll = true;
      for (final token in tokens) {
        var tokenScore = 0;
        if (titleLower == token) {
          tokenScore += 100;
        } else if (titleLower.startsWith(token)) {
          tokenScore += 60;
        } else if (titleLower.contains(token)) {
          tokenScore += 40;
        }
        if (localizedTitles.contains(token)) tokenScore += 32;
        if (categoryLower.contains(token)) tokenScore += 22;
        if (stateLower.contains(token) || regionLower.contains(token)) {
          tokenScore += 20;
        }
        if (langNames.contains(token)) tokenScore += 18;
        if (tagsLower.contains(token)) tokenScore += 14;
        if (subtitleLower.contains(token)) tokenScore += 10;
        if (moralLower.contains(token)) tokenScore += 8;
        if (noteLower.contains(token)) tokenScore += 4;

        if (tokenScore == 0) {
          matchedAll = false;
          break;
        }
        totalScore += tokenScore;
      }

      if (matchedAll) {
        scored.add((story, totalScore));
      }
    }

    if (tokens.isNotEmpty) {
      scored.sort((a, b) => b.$2.compareTo(a.$2));
    }
    return scored.map((entry) => entry.$1).toList(growable: false);
  }

  bool isBookmarked(String storyId) => _bookmarks.contains(storyId);

  bool isCompleted(String storyId) => _completedIds.contains(storyId);

  QuizResult? quizResultFor(String storyId) => _quizResults[storyId];

  List<QuizResult> get quizHistory {
    final entries = _quizResults.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<QuizResult>.unmodifiable(entries);
  }

  int get quizzesCompletedCount => _quizResults.length;

  int get totalQuizBestScore =>
      _quizResults.values.fold<int>(0, (sum, r) => sum + r.bestScore);

  int get totalQuizQuestionsAttempted =>
      _quizResults.values.fold<int>(0, (sum, r) => sum + r.totalQuestions);

  double get overallQuizAccuracy {
    final totalQ = totalQuizQuestionsAttempted;
    if (totalQ <= 0) return 0.0;
    return (totalQuizBestScore / totalQ).clamp(0.0, 1.0);
  }

  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get isSyncing => _isSyncing;
  String? get lastSyncError => _lastSyncError;

  int get bundledIllustrationCount =>
      allStories.where((s) => s.imageAsset != null).length;

  Future<String?> updateProfile({
    required String newName,
    required String newEmail,
  }) async {
    final user = _currentUser;
    if (user == null) return 'Please sign in first.';
    try {
      if (_auth != null) {
        _currentUser = await _auth.updateProfile(
          currentUser: user,
          newName: newName,
          newEmail: newEmail,
        );
      } else {
        final nameErr = AuthService.validateName(newName);
        if (nameErr != null) throw AuthException(nameErr);
        final emailErr = AuthService.validateEmail(newEmail);
        if (emailErr != null) throw AuthException(emailErr);
        _currentUser = AuthUser(
          id: user.id,
          name: newName.trim(),
          email: newEmail.trim().toLowerCase(),
          createdAt: user.createdAt,
        );
      }
      notifyListeners();
      return null;
    } on AuthException catch (error) {
      return error.message;
    } catch (_) {
      return 'Could not update profile details. Please try again.';
    }
  }

  Future<String?> updateDisplayName(String newName) async {
    final user = _currentUser;
    if (user == null) return 'Please sign in first.';
    try {
      if (_auth != null) {
        _currentUser = await _auth.updateDisplayName(
          currentUser: user,
          newName: newName,
        );
      } else {
        final nameErr = AuthService.validateName(newName);
        if (nameErr != null) throw AuthException(nameErr);
        _currentUser = AuthUser(
          id: user.id,
          name: newName.trim(),
          email: user.email,
          createdAt: user.createdAt,
        );
      }
      notifyListeners();
      return null;
    } on AuthException catch (error) {
      return error.message;
    } catch (_) {
      return 'Could not update display name. Please try again.';
    }
  }

  Future<void> syncOfflineCache() async {
    if (_isSyncing) return;
    _isSyncing = true;
    _lastSyncError = null;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 240));
      final storage = _storage;
      if (storage != null) {
        final report = SyncMergeService.reconcileSnapshot(
          localBookmarks: _bookmarks,
          remoteBookmarks: storage.loadBookmarks(),
          localCompleted: _completedIds,
          remoteCompleted: storage.loadCompletedStories(),
          localProgress: _progressMap,
          remoteProgress: storage.loadReadingProgress(),
          localQuizzes: _quizResults,
          remoteQuizzes: storage.loadQuizResults(),
        );
        _bookmarks = report.mergedBookmarks;
        _completedIds = report.mergedCompleted;
        _progressMap = report.mergedProgress;
        _quizResults = report.mergedQuizzes;

        await storage.saveBookmarks(_bookmarks);
        await storage.saveCompletedStories(_completedIds);
        await storage.saveReadingProgress(_progressMap);
        await storage.saveQuizResults(_quizResults);
        _lastSyncedAt = DateTime.now();
        await storage.saveLastSyncedAt(_lastSyncedAt!);
      } else {
        _lastSyncedAt = DateTime.now();
      }
    } catch (_) {
      // Preserve in-memory user state completely on sync failures.
      _lastSyncError = 'Could not verify local cache. Your data remains safe.';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> recordQuizResult({
    required String storyId,
    required int score,
    required int totalQuestions,
  }) async {
    final existing = _quizResults[storyId];
    final best = existing == null
        ? score
        : (score > existing.bestScore ? score : existing.bestScore);
    final attempts = (existing?.attempts ?? 0) + 1;
    _quizResults[storyId] = QuizResult(
      storyId: storyId,
      bestScore: best,
      totalQuestions: totalQuestions,
      attempts: attempts,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage?.saveQuizResults(_quizResults);
  }

  double progressFor(String storyId) {
    if (_completedIds.contains(storyId)) return 1.0;
    return _progressMap[storyId]?.fraction ?? 0.0;
  }

  void setSelectedTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void browseByLanguage(String code) {
    _filterLanguageCode = code;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void browseByCategory(StoryCategory category) {
    _selectedCategory = category;
    _searchQuery = '';
    _filterLanguageCode = 'all';
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void openSearch([String query = '']) {
    _searchQuery = query;
    _selectedCategory = null;
    _filterLanguageCode = 'all';
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void setFilterLanguage(String code) {
    if (_filterLanguageCode == code) return;
    _filterLanguageCode = code;
    notifyListeners();
  }

  void setCategory(StoryCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setTheme(DiscoveryTheme? theme) {
    if (_selectedTheme == theme) return;
    _selectedTheme = theme;
    notifyListeners();
  }

  void setRegion(String region) {
    if (_selectedRegion == region) return;
    _selectedRegion = region;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedTheme = null;
    _selectedRegion = 'all';
    _filterLanguageCode = 'all';
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (_languageCode == code) return;
    _languageCode = code;
    notifyListeners();
    await _storage?.saveLanguageCode(code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage?.saveThemeMode(mode);
  }

  Future<void> setFontScale(double scale) async {
    final clamped =
        scale.clamp(AppConstants.minFontScale, AppConstants.maxFontScale);
    if ((_fontScale - clamped).abs() < 0.001) return;
    _fontScale = clamped;
    notifyListeners();
    await _storage?.saveFontScale(clamped);
  }

  Future<void> toggleBookmark(String storyId) async {
    if (_bookmarks.contains(storyId)) {
      _bookmarks.remove(storyId);
    } else {
      _bookmarks.add(storyId);
    }
    notifyListeners();
    await _storage?.saveBookmarks(_bookmarks);
  }

  Future<void> toggleCompleted(String storyId) async {
    if (_completedIds.contains(storyId)) {
      _completedIds.remove(storyId);
    } else {
      _completedIds.add(storyId);
      _progressMap[storyId] = ReadingProgress(
        storyId: storyId,
        fraction: 1.0,
        completed: true,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
    await _storage?.saveCompletedStories(_completedIds);
    await _storage?.saveReadingProgress(_progressMap);
  }

  Future<void> markOpened(String storyId) async {
    _recentIds.remove(storyId);
    _recentIds.insert(0, storyId);
    if (_recentIds.length > 10) {
      _recentIds = _recentIds.sublist(0, 10);
    }
    final existing = _progressMap[storyId];
    if (existing == null) {
      _progressMap[storyId] = ReadingProgress(
        storyId: storyId,
        fraction: 0.15,
        completed: _completedIds.contains(storyId),
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
    await _storage?.saveRecentStories(_recentIds);
    await _storage?.saveReadingProgress(_progressMap);
  }

  Future<void> updateReadingProgress(String storyId, double fraction) async {
    final clamped = fraction.clamp(0.0, 1.0);
    final existing = _progressMap[storyId];
    final previous = existing?.fraction ?? 0.0;
    if (clamped <= previous && clamped < 0.99) return;
    _progressMap[storyId] = ReadingProgress(
      storyId: storyId,
      fraction: clamped,
      completed: _completedIds.contains(storyId) || clamped >= 0.98,
      updatedAt: DateTime.now(),
    );
    if (clamped >= 0.98) {
      _completedIds.add(storyId);
    }
    notifyListeners();
    await _storage?.saveReadingProgress(_progressMap);
    await _storage?.saveCompletedStories(_completedIds);
  }

  void clearAuthError() {
    if (_authError == null) return;
    _authError = null;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    _isAuthBusy = true;
    _authError = null;
    _rememberSession = rememberSession;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (_auth != null) {
        _currentUser = await _auth.signIn(
          email: email,
          password: password,
          rememberSession: rememberSession,
        );
      } else {
        final emailErr = AuthService.validateEmail(email);
        if (emailErr != null) throw AuthException(emailErr);
        final passErr = AuthService.validatePassword(password);
        if (passErr != null) throw AuthException(passErr);
        _currentUser = AuthUser(
          id: 'usr_local',
          name: email.trim().split('@').first,
          email: email.trim().toLowerCase(),
          createdAt: DateTime.now(),
        );
      }
      _selectedTabIndex = 0;
      return true;
    } on AuthException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Unable to sign in right now. Please try again.';
      return false;
    } finally {
      _isAuthBusy = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    _isAuthBusy = true;
    _authError = null;
    _rememberSession = rememberSession;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 320));
      if (_auth != null) {
        _currentUser = await _auth.signUp(
          name: name,
          email: email,
          password: password,
          rememberSession: rememberSession,
        );
      } else {
        final nameErr = AuthService.validateName(name);
        if (nameErr != null) throw AuthException(nameErr);
        final emailErr = AuthService.validateEmail(email);
        if (emailErr != null) throw AuthException(emailErr);
        final passErr = AuthService.validatePassword(password);
        if (passErr != null) throw AuthException(passErr);
        _currentUser = AuthUser(
          id: 'usr_local',
          name: name.trim(),
          email: email.trim().toLowerCase(),
          createdAt: DateTime.now(),
        );
      }
      _selectedTabIndex = 0;
      return true;
    } on AuthException catch (error) {
      _authError = error.message;
      return false;
    } catch (_) {
      _authError = 'Unable to create account right now. Please try again.';
      return false;
    } finally {
      _isAuthBusy = false;
      notifyListeners();
    }
  }

  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _isAuthBusy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 240));
      if (_auth != null) {
        await _auth.resetPassword(email: email, newPassword: newPassword);
      } else {
        final emailErr = AuthService.validateEmail(email);
        if (emailErr != null) throw AuthException(emailErr);
        final passErr = AuthService.validatePassword(newPassword);
        if (passErr != null) throw AuthException(passErr);
      }
      return null;
    } on AuthException catch (error) {
      return error.message;
    } catch (_) {
      return 'Could not reset password. Please try again.';
    } finally {
      _isAuthBusy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _currentUser = null;
    _authError = null;
    _selectedTabIndex = 0;
    notifyListeners();
    await _auth?.signOut();
  }

  Future<void> resetReadingData() async {
    _bookmarks.clear();
    _completedIds.clear();
    _recentIds.clear();
    _progressMap.clear();
    _quizResults.clear();
    notifyListeners();
    await _storage?.clearReadingData();
  }
}
