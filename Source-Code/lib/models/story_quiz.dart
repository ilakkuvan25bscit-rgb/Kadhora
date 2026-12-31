class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class QuizResult {
  const QuizResult({
    required this.storyId,
    required this.bestScore,
    required this.totalQuestions,
    required this.attempts,
    required this.updatedAt,
  });

  final String storyId;
  final int bestScore;
  final int totalQuestions;
  final int attempts;
  final DateTime updatedAt;

  double get accuracy =>
      totalQuestions <= 0 ? 0.0 : (bestScore / totalQuestions).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'storyId': storyId,
        'bestScore': bestScore,
        'totalQuestions': totalQuestions,
        'attempts': attempts,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    final rawTotal = (json['totalQuestions'] as num?)?.toInt() ?? 3;
    final safeTotal = rawTotal < 1 ? 3 : rawTotal;
    final rawBest = (json['bestScore'] as num?)?.toInt() ?? 0;
    final safeBest = rawBest.clamp(0, safeTotal);
    final rawAttempts = (json['attempts'] as num?)?.toInt() ?? 1;
    final safeAttempts = rawAttempts < 1 ? 1 : rawAttempts;
    return QuizResult(
      storyId: json['storyId'] as String? ?? '',
      bestScore: safeBest,
      totalQuestions: safeTotal,
      attempts: safeAttempts,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
