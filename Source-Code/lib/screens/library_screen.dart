import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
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

    if (_searchController.text != state.searchQuery) {
      _searchController.value = TextEditingValue(
        text: state.searchQuery,
        selection: TextSelection.collapsed(offset: state.searchQuery.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.navLibrary,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${stories.length} / ${state.allStories.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _searchController,
              onChanged: state.setSearchQuery,
              decoration: InputDecoration(
                hintText: strings.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          state.setSearchQuery('');
                        },
                      )
                    : null,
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
          const SizedBox(height: 8),
          Expanded(
            child: stories.isEmpty
                ? EmptyStateView(
                    icon: Icons.search_off_outlined,
                    title: strings.noResultsTitle,
                    subtitle: 'Try another keyword, language, or folk tradition.',
                    actionLabel: strings.clearFilters,
                    onAction: () {
                      _searchController.clear();
                      state.clearFilters();
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    itemCount: stories.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final story = stories[index];
                      return StoryCard(
                        story: story,
                        languageCode: state.languageCode,
                        isBookmarked: state.isBookmarked(story.id),
                        isCompleted: state.isCompleted(story.id),
                        progress: state.progressFor(story.id),
                        onTap: () =>
                            Navigator.of(context).push(AppRoutes.openStory(story)),
                        onToggleBookmark: () => state.toggleBookmark(story.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
