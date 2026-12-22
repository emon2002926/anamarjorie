import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/memories_controller.dart';
import '../models/day_model.dart';
import '../widgets/audio_player_tile.dart';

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
                        label: MemoriesStrings.get('detail_skip'),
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
                          label: controller.isSaving.value
                              ? MemoriesStrings.get('detail_saving')
                              : MemoriesStrings.get('detail_save'),
                          filled: true,
                          onTap: () =>
                              controller.saveMemory(ModalRoute.of(context)!),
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
                            style: _noteStyle(context),
                            strutStyle: _noteStrut(context),
                            decoration: InputDecoration(
                              hintText: MemoriesStrings.get('detail_hint'),
                              hintStyle: _noteStyle(
                                context,
                              ).copyWith(color: AppColors.textSecondary),
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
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
                              onAddPhoto: controller.pickPhoto,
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

/// The page is ruled paper, so the handwriting sits on a fixed line pitch.
double _linePitch(BuildContext context) => context.w(21.8);

TextStyle _noteStyle(BuildContext context) => TextStyle(
  fontFamily: 'Kalam',
  fontSize: context.sp(15.5),
  color: AppColors.textPrimary,
);

StrutStyle _noteStrut(BuildContext context) => StrutStyle(
  fontFamily: 'Kalam',
  fontSize: context.sp(15.5),
  height: _linePitch(context) / context.sp(15.5),
  forceStrutHeight: true,
);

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

/// Voice memories, photos and videos of the day as white cards under the
/// note. Long-press removes one.
class _MediaStrip extends StatelessWidget {
  const _MediaStrip({
    required this.media,
    required this.isUploading,
    required this.onRemove,
    required this.onAddPhoto,
  });

  final List<MediaModel> media;
  final bool isUploading;
  final ValueChanged<MediaModel> onRemove;
  final VoidCallback onAddPhoto;

  static const int _visiblePhotos = 3;

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty && !isUploading) return const SizedBox.shrink();
    final audio = media.where((m) => m.isAudio).toList();
    final photos = media.where((m) => m.isPhoto).toList();
    final videos = media.where((m) => m.isVideo).toList();
    final gap = SizedBox(height: context.h(10));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (audio.isNotEmpty) ...[
          _SectionCard(
            icon: Icons.graphic_eq_rounded,
            title: MemoriesStrings.get('detail_audio'),
            child: Column(
              children: [
                for (final item in audio)
                  AudioPlayerTile(
                    key: ValueKey('audio_${item.id}'),
                    id: item.id,
                    url: item.url,
                    onLongPress: () => onRemove(item),
                  ),
              ],
            ),
          ),
          gap,
        ],
        if (photos.isNotEmpty) ...[
          _SectionCard(
            icon: Icons.image_outlined,
            title: MemoriesStrings.get('detail_photos'),
            onViewAll: photos.length > _visiblePhotos
                ? () => _showAllPhotos(context, photos)
                : null,
            child: Row(
              children: [
                for (final item in photos.take(_visiblePhotos))
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: context.w(6)),
                      child: _PhotoThumb(item: item, onRemove: onRemove),
                    ),
                  ),
                for (
                  var i = photos.length.clamp(0, _visiblePhotos);
                  i < _visiblePhotos;
                  i++
                )
                  const Expanded(child: SizedBox()),
                Expanded(
                  child: InkWell(
                    onTap: onAddPhoto,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: context.h(14)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('+', style: _hint(context)),
                          Text(
                            MemoriesStrings.get('detail_add_image'),
                            style: _hint(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          gap,
        ],
        if (videos.isNotEmpty) ...[
          _SectionCard(
            icon: Icons.play_circle_outline_rounded,
            title: MemoriesStrings.get('detail_video'),
            child: Column(
              children: [
                for (final item in videos)
                  GestureDetector(
                    onLongPress: () => onRemove(item),
                    child: Container(
                      height: context.h(92),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.iconSurface,
                        borderRadius: BorderRadius.circular(context.w(8)),
                      ),
                      child: Center(
                        child: Container(
                          width: context.w(34),
                          height: context.w(34),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.textPrimary,
                          ),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: context.sp(22),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          gap,
        ],
        if (isUploading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: context.h(6)),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  TextStyle _hint(BuildContext context) => TextStyle(
    fontFamily: 'Georgia',
    fontSize: context.sp(9.5),
    color: AppColors.textSecondary,
  );

  void _showAllPhotos(BuildContext context, List<MediaModel> photos) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.w(20)),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(16)),
          child: GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            mainAxisSpacing: context.w(8),
            crossAxisSpacing: context.w(8),
            children: [
              for (final item in photos)
                _PhotoThumb(
                  item: item,
                  onRemove: (m) {
                    Navigator.of(sheetContext).pop();
                    onRemove(m);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.item, required this.onRemove});

  final MediaModel item;
  final ValueChanged<MediaModel> onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => onRemove(item),
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                child: AppNetworkImage(url: item.url, fit: BoxFit.contain),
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
      ),
      child: AspectRatio(
        aspectRatio: 0.9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(context.w(5)),
          child: AppNetworkImage(url: item.previewUrl ?? item.url),
        ),
      ),
    );
  }
}

/// White rounded card with an icon, a title and an optional "View all".
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.onViewAll,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        context.w(8),
        context.h(8),
        context.w(8),
        context.h(8),
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(context.w(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.w(2),
              0,
              context.w(2),
              context.h(6),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: context.sp(16),
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: context.w(6)),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(12),
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (onViewAll != null)
                  GestureDetector(
                    onTap: onViewAll,
                    child: Text(
                      MemoriesStrings.get('detail_view_all'),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(11),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
