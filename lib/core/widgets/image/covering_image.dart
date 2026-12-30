import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Loads [image] just big enough to cover a box of [width] x [height] pixels, for
/// [BoxFit.cover] and [BoxFit.fill]. ResizeImage makes a picture fit into the box instead: where the
/// two have different shapes, the part that is seen is then blurry.
@immutable
class CoveringImage extends ImageProvider<(Object, int, int)> {
  const CoveringImage(this.image, {required this.width, required this.height});

  final ImageProvider image;
  final int width;
  final int height;

  /// The size to load a picture of [across] x [down] pixels in; never bigger than
  /// it is.
  static ui.TargetImageSize sizeOf(
    int across,
    int down,
    int width,
    int height,
  ) {
    final scale = math.max(width / across, height / down);
    return scale >= 1
        ? ui.TargetImageSize(width: across, height: down)
        : ui.TargetImageSize(
            width: (across * scale).ceil(),
            height: (down * scale).ceil(),
          );
  }

  @override
  Future<(Object, int, int)> obtainKey(ImageConfiguration configuration) =>
      image.obtainKey(configuration).then((key) => (key, width, height));

  @override
  ImageStreamCompleter loadImage(
    (Object, int, int) key,
    ImageDecoderCallback decode,
  ) => image.loadImage(
    key.$1,
    (buffer, {getTargetSize}) => decode(
      buffer,
      getTargetSize: (across, down) => sizeOf(across, down, width, height),
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is CoveringImage &&
      other.image == image &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(image, width, height);
}
