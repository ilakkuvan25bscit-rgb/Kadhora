import '../models/story.dart';
import '../models/story_quiz.dart';
import 'stories_data.dart';

abstract final class QuizData {
  /// Generates 3 deterministic, meaningful multiple-choice questions for any
  /// of the 30 KADHORA folk stories using real cultural metadata from the catalog.
  static List<QuizQuestion> forStory(Story story) {
    final others =
        StoriesData.all.where((s) => s.id != story.id).toList(growable: false);

    // 1. State / regional heritage question
    final otherStates = others
        .map((s) => s.state)
        .where((st) => st != story.state)
        .toSet()
        .toList()
      ..sort();
    final stateOptions = _buildOptions(
      correct: story.state,
      distractors: otherStates,
      seed: story.id.length + 3,
    );

    // 2. Folk tradition / collection question
    final otherCategories = StoryCategory.values
        .map((c) => c.label)
        .where((label) => label != story.category.label)
        .toList();
    final categoryOptions = _buildOptions(
      correct: story.category.label,
      distractors: otherCategories,
      seed: story.id.codeUnitAt(0) + 7,
    );

    // 3. Moral of the story question
    final otherMorals = others
        .map((s) => s.moral)
        .where((m) => m != story.moral && m.isNotEmpty)
        .toSet()
        .toList();
    final moralOptions = _buildOptions(
      correct: story.moral,
      distractors: otherMorals,
      seed: story.readingTimeMinutes + story.id.codeUnitAt(story.id.length - 1),
    );

    return [
      QuizQuestion(
        prompt: 'Which Indian state is associated with "${story.title}"?',
        options: stateOptions.$1,
        correctIndex: stateOptions.$2,
        explanation:
            '"${story.title}" comes from ${story.state} (${story.region}).',
      ),
      QuizQuestion(
        prompt: 'Which folk storytelling tradition does "${story.title}" belong to?',
        options: categoryOptions.$1,
        correctIndex: categoryOptions.$2,
        explanation:
            'This tale is part of the ${story.category.label} tradition (${story.originEra}).',
      ),
      QuizQuestion(
        prompt: 'What is the core moral taught by "${story.title}"?',
        options: moralOptions.$1,
        correctIndex: moralOptions.$2,
        explanation: 'Moral: ${story.moral}',
      ),
    ];
  }

  static (List<String>, int) _buildOptions({
    required String correct,
    required List<String> distractors,
    required int seed,
  }) {
    final chosen = <String>[];
    final len = distractors.length;
    for (var i = 0; i < len && chosen.length < 3; i++) {
      final candidate = distractors[(seed + i) % len];
      if (!chosen.contains(candidate) && candidate != correct) {
        chosen.add(candidate);
      }
    }
    final all = [...chosen, correct];
    // Deterministic rotation so correct answer position varies naturally
    final shift = seed % all.length;
    final rotated = List<String>.generate(
      all.length,
      (index) => all[(index + shift) % all.length],
    );
    return (rotated, rotated.indexOf(correct));
  }
}
