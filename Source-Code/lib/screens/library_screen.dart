import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/app_language.dart';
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
  Timer? _debounce;
  bool _isFiltering = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final state = AppStateScope.of(context);
    _debounce?.cancel();
    setState(() => _isFiltering = true);
    _debounce = Timer(const Duration(milliseconds: 140), () {
      if (!mounted) return;
      state.setSearchQuery(value);
      setState(() => _isFiltering = false);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    AppStateScope.of(context).setSearchQuery('');
    setState(() => _isFiltering = false);
  }

  void _clearAll() {
    _debounce?.cancel();
    _searchController.clear();
    AppStateScope.of(context).clearFilters();
    setState(() => _isFiltering = false);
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
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;

    if (!_isFiltering && _searchController.text != state.searchQuery) {
      _searchController.value = TextEditingValue(
        text: state.searchQuery,
        selection: TextSelection.collapsed(offset: state.searchQuery.length),
      );
    }

    final resultSummary = state.searchQuery.trim().isNotEmpty
        ? 'Showing ${stories.length} ${stories.length == 1 ? 'result' : 'results'} for "${state.searchQuery.trim()}"'
        : state.hasActiveFilters
            ? 'Showing ${stories.length} of ${state.allStories.length} folk tales'
            : 'All ${state.allStories.length} Indian folk tales';

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navLibrary, style: theme.textTheme.titleLarge),
        actions: [
          if (state.hasActiveFilters)
            TextButton(
              onPressed: _clearAll,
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
          // Live debounced search bar + subtle loading feedback
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isDark ? null : KadhoraColors.softShadow,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) {
                        _debounce?.cancel();
                        state.setSearchQuery(value);
                        setState(() => _isFiltering = false);
                      },
                      decoration: InputDecoration(
                        hintText: strings.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty ||
                                state.searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: _clearSearch,
                              )
                            : null,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: _isFiltering ? 3 : 0,
                    margin: EdgeInsets.only(top: _isFiltering ? 6 : 0),
                    child: _isFiltering
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              backgroundColor: borderColor,
                              valueColor:
                                  AlwaysStoppedAnimation(primaryAccent),
                            ),
                          )
                        : null,
                  ),
                ],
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
                    label: Text(strings.allRegions),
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

          // Active removable filter summary chips
          if (state.hasActiveFilters)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (state.searchQuery.trim().isNotEmpty)
                      InputChip(
                        label: Text('"${state.searchQuery.trim()}"'),
                        onDeleted: _clearSearch,
                      ),
                    if (state.selectedTheme != null)
                      InputChip(
                        label: Text(state.selectedTheme!.label),
                        onDeleted: () => state.setTheme(null),
                      ),
                    if (state.filterLanguageCode != 'all')
                      InputChip(
                        label: Text(
                          AppLanguage.byCode(state.filterLanguageCode)
                              .nativeName,
                        ),
                        onDeleted: () => state.setFilterLanguage('all'),
                      ),
                    if (state.selectedRegion != 'all')
                      InputChip(
                        label: Text(state.selectedRegion),
                        onDeleted: () => state.setRegion('all'),
                      ),
                    if (state.selectedCategory != null)
                      InputChip(
                        label: Text(state.selectedCategory!.label),
                        onDeleted: () => state.setCategory(null),
                      ),
                  ],
                ),
              ),
            ),

          const SliverToBoxAdapter(
            child: KadhoraOrnamentDivider(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
          ),

          // Result count header
          if (stories.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(
                  resultSummary,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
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
                    'No stories matched your current filters. Try a different keyword, theme, region, or language.',
                actionLabel: 'Reset search & filters',
                onAction: _clearAll,
              ),
            )
          else
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.crossAxisExtent >= 680;
                if (isWide) {
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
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
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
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
