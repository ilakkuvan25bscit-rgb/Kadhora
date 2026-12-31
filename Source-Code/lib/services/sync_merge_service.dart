import '../data/stories_data.dart';
import '../models/reading_progress.dart';
import '../models/story_quiz.dart';

class SyncMergeReport {
  const SyncMergeReport({
    required this.mergedBookmarks,
    required this.mergedCompleted,
    required this.mergedProgress,
    required this.mergedQuizzes,
    required this.conflictsResolved,
  });

  final Set<String> mergedBookmarks;
  final Set<String> mergedCompleted;
  final Map<String, ReadingProgress> mergedProgress;
  final Map<String, QuizResult> mergedQuizzes;
  final int conflictsResolved;
}

/// Pure, deterministic conflict-resolution helpers for local/remote sync.
/// Protects local user data by never discarding higher progress, completed
/// flags, or better quiz scores when reconciling stale snapshots.
abstract final class SyncMergeService {
  static final Set<String> _validIds = StoriesData.all.map((s) => s.id).toSet();

  static Set<String> mergeIdSets(Iterable<String> local, Iterable<String> remote) {
    final result = <String>{};
    for (final id in local) {
      if (_validIds.contains(id)) result.add(id);
    }
    for (final id in remote) {
      if (_validIds.contains(id)) result.add(id);
    }
    return result;
  }

  static (Map<String, ReadingProgress>, int) mergeProgress(
    Map<String, ReadingProgress> local,
    Map<String, ReadingProgress> remote,
  ) {
    final merged = <String, ReadingProgress>{};
    var conflicts = 0;

    for (final entry in local.entries) {
      if (_validIds.contains(entry.key)) {
        merged[entry.key] = entry.value;
      }
    }

    for (final entry in remote.entries) {
      if (!_validIds.contains(entry.key)) continue;
      final existing = merged[entry.key];
      if (existing == null) {
        merged[entry.key] = entry.value;
        continue;
      }

      conflicts += 1;
      final completed = existing.completed || entry.value.completed;
      final fraction = completed
          ? 1.0
          : (existing.fraction >= entry.value.fraction
              ? existing.fraction
              : entry.value.fraction);
      final updatedAt = existing.updatedAt.isAfter(entry.value.updatedAt)
          ? existing.updatedAt
          : entry.value.updatedAt;

      merged[entry.key] = ReadingProgress(
        storyId: entry.key,
        fraction: fraction,
        completed: completed,
        updatedAt: updatedAt,
      );
    }
    return (merged, conflicts);
  }

  static (Map<String, QuizResult>, int) mergeQuizResults(
    Map<String, QuizResult> local,
    Map<String, QuizResult> remote,
  ) {
    final merged = <String, QuizResult>{};
    var conflicts = 0;

    for (final entry in local.entries) {
      if (_validIds.contains(entry.key)) {
        merged[entry.key] = entry.value;
      }
    }

    for (final entry in remote.entries) {
      if (!_validIds.contains(entry.key)) continue;
      final existing = merged[entry.key];
      if (existing == null) {
        merged[entry.key] = entry.value;
        continue;
      }

      conflicts += 1;
      final bestScore = existing.bestScore >= entry.value.bestScore
          ? existing.bestScore
          : entry.value.bestScore;
      final totalQuestions = existing.totalQuestions >= entry.value.totalQuestions
          ? existing.totalQuestions
          : entry.value.totalQuestions;
      final attempts = existing.attempts >= entry.value.attempts
          ? existing.attempts
          : entry.value.attempts;
      final updatedAt = existing.updatedAt.isAfter(entry.value.updatedAt)
          ? existing.updatedAt
          : entry.value.updatedAt;

      merged[entry.key] = QuizResult(
        storyId: entry.key,
        bestScore: bestScore,
        totalQuestions: totalQuestions,
        attempts: attempts,
        updatedAt: updatedAt,
      );
    }
    return (merged, conflicts);
  }

  static SyncMergeReport reconcileSnapshot({
    required Set<String> localBookmarks,
    required Set<String> remoteBookmarks,
    required Set<String> localCompleted,
    required Set<String> remoteCompleted,
    required Map<String, ReadingProgress> localProgress,
    required Map<String, ReadingProgress> remoteProgress,
    required Map<String, QuizResult> localQuizzes,
    required Map<String, QuizResult> remoteQuizzes,
  }) {
    final (mergedProgress, progressConflicts) =
        mergeProgress(localProgress, remoteProgress);
    final (mergedQuizzes, quizConflicts) =
        mergeQuizResults(localQuizzes, remoteQuizzes);

    return SyncMergeReport(
      mergedBookmarks: mergeIdSets(localBookmarks, remoteBookmarks),
      mergedCompleted: mergeIdSets(localCompleted, remoteCompleted),
      mergedProgress: mergedProgress,
      mergedQuizzes: mergedQuizzes,
      conflictsResolved: progressConflicts + quizConflicts,
    );
  }
}
