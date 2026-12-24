import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/favorite_strings.dart';
import '../../../core/util/screen_size.dart';

/// The heart. When a day is loved, small hearts fly up from it.
class LoveButton extends StatefulWidget {
  const LoveButton({super.key, required this.isLoved, required this.onTap});

  final bool isLoved;
  final VoidCallback onTap;

  @override
  State<LoveButton> createState() => _LoveButtonState();
}

class _LoveButtonState extends State<LoveButton>
    with SingleTickerProviderStateMixin {
  late final _joy = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _beat = _joy.drive(
    TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1, end: 0.86), weight: 8),
      TweenSequenceItem(tween: Tween(begin: 0.86, end: 1.18), weight: 16),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 1), weight: 22),
      TweenSequenceItem(tween: ConstantTween(1), weight: 54),
    ]),
  );

  @override
  void dispose() {
    _joy.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.isLoved) {
      HapticFeedback.lightImpact();
      if (!MediaQuery.disableAnimationsOf(context)) _joy.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final size = context.w(56);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Behind the button, and wider than it.
        Positioned(
          left: -size,
          right: -size,
          bottom: size / 2,
          height: size * 3,
          child: IgnorePointer(
            child: CustomPaint(painter: _HeartsPainter(_joy)),
          ),
        ),
        ScaleTransition(
          scale: _beat,
          child: IconButton(
            tooltip: FavoriteStrings.get(
              widget.isLoved ? 'favorite_remove' : 'favorite_add',
            ),
            onPressed: _tap,
            style: IconButton.styleFrom(
              fixedSize: Size.square(size),
              backgroundColor: AppColors.paper,
              side: const BorderSide(color: AppColors.cardBorder),
              elevation: 5,
              shadowColor: AppColors.primaryShadow.withValues(alpha: 0.5),
            ),
            icon: Icon(
              widget.isLoved
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              size: context.sp(27),
              color: widget.isLoved ? AppColors.heart : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeartsPainter extends CustomPainter {
  const _HeartsPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  static const _count = 9;
  static const _colors = [
    AppColors.heart,
    Color(0xFFE58A9B),
    Color(0xFFF2B3BF),
  ];

  /// A heart of 2 by 2.
  static final Path _shape = Path()
    ..moveTo(0, 0.92)
    ..cubicTo(-1.36, -0.06, -0.92, -1.18, 0, -0.44)
    ..cubicTo(0.92, -1.18, 1.36, -0.06, 0, 0.92);

  @override
  void paint(Canvas canvas, Size size) {
    if (!time.isAnimating) return;
    final paint = Paint();
    for (var i = 0; i < _count; i++) {
      // They leave one after the other, fast at first.
      final since = (time.value - (i * 4 % _count) * 0.03) / 0.74;
      if (since <= 0 || since >= 1) continue;
      final way = Curves.easeOutCubic.transform(since);
      final angle = (i / (_count - 1) - 0.5) * 1.9;
      final far = size.height * (0.62 + 0.36 * (i * 5 % 4) / 3);
      canvas
        ..save()
        ..translate(
          size.width / 2 + math.sin(angle) * far * 0.8 * way,
          size.height - math.cos(angle) * far * way,
        )
        ..rotate(angle * 0.5)
        ..scale(size.width * (0.03 + 0.014 * (i % 3)) * math.min(1, way * 2))
        ..drawPath(
          _shape,
          paint
            ..color = _colors[i % _colors.length].withValues(
              alpha: math.min(1, (1 - since) * 2.2),
            ),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_HeartsPainter old) => false;
}
