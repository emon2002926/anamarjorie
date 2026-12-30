import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Fixed bar heights (0..1): bursts with short pauses, like someone talking.
const List<double> _wave = [
  ...[.28, .58, .71, .54, .76, .48, .56, .64, .61, .69, .71, .49, .26, .19],
  ...[.25, .46, .46, .39, .90, .65, .54, .77, 1, .87, .58, .74, .57, .41],
  ...[.27, .30, .27, .44, .38, .42, .66, .69, .48, .80, .87, .78, .46, .70],
  ...[.52, .50, .28, .26, .17, .26],
];

/// A decorative waveform over the whole width; what is still to come is lighter.
class VoiceWave extends StatelessWidget {
  const VoiceWave({
    super.key,
    required this.height,
    required this.ink,
    this.played = 1,
    this.bars,
  });

  final double height;
  final Color ink;

  /// 0..1
  final double played;

  /// How many bars, for a small one. All when not given.
  final int? bars;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.fromHeight(height),
    painter: _WavePainter(
      played: played,
      ink: ink,
      bars: math.min(bars ?? _wave.length, _wave.length),
    ),
  );
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.played,
    required this.ink,
    required this.bars,
  });

  final double played;
  final Color ink;
  final int bars;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / bars;
    final bar = Paint()
      ..strokeWidth = math.min(step / 2, 2.4)
      ..strokeCap = StrokeCap.round;
    // A few bars are taken from the middle, where the wave is highest.
    final skipped = (_wave.length - bars) ~/ 2;
    for (var i = 0; i < bars; i++) {
      bar.color = i / bars < played ? ink : AppColors.primaryLight;
      final half = Offset(0, size.height * _wave[skipped + i] / 2);
      final middle = Offset(step * (i + 0.5), size.height / 2);
      canvas.drawLine(middle - half, middle + half, bar);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.played != played || old.ink != ink || old.bars != bars;
}
