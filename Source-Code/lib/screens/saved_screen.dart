import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/story_card.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final bookmarked = state.bookmarkedStories;
    final completed = state.completedStories;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.navSaved, style: theme.textTheme.titleLarge),
          bottom: TabBar(
            dividerColor: isDark
                ? KadhoraColors.darkBorder
                : KadhoraColors.borderParchment,
            tabs: [
              Tab(text: '${strings.bookmarksTab} (${bookmarked.length})'),
              Tab(text: '${strings.completedTab} (${completed.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            bookmarked.isEmpty
                ? EmptyStateView(
                    icon: Icons.bookmark_border_rounded,
                    title: strings.noBookmarksTitle,
                    subtitle: strings.noBookmarksSubtitle,
                    actionLabel: strings.navLibrary,
                    onAction: () => state.setSelectedTab(1),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    itemCount: bookmarked.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final story = bookmarked[index];
                      return StoryCard(
                        story: story,
                        languageCode: state.languageCode,
                        isBookmarked: true,
                        isCompleted: state.isCompleted(story.id),
                        progress: state.progressFor(story.id),
                        onTap: () => Navigator.of(context)
                            .push(AppRoutes.openStory(story)),
                        onToggleBookmark: () => state.toggleBookmark(story.id),
                      );
                    },
                  ),
            completed.isEmpty
                ? EmptyStateView(
                    icon: Icons.auto_stories_outlined,
                    title: strings.noCompletedTitle,
                    subtitle: strings.noCompletedSubtitle,
                    actionLabel: strings.navLibrary,
                    onAction: () => state.setSelectedTab(1),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    itemCount: completed.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final story = completed[index];
                      return StoryCard(
                        story: story,
                        languageCode: state.languageCode,
                        isBookmarked: state.isBookmarked(story.id),
                        isCompleted: true,
                        progress: 1.0,
                        onTap: () => Navigator.of(context)
                            .push(AppRoutes.openStory(story)),
                        onToggleBookmark: () => state.toggleBookmark(story.id),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
