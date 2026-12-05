/// Choose an exercise for a break.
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

import 'package:timepod/models/exercise.dart';
import 'package:timepod/models/rave_break.dart';

/// A random exercise [from] those that suit [rave], or any when [rave] is
/// null, other than [not] so the same one does not come twice in a row.
/// Null when none suits.

Exercise? pickExercise(
  List<Exercise> from,
  Random random, {
  RaveBreak? rave,
  Exercise? not,
}) {
  final suits = [
    for (final exercise in from)
      if ((rave == null || exercise.breaks.contains(rave)) && exercise != not)
        exercise,
  ];
  return suits.isEmpty ? null : suits[random.nextInt(suits.length)];
}
