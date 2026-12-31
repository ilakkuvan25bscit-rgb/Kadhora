import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final chipBg = isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment;
    final featured = state.featuredStories;
    final heroStory = featured.isNotEmpty ? featured.first : state.allStories.first;
    final continueStory = state.continueReadingStory;
    final regionalHighlights = state.allStories
        .where((s) => s.id != heroStory.id)
        .take(5)
        .toList(growable: false);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Editorial Masthead
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Row(
              children: [
                const KadhoraBrandMark(size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 24,
                          letterSpacing: 1.8,
                          color: isDark
                              ? KadhoraColors.marigoldGold
                              : KadhoraColors.templeCrimson,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        strings.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        size: 14,
                        color: KadhoraColors.terracottaOchre,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${state.completedIds.length}/${state.allStories.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isDark
                              ? KadhoraColors.darkText
                              : KadhoraColors.inkEspresso,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const KadhoraOrnamentDivider(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),

          // Refined Editorial Featured Story Card (no excessive gradients)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
                boxShadow: isDark ? null : KadhoraColors.cardShadow,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      Navigator.of(context).push(AppRoutes.openStory(heroStory)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StoryArtworkBanner(
                        story: heroStory,
                        height: 162,
                        borderRadius: BorderRadius.zero,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: KadhoraColors.marigoldGold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    strings.featuredLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: KadhoraColors.terracottaOchre,
                                      letterSpacing: 0.9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${AppLanguage.byCode(heroStory.originLanguageCode).nativeName} · ${Formatters.readingTime(heroStory.readingTimeMinutes)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              heroStory.displayTitle(state.languageCode),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontSize: 22,
                                height: 1.24,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              heroStory.displaySubtitle(state.languageCode),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: muted,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                FilledButton.icon(
                                  onPressed: () => Navigator.of(context)
                                      .push(AppRoutes.openStory(heroStory)),
                                  icon: const Icon(Icons.auto_stories_rounded,
                                      size: 18),
                                  label: Text(strings.readStory),
                                ),
                                const Spacer(),
                                Text(
                                  heroStory.originEra,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: muted,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 26),
          SectionHeader(
            title: strings.exploreByLanguage,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 10),
          LanguageChipBar(
            selectedCode: state.languageCode,
            onSelected: (code) => state.setLanguage(code),
          ),

          if (continueStory != null) ...[
            const SizedBox(height: 26),
            SectionHeader(title: strings.continueReading),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                  boxShadow: isDark ? null : KadhoraColors.softShadow,
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context)
                        .push(AppRoutes.openStory(continueStory)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 66,
                            child: StoryArtworkBanner(
                              story: continueStory,
                              height: 66,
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
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${continueStory.region} · ${Formatters.readingTime(continueStory.readingTimeMinutes)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: state
                                        .progressFor(continueStory.id)
                                        .clamp(0.1, 1.0),
                                    minHeight: 5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? KadhoraColors.marigoldGold
                                  : KadhoraColors.templeCrimson,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: isDark
                                  ? KadhoraColors.inkEspresso
                                  : KadhoraColors.ivoryCanvas,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 26),
          SectionHeader(
            title: strings.featuredStories,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 224,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
              itemCount: featured.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final story = featured[index];
                return StoryCard(
                  story: story,
                  languageCode: state.languageCode,
                  isBookmarked: state.isBookmarked(story.id),
                  isCompleted: state.isCompleted(story.id),
                  compact: true,
                  onTap: () =>
                      Navigator.of(context).push(AppRoutes.openStory(story)),
                  onToggleBookmark: () => state.toggleBookmark(story.id),
                );
              },
            ),
          ),

          const KadhoraOrnamentDivider(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),

          SectionHeader(
            title: strings.regionalTreasures,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 10),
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
                    onTap: () =>
                        Navigator.of(context).push(AppRoutes.openStory(story)),
                    onToggleBookmark: () => state.toggleBookmark(story.id),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
