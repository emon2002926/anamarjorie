/// How much of the plan's storage the user's files take, in bytes.
class StorageSpace {
  const StorageSpace({required this.used, required this.total});

  /// Null when the server doesn't say.
  static StorageSpace? fromJson(Object? json) => switch (json) {
    {'used': final num used, 'total': final num total} when total > 0 =>
      StorageSpace(used: used.toInt(), total: total.toInt()),
    _ => null,
  };

  final int used;
  final int total;

  int get left => used < total ? total - used : 0;

  /// From 0 to 1; never more, also when the plan got smaller.
  double get share => used < total ? used / total : 1;

  bool get isFull => left == 0;

  /// The highest of the marks that is reached, in percent, or 0. People hear
  /// about it when they pass one.
  int get mark => share >= 0.95
      ? 95
      : share >= 0.8
      ? 80
      : 0;

  /// "350 MB", "1.2 GB", "20 GB". What is used is rounded up, so "0 MB" always
  /// means nothing.
  static String label(int bytes, {bool spanish = false}) {
    const mb = 1024 * 1024;
    if (bytes < 1000 * mb) return '${(bytes / mb).ceil()} MB';
    final gb = bytes / (1024 * mb);
    final text = gb.toStringAsFixed(gb < 10 ? 1 : 0);
    final short = text.endsWith('.0')
        ? text.substring(0, text.length - 2)
        : text;
    return '${spanish ? short.replaceFirst('.', ',') : short} GB';
  }
}
