import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../models/day_model.dart';

/// Grid card for one saved day: its photo, or — when there is no photo —
/// the diary background with the start of the note. Date along the bottom.
class MemoryCard extends StatelessWidget {
  const MemoryCard({super.key, required this.entry, this.onFavoriteTap});

  final EntryModel entry;

  /// Tapping the heart; when null the heart is not shown.
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = entry.coverUrl.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.w(14)),
        color: const Color(0xFFEBE2D5),
        border: Border.all(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            url: entry.thumbnailUrl,
            fallbackAsset: 'assets/memoryBackground.png',
          ),
          if (!hasPhoto)
            Container(color: const Color(0xFFF7F0E6).withValues(alpha: 0.72)),
          Padding(
            padding: EdgeInsets.all(context.w(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!hasPhoto)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: onFavoriteTap != null ? context.w(24) : 0,
                      ),
                      child: Text(
                        entry.note,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: context.sp(13),
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(8),
                    vertical: context.h(3),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(context.w(10)),
                  ),
                  child: Text(
                    entry.formattedDate,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: context.sp(10.5),
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onFavoriteTap != null)
            Positioned(
              top: context.w(8),
              right: context.w(8),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFavoriteTap,
                child: Container(
                  padding: EdgeInsets.all(context.w(6)),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    entry.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: context.sp(18),
                    color: entry.isFavorite
                        ? AppColors.error
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
