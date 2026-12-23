import '../../../core/util/app_date.dart';

class MediaModel {
  const MediaModel({
    required this.id,
    required this.kind,
    required this.url,
    this.previewUrl,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) => MediaModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    kind: json['kind'] as String? ?? 'photo',
    url: json['photo_display_url'] as String? ?? json['url'] as String? ?? '',
    previewUrl: json['photo_thumbnail_url'] as String?,
  );

  final int id;

  /// photo / video / audio
  final String kind;
  final String url;
  final String? previewUrl;

  bool get isPhoto => kind == 'photo';
  bool get isVideo => kind == 'video';
  bool get isAudio => kind == 'audio';
}

/// What the user saved for one day (a "memory").
class EntryModel {
  const EntryModel({
    required this.id,
    required this.date,
    this.note = '',
    this.coverUrl = '',
    this.previewUrl,
    this.backgroundUrl = '',
    this.backgroundPreviewUrl,
    this.media = const [],
    this.isFavorite = false,
  });

  factory EntryModel.fromJson(Map<String, dynamic> json) => EntryModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    date: AppDate.parse(json['date']) ?? AppDate.today(),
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
  );

  final int id;
  final DateTime date;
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

  /// Nothing written and nothing attached: the server keeps no such memory.
  bool get isEmpty => note.trim().isEmpty && media.isEmpty;

  EntryModel copyWith({String? note, bool? isFavorite}) => EntryModel(
    id: id,
    date: date,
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
    this.quote = '',
    this.backgroundUrl = '',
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
      quote: json['quote'] as String? ?? '',
      backgroundUrl:
          json['background_display_url'] as String? ??
          json['background_url'] as String? ??
          '',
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
  final String quote;
  final String backgroundUrl;

  /// Home-banner image set by the admin (empty: the app shows its bundled default).
  final String bannerUrl;
  final String? previewUrl;
  final bool isFavorite;
  final EntryModel? entry;

  /// Kept on this phone earlier: the server may have something newer.
  final bool isCopy;

  String get formattedDate => AppDate.long(date);
}
