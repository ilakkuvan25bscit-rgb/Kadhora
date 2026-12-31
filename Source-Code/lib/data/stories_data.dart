import '../models/story.dart';
import 'stories_part_1.dart';
import 'stories_part_2.dart';
import 'stories_part_3.dart';

abstract final class StoriesData {
  static final List<Story> all = List<Story>.unmodifiable([
    ...storiesPart1,
    ...storiesPart2,
    ...storiesPart3,
  ]);

  static Story? findById(String id) {
    for (final story in all) {
      if (story.id == id) return story;
    }
    return null;
  }

  static List<Story> get featured =>
      all.where((story) => story.isFeatured).toList(growable: false);

  static List<Story> byCategory(StoryCategory category) =>
      all.where((story) => story.category == category).toList(growable: false);

  static List<Story> byLanguage(String code) {
    if (code == 'all' || code == 'en') return all;
    return all
        .where((story) => story.supportsLanguage(code))
        .toList(growable: false);
  }
}
