/// Tests for naming time zones and their differences.

library;

import 'package:flutter_test/flutter_test.dart';

import 'package:timepod/utils/zone_format.dart';

void main() {
  test('the city and region of a zone', () {
    expect(zoneCity('Asia/Ho_Chi_Minh'), 'Ho Chi Minh');
    expect(zoneRegion('Australia/Sydney'), 'Australia');
    expect(zoneCity('America/Argentina/Buenos_Aires'), 'Buenos Aires');
    expect(zoneRegion('America/Argentina/Buenos_Aires'), 'Argentina, America');
    expect(zoneCity('UTC'), 'UTC');
    expect(zoneRegion('UTC'), '');
  });

  test('offsets from UTC', () {
    expect(formatUtcOffset(Duration.zero), 'UTC');
    expect(formatUtcOffset(const Duration(hours: 11)), 'UTC+11');
    expect(formatUtcOffset(const Duration(hours: 5, minutes: 45)), 'UTC+5:45');
    expect(
      formatUtcOffset(const Duration(hours: -3, minutes: -30)),
      'UTC-3:30',
    );
  });

  test('differences from here', () {
    expect(formatDifference(Duration.zero), 'Same time');
    expect(formatDifference(const Duration(hours: 1)), '1 hour ahead');
    expect(formatDifference(const Duration(hours: -9)), '9 hours behind');
    expect(
      formatDifference(const Duration(hours: -5, minutes: -30)),
      '5:30 hours behind',
    );
  });

  test('a day ahead or behind by the calendar', () {
    final here = DateTime(2026, 11, 30, 23);

    expect(relativeDay(here, DateTime(2026, 11, 30, 1)), 'Today');
    expect(relativeDay(here, DateTime(2026, 12, 1, 2)), 'Tomorrow');
    expect(relativeDay(here, DateTime(2026, 11, 29, 20)), 'Yesterday');
  });
}
