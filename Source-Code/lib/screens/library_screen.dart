import 'package:material_ui/material_ui.dart';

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
                    color: isDark
                        ? KadhoraColors.marigoldGold
                        : KadhoraColors.templeCrimson,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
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
          LanguageChipBar(
            selectedCode: state.filterLanguageCode,
            includeAllOption: true,
            allLabel: strings.allLabel,
            onSelected: state.setFilterLanguage,
          ),
          const SizedBox(height: 8),
          CategoryChipBar(
            selectedCategory: state.selectedCategory,
            allLabel: strings.allLabel,
            onSelected: state.setCategory,
          ),
          const KadhoraOrnamentDivider(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: stories.isEmpty
                  ? EmptyStateView(
                      key: const ValueKey('empty'),
                      icon: Icons.search_off_rounded,
                      title: strings.noResultsTitle,
                      subtitle:
                          'Try another keyword, language, or folk tradition.',
                      actionLabel: strings.clearFilters,
                      onAction: () {
                        _searchController.clear();
                        state.clearFilters();
                      },
                    )
                  : ListView.separated(
                      key: ValueKey('list_${stories.length}_${state.filterLanguageCode}_${state.selectedCategory?.name}'),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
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
            ),
          ),
        ],
      ),
    );
  }
}
