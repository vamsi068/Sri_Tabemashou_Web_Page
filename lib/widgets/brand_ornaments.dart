import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Brand emblem + wordmark matching Mockup 1's lotus & chopsticks crest.
class TabemashouLogo extends StatelessWidget {
  const TabemashouLogo({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(compact ? 42 : 56, compact ? 22 : 28),
          painter: _LotusCrestPainter(),
        ),
        Text(
          'SRI TABEMASHOU',
          style: AppText.display(
            compact ? 16 : 21,
            color: AppColors.green,
            weight: FontWeight.w600,
            height: 1.05,
          ).copyWith(letterSpacing: 1.1),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: compact ? 10 : 16, height: 0.7, color: AppColors.gold),
            const SizedBox(width: 5),
            Text(
              'JAPANESE • THAI • INDO-CHINESE',
              style: AppText.body(
                compact ? 7.2 : 8.2,
                color: AppColors.goldDark,
                weight: FontWeight.w600,
                height: 1.1,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(width: 5),
            Container(width: compact ? 10 : 16, height: 0.7, color: AppColors.gold),
          ],
        ),
      ],
    );
  }
}

class _LotusCrestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width * 0.5;
    final bottom = size.height * 0.92;

    // Subtle arched halo behind the lotus
    final archRect = Rect.fromCenter(
      center: Offset(cx, bottom + size.height * 0.08),
      width: size.width * 0.88,
      height: size.height * 1.65,
    );
    canvas.drawArc(archRect, math.pi * 1.06, math.pi * 0.88, false, goldPaint..strokeWidth = 0.9);

    goldPaint.strokeWidth = 1.25;
    // Center lotus petal
    final centerPetal = Path()
      ..moveTo(cx, bottom)
      ..quadraticBezierTo(cx - 6, bottom - size.height * 0.48, cx, bottom - size.height * 0.76)
      ..quadraticBezierTo(cx + 6, bottom - size.height * 0.48, cx, bottom);
    canvas.drawPath(centerPetal, goldPaint);

    // Side lotus petals
    for (final dir in [-1.0, 1.0]) {
      final inner = Path()
        ..moveTo(cx, bottom)
        ..quadraticBezierTo(
          cx + dir * 11,
          bottom - size.height * 0.36,
          cx + dir * 13,
          bottom - size.height * 0.56,
        )
        ..quadraticBezierTo(
          cx + dir * 5,
          bottom - size.height * 0.48,
          cx,
          bottom,
        );
      canvas.drawPath(inner, goldPaint);

      final outer = Path()
        ..moveTo(cx + dir * 2, bottom)
        ..quadraticBezierTo(
          cx + dir * 15,
          bottom - size.height * 0.12,
          cx + dir * 19,
          bottom - size.height * 0.32,
        )
        ..quadraticBezierTo(
          cx + dir * 10,
          bottom - size.height * 0.25,
          cx + dir * 2,
          bottom,
        );
      canvas.drawPath(outer, goldPaint);
    }

    // Fine chopsticks crossing behind the top-right petal
    final stickPaint = Paint()
      ..color = AppColors.goldDark
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx + 2, bottom - size.height * 0.44),
      Offset(cx + size.width * 0.24, size.height * 0.06),
      stickPaint,
    );
    canvas.drawLine(
      Offset(cx + 5, bottom - size.height * 0.36),
      Offset(cx + size.width * 0.30, size.height * 0.14),
      stickPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small delicate gold leaf sprig flanking "OUR SIGNATURE" in Mockup 2.
class GoldSprig extends StatelessWidget {
  const GoldSprig({super.key, this.flip = false, this.size = 24});

  final bool flip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flip ? -1 : 1,
      child: CustomPaint(
        size: Size(size, size * 0.7),
        painter: _GoldSprigPainter(),
      ),
    );
  }
}

class _GoldSprigPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final stem = Path()
      ..moveTo(size.width * 0.1, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.55, size.width * 0.88, size.height * 0.15);
    canvas.drawPath(stem, paint);

    // Three little leaves along the stem
    void drawLeaf(Offset base, double angle, double len) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.45, -len * 0.36, len, 0)
        ..quadraticBezierTo(len * 0.45, len * 0.36, 0, 0);
      canvas.drawPath(p, paint);
      canvas.restore();
    }

    drawLeaf(Offset(size.width * 0.35, size.height * 0.65), -1.1, size.width * 0.34);
    drawLeaf(Offset(size.width * 0.58, size.height * 0.45), -0.95, size.width * 0.32);
    drawLeaf(Offset(size.width * 0.50, size.height * 0.56), 0.25, size.width * 0.30);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sweeping gold calligraphic brushstroke underneath "Menu" in Mockup 2.
class GoldBrushUnderline extends StatelessWidget {
  const GoldBrushUnderline({super.key, this.width = 160});

  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, 14),
      painter: _GoldBrushUnderlinePainter(),
    );
  }
}

class _GoldBrushUnderlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x00C29B47),
          AppColors.gold,
          AppColors.goldLight,
          Color(0x00C29B47),
        ],
        stops: [0.0, 0.22, 0.78, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(4, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.08,
        size.width - 4,
        size.height * 0.58,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle horizontal gold divider with center diamond/dot below card titles (Mockup 2).
class GoldDiamondDivider extends StatelessWidget {
  const GoldDiamondDivider({super.key, this.width = 128});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 10,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.gold.withValues(alpha: 0.08),
                    AppColors.gold.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            transform: Matrix4.rotationZ(math.pi / 4),
            transformAlignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.gold),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.gold.withValues(alpha: 0.65),
                    AppColors.gold.withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fine gold cloche serving-dome icon for Hero stats (Mockup 1).
class GoldClocheIcon extends StatelessWidget {
  const GoldClocheIcon({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size * 0.78), painter: _ClochePainter());
  }
}

class _ClochePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round;

    // Top knob
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.16), 2.2, p);
    // Dome arc
    final rect = Rect.fromLTWH(
      size.width * 0.14,
      size.height * 0.24,
      size.width * 0.72,
      size.height * 1.15,
    );
    canvas.drawArc(rect, math.pi, math.pi, false, p);
    // Tray base line
    canvas.drawLine(
      Offset(size.width * 0.06, size.height * 0.84),
      Offset(size.width * 0.94, size.height * 0.84),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.96),
      Offset(size.width * 0.82, size.height * 0.96),
      p..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle faint botanical gold line-art leaf silhouettes for parchment edges.
class BotanicalCornerAccent extends StatelessWidget {
  const BotanicalCornerAccent({
    super.key,
    this.flipX = false,
    this.size = 150,
    this.opacity = 0.22,
  });

  final bool flipX;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scaleX: flipX ? -1 : 1,
          child: CustomPaint(
            size: Size(size, size * 1.1),
            painter: _BotanicalLeafPainter(),
          ),
        ),
      ),
    );
  }
}

class _BotanicalLeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final mainStem = Path()
      ..moveTo(size.width * 0.05, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.48,
        size.width * 0.82,
        size.height * 0.10,
      );
    canvas.drawPath(mainStem, paint);

    void leaf(Offset o, double angle, double w, double h) {
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(angle);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(w * 0.5, -h, w, 0)
        ..quadraticBezierTo(w * 0.5, h, 0, 0);
      canvas.drawPath(p, paint);
      canvas.drawLine(Offset.zero, Offset(w * 0.82, 0), paint..strokeWidth = 0.7);
      paint.strokeWidth = 1.1;
      canvas.restore();
    }

    leaf(Offset(size.width * 0.22, size.height * 0.72), -1.15, size.width * 0.34, 14);
    leaf(Offset(size.width * 0.38, size.height * 0.54), -0.95, size.width * 0.36, 15);
    leaf(Offset(size.width * 0.56, size.height * 0.36), -0.82, size.width * 0.32, 13);
    leaf(Offset(size.width * 0.30, size.height * 0.64), 0.18, size.width * 0.32, 13);
    leaf(Offset(size.width * 0.48, size.height * 0.45), 0.12, size.width * 0.34, 14);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
