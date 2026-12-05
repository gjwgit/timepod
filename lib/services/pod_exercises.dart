/// Keeping the exercises the user added on the Pod.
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

import 'package:timepod/models/custom_exercise.dart';
import 'package:timepod/services/exercise_store.dart';
import 'package:timepod/utils/merge_exercises.dart';

/// Keeps the exercises the user added on the Pod in step with this
/// device's, once connected, as PodWorldClocks does the cities.
///
/// Each sync reads the Pod's copy, merges it with this device's, takes on
/// the result here and writes it back if the Pod's copy differs. It runs on
/// connecting, after every exercise added or removed here, and as the app
/// comes back to the screen.

class PodExercises {
  // 20261206 gjw JSON in a .ttl, as for the cities, since solidpod encrypts
  // only turtle files.

  static const _file = 'exercises.ttl';

  AppLifecycleListener? _lifecycle;
  Future<void> _run = Future.value();
  Object? _failed;
  bool _connected = false;

  /// Start keeping the exercises on the Pod, syncing them now.

  Future<void> start() async {
    _connected = true;
    exerciseStore.onEdit = sync;
    _lifecycle ??= AppLifecycleListener(onResume: sync);
    await sync();
  }

  /// Stop, the Pod no longer connected. The exercises stay on this device.

  void stop() {
    _connected = false;
    exerciseStore.onEdit = null;
  }

  /// Sync the exercises with the Pod, one sync at a time, each queued
  /// behind the last, so two never race to write the Pod.

  Future<void> sync() {
    if (!_connected) return Future.value();

    return _run = _run.then((_) => _syncOnce());
  }

  /// Sync the exercises now, for Refresh from Pod, returning whether they
  /// changed here. Throws if not connected or the sync failed.

  Future<bool> refresh() async {
    if (!_connected) {
      throw StateError(
        'Your security key is needed to read your exercises from your Pod.',
      );
    }

    final before = jsonEncode(exercisesToJson(exerciseStore.added));
    await sync();
    if (_failed case final failed?) throw failed;

    return jsonEncode(exercisesToJson(exerciseStore.added)) != before;
  }

  Future<void> _syncOnce() async {
    _failed = null;
    try {
      String? text;

      // Only a missing file counts as no exercises. Any other failure ends
      // the sync rather than writing this device's exercises over the
      // Pod's.

      try {
        text = await readPod(_file);
      } on ResourceNotExistException {
        text = null;
      }

      final List<CustomExercise> theirs = text == null || text.trim().isEmpty
          ? []
          : exercisesFromJson(jsonDecode(text) as Map<String, dynamic>);
      final merged = mergeExercises(exerciseStore.snapshot, theirs);
      await exerciseStore.adopt(merged);

      final json = jsonEncode(exercisesToJson(merged));
      if (json != jsonEncode(exercisesToJson(theirs))) {
        await SolidPendingWrites.track(writePod(_file, json, overwrite: true));
      }
    } on Object catch (e) {
      debugPrint('[PodExercises] sync failed: $e');
      _failed = e;
    }
  }
}

/// The app's one link between the exercises and the Pod.

final podExercises = PodExercises();
