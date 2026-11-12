import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The big round check on a habit card. Checking it off pops the button and
/// throws a ring of petals, so finishing a habit feels like something.
class CheckButton extends StatefulWidget {
  const CheckButton({super.key, required this.done, required this.color, required this.onTap, required this.label});

  final bool done;
  final Color color;
  final VoidCallback onTap;
  final String label;

  @override
  State<CheckButton> createState() => _CheckButtonState();
}

class _CheckButtonState extends State<CheckButton> with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void didUpdateWidget(CheckButton old) {
    super.didUpdateWidget(old);
    if (widget.done && !old.done) {
      HapticFeedback.mediumImpact();
      _burst.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: widget.done,
      label: widget.label,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: 60,
          child: AnimatedBuilder(
            animation: _burst,
            builder: (context, child) {
              // Squash on the way in, overshoot on the way out.
              final t = _burst.value;
              final scale = _burst.isAnimating ? 1 + 0.28 * math.sin(t * math.pi) * (1 - t) : 1.0;
              return CustomPaint(
                painter: _BurstPainter(t, widget.color, _burst.isAnimating),
                child: Transform.scale(scale: scale, child: child),
              );
            },
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.done ? widget.color : Colors.white,
                  border: Border.all(color: widget.color, width: 3),
                ),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: widget.done ? 1 : 0,
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 30),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.color, this.active);

  final double t;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;
    final centre = size.center(Offset.zero);
    final eased = Curves.easeOutCubic.transform(t);
    final paint = Paint()..color = color.withValues(alpha: 1 - t);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + 0.3;
      final distance = 22 + 24 * eased;
      canvas.drawCircle(centre + Offset(math.cos(angle), math.sin(angle)) * distance, 4.5 * (1 - t * 0.6), paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.active != active;
}
