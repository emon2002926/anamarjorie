import '../../../core/util/app_date.dart';

class MediaModel {
  const MediaModel({required this.id, required this.kind, required this.url});

  factory MediaModel.fromJson(Map<String, dynamic> json) => MediaModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    kind: json['kind'] as String? ?? 'photo',
    url: json['url'] as String? ?? '',
  );

  final int id;

  /// photo / video / audio
  final String kind;
  final String url;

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
    this.backgroundUrl = '',
    this.media = const [],
    this.isFavorite = false,
  });

  factory EntryModel.fromJson(Map<String, dynamic> json) => EntryModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    date: AppDate.parse(json['date']) ?? AppDate.today(),
    note: json['note'] as String? ?? '',
    coverUrl: json['cover_url'] as String? ?? '',
    backgroundUrl: json['background_url'] as String? ?? '',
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

  /// The day's diary background (region photo or the user's own).
  final String backgroundUrl;
  final List<MediaModel> media;

  /// True when the user hearted this day (shown in the Favorite tab).
  final bool isFavorite;

  EntryModel copyWith({bool? isFavorite}) => EntryModel(
    id: id,
    date: date,
    note: note,
    coverUrl: coverUrl,
    backgroundUrl: backgroundUrl,
    media: media,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  String get formattedDate => AppDate.long(date);

  /// Photo if there is one, otherwise the diary background.
  String get thumbnailUrl => coverUrl.isNotEmpty ? coverUrl : backgroundUrl;
}

/// One calendar day: its quote, background, favorite flag and saved memory.
class DayModel {
  const DayModel({
    required this.date,
    this.quote = '',
    this.backgroundUrl = '',
    this.bannerUrl = '',
    this.isFavorite = false,
    this.entry,
  });

  factory DayModel.fromJson(Map<String, dynamic> json) {
    final entry = json['entry'];
    return DayModel(
      date: AppDate.parse(json['date']) ?? AppDate.today(),
      quote: json['quote'] as String? ?? '',
      backgroundUrl: json['background_url'] as String? ?? '',
      bannerUrl: json['banner_url'] as String? ?? '',
      isFavorite: json['is_favorite'] as bool? ?? false,
      entry: entry is Map<String, dynamic> ? EntryModel.fromJson(entry) : null,
    );
  }

  final DateTime date;
  final String quote;
  final String backgroundUrl;

  /// Home-banner image set by the admin (falls back to the background).
  final String bannerUrl;
  final bool isFavorite;
  final EntryModel? entry;

  String get formattedDate => AppDate.long(date);
}
