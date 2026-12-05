/// The exercises the user added.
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
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:timepod/models/custom_exercise.dart';
import 'package:timepod/models/exercise.dart';
import 'package:timepod/models/rave_break.dart';
import 'package:timepod/models/rave_exercise.dart';
import 'package:timepod/utils/merge_exercises.dart';

/// The exercises the user added, alongside the app's own. They are saved
/// on this device and, logged in, kept on the Pod, so every device has the
/// same ones.

class ExerciseStore extends ChangeNotifier {
  static const _key = 'timepod_exercises';

  final _saved = <CustomExercise>[];
  final _random = Random();

  /// Called after the user adds or removes an exercise, to pass the change
  /// on to the Pod.

  VoidCallback? onEdit;

  /// Every exercise saved, removed ones too, to merge with the Pod's.

  List<CustomExercise> get snapshot => List.of(_saved);

  /// The exercises the user added and has not removed, in the order added.

  List<CustomExercise> get added => [
    for (final exercise in _saved)
      if (!exercise.removed) exercise,
  ];

  /// Every exercise to choose from, the app's own then the user's.

  List<Exercise> get all => [...RaveExercise.values, ...added];

  /// Read the saved exercises.

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);

    _set(
      saved == null
          ? []
          : exercisesFromJson(jsonDecode(saved) as Map<String, dynamic>),
    );
    notifyListeners();
  }

  /// Take on [exercises], merged with the Pod's, saving them here.

  Future<void> adopt(List<CustomExercise> exercises) async {
    _set(exercises);
    await _save();
  }

  /// Add an exercise called [title], done by [steps], that comes up in
  /// [breaks], returning it.

  Future<CustomExercise> add(
    String title,
    String steps,
    Set<RaveBreak> breaks,
  ) async {
    // 20261206 gjw The time first, so the exercises sort in the order
    // added, then a random tail so two devices adding one at the same
    // moment do not clash.

    final now = _now;
    final exercise = CustomExercise(
      id: '$now-${_random.nextInt(1 << 32).toRadixString(16)}',
      title: title,
      steps: steps,
      breaks: breaks,
      changed: now,
    );
    _saved.add(exercise);
    await _edited();

    return exercise;
  }

  /// Remove [exercise].

  Future<void> remove(CustomExercise exercise) =>
      _replace(exercise.stamp(_now, removed: true));

  /// Put back [exercise], once removed.

  Future<void> restore(CustomExercise exercise) =>
      _replace(exercise.stamp(_now));

  Future<void> _replace(CustomExercise exercise) async {
    final index = _saved.indexWhere((e) => e.id == exercise.id);
    if (index < 0) return;
    _saved[index] = exercise;
    await _edited();
  }

  void _set(List<CustomExercise> exercises) {
    _saved
      ..clear()
      ..addAll(exercises);
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  Future<void> _edited() async {
    await _save();
    onEdit?.call();
  }

  Future<void> _save() async {
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(exercisesToJson(_saved)));
  }
}

/// The app's one store of exercises.

final exerciseStore = ExerciseStore();
