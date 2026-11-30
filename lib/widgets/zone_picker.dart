/// A searchable list of places to add to the World page.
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

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:timepod/utils/zone_format.dart';

/// Ask for a place to add, from every time zone not in [exclude], returning
/// its IANA name or null if cancelled.

Future<String?> pickZone(BuildContext context, List<String> exclude) =>
    showDialog<String>(
      context: context,
      builder: (context) => ZonePicker(exclude: exclude),
    );

/// The time zones, each named for a city, narrowed as a search is typed.

class ZonePicker extends StatefulWidget {
  const ZonePicker({super.key, required this.exclude});

  /// The zones already shown, left out of the list.

  final List<String> exclude;

  @override
  State<ZonePicker> createState() => _ZonePickerState();
}

class _ZonePickerState extends State<ZonePicker> {
  // 20261130 gjw The Etc zones, as Etc/GMT+5, are offsets rather than places,
  // and the sign of their names is the reverse of what is expected, so they
  // are left out.

  late final _all =
      tz.timeZoneDatabase.locations.keys
          .where((z) => !z.startsWith('Etc/') && !widget.exclude.contains(z))
          .toList()
        ..sort((a, b) => zoneCity(a).compareTo(zoneCity(b)));

  var _query = '';

  List<String> get _matches {
    final words = _query.toLowerCase().split(' ').where((w) => w.isNotEmpty);

    return [
      for (final zone in _all)
        if (words.every(zone.replaceAll('_', ' ').toLowerCase().contains)) zone,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    final now = DateTime.now();

    return AlertDialog(
      title: const Text('Add a Place'),
      content: SizedBox(
        width: 400,
        height: min(480, MediaQuery.sizeOf(context).height * 0.6),
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'City or region, as Sydney or Europe',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, i) {
                  final zone = matches[i];
                  final there = tz.TZDateTime.from(now, tz.getLocation(zone));

                  return ListTile(
                    title: Text(zoneCity(zone)),
                    subtitle: Text(zoneRegion(zone)),
                    trailing: Text(formatUtcOffset(there.timeZoneOffset)),
                    onTap: () => Navigator.pop(context, zone),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
