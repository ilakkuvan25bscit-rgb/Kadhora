import 'package:material_ui/material_ui.dart';

import '../data/quiz_data.dart';
import '../models/story.dart';
import '../models/story_quiz.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.story});

  final Story story;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> _questions;
  late List<int?> _answers;
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _score = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _questions = QuizData.forStory(widget.story);
    _answers = List<int?>.filled(_questions.length, null);
  }

  void _selectOption(int index) {
    if (_answered || _completed) return;
    final question = _questions[_currentIndex];
    setState(() {
      _selectedOption = index;
      _answers[_currentIndex] = index;
      _answered = true;
      if (index == question.correctIndex) {
        _score += 1;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (!_answered) return;
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      final state = AppStateScope.of(context);
      await state.recordQuizResult(
        storyId: widget.story.id,
        score: _score,
        totalQuestions: _questions.length,
      );
      if (!mounted) return;
      setState(() => _completed = true);
    }
  }

  void _retryQuiz() {
    setState(() {
      _answers = List<int?>.filled(_questions.length, null);
      _currentIndex = 0;
      _selectedOption = null;
      _answered = false;
      _score = 0;
      _completed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Story Quiz',
          style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
        ),
        bottom: _completed
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: (_currentIndex + (_answered ? 1 : 0)) /
                      _questions.length,
                  minHeight: 3,
                  backgroundColor: borderColor,
                  valueColor: AlwaysStoppedAnimation(primaryAccent),
                ),
              ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: _completed
              ? _buildCompletionView(context)
              : _buildQuestionView(context),
        ),
      ),
    );
  }

  Widget _buildQuestionView(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final question = _questions[_currentIndex];
    final isCorrect =
        _answered && _selectedOption == question.correctIndex;

    return ListView(
      key: ValueKey('q_$_currentIndex'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        // Framed editorial question card
        DecoratedBox(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor),
            boxShadow: isDark ? null : KadhoraColors.cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? KadhoraColors.darkSurface
                            : KadhoraColors.parchment,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Text(
                        'Question ${_currentIndex + 1} of ${_questions.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: KadhoraColors.terracottaOchre,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Score: $_score',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isDark
                            ? KadhoraColors.marigoldGold
                            : KadhoraColors.templeCrimson,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${widget.story.title} · ${widget.story.state}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const KadhoraOrnamentDivider(
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                Text(
                  question.prompt,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 20.5,
                    height: 1.32,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        for (var i = 0; i < question.options.length; i++) ...[
          _OptionTile(
            label: question.options[i],
            optionLetter: String.fromCharCode(65 + i),
            selected: _selectedOption == i,
            answered: _answered,
            isCorrectAnswer: i == question.correctIndex,
            cardColor: cardColor,
            borderColor: borderColor,
            onTap: () => _selectOption(i),
          ),
          const SizedBox(height: 12),
        ],
        if (_answered) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isCorrect
                  ? const Color(0x1615803D)
                  : const Color(0x148F3026),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCorrect
                    ? const Color(0xFF15803D).withValues(alpha: 0.5)
                    : KadhoraColors.templeCrimson.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: isCorrect
                      ? const Color(0xFF15803D)
                      : KadhoraColors.templeCrimson,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect ? 'Correct!' : 'Not quite right',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isCorrect
                              ? const Color(0xFF15803D)
                              : KadhoraColors.templeCrimson,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        question.explanation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? KadhoraColors.darkText
                              : KadhoraColors.inkEspresso,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _nextQuestion,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: Icon(
              _currentIndex + 1 < _questions.length
                  ? Icons.arrow_forward_rounded
                  : Icons.emoji_events_outlined,
            ),
            label: Text(
              _currentIndex + 1 < _questions.length
                  ? 'Next question'
                  : 'See results',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ] else ...[
          const SizedBox(height: 10),
          Text(
            'Tap an option above to check your answer.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ],
    );
  }

  Widget _buildCompletionView(BuildContext context) {
    final theme = Theme.of(context);
    final state = AppStateScope.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final total = _questions.length;
    final fraction = total <= 0 ? 0.0 : (_score / total).clamp(0.0, 1.0);
    final percent = (fraction * 100).round();
    final result = state.quizResultFor(widget.story.id);
    final best = result?.bestScore ?? _score;
    final attempts = result?.attempts ?? 1;
    final rank = switch (_score) {
      3 => 'Heritage Scholar',
      2 => 'Story Keeper',
      _ => 'Rising Reader',
    };

    return SingleChildScrollView(
      key: const ValueKey('quiz_done'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: KadhoraColors.marigoldGold.withValues(alpha: 0.7),
                width: 1.2,
              ),
              boxShadow: isDark ? null : KadhoraColors.cardShadow,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Score Ring
                  SizedBox(
                    width: 108,
                    height: 108,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 108,
                          height: 108,
                          child: CircularProgressIndicator(
                            value: fraction,
                            strokeWidth: 7,
                            backgroundColor: borderColor,
                            valueColor: AlwaysStoppedAnimation(primaryAccent),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_score / $total',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 22,
                                color: primaryAccent,
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    rank,
                    style: theme.textTheme.headlineSmall?.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.story.title} · Attempt #$attempts',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const KadhoraOrnamentDivider(
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ScoreStat(label: 'Score', value: '$_score / $total'),
                      Container(width: 1, height: 34, color: borderColor),
                      _ScoreStat(label: 'Accuracy', value: '$percent%'),
                      Container(width: 1, height: 34, color: borderColor),
                      _ScoreStat(label: 'Best', value: '$best / $total'),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _retryQuiz,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Retry quiz'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to story'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Answer Review Breakdown
          DecoratedBox(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: isDark ? null : KadhoraColors.softShadow,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Answer Review',
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 16.5),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < _questions.length; i++) ...[
                    Builder(
                      builder: (context) {
                        final q = _questions[i];
                        final right = _answers[i] == q.correctIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                right
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                size: 18,
                                color: right
                                    ? const Color(0xFF15803D)
                                    : KadhoraColors.templeCrimson,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Q${i + 1}: ${q.prompt}',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                        color: isDark
                                            ? KadhoraColors.darkText
                                            : KadhoraColors.inkEspresso,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Answer: ${q.options[q.correctIndex]}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: muted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (i + 1 < _questions.length) const Divider(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.optionLetter,
    required this.selected,
    required this.answered,
    required this.isCorrectAnswer,
    required this.cardColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final String optionLetter;
  final bool selected;
  final bool answered;
  final bool isCorrectAnswer;
  final Color cardColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color bg = cardColor;
    Color stroke = borderColor;
    Color badgeColor = KadhoraColors.terracottaOchre;

    if (answered) {
      if (isCorrectAnswer) {
        bg = const Color(0x1415803D);
        stroke = const Color(0xFF15803D);
        badgeColor = const Color(0xFF15803D);
      } else if (selected) {
        bg = const Color(0x148F3026);
        stroke = KadhoraColors.templeCrimson;
        badgeColor = KadhoraColors.templeCrimson;
      }
    } else if (selected) {
      stroke = KadhoraColors.templeCrimson;
      badgeColor = KadhoraColors.templeCrimson;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: stroke,
          width: (answered && (isCorrectAnswer || selected)) ? 1.5 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: answered ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    optionLetter,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: badgeColor,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
                if (answered && isCorrectAnswer)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF15803D),
                    size: 20,
                  )
                else if (answered && selected && !isCorrectAnswer)
                  const Icon(
                    Icons.cancel_rounded,
                    color: KadhoraColors.templeCrimson,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreStat extends StatelessWidget {
  const _ScoreStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            color: KadhoraColors.templeCrimson,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
