import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_fonts.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/daily_inspiration_controller.dart';
import '../models/photo_mood.dart';
import 'love_button.dart';
import 'quote_lines.dart';

/// The words of one day: the date, the quote, and the heart in the middle of a
/// curled line. They stay in the empty middle of the painting.
class DayWords extends StatefulWidget {
  const DayWords({
    super.key,
    required this.item,
    required this.mood,
    required this.arrives,
    required this.onLove,
  });

  final DailyInspirationItem item;
  final PhotoMood mood;

  /// The words come in one after the other. Otherwise they are there at once.
  final bool arrives;
  final VoidCallback onLove;

  @override
  State<DayWords> createState() => _DayWordsState();
}

class _DayWordsState extends State<DayWords>
    with SingleTickerProviderStateMixin {
  late final _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
    value: widget.arrives ? 0 : 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _arrival.value = 1;
    } else if (!_arrival.isCompleted) {
      _arrival.forward();
    }
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  double get _width => context.w(258);

  Animation<double> _part(double from, double to, [Curve? curve]) =>
      _arrival.drive(
        CurveTween(
          curve: Interval(from, to, curve: curve ?? Curves.easeOutCubic),
        ),
      );

  Widget _rising(double from, double to, Widget child) => FadeTransition(
    opacity: _part(from, to),
    child: SlideTransition(
      position: _part(
        from,
        to,
      ).drive(Tween(begin: const Offset(0, 0.4), end: Offset.zero)),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final mood = widget.mood;
    // Lifts the letters off what they may touch: leaves and branches, or a bright
    // spot in a dark photo. That needs more, and is not seen anywhere else.
    final isLight = mood.ink.computeLuminance() > 0.5;
    Shadow glow(double strength, double blur) => Shadow(
      color: mood.shade.withValues(alpha: isLight ? 1 : strength),
      blurRadius: context.w(blur),
    );
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: mood.accent,
        shadows: [glow(0.8, isLight ? 9 : 14), glow(0.5, isLight ? 3 : 4)],
      ),
      child: SizedBox(
        width: _width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rising(0.08, 0.36, _DateLine(widget.item.date, mood)),
            SizedBox(height: context.h(22)),
            _quote(context),
            SizedBox(height: context.h(20)),
            Row(
              children: [
                Expanded(
                  child: Transform.flip(flipX: true, child: _curl(context)),
                ),
                SizedBox(width: context.w(11)),
                ScaleTransition(
                  scale: _part(0.5, 0.78, Curves.easeOutBack),
                  child: Obx(
                    () => LoveButton(
                      isLoved: widget.item.isLiked.value,
                      onTap: widget.onLove,
                    ),
                  ),
                ),
                SizedBox(width: context.w(11)),
                Expanded(child: _curl(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _curl(BuildContext context) => CustomPaint(
    size: Size.fromHeight(context.w(15)),
    painter: _CurlPainter(widget.mood.accent, _part(0.6, 1, Curves.easeInOut)),
  );

  Widget _quote(BuildContext context) {
    final (:lines, :style) = _setQuote(context);
    final step = math.min(0.08, 0.36 / lines.length);
    return Semantics(
      label: widget.item.quote,
      excludeSemantics: true,
      child: Column(
        children: [
          for (final (i, line) in lines.indexed)
            _rising(
              0.18 + i * step,
              0.52 + i * step,
              Text(
                line,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: style.copyWith(color: widget.mood.ink),
              ),
            ),
        ],
      ),
    );
  }

  (Object, QuoteLines)? _set;

  /// Only done again when something changed that matters for it.
  QuoteLines _setQuote(BuildContext context) {
    final quote = widget.item.quote;
    final letters = context.sp(31);
    // The upper part of the page, above the people in the paintings.
    final box = Size(_width, context.screenHeight * 0.31);
    final scaler = MediaQuery.textScalerOf(context);
    final wish = (quote, letters, box, scaler);
    if (_set case (final done, final lines) when done == wish) return lines;
    final lines = quoteLines(
      quote,
      style: TextStyle(
        fontFamily: AppFonts.title,
        fontSize: letters,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      smallest: context.sp(18),
      box: box,
      scaler: scaler,
    );
    _set = (wish, lines);
    return lines;
  }
}

/// "Wednesday | 23 | December", like on an invitation.
class _DateLine extends StatelessWidget {
  const _DateLine(this.date, this.mood);

  final DateTime date;
  final PhotoMood mood;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppDate.friendly(date),
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Row(
          children: [
            _side(context, AppDate.weekday(date), Alignment.centerRight),
            Container(
              margin: EdgeInsets.symmetric(horizontal: context.w(12)),
              padding: EdgeInsets.symmetric(horizontal: context.w(12)),
              decoration: BoxDecoration(
                border: Border.symmetric(
                  vertical: BorderSide(
                    color: mood.accent.withValues(alpha: 0.55),
                    width: 1.2,
                  ),
                ),
              ),
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontFamily: AppFonts.title,
                  fontSize: context.sp(40),
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: mood.ink,
                ),
              ),
            ),
            _side(context, AppDate.monthName(date), Alignment.centerLeft),
          ],
        ),
      ),
    );
  }

  /// As wide on the left as on the right, so the day is exactly in the middle.
  Widget _side(BuildContext context, String text, Alignment alignment) =>
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignment,
          child: Text(
            text,
            style: TextStyle(
              fontSize: context.sp(14.5),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
}

/// The curled line on the right of the heart, thinner towards its end. It draws
/// itself from the heart outwards.
class _CurlPainter extends CustomPainter {
  _CurlPainter(this.color, this.drawn) : super(repaint: drawn);

  final Color color;
  final Animation<double> drawn;

  static const _steps = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final line =
        (Path()
              ..moveTo(0, h * 0.5)
              ..cubicTo(
                w * 0.18,
                h * 0.95,
                w * 0.33,
                h * 0.92,
                w * 0.5,
                h * 0.5,
              )
              ..cubicTo(w * 0.67, h * 0.08, w * 0.84, h * 0.04, w, h * 0.58))
            .computeMetrics()
            .first;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _steps && i / _steps < drawn.value; i++) {
      canvas.drawPath(
        line.extractPath(
          line.length * i / _steps,
          line.length * math.min((i + 1) / _steps, drawn.value),
        ),
        paint..strokeWidth = h * 0.14 * (1 - 0.6 * i / _steps),
      );
    }
  }

  @override
  bool shouldRepaint(_CurlPainter old) => old.color != color;
}
