import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kadhora/app.dart';
import 'package:kadhora/core/app_strings.dart';
import 'package:kadhora/data/quiz_data.dart';
import 'package:kadhora/data/stories_data.dart';
import 'package:kadhora/models/app_language.dart';
import 'package:kadhora/models/reading_progress.dart';
import 'package:kadhora/models/story.dart';
import 'package:kadhora/models/story_collection.dart';
import 'package:kadhora/models/story_quiz.dart';
import 'package:kadhora/providers/app_state.dart';
import 'package:kadhora/routes/app_routes.dart';
import 'package:kadhora/services/auth_service.dart';
import 'package:kadhora/services/storage_service.dart';
import 'package:kadhora/services/sync_merge_service.dart';
import 'package:kadhora/theme/app_theme.dart';
import 'package:kadhora/widgets/pressable_scale.dart';

void main() {
  group('KADHORA catalog & languages', () {
    test('AppRoutes resolves valid routes and safely ignores unknown routes',
        () {
      final story = StoriesData.all.first;
      expect(
        AppRoutes.onGenerateRoute(
          RouteSettings(name: AppRoutes.storyReader, arguments: story),
        ),
        isNotNull,
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.collections),
        ),
        isNotNull,
      );
      expect(
        AppRoutes.onGenerateRoute(
          RouteSettings(name: AppRoutes.quiz, arguments: story),
        ),
        isNotNull,
      );
      expect(
        AppRoutes.onGenerateRoute(
          const RouteSettings(name: AppRoutes.storyReader),
        ),
        isNull,
      );
      expect(
        AppRoutes.onGenerateRoute(const RouteSettings(name: '/unknown')),
        isNull,
      );
    });

    test('all 6 collections partition 30 stories with unique covers and metadata',
        () {
      expect(StoryCollection.all.length, 6);
      final coverIds = StoryCollection.all.map((c) => c.coverStoryId).toSet();
      expect(coverIds.length, 6);

      final seenStoryIds = <String>{};
      for (final collection in StoryCollection.all) {
        expect(collection.description, isNotEmpty);
        expect(collection.region, isNotEmpty);
        expect(collection.era, isNotEmpty);
        expect(collection.stories, isNotEmpty);
        for (final story in collection.stories) {
          expect(
            seenStoryIds.add(story.id),
            isTrue,
            reason: 'Duplicate story ${story.id} across collections',
          );
        }
      }
      expect(seenStoryIds.length, 30);
    });

    testWidgets('Collections shelf navigates to filtered Explore stories',
        (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        KadhoraApp(state: state, showSplash: false, requireAuth: false),
      );
      final colHeader = find.text('Collections');
      await tester.scrollUntilVisible(
        colHeader,
        350,
        scrollable: find.byType(Scrollable).first,
      );
      expect(colHeader, findsOneWidget);
      state.browseByCategory(StoryCategory.tenaliRama);
      await tester.pumpAndSettle();
      expect(find.text('3 / 30'), findsOneWidget);
    });

    test('every one of the 30 stories passes full content integrity checks', () {
      expect(StoriesData.all.length, 30);
      final supportedCodes = AppLanguage.supported.map((l) => l.code).toSet();
      final titles = <String>{};
      for (final story in StoriesData.all) {
        expect(story.id, isNotEmpty);
        expect(titles.add(story.title), isTrue,
            reason: 'Duplicate title: ${story.title}');
        expect(story.subtitle, isNotEmpty);
        expect(story.region, isNotEmpty);
        expect(story.state, isNotEmpty);
        expect(story.moral, isNotEmpty);
        expect(story.culturalNote, isNotEmpty);
        expect(story.originEra, isNotEmpty);
        expect(story.readingTimeMinutes, greaterThan(0));
        expect(story.paragraphs.length, greaterThanOrEqualTo(3),
            reason: 'Expected rich narrative for ${story.id}');
        expect(story.tags, isNotEmpty);
        expect(supportedCodes.contains(story.originLanguageCode), isTrue,
            reason: 'Unsupported origin language on ${story.id}');
      }
    });

    test('contains exactly 30 unique Indian folk stories', () {
      expect(StoriesData.all.length, 30);
      final ids = StoriesData.all.map((s) => s.id).toSet();
      expect(ids.length, 30);
    });

    test('verifies all 8 languages have Unicode content and hero localization',
        () async {
      final hero = StoriesData.all.first;
      for (final lang in AppLanguage.supported) {
        final s = AppStrings.of(lang.code);
        expect(s.dailyFolkStory, isNotEmpty);
        expect(s.collections, isNotEmpty);
        expect(s.popularStories, isNotEmpty);
        expect(s.dailySpotlight, isNotEmpty);
        expect(s.recentlyAdded, isNotEmpty);
        expect(s.allRegions, isNotEmpty);
        expect(s.relatedStories, isNotEmpty);
        expect(s.availableOffline, isNotEmpty);
        expect(s.readingStatistics, isNotEmpty);
        expect(s.offlineSystem, isNotEmpty);
        expect(s.logOut, isNotEmpty);

        // Hero story has native localized title/moral for all 7 Indic languages
        if (lang.code != 'en') {
          expect(
            hero.localizations.containsKey(lang.code),
            isTrue,
            reason: 'Hero story missing ${lang.code} localization',
          );
          expect(hero.displayTitle(lang.code), isNot(hero.title));
        }
      }

      // Saved language preference persists across cold restarts
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state1 = AppState(storage: StorageService(prefs));
      await state1.setLanguage('ta');
      final state2 = AppState(storage: StorageService(prefs));
      expect(state2.languageCode, 'ta');
      expect(state2.activeLanguage.nativeName, 'தமிழ்');
    });

    test('supports exactly 8 languages with localized UI strings', () {
      expect(AppLanguage.supported.length, 8);
      for (final lang in AppLanguage.supported) {
        final strings = AppStrings.of(lang.code);
        expect(strings.navHome, isNotEmpty);
        expect(strings.navLibrary, isNotEmpty);
        expect(strings.navSaved, isNotEmpty);
        expect(strings.navSettings, isNotEmpty);
        expect(strings.moralTitle, isNotEmpty);
        expect(StoriesData.byLanguage(lang.code), isNotEmpty,
            reason: 'Expected stories for ${lang.code}');
      }
    });

    test('defines exact KADHORA visual design system palette tokens', () {
      expect(KadhoraColors.ivoryCanvas.toARGB32(), 0xFFFFF9ED);
      expect(KadhoraColors.parchment.toARGB32(), 0xFFF7EBD8);
      expect(KadhoraColors.marigoldGold.toARGB32(), 0xFFE8B437);
      expect(KadhoraColors.templeCrimson.toARGB32(), 0xFF8F3026);
      expect(KadhoraColors.terracottaOchre.toARGB32(), 0xFFB76B38);
      expect(KadhoraColors.inkEspresso.toARGB32(), 0xFF302820);
      expect(KadhoraColors.mutedTaupe.toARGB32(), 0xFF81766A);
      expect(KadhoraColors.cardWhite.toARGB32(), 0xFFFFFFFF);
      expect(KadhoraColors.borderParchment.toARGB32(), 0xFFE9DFCF);
    });

    test('all mapped story illustrations are unique and load from assets', () async {
      final mapped = StoriesData.all.where((s) => s.imageAsset != null).toList();
      expect(mapped.length, 13);
      final uniquePaths = mapped.map((s) => s.imageAsset!).toSet();
      expect(uniquePaths.length, mapped.length);
      for (final story in mapped) {
        final data = await rootBundle.load(story.imageAsset!);
        final bytes = data.buffer.asUint8List();
        expect(bytes.length, greaterThan(1024),
            reason: 'Expected valid image bytes for ${story.imageAsset}');
        expect(bytes.length, lessThan(250 * 1024),
            reason: 'Expected optimized asset <250KB for ${story.imageAsset}');
        // Valid JPEG magic header (FF D8)
        expect(bytes[0], 0xFF);
        expect(bytes[1], 0xD8);
      }
    });

    test('all 8 discovery themes and regional filters match real stories', () {
      expect(DiscoveryTheme.values.length, 8);
      final state = AppState();
      for (final dt in DiscoveryTheme.values) {
        state.setTheme(dt);
        expect(
          state.filteredStories,
          isNotEmpty,
          reason: 'Expected matching stories for theme ${dt.label}',
        );
      }
      state.clearFilters();
      expect(state.availableRegions, isNotEmpty);
      state.setRegion('South India');
      expect(state.filteredStories, isNotEmpty);
      expect(
        state.filteredStories.every((s) => s.region == 'South India'),
        isTrue,
      );
      state.clearFilters();
      expect(state.hasActiveFilters, isFalse);
      expect(state.filteredStories.length, 30);
    });

    test('relevance-ranked multi-token and native-script search works', () {
      final state = AppState();

      // Multi-token search
      state.setSearchQuery('rabbit lion');
      expect(state.filteredStories, isNotEmpty);
      expect(state.filteredStories.first.id, 'the-clever-rabbit');

      // Native-script Tamil search
      state.setSearchQuery('புண்யகோடி');
      expect(state.filteredStories.length, 1);
      expect(state.filteredStories.first.id, 'punyakoti-the-truthful-cow');

      // Native-script Hindi search
      state.setSearchQuery('बीरबल');
      expect(state.filteredStories, isNotEmpty);
      expect(
        state.filteredStories.any((s) => s.id == 'birbal-khichdi'),
        isTrue,
      );

      // Language name search
      state.setSearchQuery('Malayalam');
      expect(
        state.filteredStories.any((s) => s.id == 'mahabali-and-onam'),
        isTrue,
      );

      // Empty result and recovery
      state.setSearchQuery('zzzznonexistentterm');
      expect(state.filteredStories, isEmpty);
      state.clearFilters();
      expect(state.filteredStories.length, 30);
    });

    test('AppState filters, bookmarks, and tracks completion', () async {
      final state = AppState();
      expect(state.filteredStories.length, 30);

      state.setCategory(StoryCategory.tenaliRama);
      expect(state.filteredStories.length, 3);

      state.clearFilters();
      state.setFilterLanguage('ta');
      expect(state.filteredStories.isNotEmpty, isTrue);

      state.clearFilters();
      state.setSearchQuery('Punyakoti');
      expect(state.filteredStories.length, 1);
      expect(state.filteredStories.first.id, 'punyakoti-the-truthful-cow');

      await state.toggleBookmark('punyakoti-the-truthful-cow');
      expect(state.isBookmarked('punyakoti-the-truthful-cow'), isTrue);
      expect(state.bookmarkedStories.length, 1);

      await state.toggleCompleted('punyakoti-the-truthful-cow');
      expect(state.isCompleted('punyakoti-the-truthful-cow'), isTrue);
      expect(state.completedStories.length, 1);

      await state.resetReadingData();
      expect(state.bookmarkedStories, isEmpty);
      expect(state.completedStories, isEmpty);
    });
  });

  group('KADHORA authentication', () {
    test('signUp, signIn, resetPassword, rememberSession, and signOut work',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(prefs);

      // Initially no session
      expect(auth.loadActiveSession(), isNull);

      // Create account with rememberSession = true
      final created = await auth.signUp(
        name: 'Aarav Rao',
        email: 'aarav@kadhora.in',
        password: 'password123',
        rememberSession: true,
      );
      expect(created.email, 'aarav@kadhora.in');
      expect(auth.loadActiveSession()?.name, 'Aarav Rao');

      // Duplicate signup rejected
      await expectLater(
        () => auth.signUp(
          name: 'Aarav Again',
          email: 'aarav@kadhora.in',
          password: 'password123',
          rememberSession: true,
        ),
        throwsA(isA<AuthException>()),
      );

      // Wrong password rejected
      await expectLater(
        () => auth.signIn(
          email: 'aarav@kadhora.in',
          password: 'wrongpassword',
          rememberSession: true,
        ),
        throwsA(isA<AuthException>()),
      );

      // Reset password succeeds and new password works
      await auth.resetPassword(
        email: 'aarav@kadhora.in',
        newPassword: 'newpassword456',
      );
      final signedIn = await auth.signIn(
        email: 'aarav@kadhora.in',
        password: 'newpassword456',
        rememberSession: false,
      );
      expect(signedIn.email, 'aarav@kadhora.in');
      // Not remembered across cold restart
      expect(auth.loadActiveSession(), isNull);

      // Sign in remembered then signOut clears it
      await auth.signIn(
        email: 'aarav@kadhora.in',
        password: 'newpassword456',
        rememberSession: true,
      );
      expect(auth.loadActiveSession(), isNotNull);
      await auth.signOut();
      expect(auth.loadActiveSession(), isNull);
    });

    test('SyncMergeService resolves conflicts without losing local user data',
        () {
      final t1 = DateTime(2026, 12, 1);
      final t2 = DateTime(2026, 12, 2);

      final report = SyncMergeService.reconcileSnapshot(
        localBookmarks: {'the-clever-rabbit', 'invalid-id'},
        remoteBookmarks: {'the-clever-rabbit', 'birbal-khichdi'},
        localCompleted: {'the-clever-rabbit'},
        remoteCompleted: {'the-monkey-and-the-crocodile'},
        localProgress: {
          'the-clever-rabbit': ReadingProgress(
            storyId: 'the-clever-rabbit',
            fraction: 0.85,
            completed: false,
            updatedAt: t2,
          ),
        },
        remoteProgress: {
          'the-clever-rabbit': ReadingProgress(
            storyId: 'the-clever-rabbit',
            fraction: 0.30, // stale lower progress must not overwrite local
            completed: true, // completed flag must be preserved
            updatedAt: t1,
          ),
        },
        localQuizzes: {
          'the-clever-rabbit': QuizResult(
            storyId: 'the-clever-rabbit',
            bestScore: 3,
            totalQuestions: 3,
            attempts: 2,
            updatedAt: t1,
          ),
        },
        remoteQuizzes: {
          'the-clever-rabbit': QuizResult(
            storyId: 'the-clever-rabbit',
            bestScore: 1, // lower score must not overwrite local best
            totalQuestions: 3,
            attempts: 4, // higher attempt count preserved
            updatedAt: t2,
          ),
        },
      );

      expect(report.mergedBookmarks, {'the-clever-rabbit', 'birbal-khichdi'});
      expect(report.mergedCompleted, {
        'the-clever-rabbit',
        'the-monkey-and-the-crocodile',
      });
      expect(report.mergedProgress['the-clever-rabbit']?.completed, isTrue);
      expect(report.mergedProgress['the-clever-rabbit']?.fraction, 1.0);
      expect(report.mergedQuizzes['the-clever-rabbit']?.bestScore, 3);
      expect(report.mergedQuizzes['the-clever-rabbit']?.attempts, 4);
      expect(report.conflictsResolved, 2);
    });

    test('ReadingProgress and QuizResult safely clamp corrupted JSON values',
        () {
      final nanProgress = ReadingProgress.fromJson({
        'storyId': 'the-clever-rabbit',
        'fraction': double.nan,
        'completed': false,
        'updatedAt': 'bad-date',
      });
      expect(nanProgress.fraction, 0.0);

      final overProgress = ReadingProgress.fromJson({
        'storyId': 'the-clever-rabbit',
        'fraction': 4.5,
      });
      expect(overProgress.fraction, 1.0);

      final badQuiz = QuizResult.fromJson({
        'storyId': 'the-clever-rabbit',
        'bestScore': 99,
        'totalQuestions': 0,
        'attempts': -3,
      });
      expect(badQuiz.totalQuestions, 3);
      expect(badQuiz.bestScore, 3);
      expect(badQuiz.attempts, 1);
    });

    test('StorageService handles schema, corruption recovery, and snapshot backup',
        () async {
      SharedPreferences.setMockInitialValues({
        'kadhora_language_code': 'unsupported_lang',
        'kadhora_bookmarks': ['the-clever-rabbit', 'non-existent-story-id'],
        'kadhora_reading_progress': '{broken json',
        'kadhora_quiz_results': 'not-valid-json',
        'kadhora_recent_stories': [
          'the-clever-rabbit',
          'the-clever-rabbit',
          'stale-id',
        ],
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      await storage.ensureSchema();

      expect(storage.schemaVersion, 1);
      expect(storage.loadLanguageCode(), 'en');
      expect(storage.loadBookmarks(), {'the-clever-rabbit'});
      expect(storage.loadRecentStories(), ['the-clever-rabbit']);
      expect(storage.loadReadingProgress(), isEmpty);
      expect(storage.loadQuizResults(), isEmpty);

      final summary = storage.createSnapshotSummary();
      expect(summary.schemaVersion, 1);
      expect(summary.bookmarkCount, 1);
      expect(summary.recentCount, 1);

      final backup = storage.exportBackupJson();
      expect(backup, contains('com.kadhora.folkstories'));
      expect(backup, contains('the-clever-rabbit'));
    });

    test('Profile display name update and offline cache sync persist', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(prefs);
      final storage = StorageService(prefs);
      await auth.signUp(
        name: 'Kavya Nair',
        email: 'kavya@kadhora.in',
        password: 'password123',
        rememberSession: true,
      );

      final state = AppState(storage: storage, auth: auth);
      expect(state.currentUser?.name, 'Kavya Nair');
      expect(state.bundledIllustrationCount, 13);

      final err = await state.updateDisplayName('Kavya Menon');
      expect(err, isNull);
      expect(state.currentUser?.name, 'Kavya Menon');
      expect(auth.loadActiveSession()?.name, 'Kavya Menon');

      await state.syncOfflineCache();
      expect(state.lastSyncedAt, isNotNull);
      expect(storage.loadLastSyncedAt(), isNotNull);

      await state.recordQuizResult(
        storyId: 'the-clever-rabbit',
        score: 3,
        totalQuestions: 3,
      );
      expect(state.overallQuizAccuracy, 1.0);

      // Update both name & email and verify password still works after restart
      final profileErr = await state.updateProfile(
        newName: 'Kavya Sharma',
        newEmail: 'kavya.new@kadhora.in',
      );
      expect(profileErr, isNull);
      await state.setLanguage('ml');
      await state.setThemeMode(ThemeMode.dark);
      await state.setFontScale(1.2);
      await state.toggleBookmark('the-clever-rabbit');

      // Simulated cold restart
      final restarted = AppState(
        storage: StorageService(prefs),
        auth: AuthService(prefs),
      );
      expect(restarted.currentUser?.name, 'Kavya Sharma');
      expect(restarted.currentUser?.email, 'kavya.new@kadhora.in');
      expect(restarted.languageCode, 'ml');
      expect(restarted.themeMode, ThemeMode.dark);
      expect(restarted.fontScale, closeTo(1.2, 0.001));
      expect(restarted.isBookmarked('the-clever-rabbit'), isTrue);
      expect(restarted.quizResultFor('the-clever-rabbit')?.bestScore, 3);

      // Logout clears session across cold restart, login works with new email
      await restarted.signOut();
      final afterLogout = AppState(
        storage: StorageService(prefs),
        auth: AuthService(prefs),
      );
      expect(afterLogout.isAuthenticated, isFalse);
      final signedBackIn = await afterLogout.signIn(
        email: 'kavya.new@kadhora.in',
        password: 'password123',
        rememberSession: true,
      );
      expect(signedBackIn, isTrue);
    });
  });

  group('KADHORA widget tests', () {
    testWidgets('Splash routes unauthenticated users to Login screen',
        (tester) async {
      await tester.pumpWidget(const KadhoraApp(showSplash: true));
      await tester.pump(const Duration(milliseconds: 1200));

      expect(find.text('K'), findsOneWidget);
      expect(find.text('KADHORA'), findsOneWidget);
      expect(find.text('30 Folk Stories  ·  8 Languages'), findsOneWidget);
      expect(find.text('INDIAN FOLK STORIES & CULTURAL HERITAGE'), findsOneWidget);

      await tester.tap(find.text('KADHORA'));
      await tester.pumpAndSettle();
      expect(find.text('Sign In'), findsWidgets);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
    });

    testWidgets('Authenticated session skips login and goes straight to Home',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(prefs);
      await auth.signUp(
        name: 'Meera Iyer',
        email: 'meera@kadhora.in',
        password: 'password123',
        rememberSession: true,
      );
      final state = AppState(auth: auth);

      await tester.pumpWidget(KadhoraApp(state: state, showSplash: true));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.tap(find.text('KADHORA'));
      await tester.pumpAndSettle();

      expect(find.text('Stories'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('Home screen renders all editorial sections and navigates',
        (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        KadhoraApp(state: state, showSplash: false, requireAuth: false),
      );

      expect(find.text('KADHORA'), findsOneWidget);
      expect(find.text('Namaste, Storyteller'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      final homeScroll = find.byType(Scrollable).first;
      for (final section in [
        'Daily Folk Story',
        'Collections',
        'Popular Stories',
        'Daily Spotlight',
        'Recently Added',
      ]) {
        await tester.scrollUntilVisible(
          find.text(section),
          350,
          scrollable: homeScroll,
        );
        expect(find.text(section), findsOneWidget);
      }

      // Verify browsing a collection navigates to Stories tab filtered
      state.browseByCategory(StoryCategory.panchatantra);
      await tester.pumpAndSettle();
      expect(find.text('6 / 30'), findsOneWidget);
    });

    test('generates 3 valid quiz questions for all 30 stories', () {
      for (final story in StoriesData.all) {
        final questions = QuizData.forStory(story);
        expect(questions.length, 3);
        for (final q in questions) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
          expect(q.explanation, isNotEmpty);
        }
      }
    });

    test('AppState records quiz results and tracks best score', () async {
      final state = AppState();
      await state.recordQuizResult(
        storyId: 'the-clever-rabbit',
        score: 2,
        totalQuestions: 3,
      );
      expect(state.quizzesCompletedCount, 1);
      expect(state.quizResultFor('the-clever-rabbit')?.bestScore, 2);

      // Lower retry keeps best score
      await state.recordQuizResult(
        storyId: 'the-clever-rabbit',
        score: 1,
        totalQuestions: 3,
      );
      expect(state.quizResultFor('the-clever-rabbit')?.bestScore, 2);
      expect(state.quizResultFor('the-clever-rabbit')?.attempts, 2);
      expect(state.quizHistory.length, 1);
      expect(state.quizHistory.first.storyId, 'the-clever-rabbit');
    });

    testWidgets('QuizScreen validates answers, shows feedback, score, and retry',
        (tester) async {
      final story = StoriesData.all.first;
      final questions = QuizData.forStory(story);
      final state = AppState();

      await tester.pumpWidget(
        KadhoraApp(state: state, showSplash: false, requireAuth: false),
      );
      final readBtn = find.text('Read story').first;
      await tester.ensureVisible(readBtn);
      await tester.pumpAndSettle();
      await tester.tap(readBtn);
      await tester.pumpAndSettle();

      final quizBtn = find.text('Take story quiz (3 questions)');
      await tester.scrollUntilVisible(
        quizBtn,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(quizBtn);
      await tester.pumpAndSettle();

      // Answer all 3 correctly
      for (var i = 0; i < questions.length; i++) {
        expect(find.text('Question ${i + 1} of 3'), findsOneWidget);
        final correctText = questions[i].options[questions[i].correctIndex];
        await tester.tap(find.text(correctText));
        await tester.pumpAndSettle();
        expect(find.text('Correct!'), findsOneWidget);
        final nextLabel = i < 2 ? 'Next question' : 'See results';
        await tester.scrollUntilVisible(
          find.text(nextLabel),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(nextLabel));
        await tester.pumpAndSettle();
      }

      expect(find.text('Heritage Scholar'), findsOneWidget);
      expect(find.text('3 / 3'), findsWidgets);
      expect(find.text('Answer Review'), findsOneWidget);
      expect(state.quizResultFor(story.id)?.bestScore, 3);

      // Retry resets quiz to Question 1 and verify incorrect-answer feedback
      await tester.tap(find.text('Retry quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 3'), findsOneWidget);
      final wrongIdx = (questions[0].correctIndex + 1) % 4;
      await tester.tap(find.text(questions[0].options[wrongIdx]));
      await tester.pumpAndSettle();
      expect(find.text('Not quite right'), findsOneWidget);
    });

    testWidgets('App shell renders navigation and switches tabs', (tester) async {
      await tester.pumpWidget(
        const KadhoraApp(showSplash: false, requireAuth: false),
      );
      expect(find.text('KADHORA'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Stories'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.text('Stories'));
      await tester.pumpAndSettle();
      expect(find.text('30 / 30'), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('No bookmarked stories yet'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      final appIdFinder = find.text('com.kadhora.folkstories');
      await tester.scrollUntilVisible(
        appIdFinder,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(appIdFinder, findsOneWidget);
    });

    testWidgets('Opening a story displays reader and toggles bookmark', (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        KadhoraApp(state: state, showSplash: false, requireAuth: false),
      );

      final readButton = find.text('Read story').first;
      await tester.ensureVisible(readButton);
      await tester.pumpAndSettle();
      await tester.tap(readButton);
      await tester.pumpAndSettle();

      final readerScroll = find.byType(Scrollable).first;
      final moralFinder = find.text('Moral of the Story');
      await tester.scrollUntilVisible(
        moralFinder,
        300,
        scrollable: readerScroll,
      );
      expect(moralFinder, findsOneWidget);
      final culturalFinder = find.text('Cultural Heritage Note');
      await tester.scrollUntilVisible(
        culturalFinder,
        300,
        scrollable: readerScroll,
      );
      expect(culturalFinder, findsOneWidget);

      final relatedFinder = find.text('Related Stories');
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(relatedFinder, findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.bookmark_border_rounded),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.bookmark_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
        'Reader supports typography controls, language switching, and related navigation',
        (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        KadhoraApp(state: state, showSplash: false, requireAuth: false),
      );

      final readBtn = find.text('Read story').first;
      await tester.ensureVisible(readBtn);
      await tester.pumpAndSettle();
      await tester.tap(readBtn);
      await tester.pumpAndSettle();

      // Open font controls sheet and increase text size
      await tester.tap(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.text_fields_rounded),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(state.fontScale, greaterThan(1.0));
      Navigator.of(tester.element(find.text('Reset to default'))).pop();
      await tester.pumpAndSettle();

      // Switch language inside reader to Tamil native script
      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('புத்திசாலி முயலும் சிங்கமும்'), findsOneWidget);

      // Navigate to a related story
      final relatedTitle = find.text('The Monkey and the Crocodile');
      await tester.scrollUntilVisible(
        relatedTitle,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(relatedTitle, findsOneWidget);
      await tester.tap(relatedTitle);
      await tester.pumpAndSettle();
      expect(find.text('The Monkey and the Crocodile'), findsWidgets);
    });

    testWidgets('uses NavigationBar on mobile and NavigationRail on wide screens',
        (tester) async {
      // Mobile viewport
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const KadhoraApp(showSplash: false, requireAuth: false),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Tablet / Web viewport
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('PressableScale responds to press and respects reduced motion',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PressableScale(
              child: ElevatedButton(
                onPressed: () => tapped = true,
                child: const Text('Tap me'),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(AnimatedScale), findsOneWidget);
      await tester.tap(find.text('Tap me'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);

      // Reduced motion disables AnimatedScale wrapper
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: PressableScale(
                child: Text('Static'),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(AnimatedScale), findsNothing);
      expect(find.text('Static'), findsOneWidget);
    });

    testWidgets('Switching language updates navigation labels', (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        KadhoraApp(state: state, showSplash: false, requireAuth: false),
      );

      await state.setLanguage('ta');
      await tester.pumpAndSettle();

      expect(find.text('முகப்பு'), findsOneWidget);
      expect(find.text('கதைகள்'), findsOneWidget);
    });
  });
}
