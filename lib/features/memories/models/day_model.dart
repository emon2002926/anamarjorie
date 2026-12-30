import 'package:flutter/painting.dart' show Alignment;

import '../../../core/util/app_date.dart';
import '../../auth/models/storage_space.dart';

/// Which part of a day's inspiration photo a phone shows, as the admin chose it.
Alignment _focus(Object? json) => switch (json) {
  [final num x, final num y] => Alignment(
    (x * 2 - 1).clamp(-1, 1).toDouble(),
    (y * 2 - 1).clamp(-1, 1).toDouble(),
  ),
  _ => Alignment.center,
};

class MediaModel {
  const MediaModel({
    required this.id,
    required this.kind,
    required this.url,
    this.previewUrl,
    this.length,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) => MediaModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    kind: json['kind'] as String? ?? 'photo',
    url: json['photo_display_url'] as String? ?? json['url'] as String? ?? '',
    previewUrl: json['photo_thumbnail_url'] as String?,
    length: switch (json['seconds']) {
      final num seconds => Duration(milliseconds: (seconds * 1000).round()),
      _ => null,
    },
  );

  final int id;

  /// photo / video / audio
  final String kind;
  final String url;
  final String? previewUrl;

  /// Of a video or recording; null while the server has not measured it.
  final Duration? length;

  bool get isPhoto => kind == 'photo';
  bool get isVideo => kind == 'video';
  bool get isAudio => kind == 'audio';
}

/// What the user saved for one day (a "memory").
class EntryModel {
  const EntryModel({
    required this.id,
    required this.date,
    this.childId,
    this.note = '',
    this.coverUrl = '',
    this.previewUrl,
    this.backgroundUrl = '',
    this.backgroundPreviewUrl,
    this.media = const [],
    this.isFavorite = false,
    this.storage,
  });

  factory EntryModel.fromJson(Map<String, dynamic> json) => EntryModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    date: AppDate.parse(json['date']) ?? AppDate.today(),
    childId: (json['child_id'] as num?)?.toInt(),
    note: json['note'] as String? ?? '',
    coverUrl:
        json['cover_display_url'] as String? ??
        json['cover_url'] as String? ??
        '',
    previewUrl: (json['cover_url'] as String? ?? '').isNotEmpty
        ? json['cover_thumbnail_url'] as String?
        : json['background_thumbnail_url'] as String?,
    backgroundUrl:
        json['background_display_url'] as String? ??
        json['background_url'] as String? ??
        '',
    backgroundPreviewUrl: json['background_thumbnail_url'] as String?,
    media:
        (json['media'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(MediaModel.fromJson)
            .toList() ??
        const [],
    isFavorite: json['is_favorite'] as bool? ?? false,
    storage: StorageSpace.fromJson(json['storage']),
  );

  final int id;
  final DateTime date;

  /// Whose memory it is. Null while the account has no child: the first one
  /// that is added gets it.
  final int? childId;
  final String note;

  /// First photo of the day ('' when none).
  final String coverUrl;
  final String? previewUrl;

  /// The day's diary background (region photo or the user's own).
  final String backgroundUrl;
  final String? backgroundPreviewUrl;
  final List<MediaModel> media;

  /// True when the user hearted this day (shown in the Favorite tab).
  final bool isFavorite;

  /// What all files of the user take now; only in the answer to a change of files.
  final StorageSpace? storage;

  /// Nothing written and nothing attached: the server keeps no such memory.
  bool get isEmpty => note.trim().isEmpty && media.isEmpty;

  EntryModel copyWith({String? note, bool? isFavorite}) => EntryModel(
    id: id,
    date: date,
    childId: childId,
    note: note ?? this.note,
    coverUrl: coverUrl,
    previewUrl: previewUrl,
    backgroundUrl: backgroundUrl,
    backgroundPreviewUrl: backgroundPreviewUrl,
    media: media,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  String get formattedDate => AppDate.long(date);

  /// Small copy of the day's background, for the Memories page.
  String get backgroundThumbnailUrl => backgroundPreviewUrl ?? backgroundUrl;

  /// Photo if there is one, otherwise the diary background.
  String get thumbnailUrl =>
      previewUrl ?? (coverUrl.isNotEmpty ? coverUrl : backgroundUrl);
}

/// One calendar day: its quote, background, favorite flag and saved memory.
class DayModel {
  const DayModel({
    required this.date,
    this.childId,
    this.quote = '',
    this.backgroundUrl = '',
    this.backgroundFocus = Alignment.center,
    this.bannerUrl = '',
    this.previewUrl,
    this.isFavorite = false,
    this.entry,
    this.isCopy = false,
  });

  factory DayModel.fromJson(Map<String, dynamic> json, {bool isCopy = false}) {
    final entry = json['entry'];
    return DayModel(
      date: AppDate.parse(json['date']) ?? AppDate.today(),
      childId: (json['child_id'] as num?)?.toInt(),
      quote: json['quote'] as String? ?? '',
      backgroundUrl:
          json['background_display_url'] as String? ??
          json['background_url'] as String? ??
          '',
      backgroundFocus: _focus(json['background_focus']),
      bannerUrl:
          json['banner_display_url'] as String? ??
          json['banner_url'] as String? ??
          '',
      previewUrl: json['background_thumbnail_url'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
      entry: entry is Map<String, dynamic> ? EntryModel.fromJson(entry) : null,
      isCopy: isCopy,
    );
  }

  final DateTime date;

  /// Whose day it is; null for the day's inspiration.
  final int? childId;
  final String quote;
  final String backgroundUrl;
  final Alignment backgroundFocus;

  /// Home-banner image set by the admin (empty: the app shows its bundled default).
  final String bannerUrl;
  final String? previewUrl;
  final bool isFavorite;
  final EntryModel? entry;

  /// Kept on this phone earlier: the server may have something newer.
  final bool isCopy;

  String get formattedDate => AppDate.long(date);
}
