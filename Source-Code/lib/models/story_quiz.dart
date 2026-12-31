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

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        storyId: json['storyId'] as String? ?? '',
        bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
        totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 3,
        attempts: (json['attempts'] as num?)?.toInt() ?? 1,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}
