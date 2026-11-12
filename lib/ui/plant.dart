import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// A habit's plant at one of five stages: seed, sprout, leafy, bud, bloom.
/// It animates between stages when the habit grows.
class Plant extends StatelessWidget {
  const Plant({super.key, required this.stage, required this.color, this.size = 96});

  final int stage;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: stage.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (context, growth, _) => CustomPaint(size: Size.square(size), painter: _PlantPainter(growth, color)),
    );
  }
}

/// A single bloom, used for the flowers earned at milestones.
class Flower extends StatelessWidget {
  const Flower({super.key, required this.color, this.size = 36});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _FlowerPainter(color));
}

void _paintBloom(Canvas canvas, Offset centre, double radius, Color color) {
  final petal = Paint()..color = color;
  for (var i = 0; i < 6; i++) {
    final angle = i * math.pi / 3;
    canvas.drawCircle(centre + Offset(math.cos(angle), math.sin(angle)) * radius * 0.62, radius * 0.46, petal);
  }
  canvas.drawCircle(centre, radius * 0.36, Paint()..color = const Color(0xFFFFE08A));
  canvas.drawCircle(centre, radius * 0.16, Paint()..color = const Color(0xFFE9A93B));
}

class _FlowerPainter extends CustomPainter {
  _FlowerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => _paintBloom(canvas, size.center(Offset.zero), size.width / 2, color);

  @override
  bool shouldRepaint(_FlowerPainter old) => old.color != color;
}

class _PlantPainter extends CustomPainter {
  _PlantPainter(this.growth, this.color);

  /// 0 to 4, fractional while animating.
  final double growth;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ground = h * 0.86;
    // The growth animation overshoots its target by about a tenth of the
    // distance travelled before settling (Curves.easeOutBack).
    final g = growth.clamp(0.0, 4.0).toDouble();

    // How far a part that belongs to the stage after [from] has come in, 0 to
    // 1. It only starts a third of the way into the stage, so the overshoot
    // of a plant settling on [from] never flashes the next stage's leaves or
    // petals. It is still exactly 1 once the next stage is reached.
    double phase(int from) => ((g - from - 0.35) / 0.65).clamp(0.0, 1.0).toDouble();

    // Soil mound.
    canvas.drawOval(Rect.fromCenter(center: Offset(w / 2, ground + h * 0.04), width: w * 0.62, height: h * 0.16), Paint()..color = soil);

    if (g < 0.05) {
      // Seed, waiting.
      canvas.drawOval(Rect.fromCenter(center: Offset(w / 2, ground - h * 0.01), width: w * 0.1, height: h * 0.07), Paint()..color = const Color(0xFF7A5C43));
      return;
    }

    // Stem grows with every stage. It rises out of the soil from nothing, and
    // is short enough that the open bloom stays inside the canvas.
    final stemHeight = h * (0.12 * math.min(g, 1.0) + 0.125 * g);
    final top = Offset(w / 2, ground - stemHeight);
    final stem = Paint()
      ..color = leafDeep
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w / 2, ground), top, stem);

    // Leaves: one pair from the sprout, a second pair from stage 2.
    final leafPaint = Paint()..color = leaf;
    void leafPair(double atHeight, double length) {
      for (final side in [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(w / 2, ground - atHeight);
        canvas.scale(side, 1);
        canvas.rotate(-0.55);
        canvas.drawOval(Rect.fromLTWH(0, -length * 0.22, length, length * 0.44), leafPaint);
        canvas.restore();
      }
    }

    leafPair(stemHeight * 0.45, w * 0.2 * math.min(g, 1.0));
    final secondPair = phase(1);
    if (secondPair > 0) leafPair(stemHeight * 0.75, w * 0.16 * secondPair);

    // Bud at stage 3 that opens into the bloom at stage 4.
    final bud = w * 0.07 * phase(2);
    final open = phase(3);
    if (open > 0) {
      _paintBloom(canvas, top, bud + w * 0.15 * open, color);
    } else if (bud > 0) {
      canvas.drawCircle(top, bud, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_PlantPainter old) => old.growth != growth || old.color != color;
}
