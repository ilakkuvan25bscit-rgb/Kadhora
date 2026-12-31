import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../screens/story_reader_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String storyReader = '/story';

  static Route<void> openStory(Story story) {
    return MaterialPageRoute<void>(
      settings: RouteSettings(name: storyReader, arguments: story),
      builder: (_) => StoryReaderScreen(story: story),
    );
  }

  static Route<void>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == storyReader && settings.arguments is Story) {
      final story = settings.arguments! as Story;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => StoryReaderScreen(story: story),
      );
    }
    return null;
  }
}
