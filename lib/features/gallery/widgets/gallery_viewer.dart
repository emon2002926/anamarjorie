import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/gallery_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../memories/widgets/audio_player_tile.dart';
import '../../memories/widgets/photo_viewer.dart';
import '../../memories/widgets/video_player_page.dart';
import '../controllers/gallery_controller.dart';
import '../models/gallery_model.dart';

/// Opens [item]: a photo over the whole screen with the other photos of [all]
/// beside it, a video in the player, a recording in a sheet.
void showGalleryItem(
  BuildContext context,
  GalleryController controller,
  List<GalleryItem> all,
  GalleryItem item,
) {
  FocusManager.instance.primaryFocus?.unfocus();
  MemoryBar bar(GalleryItem item, {Color ink = AppColors.white}) => MemoryBar(
    childName: controller.childName(item),
    date: item.date,
    ink: ink,
    onOpen: () {
      Get.back();
      controller.openMemory(item);
    },
  );
  if (item.media.isVideo) {
    showVideo(context, item.media.url, bar: bar(item));
  } else if (item.media.isAudio) {
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.w(8),
            context.h(14),
            context.w(8),
            context.h(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              bar(item, ink: AppColors.textPrimary),
              SizedBox(height: context.h(14)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.w(12)),
                child: AudioPlayerTile(id: item.media.id, url: item.media.url),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  } else {
    final photos = [
      for (final other in all)
        if (other.media.isPhoto) other,
    ];
    showPhotos(
      context,
      [for (final photo in photos) photo.media.url],
      first: photos.indexOf(item),
      bar: (index) => bar(photos[index]),
    );
  }
}

/// Whose memory it is from and which day, with the way to it.
class MemoryBar extends StatelessWidget {
  const MemoryBar({
    super.key,
    required this.childName,
    required this.date,
    required this.ink,
    required this.onOpen,
  });

  final String childName;
  final DateTime date;
  final Color ink;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.w(12),
        context.h(6),
        context.w(4),
        context.h(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              // Only as high as its two lines: under it is the photo to swipe.
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  childName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                Text(
                  AppDate.long(date),
                  style: TextStyle(fontSize: context.sp(13.5), color: ink),
                ),
              ],
            ),
          ),
          SizedBox(width: context.w(8)),
          OutlinedButton(
            onPressed: onOpen,
            style: OutlinedButton.styleFrom(
              foregroundColor: ink,
              backgroundColor: Colors.transparent,
              side: BorderSide(color: ink.withValues(alpha: 0.7)),
              minimumSize: Size(0, context.h(38)),
              padding: EdgeInsets.symmetric(horizontal: context.w(12)),
              shape: const StadiumBorder(),
            ),
            child: Text(
              GalleryStrings.get('open_memory'),
              style: TextStyle(
                fontSize: context.sp(13.5),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
