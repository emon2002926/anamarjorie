import '../../../core/services/api/services/api_services.dart';
import '../models/gallery_model.dart';

/// What the Gallery shows.
class GalleryFilter {
  const GalleryFilter({
    this.childId,
    this.kind,
    this.onlyFavorites = false,
    this.search = '',
  });

  /// Null: all children.
  final int? childId;

  /// photo / video / audio, or null for all.
  final String? kind;
  final bool onlyFavorites;

  /// Words in the note of the memory.
  final String search;
}

class GalleryApi {
  GalleryApi(this._api);

  final ApiServices _api;

  static const _gallery = '/gallery';

  /// The months and the files of [month] ("2026-12", the newest when not given),
  /// from the one at [offset] on.
  Future<GalleryPage> fetch(
    GalleryFilter filter, {
    String? month,
    int offset = 0,
  }) async {
    final query = {
      if (filter.childId case final id?) 'child': '$id',
      'kind': ?filter.kind,
      if (filter.onlyFavorites) 'favorites': '1',
      if (filter.search.isNotEmpty) 'search': filter.search,
      'month': ?month,
      if (offset > 0) 'offset': '$offset',
    };
    final res = await _api.get(
      query.isEmpty
          ? _gallery
          : '$_gallery?${Uri(queryParameters: query).query}',
      silent: true,
      // The start of a month is enough without a connection.
      cache: offset == 0 && filter.search.isEmpty,
    );
    return GalleryPage.fromJson(res.asMap ?? const {});
  }
}
