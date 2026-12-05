/// An exercise's picture and how to do it.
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

import 'package:timepod/models/exercise.dart';

/// The picture of [exercise] above its name and steps.

class ExerciseView extends StatelessWidget {
  const ExerciseView({super.key, required this.exercise});

  /// The exercise shown.

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(exercise.asset, width: 240, semanticLabel: exercise.title),
        const SizedBox(height: 12),
        Text(exercise.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(exercise.steps, textAlign: TextAlign.center),
      ],
    );
  }
}
