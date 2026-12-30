import 'package:anamarjorie/core/widgets/image/covering_image.dart';
import 'package:anamarjorie/features/auth/models/storage_space.dart';
import 'package:anamarjorie/features/memories/models/day_model.dart';
import 'package:anamarjorie/features/memories/models/media_places.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mb = 1024 * 1024;

  test('sizes are short, and never say 0 when there is something', () {
    String label(int bytes, {bool spanish = false}) =>
        StorageSpace.label(bytes, spanish: spanish);
    expect(label(0), '0 MB');
    expect(label(1), '1 MB');
    expect(label(350 * mb), '350 MB');
    expect(label(999 * mb), '999 MB');
    expect(label(1024 * mb), '1 GB');
    expect(label(1229 * mb), '1.2 GB');
    expect(label(1229 * mb, spanish: true), '1,2 GB');
    expect(label(20 * 1024 * mb), '20 GB');
    expect(label(100 * 1024 * mb), '100 GB');
  });

  test('what is left and which mark is reached', () {
    for (final (used, left, mark, isFull) in [
      (0, 100, 0, false),
      (79, 21, 0, false),
      (80, 20, 80, false),
      (95, 5, 95, false),
      (100, 0, 95, true),
      // The plan got smaller.
      (300, 0, 95, true),
    ]) {
      final space = StorageSpace(used: used, total: 100);
      expect((space.left, space.mark, space.isFull), (left, mark, isFull));
      expect(space.share, inInclusiveRange(0, 1));
    }
    expect(StorageSpace.fromJson({'used': 5, 'total': 9})!.left, 4);
    for (final json in [
      null,
      {'used': 5},
      {'used': 5, 'total': 0},
    ]) {
      expect(StorageSpace.fromJson(json), isNull);
    }
  });

  test('the places of every plan', () {
    (int, int) places(int used, int? limit, int? bigger) {
      final places = MediaPlaces(used: used, limit: limit, bigger: bigger);
      return (places.free, places.locked);
    }

    // Basic: one photo, and what Silver adds behind locks.
    expect(places(0, 1, 5), (1, 4));
    expect(places(1, 1, 5), (0, 4));
    // Videos are only in the bigger plans.
    expect(places(0, 0, 1), (0, 1));
    // Silver: everything open.
    expect(places(0, 5, 20), (5, 0));
    expect(places(3, 5, 20), (2, 0));
    expect(places(5, 5, 20), (0, 0));
    expect(places(0, 1, 5), (1, 4));
    // Gold: a full row, then one more than there are files, up to the end.
    expect(places(0, 20, null), (5, 0));
    expect(places(4, 20, null), (1, 0));
    expect(places(12, 20, null), (1, 0));
    expect(places(20, 20, null), (0, 0));
    // After a change to a smaller plan the files stay.
    expect(places(4, 1, 5), (0, 1));
    expect(places(9, 1, 5), (0, 0));
    // The plan is not known yet.
    expect(places(0, null, null), (1, 0));
  });

  test('the part of a background that is shown', () {
    Alignment focus(Object? json) =>
        DayModel.fromJson({'background_focus': json}).backgroundFocus;
    expect(focus([0.5, 0.5]), Alignment.center);
    expect(focus([0, 1]), Alignment.bottomLeft);
    expect(focus([0.75, 0.25]), const Alignment(0.5, -0.5));
    // Servers from before, and nonsense.
    for (final json in [
      null,
      <num>[],
      'left',
      [1],
      ['a', 2],
    ]) {
      expect(focus(json), Alignment.center);
    }
  });

  test('a cut picture is as sharp as the screen, and never made bigger', () {
    (int, int) size(int across, int down) {
      final size = CoveringImage.sizeOf(across, down, 1080, 2400);
      return (size.width!, size.height!);
    }

    expect(size(6000, 4000), (3600, 2400));
    expect(size(3000, 9000), (1080, 3240));
    expect(size(1024, 1536), (1024, 1536));
  });
}
