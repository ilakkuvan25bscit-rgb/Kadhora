class ReadingProgress {
  const ReadingProgress({
    required this.storyId,
    required this.fraction,
    required this.completed,
    required this.updatedAt,
  });

  final String storyId;
  final double fraction;
  final bool completed;
  final DateTime updatedAt;

  ReadingProgress copyWith({
    double? fraction,
    bool? completed,
    DateTime? updatedAt,
  }) {
    return ReadingProgress(
      storyId: storyId,
      fraction: fraction ?? this.fraction,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storyId': storyId,
      'fraction': fraction.clamp(0.0, 1.0),
      'completed': completed,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ReadingProgress.fromJson(Map<String, dynamic> json) {
    return ReadingProgress(
      storyId: json['storyId'] as String? ?? '',
      fraction: (json['fraction'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.0,
      completed: json['completed'] as bool? ?? false,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
