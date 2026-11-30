/// Tests for merging the World page's cities with the Pod's.

library;

import 'package:flutter_test/flutter_test.dart';

import 'package:timepod/utils/merge_cities.dart';

void main() {
  test('cities new to either side are kept, mine first', () {
    final merged = mergeCities(
      (zones: ['Asia/Tokyo'], stamps: {'Asia/Tokyo': 1}, ordered: 0),
      (zones: ['Europe/London'], stamps: {'Europe/London': 2}, ordered: 0),
    );

    expect(merged.zones, ['Asia/Tokyo', 'Europe/London']);
    expect(merged.stamps, {'Asia/Tokyo': 1, 'Europe/London': 2});
  });

  test('a later removal on either side wins over an earlier add', () {
    final pod = (zones: <String>[], stamps: {'Asia/Tokyo': 5}, ordered: 0);
    final mine = (zones: ['Asia/Tokyo'], stamps: {'Asia/Tokyo': 3}, ordered: 0);

    expect(mergeCities(mine, pod).zones, isEmpty);
    expect(mergeCities(pod, mine).zones, isEmpty);
    expect(mergeCities(mine, pod).stamps, {'Asia/Tokyo': 5});
  });

  test('a later add wins over an earlier removal', () {
    final pod = (zones: <String>[], stamps: {'Asia/Tokyo': 3}, ordered: 0);
    final mine = (zones: ['Asia/Tokyo'], stamps: {'Asia/Tokyo': 5}, ordered: 0);

    expect(mergeCities(mine, pod).zones, ['Asia/Tokyo']);
    expect(mergeCities(pod, mine).zones, ['Asia/Tokyo']);
  });

  test('the side put in order last keeps its order', () {
    final stamps = {'Asia/Tokyo': 1, 'Europe/London': 1};
    final pod = (
      zones: ['Europe/London', 'Asia/Tokyo'],
      stamps: stamps,
      ordered: 9,
    );
    final mine = (
      zones: ['Asia/Tokyo', 'Europe/London'],
      stamps: stamps,
      ordered: 4,
    );

    expect(mergeCities(mine, pod).zones, pod.zones);
    expect(mergeCities(pod, mine).zones, pod.zones);
    expect(mergeCities(mine, pod).ordered, 9);
  });

  test('JSON round trip, an old file with no order stamp', () {
    final set = (zones: ['Asia/Tokyo'], stamps: {'Asia/Tokyo': 7}, ordered: 3);
    final back = citySetFromJson(citySetToJson(set));

    expect(back.zones, set.zones);
    expect(back.stamps, set.stamps);
    expect(back.ordered, 3);
    expect(citySetFromJson({'zones': <String>[]}).ordered, 0);
  });
}
