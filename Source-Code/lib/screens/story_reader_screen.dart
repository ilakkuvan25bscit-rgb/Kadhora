import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../data/stories_data.dart';
import '../models/app_language.dart';
import '../models/story.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';
import '../widgets/section_header.dart';
import '../widgets/story_artwork_banner.dart';
import '../widgets/story_card.dart';
import 'quiz_screen.dart';

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({super.key, required this.story});

  final Story story;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _markedOpened = false;
  late String _activeLanguageCode;
  bool _languageInitialized = false;
  double _liveProgress = 0.0;
  bool _showScrollTop = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (!_languageInitialized) {
      _activeLanguageCode = state.languageCode;
      _liveProgress = state.progressFor(widget.story.id);
      _languageInitialized = true;
    }
    if (!_markedOpened) {
      _markedOpened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          state.markOpened(widget.story.id);
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients || !mounted) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return;
    final fraction = (_scrollController.offset / maxExtent).clamp(0.0, 1.0);
    final shouldShowTop = _scrollController.offset > 280;
    if ((fraction - _liveProgress).abs() >= 0.02 ||
        shouldShowTop != _showScrollTop) {
      setState(() {
        _liveProgress = fraction;
        _showScrollTop = shouldShowTop;
      });
    }
    if (fraction > 0.25) {
      AppStateScope.of(context).updateReadingProgress(widget.story.id, fraction);
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _toggleBookmarkWithFeedback(Story story) async {
    final state = AppStateScope.of(context);
    final wasBookmarked = state.isBookmarked(story.id);
    await state.toggleBookmark(story.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasBookmarked
                ? 'Removed "${story.title}" from saved'
                : 'Saved "${story.title}" for offline reading',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _toggleCompletedWithFeedback(Story story) async {
    final state = AppStateScope.of(context);
    final wasCompleted = state.isCompleted(story.id);
    await state.toggleCompleted(story.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasCompleted
                ? 'Marked as unread'
                : 'Completed "${story.title}" — well read!',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  List<Story> _relatedStories(Story current) {
    final others = StoriesData.all.where((s) => s.id != current.id);
    final sameCategory = others.where((s) => s.category == current.category);
    final sameRegion = others.where(
      (s) => s.category != current.category && s.region == current.region,
    );
    final combined = <Story>[...sameCategory, ...sameRegion];
    return combined.take(3).toList(growable: false);
  }

  void _showFontControls() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? KadhoraColors.darkCard
          : KadhoraColors.cardWhite,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final state = AppStateScope.of(context);
            final percent = (state.fontScale * 100).round();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            state.strings.settingsReaderText,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: KadhoraColors.terracottaOchre,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        IconButton.outlined(
                          tooltip: 'Decrease text size',
                          onPressed: state.fontScale <= AppConstants.minFontScale
                              ? null
                              : () async {
                                  await state.setFontScale(state.fontScale - 0.1);
                                  setModalState(() {});
                                },
                          icon: const Icon(Icons.remove_rounded, size: 18),
                        ),
                        Expanded(
                          child: Slider(
                            value: state.fontScale,
                            min: AppConstants.minFontScale,
                            max: AppConstants.maxFontScale,
                            divisions: 6,
                            label: '$percent%',
                            onChanged: (value) async {
                              await state.setFontScale(value);
                              setModalState(() {});
                            },
                          ),
                        ),
                        IconButton.outlined(
                          tooltip: 'Increase text size',
                          onPressed: state.fontScale >= AppConstants.maxFontScale
                              ? null
                              : () async {
                                  await state.setFontScale(state.fontScale + 0.1);
                                  setModalState(() {});
                                },
                          icon: const Icon(Icons.add_rounded, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Sample: Ancient stories carry timeless wisdom across generations.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 15.5 * state.fontScale,
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          await state.setFontScale(AppConstants.defaultFontScale);
                          setModalState(() {});
                        },
                        child: const Text('Reset to default'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final parchment = isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final story = widget.story;
    final isBookmarked = state.isBookmarked(story.id);
    final isCompleted = state.isCompleted(story.id);
    final originLang = AppLanguage.byCode(story.originLanguageCode);
    final bodySize = 17.0 * state.fontScale;
    final displayProgress = isCompleted ? 1.0 : _liveProgress.clamp(0.0, 1.0);
    final related = _relatedStories(story);
    final quizBest = state.quizResultFor(story.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          story.category.label,
          style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                Formatters.progressPercent(displayProgress),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: primaryAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: strings.settingsReaderText,
            onPressed: _showFontControls,
            icon: const Icon(Icons.text_fields_rounded),
          ),
          IconButton(
            tooltip: strings.bookmarksTab,
            onPressed: () => _toggleBookmarkWithFeedback(story),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                key: ValueKey(isBookmarked),
                color: isBookmarked ? primaryAccent : null,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: displayProgress,
            minHeight: 3,
            backgroundColor: borderColor,
            valueColor: AlwaysStoppedAnimation(primaryAccent),
          ),
        ),
      ),
      floatingActionButton: AnimatedScale(
        scale: _showScrollTop ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: FloatingActionButton.small(
          tooltip: 'Back to top',
          backgroundColor: primaryAccent,
          foregroundColor:
              isDark ? KadhoraColors.inkEspresso : KadhoraColors.ivoryCanvas,
          onPressed: _scrollToTop,
          child: const Icon(Icons.keyboard_arrow_up_rounded),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 48),
            children: [
              // Framed editorial illustration with subtle caption bar
              DecoratedBox(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderColor),
                  boxShadow: isDark ? null : KadhoraColors.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StoryArtworkBanner(
                      story: story,
                      height: 212,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(23),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            size: 13,
                            color: KadhoraColors.terracottaOchre,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${story.state}, ${story.region}  ·  ${story.category.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: muted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                          Text(
                            story.originEra,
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
              const SizedBox(height: 18),

              // Heritage metadata tags
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaBadge(
                    icon: Icons.schedule_outlined,
                    label: Formatters.readingTime(story.readingTimeMinutes),
                  ),
                  _MetaBadge(
                    icon: Icons.translate_rounded,
                    label: originLang.nativeName,
                  ),
                  _MetaBadge(
                    icon: Icons.offline_pin_outlined,
                    label: strings.availableOffline,
                  ),
                  _MetaBadge(
                    icon: Icons.text_fields_rounded,
                    label: '${(state.fontScale * 100).round()}%',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Language switcher when native script localizations exist
              if (story.localizations.isNotEmpty) ...[
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: const Text('English'),
                        selected: _activeLanguageCode == 'en',
                        onSelected: (_) =>
                            setState(() => _activeLanguageCode = 'en'),
                      ),
                      const SizedBox(width: 8),
                      for (final code in story.localizations.keys) ...[
                        ChoiceChip(
                          label: Text(AppLanguage.byCode(code).nativeName),
                          selected: _activeLanguageCode == code,
                          onSelected: (_) =>
                              setState(() => _activeLanguageCode = code),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Text(
                story.displayTitle(_activeLanguageCode),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 26,
                  height: 1.24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                story.displaySubtitle(_activeLanguageCode),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w500,
                  fontSize: 15.5,
                  height: 1.44,
                ),
              ),
              const KadhoraOrnamentDivider(
                padding: EdgeInsets.symmetric(vertical: 20),
              ),

              // Story body inside a warm editorial reading card with drop-cap opening
              Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: borderColor),
                  boxShadow: isDark ? null : KadhoraColors.softShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < story.paragraphs.length; i++) ...[
                      if (i == 0 && story.paragraphs[i].length > 1)
                        _DropCapParagraph(
                          text: story.paragraphs[i],
                          fontSize: bodySize,
                          accentColor: primaryAccent,
                          parchmentColor: parchment,
                          borderColor: borderColor,
                        )
                      else
                        Text(
                          story.paragraphs[i],
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: bodySize,
                            height: 1.8,
                          ),
                        ),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Moral callout card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: parchment,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: KadhoraColors.marigoldGold.withValues(alpha: 0.65),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded,
                            color: primaryAccent, size: 19),
                        const SizedBox(width: 8),
                        Text(
                          strings.moralTitle,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: primaryAccent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      story.displayMoral(_activeLanguageCode),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: bodySize * 0.96,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        height: 1.52,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Cultural heritage note card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.temple_hindu_outlined,
                          color: KadhoraColors.terracottaOchre,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          strings.culturalNoteTitle,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: KadhoraColors.terracottaOchre,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      story.culturalNote,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: muted,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              FilledButton.icon(
                onPressed: () => _toggleCompletedWithFeedback(story),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                icon: Icon(
                  isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                ),
                label: Text(
                  isCompleted ? strings.completedLabel : strings.markCompleted,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => QuizScreen(story: story),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(
                    color: primaryAccent.withValues(alpha: 0.7),
                  ),
                  foregroundColor: primaryAccent,
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(
                  quizBest == null
                      ? 'Take story quiz (3 questions)'
                      : 'Retake quiz (Best: ${quizBest.bestScore}/${quizBest.totalQuestions})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),

              if (related.isNotEmpty) ...[
                const KadhoraOrnamentDivider(
                  padding: EdgeInsets.symmetric(vertical: 22),
                ),
                SectionHeader(
                  title: strings.relatedStories,
                  padding: const EdgeInsets.only(bottom: 12),
                ),
                for (final rel in related) ...[
                  StoryCard(
                    story: rel,
                    languageCode: state.languageCode,
                    isBookmarked: state.isBookmarked(rel.id),
                    isCompleted: state.isCompleted(rel.id),
                    progress: state.progressFor(rel.id),
                    onTap: () => Navigator.of(context)
                        .pushReplacement(AppRoutes.openStory(rel)),
                    onToggleBookmark: () => state.toggleBookmark(rel.id),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DropCapParagraph extends StatelessWidget {
  const _DropCapParagraph({
    required this.text,
    required this.fontSize,
    required this.accentColor,
    required this.parchmentColor,
    required this.borderColor,
  });

  final String text;
  final double fontSize;
  final Color accentColor;
  final Color parchmentColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final firstChar = text[0];
    final rest = text.substring(1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: fontSize * 2.5,
          height: fontSize * 2.65,
          margin: const EdgeInsets.only(right: 12, top: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: parchmentColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: KadhoraColors.marigoldGold.withValues(alpha: 0.7),
            ),
          ),
          child: Text(
            firstChar,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: fontSize * 1.75,
              fontWeight: FontWeight.w700,
              color: accentColor,
              height: 1.0,
            ),
          ),
        ),
        Expanded(
          child: Text(
            rest,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: fontSize,
                  height: 1.8,
                ),
          ),
        ),
      ],
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({this.icon, required this.label});

  final IconData? icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? KadhoraColors.darkSurface : KadhoraColors.parchment,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? KadhoraColors.darkBorder
              : KadhoraColors.borderParchment,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: KadhoraColors.terracottaOchre),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDark
                      ? KadhoraColors.darkText
                      : KadhoraColors.inkEspresso,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
