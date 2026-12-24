import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../models/day_model.dart';
import '../services/video_still.dart';
import 'audio_recorder_sheet.dart' show formatAudioDuration;
import 'upload_spinner.dart';
import 'video_player_page.dart';

/// The day's photos and videos, pegged to a string across the page. Each one
/// has a place of its own, so they never cover each other. When there are more
/// than fit, the line is swiped sideways. A tap opens one, holding it asks to
/// remove it.
class PhotoLine extends StatelessWidget {
  const PhotoLine({
    super.key,
    required this.items,
    required this.onRemove,
    this.isUploading = false,
  });

  final List<MediaModel> items;
  final ValueChanged<MediaModel> onRemove;

  /// Hangs up an empty print for the file that is on its way.
  final bool isUploading;

  /// How far each print leans (degrees) and how much lower than the first one
  /// it hangs, as if hung up by hand. They lean less than the gap between them.
  static const _tilts = [-1.3, 1.1, -0.9, 1.3, -1.1, 0.9];
  static const _drops = [0.0, 4.0, 1.0, 4.0, 0.0, 3.0];

  /// The fewer there are, the bigger they hang.
  static Size _printSize(BuildContext context, int count) => switch (count) {
    1 => Size(context.w(164), context.w(206)),
    2 => Size(context.w(130), context.w(170)),
    _ => Size(context.w(106), context.w(146)),
  };

  @override
  Widget build(BuildContext context) {
    final count = items.length + (isUploading ? 1 : 0);
    final print = _printSize(context, count);
    final gap = context.w(14);
    final prints = count * print.width + (count - 1) * gap;
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.max(box.maxWidth, prints + context.w(16) * 2);
        final left = (width - prints) / 2;
        final pegs = [
          for (var i = 0; i < count; i++)
            Offset(
              left + i * (print.width + gap) + print.width / 2,
              // A single print pulls the string down in the middle.
              context.w(count == 1 ? 30 : 12) +
                  context.w(_drops[i % _drops.length]),
            ),
        ];
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          // It is as wide as the screen: only the shadows would be cut off.
          clipBehavior: Clip.none,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _StringPainter(pegs),
              child: SizedBox(
                width: width,
                height: pegs.first.dy + print.height + context.w(20),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final (i, peg) in pegs.indexed)
                      Positioned(
                        key: i < items.length
                            ? ValueKey('${items[i].kind}_${items[i].id}')
                            : const ValueKey('uploading'),
                        left: peg.dx - print.width / 2,
                        top: peg.dy + context.w(6),
                        width: print.width,
                        height: print.height,
                        child: Transform.rotate(
                          angle: _tilts[i % _tilts.length] * math.pi / 180,
                          alignment: Alignment.topCenter,
                          child: i < items.length
                              ? _Item(
                                  item: items[i],
                                  large: count < 3,
                                  onRemove: onRemove,
                                )
                              : const _Print(
                                  child: ColoredBox(
                                    color: AppColors.tint,
                                    child: UploadSpinner(),
                                  ),
                                ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// White-edged paper with a wooden peg on top.
class _Print extends StatelessWidget {
  const _Print({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        Container(
          padding: EdgeInsets.all(context.w(6)),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(context.w(2.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryShadow.withValues(alpha: 0.28),
                blurRadius: context.w(2),
                offset: Offset(0, context.w(1)),
              ),
              BoxShadow(
                color: AppColors.primaryShadow.withValues(alpha: 0.3),
                blurRadius: context.w(18),
                spreadRadius: context.w(-3),
                offset: Offset(0, context.w(9)),
              ),
            ],
          ),
          child: child,
        ),
        Positioned(
          top: context.w(-14),
          left: 0,
          right: 0,
          child: const IgnorePointer(child: Center(child: _Peg())),
        ),
      ],
    );
  }
}

class _Peg extends StatelessWidget {
  const _Peg();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.w(11),
      height: context.w(31),
      alignment: const Alignment(0, -0.14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.w(2.5)),
        gradient: const LinearGradient(
          colors: [Color(0xFFD9B184), Color(0xFFC4935F), Color(0xFFA97745)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow.withValues(alpha: 0.4),
            blurRadius: context.w(3),
            offset: Offset(0, context.w(1.5)),
          ),
        ],
      ),
      // The spring.
      child: Container(height: context.w(3), color: const Color(0xFF8D8078)),
    );
  }
}

/// A print of one photo or video.
class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.large,
    required this.onRemove,
  });

  final MediaModel item;

  /// Hangs up big: the small copy of a photo is too coarse for that.
  final bool large;
  final ValueChanged<MediaModel> onRemove;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MemoriesStrings.get('detail_${item.kind}'),
      onLongPressHint: MemoriesStrings.get('remove_confirm'),
      child: GestureDetector(
        onTap: () => item.isVideo
            ? showVideo(context, item.url)
            : _showPhoto(context, item.url),
        onLongPress: () => onRemove(item),
        child: _Print(
          child: item.isVideo
              ? _VideoPicture(url: item.url, large: large)
              : AppNetworkImage(
                  url: large ? item.url : item.previewUrl ?? item.url,
                ),
        ),
      ),
    );
  }
}

/// The first picture of a video with a play button and its length.
class _VideoPicture extends StatefulWidget {
  const _VideoPicture({required this.url, required this.large});

  final String url;
  final bool large;

  @override
  State<_VideoPicture> createState() => _VideoPictureState();
}

class _VideoPictureState extends State<_VideoPicture> {
  late final Future<VideoStill?> _still = VideoStill.of(widget.url);

  @override
  Widget build(BuildContext context) {
    final button = context.w(widget.large ? 48 : 34);
    return FutureBuilder(
      future: _still,
      builder: (context, snapshot) {
        final still = snapshot.data;
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.tintStrong),
            if (still != null)
              Image.memory(
                still.picture,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            Center(
              child: Container(
                width: button,
                height: button,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.paper.withValues(alpha: 0.94),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: button * 0.66,
                  color: AppColors.primary,
                ),
              ),
            ),
            if (still != null)
              Positioned(
                left: context.w(6),
                bottom: context.w(6),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: context.w(7)),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(context.w(10)),
                  ),
                  child: Text(
                    formatAudioDuration(still.length),
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The whole photo over the whole screen; two fingers zoom in.
void _showPhoto(BuildContext context, String url) => showDialog<void>(
  context: context,
  // Black up to the edges; the button keeps clear of the clock itself.
  useSafeArea: false,
  builder: (context) => Dialog.fullscreen(
    backgroundColor: Colors.black,
    child: Stack(
      fit: StackFit.expand,
      children: [
        InteractiveViewer(
          child: AppNetworkImage(url: url, fit: BoxFit.contain),
        ),
        const SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: CloseButton(color: Colors.white),
          ),
        ),
      ],
    ),
  ),
);

/// Two-coloured twine that sags a little between the pegs and runs off the page
/// on both sides.
class _StringPainter extends CustomPainter {
  const _StringPainter(this.pegs);

  final List<Offset> pegs;

  /// Past the edges, so its ends don't show when the line is pulled too far.
  static const _overhang = 400.0;

  /// From [a] to [b], hanging through in the middle.
  static void _sag(Path path, Offset a, Offset b) {
    final middle = (a + b) / 2;
    path.quadraticBezierTo(
      middle.dx,
      middle.dy + (b.dx - a.dx).abs() * 0.1,
      b.dx,
      b.dy,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Outside the first and the last peg it climbs towards the edges.
    final reach = pegs.length > 1 ? pegs[1].dx - pegs[0].dx : pegs.first.dx;
    final climb = Offset(reach, reach * (pegs.length > 1 ? 0.05 : 0.13));
    final start = pegs.first - climb;
    final end = pegs.last + Offset(climb.dx, -climb.dy);
    final path = Path()
      ..moveTo(start.dx - _overhang, start.dy)
      ..lineTo(start.dx, start.dy);
    for (final (i, peg) in [...pegs, end].indexed) {
      _sag(path, i == 0 ? start : pegs[i - 1], peg);
    }
    path.lineTo(end.dx + _overhang, end.dy);

    final twine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas
      ..drawPath(
        path.shift(const Offset(0, 1.6)),
        twine..color = AppColors.primaryShadow.withValues(alpha: 0.22),
      )
      ..drawPath(path, twine..color = const Color(0xFF9D7A5A));
    // The lighter thread twisted into it.
    final thread = <Offset>[];
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at + 3 < metric.length; at += 6) {
        thread
          ..add(metric.getTangentForOffset(at)!.position)
          ..add(metric.getTangentForOffset(at + 3)!.position);
      }
    }
    canvas.drawPoints(
      PointMode.lines,
      thread,
      Paint()
        ..strokeWidth = 1
        ..color = const Color(0xFFD8BD9B),
    );
  }

  @override
  bool shouldRepaint(_StringPainter old) => !listEquals(old.pegs, pegs);
}
