import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../routes/app_routes.dart';
import '../utils/formatters.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/language_chip_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/story_artwork_banner.dart';
import '../widgets/story_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final featured = state.featuredStories;
    final heroStory = featured.isNotEmpty ? featured.first : state.allStories.first;
    final continueStory = state.continueReadingStory;
    final regionalHighlights = state.allStories
        .where((s) => s.id != heroStory.id)
        .take(5)
        .toList(growable: false);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.tagline,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${state.completedIds.length}/${state.allStories.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Hero story banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => Navigator.of(context).push(AppRoutes.openStory(heroStory)),
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [heroStory.accentColor, colors.secondary],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          strings.featuredLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        heroStory.displayTitle(state.languageCode),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        heroStory.displaySubtitle(state.languageCode),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          FilledButton.icon(
                            onPressed: () =>
                                Navigator.of(context).push(AppRoutes.openStory(heroStory)),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: heroStory.accentColor,
                            ),
                            icon: const Icon(Icons.auto_stories, size: 18),
                            label: Text(strings.readStory),
                          ),
                          const Spacer(),
                          Text(
                            '${AppLanguage.byCode(heroStory.originLanguageCode).nativeName} · ${Formatters.readingTime(heroStory.readingTimeMinutes)}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
          SectionHeader(
            title: strings.exploreByLanguage,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 8),
          LanguageChipBar(
            selectedCode: state.languageCode,
            onSelected: (code) => state.setLanguage(code),
          ),

          if (continueStory != null) ...[
            const SizedBox(height: 22),
            SectionHeader(title: strings.continueReading),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      Navigator.of(context).push(AppRoutes.openStory(continueStory)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 68,
                          child: StoryArtworkBanner(
                            story: continueStory,
                            height: 68,
                            borderRadius: BorderRadius.circular(14),
                            showRegionBadge: false,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                continueStory.displayTitle(state.languageCode),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${continueStory.region} · ${Formatters.readingTime(continueStory.readingTimeMinutes)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: state.progressFor(continueStory.id).clamp(0.1, 1.0),
                                borderRadius: BorderRadius.circular(8),
                                minHeight: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.play_circle_fill, color: colors.primary, size: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 22),
          SectionHeader(
            title: strings.featuredStories,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: featured.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final story = featured[index];
                return StoryCard(
                  story: story,
                  languageCode: state.languageCode,
                  isBookmarked: state.isBookmarked(story.id),
                  isCompleted: state.isCompleted(story.id),
                  compact: true,
                  onTap: () => Navigator.of(context).push(AppRoutes.openStory(story)),
                  onToggleBookmark: () => state.toggleBookmark(story.id),
                );
              },
            ),
          ),

          const SizedBox(height: 22),
          SectionHeader(
            title: strings.regionalTreasures,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (final story in regionalHighlights) ...[
                  StoryCard(
                    story: story,
                    languageCode: state.languageCode,
                    isBookmarked: state.isBookmarked(story.id),
                    isCompleted: state.isCompleted(story.id),
                    progress: state.progressFor(story.id),
                    onTap: () => Navigator.of(context).push(AppRoutes.openStory(story)),
                    onToggleBookmark: () => state.toggleBookmark(story.id),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
