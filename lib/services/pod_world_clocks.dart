/// Keeping the World page's cities on the Pod.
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

import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'package:solidpod/solidpod.dart'
    show ResourceNotExistException, readPod, writePod;
import 'package:solidui/solidui.dart' show SolidPendingWrites;

import 'package:timepod/services/world_clocks.dart';
import 'package:timepod/utils/merge_cities.dart';

/// Keeps the World page's cities on the Pod in step with this device's,
/// once connected.
///
/// Each sync reads the Pod's copy, merges it with this device's, takes on
/// the result here and writes it back if the Pod's copy differs. It runs on
/// connecting, after every city added or removed here, and as the app comes
/// back to the screen. Cities change seldom, so unlike the timers there is
/// no polling.

class PodWorldClocks {
  // 20261130 gjw JSON in a .ttl, as for the timers, since solidpod encrypts
  // only turtle files.

  static const _file = 'world_clocks.ttl';

  AppLifecycleListener? _lifecycle;
  Future<void> _run = Future.value();
  Object? _failed;
  bool _connected = false;

  /// Start keeping the cities on the Pod, syncing them now.

  Future<void> start() async {
    _connected = true;
    worldClocks.onEdit = sync;
    _lifecycle ??= AppLifecycleListener(onResume: sync);
    await sync();
  }

  /// Stop, the Pod no longer connected. The cities stay on this device.

  void stop() {
    _connected = false;
    worldClocks.onEdit = null;
  }

  // 20261130 gjw One sync at a time, each queued behind the last, so two
  // never race to write the Pod.

  /// Sync the cities with the Pod.

  Future<void> sync() {
    if (!_connected) return Future.value();

    return _run = _run.then((_) => _syncOnce());
  }

  /// Sync the cities now, for Refresh from Pod, returning whether they
  /// changed here. Throws if not connected or the sync failed.

  Future<bool> refresh() async {
    if (!_connected) {
      throw StateError(
        'Your security key is needed to read your cities from your Pod.',
      );
    }

    final before = worldClocks.zones.join(',');
    await sync();
    if (_failed case final failed?) throw failed;

    return worldClocks.zones.join(',') != before;
  }

  Future<void> _syncOnce() async {
    _failed = null;
    try {
      String? text;

      // Only a missing file counts as no cities. Any other failure ends
      // the sync rather than writing this device's cities over the Pod's.

      try {
        text = await readPod(_file);
      } on ResourceNotExistException {
        text = null;
      }

      final CitySet theirs = text == null || text.trim().isEmpty
          ? (zones: [], stamps: {}, ordered: 0)
          : citySetFromJson(jsonDecode(text) as Map<String, dynamic>);
      final merged = mergeCities(worldClocks.snapshot, theirs);
      await worldClocks.adopt(merged);

      final json = jsonEncode(citySetToJson(merged));
      if (json != jsonEncode(citySetToJson(theirs))) {
        await SolidPendingWrites.track(writePod(_file, json, overwrite: true));
      }
    } on Object catch (e) {
      debugPrint('[PodWorldClocks] sync failed: $e');
      _failed = e;
    }
  }
}

/// The app's one link between the world clocks and the Pod.

final podWorldClocks = PodWorldClocks();
