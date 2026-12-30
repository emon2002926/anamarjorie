import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../../memories/widgets/audio_recorder_sheet.dart'
    show formatAudioDuration;
import '../../memories/widgets/video_still_builder.dart';
import '../../memories/widgets/voice_wave.dart';
import '../models/gallery_model.dart';

/// A photo, the first picture of a video, or a small waveform.
class GalleryTile extends StatelessWidget {
  const GalleryTile({super.key, required this.item, required this.onTap});

  final GalleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final media = item.media;
    final radius = BorderRadius.circular(context.w(12));
    return Semantics(
      button: true,
      label: GalleryStrings.get('item_${media.kind}', {
        'date': AppDate.long(item.date),
      }),
      excludeSemantics: true,
      child: Material(
        color: AppColors.warmTintStrong,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            switch (media.kind) {
              'video' => _video(context),
              'audio' => _audio(context),
              _ => _photo(context),
            },
            // Above the picture, or it would hide what a tap draws.
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photo(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      AppNetworkImage(
        url: item.media.previewUrl ?? item.media.url,
        placeholderColor: AppColors.warmTintStrong,
      ),
      _mark(context, Icons.photo_outlined),
    ],
  );

  Widget _video(BuildContext context) => VideoStillBuilder(
    url: item.media.url,
    builder: (context, still) {
      final length = item.media.length ?? still?.length;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (still != null)
            Image.memory(
              still.picture,
              fit: BoxFit.cover,
              // Kept as it was read: far bigger than a tile.
              cacheWidth:
                  (context.w(170) * MediaQuery.devicePixelRatioOf(context))
                      .round(),
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          _mark(context, Icons.play_arrow_rounded),
          if (length != null)
            Positioned(
              right: context.w(6),
              bottom: context.w(8),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w(7),
                  vertical: context.w(1),
                ),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary.withValues(alpha: 0.62),
                  borderRadius: BorderRadius.circular(context.w(10)),
                ),
                child: Text(
                  formatAudioDuration(length),
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _audio(BuildContext context) => Padding(
    padding: EdgeInsets.all(context.w(10)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.mic_rounded, size: context.sp(24), color: AppColors.warm),
        Flexible(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: context.w(5)),
            child: VoiceWave(
              height: context.w(26),
              ink: AppColors.warm,
              bars: 17,
            ),
          ),
        ),
        Text(
          switch (item.media.length) {
            final length? => formatAudioDuration(length),
            null => '',
          },
          textScaler: MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.4),
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w700,
            color: AppColors.warm,
          ),
        ),
      ],
    ),
  );

  /// What it is, in the corner.
  Widget _mark(BuildContext context, IconData icon) => Positioned(
    left: context.w(6),
    bottom: context.w(6),
    child: Container(
      width: context.w(24),
      height: context.w(24),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.warm.withValues(alpha: 0.88),
        border: Border.all(color: AppColors.white, width: 1.2),
      ),
      child: Icon(icon, size: context.w(14), color: AppColors.white),
    ),
  );
}
