/// The page of break exercises, one shown and all listed.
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

import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solidui/solidui.dart' show showPositiveSnackBar;

import 'package:timepod/models/custom_exercise.dart';
import 'package:timepod/models/exercise.dart';
import 'package:timepod/services/exercise_store.dart';
import 'package:timepod/utils/pick_exercise.dart';
import 'package:timepod/widgets/exercise_dialog.dart';
import 'package:timepod/widgets/exercise_tile.dart';
import 'package:timepod/widgets/exercise_view.dart';

/// An exercise chosen at random, a button for another, and every exercise
/// listed beneath to show any one, with a button to add one's own.

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  static final _random = Random();

  late Exercise _shown = _pick();

  // 20261206 gjw The app's own exercises are always there, so there is
  // always one to pick.

  Exercise _pick([Exercise? not]) =>
      pickExercise(exerciseStore.all, _random, not: not)!;

  Future<void> _add() async {
    final made = await showDialog<NewExercise>(
      context: context,
      builder: (_) => const ExerciseDialog(),
    );
    if (made == null) return;

    final added = await exerciseStore.add(made.title, made.steps, made.breaks);
    if (mounted) setState(() => _shown = added);
  }

  Future<void> _remove(CustomExercise exercise) async {
    await exerciseStore.remove(exercise);
    if (!mounted) return;

    if (_shown == exercise) setState(() => _shown = _pick(exercise));
    showPositiveSnackBar(
      context,
      'Removed ${exercise.title}.',
      actionLabel: 'Undo',
      onAction: () => exerciseStore.restore(exercise),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercises')),
      floatingActionButton: MarkdownTooltip(
        message: '''

**Add Exercise**

Add an exercise of your own, with how to do it and the breaks it is to come
up in. Logged in, it is kept on your Pod for your other devices too.

''',
        child: FloatingActionButton.extended(
          onPressed: _add,
          icon: const Icon(Icons.add),
          label: const Text('Add exercise'),
        ),
      ),
      body: ListenableBuilder(
        listenable: exerciseStore,
        builder: (context, _) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                ExerciseView(exercise: _shown),
                const SizedBox(height: 8),
                Center(
                  child: MarkdownTooltip(
                    message: '''

**Another**

Show another exercise, chosen at random from them all.

''',
                    child: TextButton.icon(
                      onPressed: () => setState(() => _shown = _pick(_shown)),
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Another'),
                    ),
                  ),
                ),
                const Divider(),
                for (final exercise in exerciseStore.all)
                  ExerciseTile(
                    exercise: exercise,
                    selected: exercise == _shown,
                    onTap: () => setState(() => _shown = exercise),
                    onRemove: exercise is CustomExercise
                        ? () => _remove(exercise)
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
