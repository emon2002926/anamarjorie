import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/memories_controller.dart';
import '../models/day_model.dart';

/// Full-screen memory editor for one day. The background is the day's diary
/// page (region photo, or the user's own on paid plans); the toolbar printed
/// at the bottom of the page (PHOTO / VIDEO / AUDIO / NOTE) has tap zones.
class MemoryDetailView extends GetView<MemoriesController> {
  const MemoryDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Obx(
            () => AppNetworkImage(
              url: controller.backgroundUrl.value,
              fallbackAsset: 'assets/memoryBackground.png',
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.w(18),
                    context.h(12),
                    context.w(18),
                    0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _TopActionPill(
                        label: 'SKIP',
                        filled: false,
                        onTap: controller.skip,
                      ),
                      SizedBox(width: context.w(6)),
                      Flexible(
                        child: Obx(
                          () => Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.w(10),
                              vertical: context.h(4),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(
                                context.w(12),
                              ),
                            ),
                            child: Text(
                              controller.editingDateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(12),
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: context.w(6)),
                      Obx(
                        () => _TopActionPill(
                          label: controller.isSaving.value ? 'SAVING' : 'SAVE',
                          filled: true,
                          onTap: controller.saveMemory,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.h(155)),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.w(92)),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: context.h(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: controller.noteController,
                            focusNode: controller.noteFocusNode,
                            maxLines: null,
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: context.sp(13.5),
                              fontStyle: FontStyle.italic,
                              color: AppColors.textPrimary,
                              height: 1.65,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Type Here...',
                              hintStyle: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(13.5),
                                fontStyle: FontStyle.italic,
                                color: AppColors.textSecondary,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          SizedBox(height: context.h(14)),
                          Obx(
                            () => _MediaStrip(
                              media: controller.media.toList(),
                              isUploading: controller.isUploading.value,
                              onRemove: controller.removeMedia,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: context.h(62),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.w(88)),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: controller.pickPhoto,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: controller.pickVideo,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: controller.pickAudio,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: controller.focusNoteEditor,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopActionPill extends StatelessWidget {
  const _TopActionPill({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(28);
    return SizedBox(
      width: context.w(112),
      height: context.h(44),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: filled
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primaryLight, AppColors.primaryDark],
                )
              : null,
          color: filled ? null : Colors.white.withValues(alpha: 0.45),
          border: filled
              ? null
              : Border.all(
                  color: Colors.white.withValues(alpha: 0.75),
                  width: 1.2,
                ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: context.w(10),
              offset: Offset(0, context.h(3)),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  shadows: filled
                      ? null
                      : [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 6,
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Photos and videos of the day, under the note. Long-press removes one.
class _MediaStrip extends StatelessWidget {
  const _MediaStrip({
    required this.media,
    required this.isUploading,
    required this.onRemove,
  });

  final List<MediaModel> media;
  final bool isUploading;
  final ValueChanged<MediaModel> onRemove;

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty && !isUploading) return const SizedBox.shrink();
    final size = context.w(92);
    return Wrap(
      spacing: context.w(8),
      runSpacing: context.h(8),
      children: [
        for (final item in media)
          GestureDetector(
            onLongPress: () => onRemove(item),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.w(10)),
              child: SizedBox(
                width: size,
                height: size,
                child: item.isPhoto
                    ? AppNetworkImage(url: item.url)
                    : Container(
                        color: AppColors.iconSurface,
                        child: Icon(
                          item.isVideo
                              ? Icons.play_circle_outline_rounded
                              : Icons.graphic_eq_rounded,
                          size: context.sp(32),
                          color: AppColors.primary,
                        ),
                      ),
              ),
            ),
          ),
        if (isUploading)
          SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
      ],
    );
  }
}
