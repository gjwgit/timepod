/// The names of a time zone and how it differs from local time.
//
// Time-stamp: <>
//
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0.
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program.  If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams

library;

import 'package:timezone/timezone.dart' as tz;

/// The place a zone is named for, Sydney for Australia/Sydney and Ho Chi
/// Minh for Asia/Ho_Chi_Minh.

String zoneCity(String zone) => zone.split('/').last.replaceAll('_', ' ');

/// Where the place is, Australia for Australia/Sydney and Argentina for
/// America/Argentina/Buenos_Aires, or empty for a zone like UTC.

String zoneRegion(String zone) {
  final parts = zone.split('/')..removeLast();

  return parts.reversed.join(', ').replaceAll('_', ' ');
}

/// An offset from UTC as UTC+11, UTC-3:30, or plain UTC.

String formatUtcOffset(Duration offset) =>
    offset == Duration.zero ? 'UTC' : 'UTC${_signedHours(offset)}';

/// How far a place is ahead of or behind here, as 9 hours behind or 5:30
/// hours ahead, or Same time.

String formatDifference(Duration diff) {
  if (diff == Duration.zero) return 'Same time';

  final hours = _hours(diff.abs());
  final unit = diff.abs() == const Duration(hours: 1) ? 'hour' : 'hours';

  return '$hours $unit ${diff.isNegative ? 'behind' : 'ahead'}';
}

/// Whether the place is a day ahead of or behind here: Today, Tomorrow or
/// Yesterday, compared by the calendar date at each.

String relativeDay(DateTime here, DateTime there) {
  final a = DateTime.utc(here.year, here.month, here.day);
  final b = DateTime.utc(there.year, there.month, there.day);

  return switch (b.difference(a).inDays) {
    0 => 'Today',
    > 0 => 'Tomorrow',
    _ => 'Yesterday',
  };
}

/// The local time at the moment the clocks in [zone] show [wall], whose
/// date and time are read as the time there.

// 20261201 gjw Converted through milliseconds since the epoch rather than
// TZDateTime.toLocal, as tz.local is never set and so is UTC.

DateTime zoneToLocal(DateTime wall, String zone) {
  final there = tz.TZDateTime(
    tz.getLocation(zone),
    wall.year,
    wall.month,
    wall.day,
    wall.hour,
    wall.minute,
  );

  return DateTime.fromMillisecondsSinceEpoch(there.millisecondsSinceEpoch);
}

String _signedHours(Duration d) =>
    '${d.isNegative ? '-' : '+'}${_hours(d.abs())}';

// 20261130 gjw Whole hours alone, else hours and minutes, for the zones a
// half or quarter hour off, as India at 5:30 and Nepal at 5:45.

String _hours(Duration d) {
  final minutes = d.inMinutes.remainder(60);

  return minutes == 0
      ? '${d.inHours}'
      : '${d.inHours}:${minutes.toString().padLeft(2, '0')}';
}
