/// The places chosen for the World page, saved on this device.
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

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:timepod/utils/merge_cities.dart';

/// The time zones on the World page, as IANA names like Europe/London, in
/// the order they were added. They are saved on this device and, logged in,
/// kept on the Pod, so every device shows the same cities.

class WorldClocks extends ChangeNotifier {
  static const _key = 'timepod_worldCities';

  final _zones = <String>[];
  final _stamps = <String, int>{};
  int _ordered = 0;

  /// The zones, in the order shown.

  List<String> get zones => List.unmodifiable(_zones);

  /// Called after the user adds or removes a city, to pass the change on to
  /// the Pod.

  VoidCallback? onEdit;

  /// The cities and when each changed, to merge with the Pod's.

  CitySet get snapshot =>
      (zones: List.of(_zones), stamps: Map.of(_stamps), ordered: _ordered);

  /// Read the saved zones.

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);

    _set(
      saved == null
          ? (zones: [], stamps: {}, ordered: 0)
          : citySetFromJson(jsonDecode(saved) as Map<String, dynamic>),
    );
    notifyListeners();
  }

  /// Take on [set], the cities merged with the Pod's, saving them here.

  Future<void> adopt(CitySet set) async {
    _set(set);
    await _save();
  }

  /// Add [zone] at [index], the end by default, unless it is already shown.

  Future<void> add(String zone, [int? index]) async {
    if (_zones.contains(zone)) return;
    _zones.insert(index ?? _zones.length, zone);

    // 20261130 gjw A city put back by Undo takes its old place on every
    // device, as a reorder would.

    if (index != null) _ordered = _now;
    await _edited(zone);
  }

  /// Move the city at [from] to [to], the index once it is taken out.

  Future<void> move(int from, int to) async {
    if (from == to) return;
    _zones.insert(to, _zones.removeAt(from));
    _ordered = _now;
    await _save();
    onEdit?.call();
  }

  /// Remove [zone], returning where it was so it can be put back.

  Future<int> remove(String zone) async {
    final index = _zones.indexOf(zone);
    _zones.removeAt(index);
    await _edited(zone);

    return index;
  }

  void _set(CitySet set) {
    _zones
      ..clear()
      ..addAll(set.zones);
    _stamps
      ..clear()
      ..addAll(set.stamps);
    _ordered = set.ordered;
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  Future<void> _edited(String zone) async {
    _stamps[zone] = _now;
    await _save();
    onEdit?.call();
  }

  Future<void> _save() async {
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(citySetToJson(snapshot)));
  }
}

/// The app's one list of world clocks.

final worldClocks = WorldClocks();
