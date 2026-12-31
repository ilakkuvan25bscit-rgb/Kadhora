import 'package:material_ui/material_ui.dart';

import '../models/story_collection.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';
import '../widgets/story_artwork_banner.dart';

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final parchment = isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.strings.collections, style: theme.textTheme.titleLarge),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
        children: [
          Text(
            'Explore ${StoryCollection.all.length} curated Indian folk traditions spanning ${state.allStories.length} timeless stories.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              fontSize: 13.5,
            ),
          ),
          const KadhoraOrnamentDivider(
            padding: EdgeInsets.symmetric(vertical: 14),
          ),
          for (final collection in StoryCollection.all) ...[
            Builder(
              builder: (context) {
                final stories = collection.stories;
                final completedCount =
                    stories.where((s) => state.isCompleted(s.id)).length;
                final progress = stories.isEmpty
                    ? 0.0
                    : (completedCount / stories.length).clamp(0.0, 1.0);

                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: borderColor),
                    boxShadow: isDark ? null : KadhoraColors.cardShadow,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        state.browseByCategory(collection.category);
                        Navigator.of(context).pop();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StoryArtworkBanner(
                            story: collection.coverStory,
                            height: 148,
                            borderRadius: BorderRadius.zero,
                            showRegionBadge: false,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: parchment,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: borderColor),
                                      ),
                                      child: Text(
                                        collection.era,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: KadhoraColors.terracottaOchre,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${stories.length} ${stories.length == 1 ? 'story' : 'stories'}',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: primaryAccent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  collection.title,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 20,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  collection.region,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: KadhoraColors.terracottaOchre,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  collection.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                    fontSize: 13.5,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: progress,
                                          minHeight: 5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      '$completedCount/${stories.length} read',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 16,
                                      color: primaryAccent,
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
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    ),
  ),
    );
  }
}
