import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Full-screen custom-painted Indian village festival at night featuring a
/// sprawling banyan tree, draped marigold garlands, glowing paper lanterns,
/// folk performers, villagers, traditional terracotta houses, and flickering
/// brass oil lamps.
class VillageFestivalScene extends StatelessWidget {
  const VillageFestivalScene({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _VillageFestivalPainter(phase: animation.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _VillageFestivalPainter extends CustomPainter {
  const _VillageFestivalPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = phase * 2 * math.pi;

    // 1. Night sky backdrop
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0B0A14),
          Color(0xFF1A1423),
          Color(0xFF2B1A1B),
          Color(0xFF1D1310),
        ],
        stops: [0.0, 0.42, 0.74, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // 2. Twinkling stars
    final starSeed = [
      const Offset(0.08, 0.06), const Offset(0.18, 0.12), const Offset(0.27, 0.05),
      const Offset(0.35, 0.15), const Offset(0.46, 0.08), const Offset(0.57, 0.04),
      const Offset(0.68, 0.13), const Offset(0.89, 0.09), const Offset(0.93, 0.19),
      const Offset(0.14, 0.24), const Offset(0.41, 0.22), const Offset(0.62, 0.20),
      const Offset(0.76, 0.26), const Offset(0.05, 0.17), const Offset(0.51, 0.14),
      const Offset(0.84, 0.23), const Offset(0.31, 0.28), const Offset(0.71, 0.07),
    ];
    for (var i = 0; i < starSeed.length; i++) {
      final p = starSeed[i];
      final twinkle = 0.45 + 0.55 * math.sin(t * (1.2 + (i % 3) * 0.4) + i);
      final paint = Paint()
        ..color = KadhoraColors.ivoryCanvas.withValues(alpha: 0.35 + 0.5 * twinkle);
      canvas.drawCircle(Offset(p.dx * w, p.dy * h), (i % 3 == 0) ? 1.8 : 1.1, paint);
    }

    // 3. Glowing crescent moon
    final moonCenter = Offset(w * 0.78, h * 0.13);
    final moonHalo = Paint()
      ..shader = RadialGradient(
        colors: [
          KadhoraColors.marigoldGold.withValues(alpha: 0.28),
          KadhoraColors.marigoldGold.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: 68));
    canvas.drawCircle(moonCenter, 68, moonHalo);
    canvas.saveLayer(Rect.fromCircle(center: moonCenter, radius: 32), Paint());
    canvas.drawCircle(
      moonCenter,
      20,
      Paint()..color = const Color(0xFFFFEFC4),
    );
    canvas.drawCircle(
      moonCenter.translate(8, -5),
      18,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    // 4. Horizon hills & distant temple gopuram silhouette
    final horizonY = h * 0.72;
    final hillPaint = Paint()..color = const Color(0xFF171012);
    final hillPath = Path()
      ..moveTo(0, h)
      ..lineTo(0, horizonY)
      ..quadraticBezierTo(w * 0.22, horizonY - 40, w * 0.45, horizonY - 10)
      ..quadraticBezierTo(w * 0.72, horizonY + 18, w, horizonY - 26)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hillPath, hillPaint);

    // Distant temple gopuram on right horizon
    _drawGopuram(canvas, w * 0.72, horizonY - 6, 46, 68);

    // 5. Traditional village houses with glowing windows & terracotta roofs
    _drawVillageHouse(canvas, w * 0.03, horizonY + 6, w * 0.24, 56);
    _drawVillageHouse(canvas, w * 0.76, horizonY + 14, w * 0.22, 52);

    // 6. Sprawling ancient banyan tree (center-left hero framing)
    _drawBanyanTree(canvas, w, h, horizonY, t);

    // 7. Draped marigold garlands (torans) across scene
    _drawMarigoldGarland(
      canvas,
      Offset(0, h * 0.19),
      Offset(w * 0.52, h * 0.25),
      12,
      t,
    );
    _drawMarigoldGarland(
      canvas,
      Offset(w * 0.48, h * 0.25),
      Offset(w, h * 0.17),
      12,
      t + 1.0,
    );
    _drawMarigoldGarland(
      canvas,
      Offset(w * 0.06, horizonY - 38),
      Offset(w * 0.30, horizonY - 22),
      8,
      t + 2.0,
    );

    // 8. Swaying hanging paper lanterns
    final lanterns = [
      (Offset(w * 0.14, h * 0.24), 10.0, KadhoraColors.marigoldGold),
      (Offset(w * 0.28, h * 0.27), 9.0, KadhoraColors.terracottaOchre),
      (Offset(w * 0.41, h * 0.26), 11.0, const Color(0xFFFFD166)),
      (Offset(w * 0.61, h * 0.27), 10.0, KadhoraColors.terracottaOchre),
      (Offset(w * 0.75, h * 0.24), 9.0, KadhoraColors.marigoldGold),
      (Offset(w * 0.89, h * 0.22), 10.5, const Color(0xFFE07A5F)),
    ];
    for (var i = 0; i < lanterns.length; i++) {
      final (basePos, radius, color) = lanterns[i];
      final swayX = math.sin(t * 1.1 + i * 0.9) * 3.5;
      final pos = basePos.translate(swayX, 0);
      final glow = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.42),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: pos, radius: radius * 3.1));
      canvas.drawCircle(pos, radius * 3.1, glow);
      canvas.drawLine(
        pos.translate(0, -18),
        pos.translate(0, -radius),
        Paint()
          ..color = const Color(0xFF4A3728)
          ..strokeWidth = 1.0,
      );
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: radius * 1.65, height: radius * 2.0),
        Paint()..color = color,
      );
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: radius * 0.7, height: radius * 1.3),
        Paint()..color = KadhoraColors.ivoryCanvas.withValues(alpha: 0.55),
      );
    }

    // 9. Warm village courtyard ground
    final groundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF281914),
          Color(0xFF1A100D),
          Color(0xFF110A08),
        ],
      ).createShader(Rect.fromLTWH(0, horizonY + 26, w, h - horizonY));
    canvas.drawRect(Rect.fromLTWH(0, horizonY + 26, w, h - horizonY), groundPaint);

    // Subtle warm festival courtyard glow around performers
    final courtGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          KadhoraColors.marigoldGold.withValues(alpha: 0.22),
          KadhoraColors.terracottaOchre.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.5, horizonY + 56), radius: w * 0.42));
    canvas.drawCircle(Offset(w * 0.5, horizonY + 56), w * 0.42, courtGlow);

    // 10. Folk performers & gathered villagers
    final stageY = horizonY + 58;
    _drawSilhouettePerson(canvas, w * 0.30, stageY, 26, dancer: false, facingRight: true, t: t);
    _drawSilhouettePerson(canvas, w * 0.38, stageY + 2, 24, dancer: false, facingRight: true, t: t);
    // Center performers with raised dancing arms & flowing dhoti/saree arcs
    _drawSilhouettePerson(canvas, w * 0.46, stageY - 4, 30, dancer: true, facingRight: true, t: t);
    _drawSilhouettePerson(canvas, w * 0.55, stageY - 2, 29, dancer: true, facingRight: false, t: t + 1.2);
    // Drummers & villagers
    _drawSilhouettePerson(canvas, w * 0.64, stageY + 3, 25, dancer: false, facingRight: false, t: t);
    _drawSilhouettePerson(canvas, w * 0.72, stageY + 1, 24, dancer: false, facingRight: false, t: t);

    // 11. Foreground stone edge & flickering brass oil lamps (diyas)
    final stepY = h * 0.88;
    canvas.drawRect(
      Rect.fromLTWH(0, stepY, w, h - stepY),
      Paint()..color = const Color(0xFF140D0A),
    );
    canvas.drawLine(
      Offset(0, stepY),
      Offset(w, stepY),
      Paint()
        ..color = KadhoraColors.marigoldGold.withValues(alpha: 0.25)
        ..strokeWidth = 1.2,
    );

    final lampPositions = [0.12, 0.26, 0.41, 0.59, 0.74, 0.88];
    for (var i = 0; i < lampPositions.length; i++) {
      final lx = w * lampPositions[i];
      final ly = stepY + (i.isEven ? 6 : 12);
      _drawBrassLamp(canvas, Offset(lx, ly), t + i * 0.85);
    }

    // 12. Subtle drifting golden dust embers
    for (var i = 0; i < 10; i++) {
      final progress = (phase + i * 0.13) % 1.0;
      final ex = w * (0.1 + (i * 0.085)) + math.sin(t + i) * 8;
      final ey = h * (0.85 - progress * 0.65);
      final alpha = math.sin(progress * math.pi) * 0.45;
      canvas.drawCircle(
        Offset(ex, ey),
        1.5,
        Paint()..color = KadhoraColors.marigoldGold.withValues(alpha: alpha),
      );
    }
  }

  void _drawGopuram(Canvas canvas, double cx, double baseY, double width, double height) {
    final paint = Paint()..color = const Color(0xFF1F1415);
    final tiers = 4;
    for (var i = 0; i < tiers; i++) {
      final f = i / tiers;
      final tw = width * (1 - f * 0.62);
      final th = height / tiers;
      final ty = baseY - (i + 1) * th;
      canvas.drawRect(Rect.fromLTWH(cx - tw / 2, ty, tw, th + 1), paint);
    }
    // Small golden kalasam tip
    canvas.drawCircle(
      Offset(cx, baseY - height - 3),
      2.2,
      Paint()..color = KadhoraColors.marigoldGold.withValues(alpha: 0.65),
    );
  }

  void _drawVillageHouse(Canvas canvas, double x, double baseY, double w, double h) {
    final wallPaint = Paint()..color = const Color(0xFF2B1C16);
    final roofPaint = Paint()..color = const Color(0xFF5A251E);
    final bodyTop = baseY - h * 0.55;
    canvas.drawRect(Rect.fromLTWH(x, bodyTop, w, h * 0.85), wallPaint);

    final roof = Path()
      ..moveTo(x - 6, bodyTop + 2)
      ..lineTo(x + w * 0.16, bodyTop - h * 0.35)
      ..lineTo(x + w * 0.84, bodyTop - h * 0.35)
      ..lineTo(x + w + 6, bodyTop + 2)
      ..close();
    canvas.drawPath(roof, roofPaint);

    // Warm lit window & doorway
    final winPaint = Paint()..color = KadhoraColors.marigoldGold.withValues(alpha: 0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + w * 0.2, bodyTop + 10, w * 0.2, h * 0.26),
        const Radius.circular(3),
      ),
      winPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + w * 0.58, bodyTop + 12, w * 0.22, h * 0.42),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF140C09),
    );
  }

  void _drawBanyanTree(Canvas canvas, double w, double h, double horizonY, double t) {
    final trunkPaint = Paint()..color = const Color(0xFF160E0D);
    final trunkX = w * 0.19;
    final trunkPath = Path()
      ..moveTo(trunkX - 24, horizonY + 34)
      ..quadraticBezierTo(trunkX - 10, horizonY - 40, trunkX - 18, h * 0.32)
      ..lineTo(trunkX + 18, h * 0.32)
      ..quadraticBezierTo(trunkX + 14, horizonY - 38, trunkX + 30, horizonY + 34)
      ..close();
    canvas.drawPath(trunkPath, trunkPaint);

    // Hanging aerial banyan roots swaying subtly
    final rootPaint = Paint()
      ..color = const Color(0xFF221513)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 6; i++) {
      final rx = w * (0.06 + i * 0.085);
      final sway = math.sin(t * 0.8 + i) * 3.0;
      final path = Path()
        ..moveTo(rx, h * 0.32)
        ..quadraticBezierTo(rx + sway, h * 0.48, rx - sway * 0.5, horizonY + 26);
      canvas.drawPath(path, rootPaint);
    }

    // Lush layered banyan canopy arching over the left/top
    final canopyDark = Paint()..color = const Color(0xFF121210);
    final canopyWarm = Paint()..color = const Color(0xFF1B1B15);
    canvas.drawOval(Rect.fromLTWH(-w * 0.12, h * 0.10, w * 0.72, h * 0.24), canopyDark);
    canvas.drawOval(Rect.fromLTWH(w * 0.12, h * 0.14, w * 0.56, h * 0.20), canopyWarm);
    canvas.drawOval(Rect.fromLTWH(-w * 0.05, h * 0.20, w * 0.40, h * 0.16), canopyDark);
  }

  void _drawMarigoldGarland(
    Canvas canvas,
    Offset start,
    Offset end,
    int count,
    double t,
  ) {
    final control = Offset(
      (start.dx + end.dx) / 2,
      math.max(start.dy, end.dy) + 26 + math.sin(t * 0.9) * 2.5,
    );
    final stringPath = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(
      stringPath,
      Paint()
        ..color = const Color(0xFF5C4028)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    for (var i = 0; i <= count; i++) {
      final u = i / count;
      final x = (1 - u) * (1 - u) * start.dx +
          2 * (1 - u) * u * control.dx +
          u * u * end.dx;
      final y = (1 - u) * (1 - u) * start.dy +
          2 * (1 - u) * u * control.dy +
          u * u * end.dy;
      final isGold = i.isEven;
      canvas.drawCircle(
        Offset(x, y),
        4.2,
        Paint()
          ..color = isGold
              ? KadhoraColors.marigoldGold.withValues(alpha: 0.88)
              : KadhoraColors.terracottaOchre.withValues(alpha: 0.88),
      );
    }
  }

  void _drawSilhouettePerson(
    Canvas canvas,
    double cx,
    double footY,
    double height, {
    required bool dancer,
    required bool facingRight,
    required double t,
  }) {
    final paint = Paint()..color = const Color(0xFF100A09);
    final headR = height * 0.16;
    final headY = footY - height + headR;
    canvas.drawCircle(Offset(cx, headY), headR, paint);

    // Flowing robe/dhoti silhouette
    final robe = Path()
      ..moveTo(cx - headR * 1.1, headY + headR)
      ..lineTo(cx + headR * 1.1, headY + headR)
      ..lineTo(cx + (dancer ? headR * 2.4 : headR * 1.6), footY)
      ..lineTo(cx - (dancer ? headR * 2.2 : headR * 1.4), footY)
      ..close();
    canvas.drawPath(robe, paint);

    if (dancer) {
      final armPaint = Paint()
        ..color = const Color(0xFF100A09)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      final swing = math.sin(t * 2.0) * 3.5;
      final dir = facingRight ? 1.0 : -1.0;
      canvas.drawLine(
        Offset(cx, headY + headR * 1.4),
        Offset(cx + dir * 13, headY - 2 + swing),
        armPaint,
      );
      canvas.drawLine(
        Offset(cx, headY + headR * 1.6),
        Offset(cx - dir * 11, headY + 4 - swing),
        armPaint,
      );
      // Warm rim highlight on folk dancer edge
      canvas.drawCircle(
        Offset(cx, headY),
        headR + 0.8,
        Paint()
          ..color = KadhoraColors.marigoldGold.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
  }

  void _drawBrassLamp(Canvas canvas, Offset base, double t) {
    final flicker = 0.88 + 0.12 * math.sin(t * 4.5);
    final flamePos = base.translate(0, -14);

    // Warm radial lamp halo
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          KadhoraColors.marigoldGold.withValues(alpha: 0.45 * flicker),
          KadhoraColors.terracottaOchre.withValues(alpha: 0.14 * flicker),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: flamePos, radius: 34 * flicker));
    canvas.drawCircle(flamePos, 34 * flicker, halo);

    // Brass stand & bowl
    final brassPaint = Paint()..color = const Color(0xFFD19A36);
    canvas.drawRect(Rect.fromCenter(center: base, width: 14, height: 3), brassPaint);
    canvas.drawRect(
      Rect.fromCenter(center: base.translate(0, -5), width: 3.5, height: 9),
      brassPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: base.translate(0, -9), width: 14, height: 5),
      brassPaint,
    );

    // Flickering flame
    final flamePath = Path()
      ..moveTo(flamePos.dx, flamePos.dy - 6 * flicker)
      ..quadraticBezierTo(flamePos.dx + 4, flamePos.dy, flamePos.dx, flamePos.dy + 4)
      ..quadraticBezierTo(flamePos.dx - 4, flamePos.dy, flamePos.dx, flamePos.dy - 6 * flicker)
      ..close();
    canvas.drawPath(flamePath, Paint()..color = const Color(0xFFFFD166));
    canvas.drawCircle(
      flamePos.translate(0, 1),
      1.8,
      Paint()..color = KadhoraColors.ivoryCanvas,
    );
  }

  @override
  bool shouldRepaint(covariant _VillageFestivalPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
