import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/favorite_strings.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../models/day_model.dart';

/// Look of a day in the diary of a child and in Favorites: a big day
/// number, the heart, the note on the day's faded background, and what else is
/// inside. The user's photos are never shown here, only counted.
class DayCard extends StatelessWidget {
  const DayCard({
    super.key,
    required this.date,
    required this.note,
    required this.backgroundUrl,
    this.media = const [],
    this.childName,
    this.isFavorite = false,
    this.isInspiration = false,
    this.onFavoriteTap,
    this.onTap,
  });

  /// Width / height of the card in a grid.
  static const double aspectRatio = 0.84;

  final DateTime date;
  final String note;
  final String backgroundUrl;
  final List<MediaModel> media;

  /// Whose memory it is, where the memories of several children are mixed.
  final String? childName;
  final bool isFavorite;

  /// [note] is the day's inspiration, not something the user wrote.
  final bool isInspiration;

  /// Tapping the heart; when null the heart is not shown.
  final VoidCallback? onFavoriteTap;

  /// Tapping anywhere else on the card.
  final VoidCallback? onTap;

  static const _icons = {
    'photo': Icons.photo_outlined,
    'video': Icons.videocam_outlined,
    'audio': Icons.mic_none_rounded,
  };

  /// How many files of each kind, only the kinds that are there.
  Map<String, int> get _files => {
    for (final kind in _icons.keys)
      if (media.where((m) => m.kind == kind).length case final n when n > 0)
        kind: n,
  };

  @override
  Widget build(BuildContext context) {
    final files = _files;
    final hasNote = note.trim().isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(context.w(20)),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12704A32),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            url: backgroundUrl,
            placeholderColor: AppColors.creamDark,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.paper.withValues(alpha: 0.97),
                  AppColors.paper.withValues(alpha: 0.86),
                  AppColors.paper.withValues(alpha: 0.35),
                ],
                stops: const [0, 0.58, 1],
              ),
            ),
          ),
          // Above the picture, or it would hide what a tap draws.
          if (onTap == null)
            _content(context, files, hasNote)
          else
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: _content(context, files, hasNote),
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, Map<String, int> files, bool hasNote) =>
      Padding(
        padding: EdgeInsets.fromLTRB(
          context.w(14),
          context.w(4),
          context.w(4),
          context.w(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _top(context),
            SizedBox(height: context.h(2)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: context.w(10)),
                child: hasNote ? _note(context) : _inside(context, files),
              ),
            ),
            if (childName != null ||
                hasNote && (files.isNotEmpty || isInspiration)) ...[
              SizedBox(height: context.h(6)),
              Wrap(
                spacing: context.w(6),
                runSpacing: context.w(4),
                children: [
                  if (childName case final name?)
                    _Tag(icon: Icons.face_rounded, label: name),
                  if (isInspiration)
                    _Tag(
                      icon: Icons.auto_awesome_outlined,
                      label: FavoriteStrings.get('favorite_inspiration'),
                    ),
                  if (hasNote)
                    for (final MapEntry(key: kind, value: n) in files.entries)
                      _Tag(
                        icon: _icons[kind]!,
                        label: '$n',
                        meaning: _count(kind, n),
                      ),
                ],
              ),
            ],
          ],
        ),
      );

  Widget _top(BuildContext context) {
    final small = TextStyle(
      fontSize: context.sp(12.5),
      fontWeight: FontWeight.w600,
      height: 1.15,
      color: AppColors.textSecondary,
    );
    return SizedBox(
      height: math.max(48, context.w(48)),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: AppDate.long(date),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontFamily: AppFonts.title,
                        fontSize: context.sp(28),
                        fontWeight: FontWeight.w700,
                        height: 1,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: context.w(7)),
                    Text(
                      '${AppDate.monthShort(date)}'
                      // The year only when it is not this one.
                      '${date.year == DateTime.now().year ? '' : ' ${date.year}'}'
                      '\n${AppDate.weekdayShort(date)}',
                      style: small,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onFavoriteTap != null)
            IconButton(
              tooltip: FavoriteStrings.get(
                isFavorite ? 'favorite_remove' : 'favorite_add',
              ),
              onPressed: onFavoriteTap,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: context.sp(22),
                color: isFavorite ? AppColors.heart : AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _note(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppFonts.title,
      fontSize: context.sp(15.5),
      fontStyle: FontStyle.italic,
      height: 1.36,
      color: AppColors.textPrimary,
    );
    // As many whole lines as fit, also with a bigger text size on the phone.
    return LayoutBuilder(
      builder: (context, box) {
        final line =
            MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            style.height!;
        return Text(
          note,
          maxLines: math.max(1, (box.maxHeight / line).floor()),
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }

  /// A day without a note says what it holds instead of looking empty: a line
  /// for each kind, or small labels beside each other where those lines don't
  /// fit (the list, small phones, bigger text).
  Widget _inside(BuildContext context, Map<String, int> files) => LayoutBuilder(
    builder: (context, box) {
      final line =
          MediaQuery.textScalerOf(context).scale(context.sp(14.5)) * 1.4;
      final row = context.h(6) + math.max(context.w(32), line);
      if (files.length * row <= box.maxHeight) return _lines(context, files);
      return Padding(
        padding: EdgeInsets.only(top: context.h(4)),
        child: Wrap(
          spacing: context.w(6),
          runSpacing: context.w(4),
          clipBehavior: Clip.hardEdge,
          children: [
            for (final MapEntry(key: kind, value: n) in files.entries)
              _Tag(icon: _icons[kind]!, label: _count(kind, n)),
          ],
        ),
      );
    },
  );

  Widget _lines(BuildContext context, Map<String, int> files) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final MapEntry(key: kind, value: n) in files.entries)
        Padding(
          padding: EdgeInsets.only(top: context.h(6)),
          child: Row(
            children: [
              CircleAvatar(
                radius: context.w(16),
                backgroundColor: AppColors.tintStrong,
                child: Icon(
                  _icons[kind],
                  size: context.sp(18),
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: context.w(9)),
              Expanded(
                // Smaller rather than "1 voice mem…" on a narrow card.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _count(kind, n),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: context.sp(14.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );

  /// "1 photo" / "3 photos"
  String _count(String kind, int n) => MemoriesStrings.get(
    'count_${kind}_${n == 1 ? 'one' : 'many'}',
    {'n': '$n'},
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label, this.meaning});

  final IconData icon;
  final String label;

  /// Read aloud instead of [label].
  final String? meaning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(8),
        vertical: context.h(3),
      ),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(context.w(20)),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: context.sp(14), color: AppColors.primary),
          SizedBox(width: context.w(4)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              semanticsLabel: meaning,
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
