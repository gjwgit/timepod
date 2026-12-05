/// Merge the user's exercises on this device with those on the Pod.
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

import 'package:timepod/models/custom_exercise.dart';

/// Merge [mine] and [theirs], each exercise as the side that changed it
/// last has it, mine on a tie, in the order they were added.

List<CustomExercise> mergeExercises(
  List<CustomExercise> mine,
  List<CustomExercise> theirs,
) {
  final byId = {for (final exercise in theirs) exercise.id: exercise};

  for (final exercise in mine) {
    final other = byId[exercise.id];
    if (other == null || exercise.changed >= other.changed) {
      byId[exercise.id] = exercise;
    }
  }

  return byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
}

/// [exercises] as JSON for the Pod and this device.

Map<String, dynamic> exercisesToJson(List<CustomExercise> exercises) => {
  'exercises': [for (final exercise in exercises) exercise.toJson()],
};

/// The exercises in [json] from the Pod or this device.

List<CustomExercise> exercisesFromJson(Map<String, dynamic> json) => [
  for (final exercise in json['exercises'] as List? ?? [])
    CustomExercise.fromJson(exercise as Map<String, dynamic>),
];
