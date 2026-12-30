import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/screen_size.dart';
import '../controllers/memories_controller.dart';
import 'media_place.dart';
import 'media_viewer.dart';
import 'upload_spinner.dart';

/// The kinds of files a page can have, with their colours as the client drew them.
enum _Kind {
  photo(Icons.image_outlined, Color(0xFFF0E3FC), Color(0xFF5B2C98)),
  video(Icons.videocam_outlined, Color(0xFFE2EBF8), Color(0xFF2F6294)),
  audio(Icons.mic_none_rounded, Color(0xFFFDE3D3), Color(0xFF83461F));

  const _Kind(this.icon, this.fill, this.ink);

  final IconData icon;
  final Color fill;
  final Color ink;
}

/// "My Media": every photo, video and recording of the page, in a bar above the
/// buttons. A tap opens it, and it shows the files, the free places, and what a
/// bigger plan would add.
class MediaTray extends GetView<MemoriesController> {
  const MediaTray({super.key});

  void _onSwipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed.abs() > 150) controller.showMedia(open: speed < 0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.w(16)),
      decoration: BoxDecoration(
        // Deeper than the lined paper, so the card stands off the page.
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7E8DA), Color(0xFFEFDBC9)],
        ),
        borderRadius: BorderRadius.circular(context.w(24)),
        border: Border.all(color: const Color(0xFFD9BEA8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow.withValues(alpha: 0.26),
            blurRadius: context.w(18),
            offset: Offset(0, context.w(6)),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          onVerticalDragEnd: _onSwipe,
          child: Obx(() {
            final isOpen = controller.mediaOpen.value;
            final content = isOpen ? const _Library() : const _Bar();
            return AnimatedSize(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              // With very big letters nothing would be left of the page on a
              // small phone.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.4,
                child: content,
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Closed: the last file, how many there are, and how much of the plan is used.
class _Bar extends GetView<MemoriesController> {
  const _Bar();

  /// "1 photo • 0 videos • 0 audio"
  String _counts() => _Kind.values
      .map((kind) {
        final n = controller.usedToday(kind.name);
        return MemoriesStrings.get(
          'media_count_${kind.name}_${n == 1 ? 'one' : 'many'}',
          {'n': '$n'},
        );
      })
      .join(' • ');

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MemoriesStrings.get('media_open'),
      child: InkWell(
        onTap: controller.showMedia,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.w(10),
            context.h(9),
            context.w(8),
            context.h(9),
          ),
          child: Row(
            children: [
              const _LastFile(),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              MemoriesStrings.get('media_title'),
                              style: _title(context, 17.5),
                            ),
                          ),
                        ),
                        SizedBox(width: context.w(6)),
                        Flexible(
                          flex: 2,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final kind in _Kind.values)
                                  _CountChip(kind: kind),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.h(2)),
                    _Status(size: 12.5, idle: _counts),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: context.sp(26),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What is on its way, or else [idle].
class _Status extends GetView<MemoriesController> {
  const _Status({required this.size, required this.idle});

  final double size;
  final String Function() idle;

  @override
  Widget build(BuildContext context) => Obx(() {
    final coming = controller.uploading.value;
    final text = controller.isShrinking.value
        ? MemoriesStrings.get('media_shrinking')
        : coming != null
        ? MemoriesStrings.get('media_adding_$coming')
        : idle();
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: context.sp(size),
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  });
}

/// A small leaning print of the newest file, with blossom behind it.
class _LastFile extends GetView<MemoriesController> {
  const _LastFile();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.w(60),
      height: context.w(44),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: context.w(-23),
            top: context.w(5),
            child: Transform.rotate(
              angle: math.pi / 2.3,
              child: Image.asset(_flowers, width: context.w(66)),
            ),
          ),
          Positioned.fill(
            left: context.w(12),
            child: Transform.rotate(
              angle: -0.05,
              child: MediaPrint(
                radius: 9,
                child: Obx(() {
                  if (controller.isUploading) {
                    return const ColoredBox(
                      color: AppColors.tint,
                      child: UploadSpinner(),
                    );
                  }
                  final newest = controller.media.reversed.toList();
                  // A photo says the most.
                  final item =
                      newest.firstWhereOrNull((m) => m.isPhoto) ??
                      newest.firstWhereOrNull((m) => m.isVideo) ??
                      newest.firstOrNull;
                  if (item == null) {
                    return ColoredBox(
                      color: _Kind.photo.fill,
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        size: context.w(21),
                        color: _Kind.photo.ink,
                      ),
                    );
                  }
                  return SizedBox.expand(
                    key: ValueKey(item.id),
                    child: MediaPicture(item: item),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The small label with how much of the plan is used, or a lock.
class _CountChip extends GetView<MemoriesController> {
  const _CountChip({required this.kind});

  final _Kind kind;

  @override
  Widget build(BuildContext context) => Obx(() {
    final count = controller.usage(kind.name);
    final style = TextStyle(
      fontSize: context.sp(12.5),
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    );
    return Container(
      margin: EdgeInsets.only(left: context.w(5)),
      padding: EdgeInsets.symmetric(
        horizontal: context.w(7),
        vertical: context.h(4),
      ),
      decoration: BoxDecoration(
        color: kind.fill,
        borderRadius: BorderRadius.circular(context.w(14)),
      ),
      child: Row(
        children: [
          Icon(kind.icon, size: context.sp(15), color: kind.ink),
          SizedBox(width: context.w(3)),
          if (count == null)
            Icon(Icons.lock_rounded, size: context.sp(13), color: kind.ink)
          else
            Text(count, style: style),
        ],
      ),
    );
  });
}

/// Open: the files of one kind, and the places for more.
class _Library extends GetView<MemoriesController> {
  const _Library();

  @override
  Widget build(BuildContext context) {
    final side = context.w(14);
    return Stack(
      children: [
        Positioned(
          top: 0,
          right: context.w(38),
          child: Image.asset(_flowers, width: context.w(76)),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              label: MemoriesStrings.get('media_close'),
              child: InkWell(
                onTap: () => controller.showMedia(open: false),
                child: Column(
                  children: [
                    Container(
                      width: context.w(34),
                      height: context.w(4),
                      margin: EdgeInsets.only(top: context.h(7)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB09385),
                        borderRadius: BorderRadius.circular(context.w(2)),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        side,
                        context.h(4),
                        context.w(8),
                        context.h(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  MemoriesStrings.get('media_library'),
                                  style: _title(context, 19),
                                ),
                                _Status(
                                  size: 13,
                                  idle: () =>
                                      MemoriesStrings.get('media_about'),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_up_rounded,
                            size: context.sp(26),
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Row(
                children: [
                  for (final kind in _Kind.values) ...[
                    if (kind != _Kind.photo) SizedBox(width: context.w(6)),
                    Expanded(child: _Tab(kind: kind)),
                  ],
                ],
              ),
            ),
            const _Places(),
            // Its letters grow less: the page above needs the room.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: const _Upgrade(),
            ),
            SizedBox(height: context.h(8)),
          ],
        ),
      ],
    );
  }
}

class _Tab extends GetView<MemoriesController> {
  const _Tab({required this.kind});

  final _Kind kind;

  @override
  Widget build(BuildContext context) => Obx(() {
    final isShown = controller.mediaKind.value == kind.name;
    final count = controller.usage(kind.name);
    final ink = isShown ? _Kind.photo.ink : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: isShown,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => controller.showMedia(kind: kind.name),
          customBorder: const StadiumBorder(),
          // Higher than the pill that is drawn, for the finger.
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            child: Ink(
              decoration: ShapeDecoration(
                color: isShown
                    ? _Kind.photo.fill
                    : AppColors.paper.withValues(alpha: 0.85),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: isShown
                        ? const Color(0xFFC6A6E6)
                        : const Color(0xFFD9BEA8),
                  ),
                ),
              ),
              child: Container(
                constraints: BoxConstraints(minHeight: context.h(38)),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: context.w(6)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(kind.icon, size: context.sp(17), color: ink),
                      SizedBox(width: context.w(4)),
                      Text(
                        MemoriesStrings.get('media_${kind.name}'),
                        style: TextStyle(
                          fontSize: context.sp(13.5),
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      SizedBox(width: context.w(3)),
                      if (count == null)
                        Icon(
                          Icons.lock_rounded,
                          size: context.sp(13),
                          color: ink,
                        )
                      else
                        Text(
                          '($count)',
                          style: TextStyle(
                            fontSize: context.sp(13),
                            color: ink,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  });
}

/// One row; when there are more than fit, it is swiped sideways.
class _Places extends GetView<MemoriesController> {
  const _Places();

  @override
  Widget build(BuildContext context) => Obx(() {
    final kind = _Kind.values.byName(controller.mediaKind.value);
    final files = [
      for (final item in controller.media)
        if (item.kind == kind.name) item,
    ];
    final isComing = controller.uploading.value == kind.name;
    final places = controller.placesFor(kind.name);
    return _Row(
      key: ValueKey(kind),
      // Goes to the newest file.
      count: files.length + (isComing ? 1 : 0),
      children: [
        for (final item in files)
          SavedPlace(
            key: ValueKey('${item.kind}_${item.id}'),
            item: item,
            onOpen: () => openMedia(context, controller, item),
            onRemove: () => controller.removeMedia(item),
          ),
        if (isComing)
          const MediaPrint(
            child: ColoredBox(color: AppColors.tint, child: UploadSpinner()),
          ),
        for (var i = isComing ? 1 : 0; i < places.free; i++)
          EmptyPlace(
            icon: Icons.add_rounded,
            label: MemoriesStrings.get('media_add_${kind.name}'),
            onTap: () => controller.pick(kind.name),
          ),
        for (var i = 0; i < places.locked; i++)
          EmptyPlace(
            icon: Icons.lock_rounded,
            label: MemoriesStrings.get('media_locked'),
            onTap: () => controller.explainLimit(kind.name),
            isLocked: true,
          ),
      ],
    );
  });
}

/// On the free plan: what the next plan adds to the open kind, and the way to it.
class _Upgrade extends GetView<MemoriesController> {
  const _Upgrade();

  @override
  Widget build(BuildContext context) => Obx(() {
    final kind = controller.mediaKind.value;
    final plan = controller.upgradeFor(kind);
    if (plan == null) return const SizedBox.shrink();
    final n = plan.maxPerDay(kind);
    final radius = BorderRadius.circular(context.w(16));
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.w(14),
        context.h(2),
        context.w(14),
        context.h(4),
      ),
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.warmPaper,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(color: Color(0xFFD9BEA8)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => controller.openPlans(plan),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: EdgeInsets.fromLTRB(
                context.w(12),
                context.h(6),
                context.w(7),
                context.h(6),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_outlined,
                    size: context.sp(22),
                    color: AppColors.warm,
                  ),
                  SizedBox(width: context.w(8)),
                  Expanded(
                    child: Text(
                      MemoriesStrings.get(
                        'media_more_${kind}_${n == 1 ? 'one' : 'many'}',
                        {'n': '$n', 'plan': plan.localizedName},
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: context.w(8)),
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      context.w(13),
                      context.h(7),
                      context.w(7),
                      context.h(7),
                    ),
                    decoration: const ShapeDecoration(
                      color: AppColors.warm,
                      shape: StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          MemoriesStrings.get('media_upgrade'),
                          style: TextStyle(
                            fontSize: context.sp(13.5),
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: context.sp(18),
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  });
}

class _Row extends StatefulWidget {
  const _Row({super.key, required this.count, required this.children});

  final int count;
  final List<Widget> children;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(_Row old) {
    super.didUpdateWidget(old);
    if (widget.count <= old.count) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = context.w(14);
      final gap = context.w(9);
      // Five fill the row.
      final width = (box.maxWidth - side * 2 - gap * 4) / 5;
      return SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        // Room for the check marks and shadows at the edges.
        padding: EdgeInsets.fromLTRB(side, context.w(9), side, context.w(8)),
        child: Row(
          children: [
            for (final (i, place) in widget.children.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              SizedBox(
                key: place.key,
                width: width,
                height: math.max(width * 0.95, 48),
                child: place,
              ),
            ],
          ],
        ),
      );
    },
  );
}

const _flowers = 'assets/media_flowers.webp';

TextStyle _title(BuildContext context, double size) => TextStyle(
  fontFamily: AppFonts.title,
  fontSize: context.sp(size),
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);
