/// The dialog to add an exercise of the user's own.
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

import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timepod/models/rave_break.dart';

/// An exercise as entered: its name, how to do it, and the breaks it is to
/// come up in.

typedef NewExercise = ({String title, String steps, Set<RaveBreak> breaks});

/// Asks for the name of an exercise, how to do it, and which breaks it
/// comes up in, closing with the [NewExercise] on Add, or null on Cancel.
/// Add is disabled until both the name and the steps are given.

class ExerciseDialog extends StatefulWidget {
  const ExerciseDialog({super.key});

  @override
  State<ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<ExerciseDialog> {
  final _title = TextEditingController();
  final _steps = TextEditingController();
  final _breaks = {RaveBreak.micro, RaveBreak.rest};

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _steps]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _steps.dispose();
    super.dispose();
  }

  bool get _ready =>
      _title.text.trim().isNotEmpty && _steps.text.trim().isNotEmpty;

  void _add() => Navigator.of(context).pop<NewExercise>((
    title: _title.text.trim(),
    steps: _steps.text.trim(),
    breaks: Set.of(_breaks),
  ));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add Exercise'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _steps,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'How to do it',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Suggest it during'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final rave in [RaveBreak.micro, RaveBreak.rest])
                  FilterChip(
                    label: Text(rave.title),
                    selected: _breaks.contains(rave),
                    onSelected: (on) => setState(
                      () => on ? _breaks.add(rave) : _breaks.remove(rave),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        MarkdownTooltip(
          message: '''

**Add**

Add the exercise to the list. It comes up at random in the breaks chosen,
along with the app's own, or only here if none is chosen.

''',
          child: FilledButton(
            onPressed: _ready ? _add : null,
            child: const Text('Add'),
          ),
        ),
      ],
    );
  }
}
