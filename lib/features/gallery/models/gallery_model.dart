import '../../../core/util/app_date.dart';
import '../../memories/models/day_model.dart';

/// A photo, video or recording with the memory it belongs to.
class GalleryItem {
  const GalleryItem({
    required this.media,
    required this.childId,
    required this.date,
  });

  factory GalleryItem.fromJson(Map<String, dynamic> json) => GalleryItem(
    media: MediaModel.fromJson(json),
    childId: (json['child_id'] as num?)?.toInt() ?? 0,
    date: AppDate.parse(json['date']) ?? AppDate.today(),
  );

  final MediaModel media;
  final int childId;
  final DateTime date;
}

/// A month with files, and how many.
class GalleryMonth {
  const GalleryMonth(this.key, this.count);

  factory GalleryMonth.fromJson(Map<String, dynamic> json) => GalleryMonth(
    json['month'] as String? ?? '',
    (json['count'] as num?)?.toInt() ?? 0,
  );

  /// "2026-12"
  final String key;
  final int count;

  String get title =>
      AppDate.monthTitle(AppDate.parse('$key-01') ?? AppDate.today());
}

/// Files of one month as far as they are loaded, newest day first.
class GalleryItems {
  const GalleryItems(this.list, {this.hasMore = false});

  final List<GalleryItem> list;
  final bool hasMore;
}

/// One answer of the server: every month, and the files of one of them.
class GalleryPage {
  const GalleryPage({
    this.months = const [],
    this.month,
    this.items = const GalleryItems([]),
  });

  factory GalleryPage.fromJson(Map<String, dynamic> json) {
    List<T> all<T>(String key, T Function(Map<String, dynamic>) read) => [
      for (final row in (json[key] as List?) ?? const [])
        if (row is Map<String, dynamic>) read(row),
    ];
    return GalleryPage(
      months: all('months', GalleryMonth.fromJson),
      month: json['month'] as String?,
      items: GalleryItems(
        all('items', GalleryItem.fromJson),
        hasMore: json['more'] as bool? ?? false,
      ),
    );
  }

  final List<GalleryMonth> months;

  /// The month of [items].
  final String? month;
  final GalleryItems items;
}
