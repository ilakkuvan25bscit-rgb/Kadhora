import 'package:material_ui/material_ui.dart';

import '../models/app_language.dart';
import '../models/story.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'pressable_scale.dart';
import 'story_artwork_banner.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    required this.languageCode,
    required this.isBookmarked,
    required this.isCompleted,
    required this.onTap,
    required this.onToggleBookmark,
    this.progress = 0.0,
    this.compact = false,
  });

  final Story story;
  final String languageCode;
  final bool isBookmarked;
  final bool isCompleted;
  final double progress;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final chipBg = isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment;
    final originLang = AppLanguage.byCode(story.originLanguageCode);
    final title = story.displayTitle(languageCode);
    final subtitle = story.displaySubtitle(languageCode);

    if (compact) {
      return PressableScale(
        child: SizedBox(
        width: 244,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: isDark ? null : KadhoraColors.cardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      StoryArtworkBanner(
                        story: story,
                        height: 112,
                        borderRadius: BorderRadius.zero,
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Semantics(
                          button: true,
                          label: isBookmarked
                              ? 'Remove bookmark for $title'
                              : 'Bookmark $title',
                          child: Material(
                            color: KadhoraColors.ivoryCanvas
                                .withValues(alpha: 0.94),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onToggleBookmark,
                              child: Padding(
                                padding: const EdgeInsets.all(9),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: Icon(
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    key: ValueKey(isBookmarked),
                                    size: 18,
                                    color: isBookmarked
                                        ? KadhoraColors.templeCrimson
                                        : KadhoraColors.inkEspresso,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.category.label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: KadhoraColors.terracottaOchre,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15.5,
                              height: 1.24,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: chipBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  originLang.nativeName,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isDark
                                        ? KadhoraColors.darkText
                                        : KadhoraColors.inkEspresso,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  Formatters.readingTime(story.readingTimeMinutes),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ),
                              if (isCompleted) ...[
                                const Spacer(),
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: primaryAccent,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      );
    }

    return PressableScale(
      child: DecoratedBox(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: isDark ? null : KadhoraColors.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 88,
                  child: StoryArtworkBanner(
                    story: story,
                    height: 100,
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
                          Expanded(
                            child: Text(
                              '${story.category.label} · ${story.state}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: KadhoraColors.terracottaOchre,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: isBookmarked
                                ? 'Remove bookmark for $title'
                                : 'Bookmark $title',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: onToggleBookmark,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: Icon(
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    key: ValueKey(isBookmarked),
                                    color: isBookmarked ? primaryAccent : muted,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          height: 1.22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: chipBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor),
                            ),
                            child: Text(
                              originLang.nativeName,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? KadhoraColors.darkText
                                    : KadhoraColors.inkEspresso,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Formatters.readingTime(story.readingTimeMinutes),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: muted,
                            ),
                          ),
                          if (isCompleted) ...[
                            const Spacer(),
                            Icon(Icons.check_circle_rounded,
                                size: 16, color: primaryAccent),
                          ] else if (progress > 0.15) ...[
                            const Spacer(),
                            Text(
                              Formatters.progressPercent(progress),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: primaryAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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
    );
  }
}
