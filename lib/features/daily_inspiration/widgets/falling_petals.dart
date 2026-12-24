import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// A few petals that sail down over the photo.
class FallingPetals extends StatefulWidget {
  const FallingPetals({super.key, required this.colors});

  final List<Color> colors;

  @override
  State<FallingPetals> createState() => _FallingPetalsState();
}

class _FallingPetalsState extends State<FallingPetals>
    with SingleTickerProviderStateMixin {
  /// After one round every petal is back where it started, so it never jumps.
  late final _round = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  )..repeat();

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PetalPainter(_round, widget.colors),
      ),
    ),
  );
}

/// Everything about one petal. [falls], [swings], [spins] and [flips] are how
/// often it does that in a round: whole numbers.
typedef _Petal = ({
  double x,
  double start,
  double size,
  double sway,
  int falls,
  int swings,
  int spins,
  int flips,
  int color,
});

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.round, this.colors) : super(repaint: round);

  final Animation<double> round;
  final List<Color> colors;

  static final List<_Petal> _petals = _scatter(15);

  /// Always the same ones, spread over the page.
  static List<_Petal> _scatter(int count) {
    final random = math.Random(11);
    return [
      for (var i = 0; i < count; i++)
        (
          x: (i + random.nextDouble()) / count,
          start: random.nextDouble(),
          // Mostly small ones, and a few that are closer.
          size: i % 5 == 0 ? 10.5 : 5 + random.nextDouble() * 3.5,
          sway: 14 + random.nextDouble() * 26,
          falls: 1 + i % 2,
          swings: 2 + random.nextInt(3),
          spins: random.nextBool() ? 1 : -1,
          flips: 3 + random.nextInt(4),
          color: i,
        ),
    ];
  }

  /// A petal of 2 by 2, with the little notch of a cherry blossom.
  static final Path _shape = Path()
    ..moveTo(0, 1)
    ..cubicTo(-0.5, 0.72, -0.92, 0.12, -0.78, -0.46)
    ..cubicTo(-0.68, -0.92, -0.24, -1.06, 0, -0.84)
    ..cubicTo(0.24, -1.06, 0.68, -0.92, 0.78, -0.46)
    ..cubicTo(0.92, 0.12, 0.5, 0.72, 0, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 400;
    final shadow = Paint()..color = const Color(0x1F2C221E);
    // Lighter where it grew on the flower.
    final paints = [
      for (final color in colors)
        Paint()
          ..shader = ui.Gradient.radial(const Offset(0, 1.1), 2, [
            Color.lerp(color, Colors.white, 0.45)!,
            color,
          ]),
    ];
    double turn(int times, double start) =>
        2 * math.pi * (round.value * times + start);
    for (final petal in _petals) {
      final fall = (petal.start + round.value * petal.falls) % 1;
      final swing = math.sin(turn(petal.swings, petal.x));
      final scale = petal.size * unit;
      // It comes and goes softly.
      final seen = math.min(1.0, math.min(fall, 1 - fall) * 9);
      final place = Offset(
        petal.x * size.width + swing * petal.sway * unit,
        (fall * 1.1 - 0.05) * size.height,
      );
      void draw(Offset place, Paint paint) => canvas
        ..save()
        ..translate(place.dx, place.dy)
        ..rotate(turn(petal.spins, petal.start) + swing * 0.5)
        // Turning over: sometimes only its edge is seen.
        ..scale(
          scale * (0.3 + 0.7 * math.cos(turn(petal.flips, petal.x)).abs()),
          scale,
        )
        ..drawPath(_shape, paint)
        ..restore();
      if (seen == 1) draw(place + Offset(1.5, 3.5) * unit, shadow);
      draw(
        place,
        paints[petal.color % paints.length]
          ..color = Colors.white.withValues(alpha: seen),
      );
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) => old.colors != colors;
}
