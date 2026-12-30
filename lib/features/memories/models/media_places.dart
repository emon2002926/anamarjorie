import 'dart:math' as math;

/// The places for one kind of file on a page: what is there, what is free, and
/// what only a bigger plan has.
class MediaPlaces {
  /// [limit] files a day are in the user's plan and [bigger] in the next one
  /// that has more; null when that is not known, or when there is none.
  factory MediaPlaces({required int used, int? limit, int? bigger}) {
    // Not known yet: the buttons below say it as soon as somebody tries.
    final free = limit == null ? 1 : math.max(0, limit - used);
    // A full row, and always one more than there are files.
    final shown = math.min(free, math.max(1, _row - used));
    final taken = math.max(used, limit ?? 0);
    final locked = bigger == null ? 0 : math.min(_row, bigger) - taken;
    return MediaPlaces._(shown, math.max(0, locked));
  }

  const MediaPlaces._(this.free, this.locked);

  /// As many as fit beside each other.
  static const _row = 5;

  final int free;
  final int locked;
}
