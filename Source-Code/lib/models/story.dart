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
