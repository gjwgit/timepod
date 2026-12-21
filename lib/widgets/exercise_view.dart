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

/// The picture of [exercise] above its name and steps, or beside them when
/// [sideBySide].

class ExerciseView extends StatelessWidget {
  const ExerciseView({
    super.key,
    required this.exercise,
    this.sideBySide = false,
  });

  /// The exercise shown.

  final Exercise exercise;

  /// Whether the name and steps sit to the right of the picture, so a wide
  /// but short window fits it all.

  final bool sideBySide;

  @override
  Widget build(BuildContext context) {
    final picture = Image.asset(
      exercise.asset,
      width: 240,
      semanticLabel: exercise.title,
    );
    final align = sideBySide ? TextAlign.start : TextAlign.center;
    final words = [
      Text(
        exercise.title,
        textAlign: align,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 4),
      Text(exercise.steps, textAlign: align),
    ];

    if (sideBySide) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          picture,
          const SizedBox(width: 16),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: words,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [picture, const SizedBox(height: 12), ...words],
    );
  }
}
