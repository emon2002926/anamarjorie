import 'package:flutter/material.dart';

import '../../memories/models/day_model.dart';
import '../../memories/widgets/day_card.dart';
import '../models/home_model.dart';

/// Home card for one memory.
class HomeMemoryCard extends StatelessWidget {
  const HomeMemoryCard({
    super.key,
    required this.memory,
    this.media = const [],
    this.onFavoriteTap,
  });

  final HomeMemoryModel memory;
  final List<MediaModel> media;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) => DayCard(
    date: memory.date,
    note: memory.note,
    backgroundUrl: memory.backgroundImage,
    media: media,
    isFavorite: memory.isFavorite ?? false,
    // Hidden when the server does not say whether the day is a favorite.
    onFavoriteTap: memory.isFavorite == null ? null : onFavoriteTap,
  );
}
