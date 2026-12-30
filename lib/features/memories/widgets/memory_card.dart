import 'package:flutter/material.dart';

import '../models/day_model.dart';
import 'day_card.dart';

/// Grid card for one saved day.
class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.entry,
    this.onFavoriteTap,
    this.onTap,
  });

  final EntryModel entry;

  /// Tapping the heart; when null the heart is not shown.
  final VoidCallback? onFavoriteTap;

  /// Tapping anywhere else on the card.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => DayCard(
    date: entry.date,
    note: entry.note,
    backgroundUrl: entry.backgroundThumbnailUrl,
    media: entry.media,
    isFavorite: entry.isFavorite,
    onFavoriteTap: onFavoriteTap,
    onTap: onTap,
  );
}
