import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/strings/memories_strings.dart';

import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/memories_controller.dart';
import '../models/day_model.dart';
import '../widgets/audio_player_tile.dart';

/// Full-screen memory editor for one day. The background matches the day's
/// card in the grid: its first photo, otherwise the diary page (region photo,
/// or the user's own on paid plans). Diary pages have the PHOTO / VIDEO /
/// AUDIO / NOTE toolbar printed on them; over a photo the app draws it.
class MemoryDetailView extends GetView<MemoriesController> {
  const MemoryDetailView({super.key});

  bool _closeKeyboardOnSwipeDown(ScrollNotification notification) {
    final drag = switch (notification) {
      ScrollUpdateNotification(:final dragDetails) => dragDetails,
      OverscrollNotification(:final dragDetails) => dragDetails,
      _ => null,
    };
    if ((drag?.delta.dy ?? 0) > 2) controller.closeKeyboard();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // No grey strip behind the clock: the page runs up to the top edge.
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        // Tapping an empty part of the page closes the keyboard.
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: controller.closeKeyboard,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Obx(
                () => AppNetworkImage(
                  url: controller.pageBackgroundUrl,
                  fallbackAsset: 'assets/memoryBackground.png',
                ),
              ),
              // Cream wash that turns a photo into diary paper.
              Obx(
                () => ColoredBox(
                  color: controller.coverPhotoUrl.isNotEmpty
                      ? AppColors.background.withValues(alpha: 0.62)
                      : Colors.transparent,
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Obx(
                      () => _EditorHeader(
                        date: controller.editingDateLabel,
                        isSaving: controller.isSaving.value,
                        onBack: controller.skip,
                        onSave: () =>
                            controller.saveMemory(ModalRoute.of(context)!),
                      ),
                    ),
                    // Diary pages have a quote printed above the first line.
                    Obx(
                      () => SizedBox(
                        height: context.h(
                          controller.coverPhotoUrl.isNotEmpty ? 20 : 155,
                        ),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) =>
                            NotificationListener<ScrollNotification>(
                              onNotification: _closeKeyboardOnSwipeDown,
                              child: SingleChildScrollView(
                                // Short pages must notice the swipe too.
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: _WritingArea(minHeight: box.maxHeight),
                              ),
                            ),
                      ),
                    ),
                    if (keyboardOpen)
                      _KeyboardBar(onDone: controller.closeKeyboard)
                    else
                      SizedBox(
                        height: context.h(62),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.w(88),
                          ),
                          child: Obx(
                            () => _MediaToolbar(
                              visible: controller.coverPhotoUrl.isNotEmpty,
                              onPhoto: controller.pickPhoto,
                              onVideo: controller.pickVideo,
                              onAudio: controller.pickAudio,
                              onNote: controller.focusNoteEditor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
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

/// The note with its audio, photo and video cards. The Photos card starts under
/// the note and can be dragged anywhere on the page.
class _WritingArea extends StatefulWidget {
  const _WritingArea({required this.minHeight});

  final double minHeight;

  @override
  State<_WritingArea> createState() => _WritingAreaState();
}

class _WritingAreaState extends State<_WritingArea> {
  final MemoriesController controller = Get.find<MemoriesController>();
  final GlobalKey _paperKey = GlobalKey();

  /// Keeps the drag going when the card leaves the column for the page.
  final GlobalKey _photosKey = GlobalKey();

  Widget _photosCard(BuildContext context, List<MediaModel> photos) {
    return _MovableCard(
      key: _photosKey,
      paperKey: _paperKey,
      onMoved: controller.movePhotoCard,
      onDropped: controller.savePhotoCardPosition,
      child: _PhotosCard(
        photos: photos,
        onRemove: controller.removeMedia,
        onAddPhoto: controller.pickPhoto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasCover = controller.coverPhotoUrl.isNotEmpty;
      final media = controller.media.toList();
      final photos = media.where((m) => m.isPhoto).toList();
      final position = controller.photoCardPosition.value;
      return Stack(
        key: _paperKey,
        children: [
          _DiaryPaper(
            ruled: hasCover,
            minHeight: widget.minHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller.noteController,
                  focusNode: controller.noteFocusNode,
                  maxLines: null,
                  // Leaves a few empty lines to tap and write on.
                  minLines: hasCover ? 8 : null,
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
                _MediaStrip(
                  media: media,
                  photosCard: photos.isNotEmpty && position == null
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: _photosCard(context, photos),
                        )
                      : null,
                  isUploading: controller.isUploading.value,
                  onRemove: controller.removeMedia,
                ),
              ],
            ),
          ),
          if (photos.isNotEmpty && position != null)
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _CardPositionDelegate(position),
                child: _photosCard(context, photos),
              ),
            ),
        ],
      );
    });
  }
}

/// Keeps a [card] of the given size fully on the [paper].
Offset _keepOnPaper(Offset position, Size paper, Size card) => Offset(
  position.dx.clamp(0, math.max(0, paper.width - card.width)).toDouble(),
  position.dy.clamp(0, math.max(0, paper.height - card.height)).toDouble(),
);

class _CardPositionDelegate extends SingleChildLayoutDelegate {
  const _CardPositionDelegate(this.position);

  final Offset position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      _keepOnPaper(position, size, childSize);

  @override
  bool shouldRelayout(_CardPositionDelegate old) => old.position != position;
}

/// Lets a card be dragged around the paper; taps and long-presses inside the
/// card still work.
class _MovableCard extends StatefulWidget {
  const _MovableCard({
    super.key,
    required this.paperKey,
    required this.onMoved,
    required this.onDropped,
    required this.child,
  });

  final GlobalKey paperKey;
  final ValueChanged<Offset> onMoved;
  final VoidCallback onDropped;
  final Widget child;

  @override
  State<_MovableCard> createState() => _MovableCardState();
}

class _MovableCardState extends State<_MovableCard> {
  Offset _position = Offset.zero;

  RenderBox get _card => context.findRenderObject()! as RenderBox;
  RenderBox get _paper =>
      widget.paperKey.currentContext!.findRenderObject()! as RenderBox;

  void _start(DragStartDetails details) {
    _position = _card.localToGlobal(Offset.zero, ancestor: _paper);
  }

  void _update(DragUpdateDetails details) {
    _position += details.delta;
    widget.onMoved(_keepOnPaper(_position, _paper.size, _card.size));
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      // The card is see-through; its empty parts can be grabbed too.
      behavior: HitTestBehavior.opaque,
      gestures: {
        PanGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
              PanGestureRecognizer.new,
              (pan) => pan
                // Starts sooner than the page's own scrolling, so dragging the
                // card moves the card.
                ..gestureSettings = const DeviceGestureSettings(touchSlop: 4)
                ..onStart = _start
                ..onUpdate = _update
                ..onEnd = ((_) => widget.onDropped()),
            ),
      },
      child: widget.child,
    );
  }
}

/// The writing area. Over a photo it is [ruled] edge to edge, at least
/// [minHeight] tall; diary pages already have lines printed in the middle.
class _DiaryPaper extends StatelessWidget {
  const _DiaryPaper({
    required this.ruled,
    required this.minHeight,
    required this.child,
  });

  final bool ruled;
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ruled
          ? _RuledLinesPainter(
              pitch: _linePitch(context),
              color: AppColors.primaryDark.withValues(alpha: 0.4),
            )
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.w(ruled ? 24 : 92),
            0,
            context.w(ruled ? 24 : 92),
            context.h(16),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// One soft line under each row of handwriting.
class _RuledLinesPainter extends CustomPainter {
  const _RuledLinesPainter({required this.pitch, required this.color});

  final double pitch;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.8;
    final rows = (size.height / pitch).floor();
    for (var row = 1; row <= rows; row++) {
      final y = row * pitch - 1;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_RuledLinesPainter old) =>
      old.pitch != pitch || old.color != color;
}

/// Sits on top of the keyboard while writing, in place of the media toolbar.
class _KeyboardBar extends StatelessWidget {
  const _KeyboardBar({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cream,
      shape: const Border(top: BorderSide(color: AppColors.cardBorder)),
      child: Align(
        alignment: Alignment.centerRight,
        heightFactor: 1,
        child: TextButton.icon(
          onPressed: onDone,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryShadow,
            minimumSize: Size(context.w(88), context.h(44)),
            padding: EdgeInsets.symmetric(horizontal: context.w(18)),
          ),
          icon: Icon(Icons.keyboard_hide_outlined, size: context.sp(20)),
          label: Text(
            MemoriesStrings.get('detail_done'),
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// PHOTO / VIDEO / AUDIO / NOTE. When not [visible] only the tap zones remain,
/// over the toolbar printed on the diary page.
class _MediaToolbar extends StatelessWidget {
  const _MediaToolbar({
    required this.visible,
    required this.onPhoto,
    required this.onVideo,
    required this.onAudio,
    required this.onNote,
  });

  final bool visible;
  final VoidCallback onPhoto;
  final VoidCallback onVideo;
  final VoidCallback onAudio;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: visible
          ? AppColors.background.withValues(alpha: 0.88)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(context.w(12)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          _item(context, Icons.photo_camera_outlined, 'detail_photo', onPhoto),
          _item(context, Icons.videocam_outlined, 'detail_video', onVideo),
          _item(context, Icons.mic_none_rounded, 'detail_audio', onAudio),
          _item(context, Icons.edit_outlined, 'detail_note', onNote),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String labelKey,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: visible
            ? Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: context.sp(22),
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(height: context.h(3)),
                      Text(
                        MemoriesStrings.get(labelKey).toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(9),
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}

/// One floating bar: back, the day being edited, save.
class _EditorHeader extends StatelessWidget {
  const _EditorHeader({
    required this.date,
    required this.isSaving,
    required this.onBack,
    required this.onSave,
  });

  final String date;
  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        context.w(16),
        context.h(6),
        context.w(16),
        0,
      ),
      padding: EdgeInsets.all(context.w(3)),
      decoration: BoxDecoration(
        color: AppColors.cream.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(context.w(30)),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow.withValues(alpha: 0.18),
            blurRadius: context.w(16),
            offset: Offset(0, context.h(4)),
          ),
        ],
      ),
      child: Row(
        children: [
          _HeaderButton(
            label: MemoriesStrings.get('detail_back'),
            filled: false,
            onTap: onBack,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(6)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: context.sp(14),
                      color: AppColors.primary,
                    ),
                    SizedBox(width: context.w(6)),
                    Text(
                      date,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: context.sp(13.5),
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _HeaderButton(
            label: MemoriesStrings.get(
              isSaving ? 'detail_saving' : 'detail_save',
            ),
            filled: true,
            onTap: onSave,
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.w(24));
    return SizedBox(
      width: context.w(88),
      height: context.h(42),
      child: Material(
        color: filled ? AppColors.primaryShadow : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(8)),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: filled ? Colors.white : AppColors.textSecondary,
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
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
    this.photosCard,
  });

  final List<MediaModel> media;
  final bool isUploading;
  final ValueChanged<MediaModel> onRemove;

  /// Null when there are no photos or the card was moved onto the page.
  final Widget? photosCard;

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty && !isUploading) return const SizedBox.shrink();
    final audio = media.where((m) => m.isAudio).toList();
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
        if (photosCard != null) ...[photosCard!, gap],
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
}

/// The day's photos, with a grip showing the card can be moved.
class _PhotosCard extends StatelessWidget {
  const _PhotosCard({
    required this.photos,
    required this.onRemove,
    required this.onAddPhoto,
  });

  final List<MediaModel> photos;
  final ValueChanged<MediaModel> onRemove;
  final VoidCallback onAddPhoto;

  static const int _visiblePhotos = 2;

  @override
  Widget build(BuildContext context) {
    final shown = photos.take(_visiblePhotos).toList();
    final thumbWidth = context.w(62);
    final gap = context.w(6);
    final addWidth = context.w(66);
    return SizedBox(
      // Only as wide as its photos and the add button; two photos still fit
      // between the pictures on a diary page.
      width:
          shown.length * (thumbWidth + gap) +
          addWidth +
          _SectionCard.sidePadding(context) * 2,
      child: _SectionCard(
        icon: Icons.image_outlined,
        title: MemoriesStrings.get('detail_photos'),
        onViewAll: photos.length > _visiblePhotos
            ? () => _showAllPhotos(context, photos)
            : null,
        movable: true,
        child: Row(
          children: [
            for (final item in shown)
              Padding(
                padding: EdgeInsets.only(right: gap),
                child: SizedBox(
                  width: thumbWidth,
                  child: _PhotoThumb(item: item, onRemove: onRemove),
                ),
              ),
            SizedBox(
              width: addWidth,
              child: InkWell(
                onTap: onAddPhoto,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: context.h(8)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: context.sp(24),
                        color: AppColors.textSecondary,
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          MemoriesStrings.get('detail_add_image'),
                          style: _hint(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _hint(BuildContext context) => TextStyle(
    fontFamily: 'Georgia',
    fontSize: context.sp(11),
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
    this.movable = false,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final VoidCallback? onViewAll;

  /// Shows a drag grip in the title row and lets the page show through.
  final bool movable;

  static double sidePadding(BuildContext context) => context.w(8);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        sidePadding(context),
        context.h(8),
        sidePadding(context),
        context.h(8),
      ),
      decoration: BoxDecoration(
        color: movable
            ? Colors.transparent
            : Colors.white.withValues(alpha: 0.94),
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
                  size: context.sp(movable ? 19 : 16),
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: context.w(6)),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(movable ? 14 : 12),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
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
                if (movable)
                  Padding(
                    padding: EdgeInsets.only(left: context.w(6)),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      size: context.sp(19),
                      color: AppColors.textHint,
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
