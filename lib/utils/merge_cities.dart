/// Merging this device's world clock cities with the Pod's.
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

/// The cities shown, as IANA zone names in order, and, by zone, when each
/// was last added or removed, in milliseconds since the epoch. A zone with
/// a stamp but not shown was removed, kept so that a city removed on one
/// device is not brought back by another that still has it. [ordered] is
/// when the cities were last put in order.

typedef CitySet = ({List<String> zones, Map<String, int> stamps, int ordered});

/// Merge [mine] and [theirs], each city shown or not as the side that
/// changed it last has it. The side put in order last keeps its order, mine
/// on a tie, then come any new from the other. A city with no stamp, saved
/// before the Pod kept cities, counts as added long ago.

CitySet mergeCities(CitySet mine, CitySet theirs) {
  final stamps = Map.of(theirs.stamps);
  final shown = <String>{};

  for (final MapEntry(:key, :value) in mine.stamps.entries) {
    if (value > (stamps[key] ?? -1)) stamps[key] = value;
  }

  // 20261130 gjw A city one side shows stays unless the other side removed
  // it later than this side added it.

  bool removed(CitySet side, CitySet other, String zone) =>
      !other.zones.contains(zone) &&
      (other.stamps[zone] ?? 0) > (side.stamps[zone] ?? 0);

  final first = theirs.ordered > mine.ordered ? theirs : mine;
  final second = identical(first, mine) ? theirs : mine;

  for (final (side, other) in [(first, second), (second, first)]) {
    for (final zone in side.zones) {
      if (!removed(side, other, zone)) shown.add(zone);
    }
  }

  return (zones: shown.toList(), stamps: stamps, ordered: first.ordered);
}

/// [set] as JSON for the Pod.

Map<String, dynamic> citySetToJson(CitySet set) => {
  'zones': set.zones,
  'stamps': set.stamps,
  'ordered': set.ordered,
};

/// The [CitySet] in [json] from the Pod.

CitySet citySetFromJson(Map<String, dynamic> json) => (
  zones: [for (final zone in json['zones'] as List? ?? []) zone as String],
  stamps: {
    for (final MapEntry(:key, :value) in (json['stamps'] as Map? ?? {}).entries)
      key as String: value as int,
  },
  ordered: json['ordered'] as int? ?? 0,
);
