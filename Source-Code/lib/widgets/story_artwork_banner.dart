import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../theme/app_theme.dart';

/// Displays each story's bespoke hand-painted storybook illustration when
/// bundled, using resolution-aware decoding, smooth reveal, and a framed
/// heritage mandala fallback if an asset is absent or fails to load.
class StoryArtworkBanner extends StatelessWidget {
  const StoryArtworkBanner({
    super.key,
    required this.story,
    this.height = 140,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.showRegionBadge = true,
  });

  final Story story;
  final double height;
  final BorderRadius borderRadius;
  final bool showRegionBadge;

  static const List<Color> _surfaceCycle = [
    KadhoraColors.templeCrimson,
    KadhoraColors.terracottaOchre,
    Color(0xFF5C4028),
    Color(0xFF6B3529),
    Color(0xFF8C5327),
  ];

  Color _heritageTone(Story story) {
    final index =
        story.id.codeUnits.fold<int>(0, (a, b) => a + b) % _surfaceCycle.length;
    return _surfaceCycle[index];
  }

  Widget _buildMandalaFallback() {
    final baseTone = _heritageTone(story);
    final isLarge = height >= 160;
    return ColoredBox(
      color: baseTone,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _HeritageArchPainter(
              strokeColor: KadhoraColors.ivoryCanvas.withValues(alpha: 0.14),
              goldColor: KadhoraColors.marigoldGold.withValues(alpha: 0.28),
            ),
          ),
          Center(
            child: Container(
              width: isLarge ? 74 : (height <= 80 ? 40 : 48),
              height: isLarge ? 74 : (height <= 80 ? 40 : 48),
              decoration: BoxDecoration(
                color: KadhoraColors.ivoryCanvas.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: KadhoraColors.marigoldGold.withValues(alpha: 0.55),
                  width: 1.2,
                ),
              ),
              child: Icon(
                story.icon,
                color: KadhoraColors.ivoryCanvas,
                size: isLarge ? 36 : (height <= 80 ? 20 : 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = story.imageAsset;
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: KadhoraColors.borderParchment.withValues(alpha: 0.7),
            width: 0.8,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (asset != null)
              LayoutBuilder(
                builder: (context, constraints) {
                  final rawWidth = constraints.maxWidth.isFinite
                      ? constraints.maxWidth * dpr
                      : 960.0;
                  final cacheWidth = rawWidth.round().clamp(160, 1280);
                  return Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    cacheWidth: cacheWidth,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    semanticLabel: story.title,
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                      if (wasSynchronouslyLoaded || frame != null) {
                        return AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(milliseconds: 220),
                          child: child,
                        );
                      }
                      return _buildMandalaFallback();
                    },
                    errorBuilder: (_, _, _) => _buildMandalaFallback(),
                  );
                },
              )
            else
              _buildMandalaFallback(),
            if (showRegionBadge)
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: KadhoraColors.ivoryCanvas.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: KadhoraColors.borderParchment),
                  ),
                  child: Text(
                    story.state,
                    style: const TextStyle(
                      color: KadhoraColors.inkEspresso,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeritageArchPainter extends CustomPainter {
  const _HeritageArchPainter({
    required this.strokeColor,
    required this.goldColor,
  });

  final Color strokeColor;
  final Color goldColor;

  @override
  void paint(Canvas canvas, Size size) {
    final framePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final accentPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final insetRect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(insetRect, const Radius.circular(12)),
      framePaint,
    );

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.44;
    canvas.drawCircle(center, radius, framePaint);
    canvas.drawCircle(center, radius * 1.24, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _HeritageArchPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.goldColor != goldColor;
}
