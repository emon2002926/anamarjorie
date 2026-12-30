import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/memories_controller.dart';
import '../models/day_model.dart';
import 'audio_player_tile.dart';
import 'photo_viewer.dart';
import 'video_player_page.dart';

/// Opens a file of the page: a photo over the whole screen with the others beside
/// it, a video in the player, a recording in a sheet. Each can be removed there.
void openMedia(
  BuildContext context,
  MemoriesController controller,
  MediaModel item,
) {
  Widget remove(MediaModel item, {Color ink = AppColors.white}) => Align(
    alignment: Alignment.centerLeft,
    // Only as high as the button: under it is the photo to swipe.
    heightFactor: 1,
    child: TextButton.icon(
      onPressed: () {
        Get.back();
        controller.removeMedia(item);
      },
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: Size(0, context.h(44)),
        padding: EdgeInsets.symmetric(horizontal: context.w(14)),
      ),
      icon: const Icon(Icons.delete_outline_rounded),
      label: Text(MemoriesStrings.get('remove_confirm')),
    ),
  );
  if (item.isVideo) {
    showVideo(context, item.url, bar: remove(item));
  } else if (item.isAudio) {
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.w(20),
            context.h(20),
            context.w(20),
            context.h(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AudioPlayerTile(id: item.id, url: item.url),
              SizedBox(height: context.h(6)),
              remove(item, ink: AppColors.error),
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
      for (final other in controller.media)
        if (other.isPhoto) other,
    ];
    showPhotos(
      context,
      [for (final photo in photos) photo.url],
      first: photos.indexOf(item),
      bar: (index) => remove(photos[index]),
    );
  }
}
