/// Ask for a date and time, as local time or the time in a city.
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

import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:timepod/models/clock_option.dart';
import 'package:timepod/services/clock_prefs.dart';
import 'package:timepod/utils/zone_format.dart';

/// Ask for a date and then a time, starting from [moment] or the current
/// time, and return the moment chosen as local time, or null if cancelled.
/// With a [zone] the date and time are asked for as the time in that city.

// 20261201 gjw The time zone data loaded is latest_10y, about five years
// either side of the current time, so the dates offered keep within it.

Future<DateTime?> pickMoment(
  BuildContext context,
  DateTime? moment, [
  String? zone,
]) async {
  final now = DateTime.now();
  final local = moment ?? now;
  final start = zone == null
      ? local
      : tz.TZDateTime.from(local, tz.getLocation(zone));
  final place = zone == null ? 'local' : zoneCity(zone);
  final date = await showDatePicker(
    context: context,
    initialDate: start,
    firstDate: DateTime(now.year - 5),
    lastDate: DateTime(now.year + 5, 12, 31),
    helpText: 'Date in $place time',
  );
  if (date == null || !context.mounted) return null;

  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(start),
    helpText: 'Time in $place time',
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(alwaysUse24HourFormat: clockPrefs[ClockOption.hour24]),
      child: child!,
    ),
  );
  if (time == null) return null;

  final wall = DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );

  return zone == null ? wall : zoneToLocal(wall, zone);
}
