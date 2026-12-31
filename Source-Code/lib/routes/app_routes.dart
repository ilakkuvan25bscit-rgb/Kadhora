import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../screens/collections_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/story_reader_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String storyReader = '/story';
  static const String collections = '/collections';
  static const String quiz = '/quiz';

  static Route<void> openStory(Story story) {
    return _fadeSlideRoute(
      settings: RouteSettings(name: storyReader, arguments: story),
      builder: (_) => StoryReaderScreen(story: story),
    );
  }

  static Route<void> openCollections() {
    return _fadeSlideRoute(
      settings: const RouteSettings(name: collections),
      builder: (_) => const CollectionsScreen(),
    );
  }

  static Route<void> openQuiz(Story story) {
    return _fadeSlideRoute(
      settings: RouteSettings(name: quiz, arguments: story),
      builder: (_) => QuizScreen(story: story),
    );
  }

  static Route<void>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case storyReader:
        if (settings.arguments is Story) {
          return openStory(settings.arguments! as Story);
        }
        return null;
      case collections:
        return openCollections();
      case quiz:
        if (settings.arguments is Story) {
          return openQuiz(settings.arguments! as Story);
        }
        return null;
      default:
        return null;
    }
  }

  static PageRouteBuilder<void> _fadeSlideRoute({
    required RouteSettings settings,
    required WidgetBuilder builder,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final offset = Tween<Offset>(
          begin: const Offset(0.0, 0.03),
          end: Offset.zero,
        ).animate(curved);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(position: offset, child: child),
        );
      },
    );
  }
}
