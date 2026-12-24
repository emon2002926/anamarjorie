import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A quote that is broken into lines, and the letters it is set in.
typedef QuoteLines = ({List<String> lines, TextStyle style});

/// Sets [quote] like on a card: in lines of about the same length, without a
/// single word left over on the last one. The letters are about as big as [style]
/// says, or smaller when the quote would not fit into [box]. Below [smallest] it
/// rather gets higher than the box.
QuoteLines quoteLines(
  String quote, {
  required TextStyle style,
  required double smallest,
  required Size box,
  required TextScaler scaler,
}) {
  final parts = [
    for (final part in quote.split('\n'))
      if (part.trim().isNotEmpty) part.trim().split(RegExp(r'\s+')),
  ];
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  );

  /// The lines in letters of this [size], how well that looks (0 is best), and
  /// whether they fit into the box.
  ({List<String> lines, double cost, bool fits}) inSize(double size) {
    double widthOf(String text) {
      painter
        ..text = TextSpan(
          text: text,
          style: style.copyWith(fontSize: size),
        )
        ..layout();
      return painter.width;
    }

    final space = widthOf('a a') - widthOf('aa');
    final lineHeight = painter.height;
    final lines = [
      for (final words in parts)
        ..._balance(
          words,
          [for (final w in words) widthOf(w)],
          space,
          box.width,
        ),
    ];
    final widths = [for (final line in lines) widthOf(line)];
    final longest = widths.fold(1.0, math.max);
    return (
      lines: lines,
      cost:
          // One line much shorter than another looks worse than one line more,
          // and that looks worse than letters that are a little smaller.
          1 -
          widths.fold(longest, math.min) / longest +
          lines.length * 0.06 +
          (1 - size / style.fontSize!) * 1.8,
      fits: longest <= box.width && lines.length * lineHeight <= box.height,
    );
  }

  var size = style.fontSize!;
  var best = inSize(size);
  while (!best.fits && size > smallest) {
    size = math.max(smallest, size - 1);
    best = inSize(size);
  }
  final biggest = size;
  for (var less = biggest - 1; less >= smallest; less--) {
    if (less < biggest * 0.8) break;
    final other = inSize(less);
    if (other.cost < best.cost) (best, size) = (other, less);
  }
  painter.dispose();
  return (lines: best.lines, style: style.copyWith(fontSize: size));
}

/// Puts [words] on as few lines as possible, with as little difference between
/// the lines as possible.
List<String> _balance(
  List<String> words,
  List<double> widths,
  double space,
  double width,
) {
  // For the words from i on: how many lines they take, how uneven these are, and
  // with which word the second one starts.
  final best = List.filled(words.length + 1, (lines: 0, uneven: 0.0, next: 0));
  for (var i = words.length - 1; i >= 0; i--) {
    var line = -space;
    for (var next = i + 1; next <= words.length; next++) {
      line += space + widths[next - 1];
      // A word that is too long for any line gets one of its own.
      if (line > width && next > i + 1) break;
      final rest = best[next];
      final uneven = rest.uneven + math.pow(math.max(0, width - line), 2);
      final isFirst = next == i + 1;
      final lines = rest.lines + 1;
      if (isFirst ||
          lines < best[i].lines ||
          (lines == best[i].lines && uneven < best[i].uneven)) {
        best[i] = (lines: lines, uneven: uneven, next: next);
      }
    }
  }
  return [
    for (var i = 0; i < words.length; i = best[i].next)
      words.sublist(i, best[i].next).join(' '),
  ];
}
