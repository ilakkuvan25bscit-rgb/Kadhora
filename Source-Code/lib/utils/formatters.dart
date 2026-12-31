abstract final class Formatters {
  static String readingTime(int minutes) => '$minutes min read';

  static String progressPercent(double fraction) {
    final pct = (fraction.clamp(0.0, 1.0) * 100).round();
    return '$pct%';
  }

  static String completionSummary(int completed, int total) {
    if (total <= 0) return '0 / 0';
    return '$completed / $total';
  }
}
