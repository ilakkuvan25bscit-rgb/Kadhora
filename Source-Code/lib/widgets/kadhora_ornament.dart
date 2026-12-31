import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Subtle Indian heritage hairline divider with a centered marigold diamond motif.
class KadhoraOrnamentDivider extends StatelessWidget {
  const KadhoraOrnamentDivider({
    super.key,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
    this.color,
    this.accentColor,
  });

  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor =
        color ?? (isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment);
    final gemColor = accentColor ?? KadhoraColors.marigoldGold;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: lineColor)),
          const SizedBox(width: 10),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: lineColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Transform.rotate(
            angle: 0.785398, // 45 deg
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: gemColor,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: lineColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: lineColor)),
        ],
      ),
    );
  }
}

/// Framed editorial brand crest for KADHORA headers.
class KadhoraBrandMark extends StatelessWidget {
  const KadhoraBrandMark({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: KadhoraColors.templeCrimson,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: KadhoraColors.marigoldGold.withValues(alpha: 0.75),
          width: 1.4,
        ),
        boxShadow: KadhoraColors.softShadow,
      ),
      child: Icon(
        Icons.auto_stories_rounded,
        color: KadhoraColors.ivoryCanvas,
        size: size * 0.52,
      ),
    );
  }
}
