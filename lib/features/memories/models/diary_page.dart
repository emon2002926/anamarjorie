import 'package:flutter/foundation.dart';

import '../../../core/util/app_date.dart';

/// One page: a day in the diary of one child.
@immutable
class DiaryPage {
  const DiaryPage(this.childId, this.day);

  final int childId;
  final DateTime day;

  /// "5:2026-12-07"
  String get key => '$childId:${AppDate.iso(day)}';

  static DiaryPage? parse(String key) {
    final parts = key.split(':');
    if (parts.length != 2) return null;
    final childId = int.tryParse(parts.first);
    final day = AppDate.parse(parts.last);
    return childId == null || day == null ? null : DiaryPage(childId, day);
  }

  @override
  bool operator ==(Object other) => other is DiaryPage && other.key == key;

  @override
  int get hashCode => key.hashCode;
}
