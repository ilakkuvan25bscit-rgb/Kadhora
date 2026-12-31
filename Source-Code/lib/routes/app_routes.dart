import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../screens/story_reader_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String storyReader = '/story';

  static Route<void> openStory(Story story) {
    return _fadeSlideRoute(
      settings: RouteSettings(name: storyReader, arguments: story),
      builder: (_) => StoryReaderScreen(story: story),
    );
  }

  static Route<void>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == storyReader && settings.arguments is Story) {
      final story = settings.arguments! as Story;
      return _fadeSlideRoute(
        settings: settings,
        builder: (_) => StoryReaderScreen(story: story),
      );
    }
    return null;
  }

  static PageRouteBuilder<void> _fadeSlideRoute({
    required RouteSettings settings,
    required WidgetBuilder builder,
  }) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final offset = Tween<Offset>(
          begin: const Offset(0.0, 0.035),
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
