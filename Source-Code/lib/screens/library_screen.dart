import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/kadhora_ornament.dart';
import '../widgets/language_chip_bar.dart';
import '../widgets/story_card.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final stories = state.filteredStories;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final chipBg = isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;

    if (_searchController.text != state.searchQuery) {
      _searchController.value = TextEditingValue(
        text: state.searchQuery,
        selection: TextSelection.collapsed(offset: state.searchQuery.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navLibrary, style: theme.textTheme.titleLarge),
        actions: [
          if (state.hasActiveFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                state.clearFilters();
              },
              child: Text(strings.clearFilters),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  '${stories.length} / ${state.allStories.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: primaryAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Live search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDark ? null : KadhoraColors.softShadow,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: state.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              state.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),

          // 8 Discovery Themes strip
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: DiscoveryTheme.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final dt = DiscoveryTheme.values[index];
                  final selected = state.selectedTheme == dt;
                  return ChoiceChip(
                    avatar: Icon(
                      dt.icon,
                      size: 16,
                      color: selected
                          ? (isDark
                              ? KadhoraColors.inkEspresso
                              : KadhoraColors.cardWhite)
                          : KadhoraColors.terracottaOchre,
                    ),
                    label: Text(dt.label),
                    selected: selected,
                    onSelected: (isSel) => state.setTheme(isSel ? dt : null),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),

          // Language filter bar (All + 8 Indian languages)
          SliverToBoxAdapter(
            child: LanguageChipBar(
              selectedCode: state.filterLanguageCode,
              includeAllOption: true,
              allLabel: strings.allLabel,
              onSelected: state.setFilterLanguage,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Regional filter bar
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  FilterChip(
                    avatar: const Icon(Icons.public_rounded, size: 15),
                    label: const Text('All Regions'),
                    selected: state.selectedRegion == 'all',
                    onSelected: (_) => state.setRegion('all'),
                  ),
                  const SizedBox(width: 8),
                  for (final region in state.availableRegions) ...[
                    FilterChip(
                      label: Text(region),
                      selected: state.selectedRegion == region,
                      onSelected: (sel) =>
                          state.setRegion(sel ? region : 'all'),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Folk tradition / collection filter bar
          SliverToBoxAdapter(
            child: CategoryChipBar(
              selectedCategory: state.selectedCategory,
              allLabel: strings.allLabel,
              onSelected: state.setCategory,
            ),
          ),
          const SliverToBoxAdapter(
            child: KadhoraOrnamentDivider(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),

          // Empty state or responsive story list / grid
          if (stories.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                title: strings.noResultsTitle,
                subtitle:
                    'Try another keyword, theme, region, language, or folk tradition.',
                actionLabel: strings.clearFilters,
                onAction: () {
                  _searchController.clear();
                  state.clearFilters();
                },
              ),
            )
          else
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.crossAxisExtent >= 680;
                if (isWide) {
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 176,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final story = stories[index];
                          return StoryCard(
                            story: story,
                            languageCode: state.languageCode,
                            isBookmarked: state.isBookmarked(story.id),
                            isCompleted: state.isCompleted(story.id),
                            progress: state.progressFor(story.id),
                            onTap: () => Navigator.of(context)
                                .push(AppRoutes.openStory(story)),
                            onToggleBookmark: () =>
                                state.toggleBookmark(story.id),
                          );
                        },
                        childCount: stories.length,
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  sliver: SliverList.separated(
                    itemCount: stories.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final story = stories[index];
                      return StoryCard(
                        story: story,
                        languageCode: state.languageCode,
                        isBookmarked: state.isBookmarked(story.id),
                        isCompleted: state.isCompleted(story.id),
                        progress: state.progressFor(story.id),
                        onTap: () => Navigator.of(context)
                            .push(AppRoutes.openStory(story)),
                        onToggleBookmark: () => state.toggleBookmark(story.id),
                      );
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
