import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/story_card.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  Future<void> _toggleWithUndo(BuildContext context, Story story) async {
    final state = AppStateScope.of(context);
    final wasBookmarked = state.isBookmarked(story.id);
    await state.toggleBookmark(story.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasBookmarked
                ? 'Removed "${story.title}" from saved'
                : 'Saved "${story.title}" for offline reading',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => state.toggleBookmark(story.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final bookmarked = state.bookmarkedStories;
    final completed = state.completedStories;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.navSaved, style: theme.textTheme.titleLarge),
          bottom: TabBar(
            dividerColor: borderColor,
            tabs: [
              Tab(text: '${strings.bookmarksTab} (${bookmarked.length})'),
              Tab(text: '${strings.completedTab} (${completed.length})'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Learning progress summary strip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                  boxShadow: isDark ? null : KadhoraColors.softShadow,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatPill(label: 'Saved', value: '${bookmarked.length}'),
                      Container(width: 1, height: 28, color: borderColor),
                      _StatPill(label: 'Read', value: '${completed.length}'),
                      Container(width: 1, height: 28, color: borderColor),
                      _StatPill(
                        label: 'Quizzes',
                        value: '${state.quizzesCompletedCount}',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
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
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                              onToggleBookmark: () =>
                                  _toggleWithUndo(context, story),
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
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                              onToggleBookmark: () =>
                                  _toggleWithUndo(context, story),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            color: isDark
                ? KadhoraColors.marigoldGold
                : KadhoraColors.templeCrimson,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
