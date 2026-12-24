import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// How a photo fills the screen. The paintings made for the app are a little
/// wider than a phone: they are stretched to fit, like on the memory page, so
/// nothing of the scene is cut off. Any other photo keeps its shape.
BoxFit photoFit(Size photo, Size screen) =>
    photo.aspectRatio < 0.7 && photo.aspectRatio / screen.aspectRatio > 0.85
    ? BoxFit.fill
    : BoxFit.cover;

/// The colours that go with a photo, read from the photo itself. The words on it
/// are always easy to read: dark letters on a light photo, light ones on a dark
/// photo, and behind them no more shade than that takes.
@immutable
class PhotoMood {
  const PhotoMood({
    required this.ink,
    required this.accent,
    required this.shade,
    required this.petals,
    this.isTopDark = false,
    this.isBottomDark = false,
  });

  /// Plain diary paper, as long as there is no photo.
  static const paper = PhotoMood(
    ink: AppColors.textPrimary,
    accent: AppColors.primary,
    shade: Color(0x00FFFAF3),
    petals: [Color(0xFFF0A8BC), Color(0xFFF6C9D2), Color(0xFFEDB48F)],
  );

  /// The quote.
  final Color ink;

  /// The small words and lines around it.
  final Color accent;

  /// Lies over the photo behind the words; see-through when it is not needed.
  final Color shade;

  /// Three warm colours of the photo.
  final List<Color> petals;

  /// The phone's own icons at the top and the bottom have to be light.
  final bool isTopDark;
  final bool isBottomDark;

  static PhotoMood lerp(PhotoMood a, PhotoMood b, double t) => PhotoMood(
    ink: Color.lerp(a.ink, b.ink, t)!,
    accent: Color.lerp(a.accent, b.accent, t)!,
    shade: Color.lerp(a.shade, b.shade, t)!,
    petals: [
      for (var i = 0; i < a.petals.length; i++)
        Color.lerp(a.petals[i], b.petals[i], t)!,
    ],
    isTopDark: (t < 0.5 ? a : b).isTopDark,
    isBottomDark: (t < 0.5 ? a : b).isBottomDark,
  );

  /// The mood of [photo] on a phone with this [screen].
  static Future<PhotoMood> of(ui.Image photo, Size screen) async {
    final copy = await _SmallCopy.of(photo, screen);
    final behindWords = copy.part(const Rect.fromLTRB(0.24, 0.14, 0.76, 0.5))
      ..sort((a, b) => a.computeLuminance().compareTo(b.computeLuminance()));
    // Leaves out the few spots that are darker or lighter than all the rest.
    final darkest = behindWords[(behindWords.length * 0.1).floor()];
    final lightest = behindWords[(behindWords.length * 0.92).floor()];
    // Made of the photo's own colour, so the shade does not look like a patch.
    final average = _average(behindWords);
    final lightShade = Color.lerp(average, const Color(0xFFFFFAF3), 0.88)!;
    final darkShade = Color.lerp(average, const Color(0xFF160F0C), 0.8)!;
    final forDark = _needed(lightShade, darkest, AppColors.textPrimary);
    final forLight = _needed(darkShade, lightest, AppColors.paper);
    // When both need some: a dark shade keeps more of the photo's colours.
    final lightLetters = forDark > forLight * 0.72;
    final shade = lightLetters ? darkShade : lightShade;
    final strength = lightLetters ? forLight : forDark;

    final paper = Color.lerp(darkest, shade, strength)!;
    final isLightPaper = _contrast(AppColors.primary, paper) >= 4.5;
    bool isDark(Rect part, {double shaded = 0}) {
      final photo = _average(copy.part(part));
      final seen = Color.lerp(photo, shade, strength * shaded)!;
      return seen.computeLuminance() < 0.2;
    }

    return PhotoMood(
      ink: lightLetters ? AppColors.paper : AppColors.textPrimary,
      accent: lightLetters
          ? AppColors.tint
          : isLightPaper
          ? AppColors.primary
          : AppColors.textPrimary,
      shade: shade.withValues(alpha: strength),
      petals: _petals(copy.part(const Rect.fromLTRB(0, 0, 1, 1))),
      isTopDark: isDark(const Rect.fromLTRB(0, 0, 1, 0.05), shaded: 0.8),
      isBottomDark: isDark(const Rect.fromLTRB(0, 0.96, 1, 1)),
    );
  }

  /// How much of [shade] has to lie over [photo] until [ink] is easy to read.
  static double _needed(Color shade, Color photo, Color ink) {
    const most = 0.85;
    for (var strength = 0.0; strength < most; strength += 0.02) {
      final seen = Color.lerp(photo, shade, strength)!;
      if (_contrast(ink, seen) >= 5.6) return strength;
    }
    return most;
  }

  /// From 1 (the same) to 21 (black on white); small letters need 4.5.
  static double _contrast(Color a, Color b) {
    final one = a.computeLuminance() + 0.05;
    final other = b.computeLuminance() + 0.05;
    return math.max(one, other) / math.min(one, other);
  }

  static Color _average(List<Color> colors) {
    double mean(double Function(Color) part) =>
        colors.fold(0.0, (sum, c) => sum + part(c)) / colors.length;
    return Color.from(
      alpha: 1,
      red: mean((c) => c.r),
      green: mean((c) => c.g),
      blue: mean((c) => c.b),
    );
  }

  /// The pinks, reds and golds of the photo, made as light as petals are. A photo
  /// without any gets blossom pink.
  static List<Color> _petals(List<Color> colors) {
    final byHue = <int, List<Color>>{};
    for (final color in colors) {
      final hsv = HSVColor.fromColor(color);
      final isWarm = hsv.hue < 50 || hsv.hue > 290;
      if (!isWarm || hsv.saturation < 0.35 || hsv.value < 0.45) continue;
      byHue.putIfAbsent(hsv.hue ~/ 20, () => []).add(color);
    }
    final found =
        byHue.values.where((c) => c.length > colors.length * 0.006).toList()
          ..sort((a, b) => b.length.compareTo(a.length));
    if (found.isEmpty) return paper.petals;
    return [
      for (var i = 0; i < paper.petals.length; i++)
        _asPetal(_average(found[i % found.length]), i),
    ];
  }

  static Color _asPetal(Color color, int i) {
    final hsv = HSVColor.fromColor(color);
    return hsv
        .withSaturation(hsv.saturation.clamp(0.4, 0.62 - i * 0.07))
        .withValue(math.max(hsv.value, 0.92))
        .toColor();
  }
}

/// Lets the colours of a page change softly from one photo to the next.
class PhotoMoodTween extends Tween<PhotoMood> {
  PhotoMoodTween({super.end});

  @override
  PhotoMood lerp(double t) => PhotoMood.lerp(begin!, end!, t);
}

/// A tiny copy of a photo, the way it fills the screen.
class _SmallCopy {
  const _SmallCopy(this._height, this._pixels);

  static const _width = 36;

  final int _height;
  final ByteData _pixels;

  static Future<_SmallCopy> of(ui.Image photo, Size screen) async {
    final height = (_width / screen.aspectRatio).round();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      // Shows through a picture with see-through parts, as on the page.
      ..drawColor(AppColors.background, BlendMode.src);
    paintImage(
      canvas: canvas,
      rect: Rect.fromLTWH(0, 0, _width.toDouble(), height.toDouble()),
      image: photo,
      fit: photoFit(
        Size(photo.width.toDouble(), photo.height.toDouble()),
        screen,
      ),
      filterQuality: FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    final copy = await picture.toImage(_width, height);
    picture.dispose();
    final pixels = await copy.toByteData();
    copy.dispose();
    return _SmallCopy(height, pixels!);
  }

  /// The pixels in [part], which is given in shares of the screen.
  List<Color> part(Rect part) => [
    for (
      var y = (part.top * _height).floor();
      y < (part.bottom * _height).ceil();
      y++
    )
      for (
        var x = (part.left * _width).floor();
        x < (part.right * _width).ceil();
        x++
      )
        _at((y * _width + x) * 4),
  ];

  Color _at(int i) => Color.fromARGB(
    255,
    _pixels.getUint8(i),
    _pixels.getUint8(i + 1),
    _pixels.getUint8(i + 2),
  );
}
