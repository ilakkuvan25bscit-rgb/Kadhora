import 'package:material_ui/material_ui.dart';

import '../data/stories_data.dart';
import '../models/story_collection.dart';

/// Warms Flutter's in-memory image cache with bundled offline illustrations so
/// Hero, Collections, and Popular cards render immediately with zero flicker.
abstract final class StoryImagePrecacher {
  static bool _didPrecache = false;

  static Future<void> precacheFeatured(BuildContext context) async {
    if (_didPrecache) return;
    _didPrecache = true;

    final assets = <String>{
      for (final story in StoriesData.featured)
        if (story.imageAsset != null) story.imageAsset!,
      for (final collection in StoryCollection.all)
        if (collection.coverStory.imageAsset != null)
          collection.coverStory.imageAsset!,
    };

    for (final path in assets) {
      if (!context.mounted) return;
      try {
        await precacheImage(AssetImage(path), context);
      } catch (_) {
        // Ignore gracefully if a test environment mocks assets differently.
      }
    }
  }
}
