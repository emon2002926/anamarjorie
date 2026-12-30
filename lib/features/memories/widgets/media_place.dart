import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../models/day_model.dart';
import 'audio_recorder_sheet.dart' show formatAudioDuration;
import 'video_still_builder.dart';

/// The purple of what is chosen or done in "My Media", as the client drew it.
const mediaPurple = Color(0xFF6A3CA5);

/// White-edged print of a photo, a video or a recording.
class MediaPrint extends StatelessWidget {
  const MediaPrint({super.key, required this.child, this.radius = 10});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final edge = context.w(3);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(context.w(radius)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow.withValues(alpha: 0.28),
            blurRadius: context.w(7),
            offset: Offset(0, context.w(2)),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(edge),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(context.w(radius) - edge),
          child: child,
        ),
      ),
    );
  }
}

/// What is in a file: the photo, the first picture of the video, or a wave.
class MediaPicture extends StatelessWidget {
  const MediaPicture({super.key, required this.item});

  final MediaModel item;

  @override
  Widget build(BuildContext context) {
    if (item.isPhoto) return AppNetworkImage(url: item.previewUrl ?? item.url);
    if (item.isAudio) {
      return _Player(
        icon: Icons.graphic_eq_rounded,
        color: const Color(0xFFFDE3D3),
        length: item.length,
      );
    }
    return VideoStillBuilder(
      url: item.url,
      builder: (context, still) => _Player(
        icon: Icons.play_arrow_rounded,
        color: const Color(0xFFE2EBF8),
        length: item.length ?? still?.length,
        picture: still == null
            ? null
            : Image.memory(
                still.picture,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
      ),
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({
    required this.icon,
    required this.color,
    required this.length,
    this.picture,
  });

  final IconData icon;
  final Color color;
  final Duration? length;
  final Widget? picture;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: color),
      ?picture,
      Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.paper.withValues(alpha: 0.94),
                ),
                child: Padding(
                  padding: EdgeInsets.all(context.w(3)),
                  child: Icon(
                    icon,
                    size: context.w(19),
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (length case final length?) ...[
                SizedBox(height: context.w(2)),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.paper.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(context.w(8)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.w(5)),
                    child: Text(
                      formatAudioDuration(length),
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

/// A file with the check mark that says it is saved. A tap opens it, holding it
/// asks to remove it.
class SavedPlace extends StatelessWidget {
  const SavedPlace({
    super.key,
    required this.item,
    required this.onOpen,
    required this.onRemove,
  });

  final MediaModel item;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MemoriesStrings.get('detail_${item.kind}'),
      onLongPressHint: MemoriesStrings.get('remove_confirm'),
      child: GestureDetector(
        onTap: onOpen,
        onLongPress: onRemove,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            MediaPrint(child: MediaPicture(item: item)),
            Positioned(
              top: context.w(-5),
              right: context.w(-5),
              child: Container(
                width: context.w(18),
                height: context.w(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: mediaPurple,
                  border: Border.all(color: AppColors.white, width: 1.5),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: context.w(11),
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A place without a file: free, or locked until there is a bigger plan.
class EmptyPlace extends StatelessWidget {
  const EmptyPlace({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isLocked = false,
  });

  final IconData icon;

  /// For a screen reader.
  final String label;
  final VoidCallback onTap;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final color = isLocked ? const Color(0xFF9C7B6B) : mediaPurple;
    return Semantics(
      button: true,
      label: label,
      child: CustomPaint(
        painter: _DashedEdge(
          color: color.withValues(alpha: isLocked ? 0.9 : 0.6),
          radius: context.w(10),
        ),
        child: Material(
          color: isLocked
              ? AppColors.paper.withValues(alpha: 0.4)
              : const Color(0xFFF3E9FC).withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(context.w(10)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Icon(icon, size: context.w(22), color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedEdge extends CustomPainter {
  const _DashedEdge({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.6),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color;
    for (final metric in edge.computeMetrics()) {
      // Whole dashes, so the last one doesn't touch the first.
      final step = metric.length / (metric.length / 7).round();
      for (var at = 0.0; at < metric.length - 1; at += step) {
        canvas.drawPath(metric.extractPath(at, at + step * 0.6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedEdge old) =>
      old.color != color || old.radius != radius;
}
