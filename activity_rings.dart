import 'dart:math' as math;
import 'package:flutter/material.dart';

class ActivityRings extends StatelessWidget {
  final double stepsProgress;
  final double kcalProgress;
  final double activeMinProgress;
  final int steps;
  final int stepGoal;

  const ActivityRings({
    super.key,
    required this.stepsProgress,
    required this.kcalProgress,
    required this.activeMinProgress,
    required this.steps,
    required this.stepGoal,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      height: 210,
      child: CustomPaint(
        painter: _TripleRingsPainter(
          outer: stepsProgress.clamp(0.0, 1.0),
          middle: kcalProgress.clamp(0.0, 1.0),
          inner: activeMinProgress.clamp(0.0, 1.0),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$steps',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                '/ $stepGoal steps',
                style: const TextStyle(fontSize: 11, color: Colors.white60),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripleRingsPainter extends CustomPainter {
  final double outer;
  final double middle;
  final double inner;

  const _TripleRingsPainter({
    required this.outer,
    required this.middle,
    required this.inner,
  });

  void _drawRing(Canvas canvas, Offset center, double radius, double stroke,
      double progress, Color color) {
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    _drawRing(canvas, center, 92, 13, outer, const Color(0xFF00E676));
    _drawRing(canvas, center, 74, 13, middle, const Color(0xFF38BDF8));
    _drawRing(canvas, center, 56, 13, inner, const Color(0xFFA855F7));
  }

  @override
  bool shouldRepaint(covariant _TripleRingsPainter old) =>
      old.outer != outer || old.middle != middle || old.inner != inner;
}
