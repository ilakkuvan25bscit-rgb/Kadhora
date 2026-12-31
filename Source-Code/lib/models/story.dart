import 'package:material_ui/material_ui.dart';

enum StoryCategory {
  panchatantra('Panchatantra'),
  tenaliRama('Tenali Rama'),
  akbarBirbal('Akbar & Birbal'),
  vikramBetaal('Vikram & Betaal'),
  jataka('Jataka Tales'),
  regionalFolk('Regional Folklore');

  const StoryCategory(this.label);

  final String label;
}

enum DiscoveryTheme {
  wisdomAndWit('Wisdom & Wit', Icons.lightbulb_outline_rounded),
  natureAndAnimals('Nature & Animals', Icons.forest_outlined),
  villageLife('Village Life', Icons.cottage_outlined),
  kingsAndKingdoms('Kings & Kingdoms', Icons.castle_outlined),
  folkLegends('Folk Legends', Icons.auto_awesome_outlined),
  festivalsAndTraditions('Festivals & Traditions', Icons.festival_outlined),
  moralStories('Moral Stories', Icons.balance_outlined),
  historicalTales('Historical Tales', Icons.history_edu_outlined);

  const DiscoveryTheme(this.label, this.icon);

  final String label;
  final IconData icon;

  bool matches(Story story) {
    final text =
        '${story.title} ${story.subtitle} ${story.moral} ${story.culturalNote} ${story.tags.join(' ')}'
            .toLowerCase();
    return switch (this) {
      DiscoveryTheme.wisdomAndWit =>
        story.category == StoryCategory.tenaliRama ||
            story.category == StoryCategory.akbarBirbal ||
            story.tags.any((t) =>
                ['Wit', 'Wisdom', 'Humor', 'Riddle', 'Logic'].contains(t)),
      DiscoveryTheme.natureAndAnimals =>
        story.category == StoryCategory.panchatantra ||
            story.category == StoryCategory.jataka ||
            text.contains('river') ||
            text.contains('forest') ||
            text.contains('tree') ||
            text.contains('cow'),
      DiscoveryTheme.villageLife =>
        text.contains('village') ||
            text.contains('farmer') ||
            text.contains('weaver') ||
            text.contains('potter') ||
            text.contains('boatman') ||
            text.contains('shepherd') ||
            text.contains('market'),
      DiscoveryTheme.kingsAndKingdoms =>
        story.category == StoryCategory.akbarBirbal ||
            story.category == StoryCategory.tenaliRama ||
            story.category == StoryCategory.vikramBetaal ||
            text.contains('king') ||
            text.contains('emperor') ||
            text.contains('royal') ||
            text.contains('court') ||
            text.contains('palace'),
      DiscoveryTheme.folkLegends =>
        story.category == StoryCategory.regionalFolk ||
            story.category == StoryCategory.vikramBetaal ||
            story.tags.any((t) => t.contains('Folk') || t == 'Classic'),
      DiscoveryTheme.festivalsAndTraditions =>
        text.contains('festival') ||
            text.contains('onam') ||
            text.contains('temple') ||
            text.contains('heritage') ||
            text.contains('lamp') ||
            text.contains('craft') ||
            text.contains('banyan'),
      DiscoveryTheme.moralStories =>
        story.moral.isNotEmpty &&
            (story.category == StoryCategory.panchatantra ||
                story.category == StoryCategory.jataka ||
                story.tags.any((t) => [
                      'Honesty',
                      'Truth',
                      'Compassion',
                      'Humility',
                      'Justice',
                      'Unity',
                      'Respect',
                      'Patience',
                    ].contains(t))),
      DiscoveryTheme.historicalTales =>
        story.originEra.contains('Century') ||
            story.category == StoryCategory.akbarBirbal ||
            story.category == StoryCategory.tenaliRama ||
            story.category == StoryCategory.jataka,
    };
  }
}

class LocalizedStoryText {
  const LocalizedStoryText({
    required this.title,
    required this.subtitle,
    required this.moral,
    this.summary,
  });

  final String title;
  final String subtitle;
  final String moral;
  final String? summary;
}

class Story {
  const Story({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.region,
    required this.state,
    required this.category,
    required this.originLanguageCode,
    required this.availableLanguageCodes,
    required this.readingTimeMinutes,
    required this.ageGroup,
    required this.originEra,
    required this.moral,
    required this.culturalNote,
    required this.tags,
    required this.paragraphs,
    required this.accentColor,
    required this.secondaryColor,
    required this.icon,
    this.imageAsset,
    this.isFeatured = false,
    this.localizations = const {},
  });

  final String id;
  final String title;
  final String subtitle;
  final String region;
  final String state;
  final StoryCategory category;
  final String originLanguageCode;
  final List<String> availableLanguageCodes;
  final int readingTimeMinutes;
  final String ageGroup;
  final String originEra;
  final String moral;
  final String culturalNote;
  final List<String> tags;
  final List<String> paragraphs;
  final Color accentColor;
  final Color secondaryColor;
  final IconData icon;
  final String? imageAsset;
  final bool isFeatured;
  final Map<String, LocalizedStoryText> localizations;

  String displayTitle(String languageCode) {
    return localizations[languageCode]?.title ?? title;
  }

  String displaySubtitle(String languageCode) {
    return localizations[languageCode]?.subtitle ?? subtitle;
  }

  String displayMoral(String languageCode) {
    return localizations[languageCode]?.moral ?? moral;
  }

  bool supportsLanguage(String languageCode) {
    if (languageCode == 'all' || languageCode == 'en') return true;
    return originLanguageCode == languageCode ||
        availableLanguageCodes.contains(languageCode) ||
        localizations.containsKey(languageCode);
  }
}
