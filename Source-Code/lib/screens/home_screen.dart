import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../models/story.dart';
import '../models/story_collection.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/image_precacher.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';
import '../widgets/language_chip_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/story_artwork_banner.dart';
import '../widgets/story_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _scheduledPrecache = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_scheduledPrecache) {
      _scheduledPrecache = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          StoryImagePrecacher.precacheFeatured(context);
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final state = AppStateScope.of(context);
    state.openSearch(value.trim());
    _searchController.clear();
  }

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
    final parchment = isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;

    final allStories = state.allStories;
    final illustratedStories =
        allStories.where((s) => s.imageAsset != null).toList(growable: false);
    final heroStory =
        illustratedStories.isNotEmpty ? illustratedStories.first : allStories.first;

    // Deterministic Daily Folk Story & Daily Spotlight from illustrated tales
    final daySeed = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    final dailyPool =
        illustratedStories.length > 1 ? illustratedStories.sublist(1) : allStories;
    final dailyStory = dailyPool[daySeed % dailyPool.length];
    final spotlightStory = dailyPool[(daySeed + 4) % dailyPool.length];

    // Popular stories shelf (preferring bespoke illustrated classics)
    final popularStories = illustratedStories
        .where((s) => s.id != heroStory.id)
        .take(6)
        .toList(growable: false);

    // Recently added stories list (diverse regional heritage mix with art)
    final recentlyAdded = allStories
        .where((s) =>
            s.id != heroStory.id &&
            s.id != dailyStory.id &&
            s.id != spotlightStory.id)
        .skip(4)
        .take(5)
        .toList(growable: false);

    final continueStory = state.continueReadingStory;
    final readerName = state.currentUser?.name.trim().split(' ').first;
    final welcomeTitle =
        (readerName != null && readerName.isNotEmpty)
            ? 'Namaste, $readerName'
            : 'Namaste, Storyteller';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 34),
        children: [
          // 1. KADHORA Branding Masthead
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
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
                          fontSize: 23,
                          letterSpacing: 2.0,
                          color: primaryAccent,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        strings.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => state.setSelectedTab(2),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: parchment,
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
                          '${state.completedIds.length}/${allStories.length}',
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
                ),
              ],
            ),
          ),

          // 2. Welcome Heading
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  welcomeTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Discover timeless Indian tales across ${AppLanguage.supported.length} languages and every region.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),

          // 3. Editorial Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: isDark ? null : KadhoraColors.softShadow,
              ),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: _submitSearch,
                decoration: InputDecoration(
                  hintText: strings.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'Browse library',
                    icon: const Icon(Icons.tune_rounded, size: 20),
                    onPressed: () => _submitSearch(_searchController.text),
                  ),
                ),
              ),
            ),
          ),

          // 4. Illustrated Hero Story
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
                        height: 192,
                        borderRadius: BorderRadius.zero,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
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
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: KadhoraColors.terracottaOchre,
                                      letterSpacing: 0.9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '${AppLanguage.byCode(heroStory.originLanguageCode).nativeName} · ${Formatters.readingTime(heroStory.readingTimeMinutes)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 9),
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
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                FilledButton.icon(
                                  onPressed: () => Navigator.of(context)
                                      .push(AppRoutes.openStory(heroStory)),
                                  icon: const Icon(Icons.auto_stories_rounded,
                                      size: 18),
                                  label: Text(strings.readStory),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${heroStory.region} · ${heroStory.originEra}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: muted,
                                      fontStyle: FontStyle.italic,
                                    ),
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

          const KadhoraOrnamentDivider(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),

          // 5. Daily Folk Story
          SectionHeader(
            title: strings.dailyFolkStory,
            actionLabel: strings.readStory,
            onAction: () =>
                Navigator.of(context).push(AppRoutes.openStory(dailyStory)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _DailyFeatureCard(
              badge: "TODAY'S PICK",
              story: dailyStory,
              languageCode: state.languageCode,
              isBookmarked: state.isBookmarked(dailyStory.id),
              onTap: () =>
                  Navigator.of(context).push(AppRoutes.openStory(dailyStory)),
              onToggleBookmark: () => state.toggleBookmark(dailyStory.id),
            ),
          ),

          if (continueStory != null) ...[
            const SizedBox(height: 24),
            SectionHeader(title: strings.continueReading),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: parchment,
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
                                  '${continueStory.state} · ${Formatters.readingTime(continueStory.readingTimeMinutes)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                                const SizedBox(height: 9),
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
                              color: primaryAccent,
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
            title: strings.exploreByLanguage,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 10),
          LanguageChipBar(
            selectedCode: state.languageCode,
            onSelected: (code) => state.setLanguage(code),
          ),

          // 6. Collections (6 Folk Traditions)
          const SizedBox(height: 26),
          SectionHeader(
            title: strings.collections,
            actionLabel: strings.seeAll,
            onAction: () =>
                Navigator.of(context).push(AppRoutes.openCollections()),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 158,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
              itemCount: StoryCollection.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final collection = StoryCollection.all[index];
                return _CollectionCard(
                  category: collection.category,
                  storyCount: collection.stories.length,
                  coverStory: collection.coverStory,
                  region: collection.region,
                  onTap: () => state.browseByCategory(collection.category),
                );
              },
            ),
          ),

          // 7. Popular Stories
          const SizedBox(height: 24),
          SectionHeader(
            title: strings.popularStories,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 248,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
              itemCount: popularStories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final story = popularStories[index];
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

          // 8. Daily Spotlight
          SectionHeader(title: strings.dailySpotlight),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SpotlightCard(
              story: spotlightStory,
              languageCode: state.languageCode,
              onTap: () => Navigator.of(context)
                  .push(AppRoutes.openStory(spotlightStory)),
            ),
          ),

          // 9. Recently Added
          const SizedBox(height: 26),
          SectionHeader(
            title: strings.recentlyAdded,
            actionLabel: strings.seeAll,
            onAction: () => state.setSelectedTab(1),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (final story in recentlyAdded) ...[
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

class _DailyFeatureCard extends StatelessWidget {
  const _DailyFeatureCard({
    required this.badge,
    required this.story,
    required this.languageCode,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final String badge;
  final Story story;
  final String languageCode;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final accent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KadhoraColors.marigoldGold.withValues(alpha: 0.65),
          width: 1.1,
        ),
        boxShadow: isDark ? null : KadhoraColors.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  child: StoryArtworkBanner(
                    story: story,
                    height: 108,
                    borderRadius: BorderRadius.circular(14),
                    showRegionBadge: false,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? KadhoraColors.darkSurface
                                  : KadhoraColors.parchment,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: borderColor),
                            ),
                            child: Text(
                              badge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: accent,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: onToggleBookmark,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 19,
                                color: isBookmarked ? accent : muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        story.displayTitle(languageCode),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          height: 1.22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        story.displaySubtitle(languageCode),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${story.state} · ${Formatters.readingTime(story.readingTimeMinutes)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: KadhoraColors.terracottaOchre,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.category,
    required this.storyCount,
    required this.coverStory,
    required this.region,
    required this.onTap,
  });

  final StoryCategory category;
  final int storyCount;
  final Story coverStory;
  final String region;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;

    return SizedBox(
      width: 152,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
          boxShadow: isDark ? null : KadhoraColors.softShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StoryArtworkBanner(
                  story: coverStory,
                  height: 78,
                  borderRadius: BorderRadius.zero,
                  showRegionBadge: false,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$storyCount ${storyCount == 1 ? 'story' : 'stories'} · ${region.split('·').first.trim()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({
    required this.story,
    required this.languageCode,
    required this.onTap,
  });

  final Story story;
  final String languageCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final originLang = AppLanguage.byCode(story.originLanguageCode);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: KadhoraColors.templeCrimson,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: KadhoraColors.marigoldGold.withValues(alpha: 0.65),
          width: 1.2,
        ),
        boxShadow: KadhoraColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: KadhoraColors.marigoldGold,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'HERITAGE MORAL · ${story.region.toUpperCase()}',
                      style: const TextStyle(
                        color: KadhoraColors.marigoldGold,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '“${story.displayMoral(languageCode)}”',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: KadhoraColors.ivoryCanvas,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${story.displayTitle(languageCode)} · ${originLang.nativeName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: KadhoraColors.parchment,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: KadhoraColors.marigoldGold,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
