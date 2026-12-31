import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../models/story.dart';
import '../utils/formatters.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/story_artwork_banner.dart';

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (!_languageInitialized) {
      _activeLanguageCode = state.languageCode;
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
    if (fraction > 0.25) {
      AppStateScope.of(context).updateReadingProgress(widget.story.id, fraction);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _showFontControls() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final state = AppStateScope.of(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.strings.settingsReaderText,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('A', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Slider(
                            value: state.fontScale,
                            min: AppConstants.minFontScale,
                            max: AppConstants.maxFontScale,
                            divisions: 6,
                            label: '${(state.fontScale * 100).round()}%',
                            onChanged: (value) async {
                              await state.setFontScale(value);
                              setModalState(() {});
                            },
                          ),
                        ),
                        const Text('A', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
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
    final colors = theme.colorScheme;
    final story = widget.story;
    final isBookmarked = state.isBookmarked(story.id);
    final isCompleted = state.isCompleted(story.id);
    final originLang = AppLanguage.byCode(story.originLanguageCode);
    final bodySize = 17.0 * state.fontScale;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          story.category.label,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: strings.settingsReaderText,
            onPressed: _showFontControls,
            icon: const Icon(Icons.text_fields),
          ),
          IconButton(
            tooltip: strings.bookmarksTab,
            onPressed: () => state.toggleBookmark(story.id),
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isBookmarked ? colors.primary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          StoryArtworkBanner(
            story: story,
            height: 190,
            borderRadius: BorderRadius.circular(24),
          ),
          const SizedBox(height: 20),

          // Metadata row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.location_on_outlined, size: 16),
                label: Text('${story.state}, ${story.region}'),
              ),
              Chip(
                avatar: const Icon(Icons.schedule_outlined, size: 16),
                label: Text(Formatters.readingTime(story.readingTimeMinutes)),
              ),
              Chip(
                avatar: const Icon(Icons.translate_outlined, size: 16),
                label: Text(originLang.nativeName),
              ),
              Chip(
                label: Text(story.originEra),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Language toggle for story title/moral if multiple localizations exist
          if (story.localizations.isNotEmpty) ...[
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ChoiceChip(
                    label: const Text('English'),
                    selected: _activeLanguageCode == 'en',
                    onSelected: (_) => setState(() => _activeLanguageCode = 'en'),
                  ),
                  const SizedBox(width: 8),
                  for (final code in story.localizations.keys) ...[
                    ChoiceChip(
                      label: Text(AppLanguage.byCode(code).nativeName),
                      selected: _activeLanguageCode == code,
                      onSelected: (_) => setState(() => _activeLanguageCode = code),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          Text(
            story.displayTitle(_activeLanguageCode),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            story.displaySubtitle(_activeLanguageCode),
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: colors.outlineVariant.withValues(alpha: 0.6)),
          const SizedBox(height: 18),

          // Story body
          for (final paragraph in story.paragraphs) ...[
            Text(
              paragraph,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: bodySize,
                height: 1.72,
              ),
            ),
            const SizedBox(height: 18),
          ],

          // Moral card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      strings.moralTitle,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  story.displayMoral(_activeLanguageCode),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: bodySize * 0.94,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Cultural heritage note
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.secondaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.temple_hindu_outlined, color: colors.secondary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      strings.culturalNoteTitle,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  story.culturalNote,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Completion action
          FilledButton.icon(
            onPressed: () => state.toggleCompleted(story.id),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: Icon(
              isCompleted ? Icons.check_circle : Icons.check_circle_outline,
            ),
            label: Text(
              isCompleted ? strings.completedLabel : strings.markCompleted,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
