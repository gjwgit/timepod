/// An exercise the user added.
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

import 'package:timepod/models/exercise.dart';
import 'package:timepod/models/rave_break.dart';

/// An exercise of the user's own, shown with the one picture all such
/// exercises share.
///
/// 20261206 gjw A removed exercise is kept, marked [removed], so that once
/// merged with the Pod it is not brought back by a device that still has
/// it. Whichever side [changed] it last wins.

class CustomExercise implements Exercise {
  const CustomExercise({
    required this.id,
    required this.title,
    required this.steps,
    required this.breaks,
    required this.changed,
    this.removed = false,
  });

  /// The exercise in [json] from the Pod or this device.

  factory CustomExercise.fromJson(Map<String, dynamic> json) {
    final names = RaveBreak.values.asNameMap();

    return CustomExercise(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      steps: json['steps'] as String? ?? '',
      breaks: {for (final name in json['breaks'] as List? ?? []) ?names[name]},
      changed: json['changed'] as int? ?? 0,
      removed: json['removed'] as bool? ?? false,
    );
  }

  /// Unique to the exercise, from when and where it was added.

  final String id;

  @override
  final String title;

  @override
  final String steps;

  @override
  final Set<RaveBreak> breaks;

  /// When the exercise was last added or removed, in milliseconds since the
  /// epoch.

  final int changed;

  /// Whether the exercise was removed.

  final bool removed;

  @override
  String get asset => 'assets/images/exercises/custom.png';

  /// This exercise as changed at [now], removed or put back.

  CustomExercise stamp(int now, {bool removed = false}) => CustomExercise(
    id: id,
    title: title,
    steps: steps,
    breaks: breaks,
    changed: now,
    removed: removed,
  );

  /// The exercise as JSON for the Pod and this device.

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'steps': steps,
    'breaks': [for (final rave in breaks) rave.name],
    'changed': changed,
    'removed': removed,
  };
}
