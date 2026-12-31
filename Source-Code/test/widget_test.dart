import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kadhora/app.dart';
import 'package:kadhora/core/app_strings.dart';
import 'package:kadhora/data/stories_data.dart';
import 'package:kadhora/models/app_language.dart';
import 'package:kadhora/models/story.dart';
import 'package:kadhora/providers/app_state.dart';
import 'package:kadhora/theme/app_theme.dart';

void main() {
  group('KADHORA catalog & languages', () {
    test('contains exactly 30 unique Indian folk stories', () {
      expect(StoriesData.all.length, 30);
      final ids = StoriesData.all.map((s) => s.id).toSet();
      expect(ids.length, 30);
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
        expect(data.lengthInBytes, greaterThan(1024),
            reason: 'Expected valid image bytes for ${story.imageAsset}');
      }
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

  group('KADHORA widget tests', () {
    testWidgets('Splash screen displays festival lockup and transitions home',
        (tester) async {
      await tester.pumpWidget(const KadhoraApp(showSplash: true));
      await tester.pump(const Duration(milliseconds: 1200));

      expect(find.text('K'), findsOneWidget);
      expect(find.text('KADHORA'), findsOneWidget);
      expect(find.text('30 Folk Stories  ·  8 Languages'), findsOneWidget);
      expect(find.text('INDIAN FOLK STORIES & CULTURAL HERITAGE'), findsOneWidget);

      await tester.tap(find.text('KADHORA'));
      await tester.pumpAndSettle();
      expect(find.text('Stories'), findsOneWidget);
    });

    testWidgets('App shell renders navigation and switches tabs', (tester) async {
      await tester.pumpWidget(const KadhoraApp(showSplash: false));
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
      await tester.pumpWidget(KadhoraApp(state: state, showSplash: false));

      await tester.tap(find.text('Read story'));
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

      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    });

    testWidgets('Switching language updates navigation labels', (tester) async {
      final state = AppState();
      await tester.pumpWidget(KadhoraApp(state: state, showSplash: false));

      await state.setLanguage('ta');
      await tester.pumpAndSettle();

      expect(find.text('முகப்பு'), findsOneWidget);
      expect(find.text('கதைகள்'), findsOneWidget);
    });
  });
}
