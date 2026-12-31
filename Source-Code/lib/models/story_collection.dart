import 'package:material_ui/material_ui.dart';

import '../data/stories_data.dart';
import '../theme/app_theme.dart';
import 'story.dart';

class StoryCollection {
  const StoryCollection({
    required this.category,
    required this.description,
    required this.region,
    required this.era,
    required this.coverStoryId,
    required this.icon,
    required this.accentColor,
  });

  final StoryCategory category;
  final String description;
  final String region;
  final String era;
  final String coverStoryId;
  final IconData icon;
  final Color accentColor;

  String get title => category.label;

  List<Story> get stories => StoriesData.byCategory(category);

  Story get coverStory =>
      StoriesData.findById(coverStoryId) ??
      (stories.isNotEmpty ? stories.first : StoriesData.all.first);

  static const List<StoryCollection> all = [
    StoryCollection(
      category: StoryCategory.panchatantra,
      description:
          'Ancient animal fables attributed to Vishnu Sharma, weaving wit, strategy, and timeless ethics for every generation.',
      region: 'Pan-India & Central India',
      era: '3rd Century BCE',
      coverStoryId: 'the-clever-rabbit',
      icon: Icons.pets_outlined,
      accentColor: KadhoraColors.templeCrimson,
    ),
    StoryCollection(
      category: StoryCategory.tenaliRama,
      description:
          'Sparkling tales of Tenali Ramakrishna from the Vijayanagara court, celebrating humor, justice, and sharp common sense.',
      region: 'Andhra Pradesh · South India',
      era: '16th Century CE',
      coverStoryId: 'tenali-raman-and-the-cats',
      icon: Icons.sentiment_very_satisfied_outlined,
      accentColor: KadhoraColors.terracottaOchre,
    ),
    StoryCollection(
      category: StoryCategory.akbarBirbal,
      description:
          'Beloved Mughal-era stories where wise Birbal solves royal riddles and restores fairness with calm poise and wit.',
      region: 'Uttar Pradesh & Delhi · North India',
      era: '16th Century CE',
      coverStoryId: 'birbal-khichdi',
      icon: Icons.psychology_outlined,
      accentColor: Color(0xFF5C4028),
    ),
    StoryCollection(
      category: StoryCategory.vikramBetaal,
      description:
          'Moonlit philosophical riddles testing courage, discernment, and ethical judgment between King Vikramaditya and Betaal.',
      region: 'Madhya Pradesh · Central India',
      era: '11th Century CE',
      coverStoryId: 'vikram-and-betaal-three-suitors',
      icon: Icons.nights_stay_outlined,
      accentColor: Color(0xFF423124),
    ),
    StoryCollection(
      category: StoryCategory.jataka,
      description:
          'Serene heritage narratives celebrating compassion, humility, generosity, and harmony with the natural world.',
      region: 'Bihar & Pan-India',
      era: '4th Century BCE',
      coverStoryId: 'the-banyan-deer',
      icon: Icons.forest_outlined,
      accentColor: Color(0xFF6B3529),
    ),
    StoryCollection(
      category: StoryCategory.regionalFolk,
      description:
          'Treasured ballads, village legends, festival tales, and artisan stories spanning Tamil, Kannada, Malayalam, Bengali, Marathi, and Telugu traditions.',
      region: 'Across India · 6 Regions',
      era: 'Traditional Heritage',
      coverStoryId: 'mariyada-raman-pot-of-gold',
      icon: Icons.festival_outlined,
      accentColor: Color(0xFF8C5327),
    ),
  ];
}
