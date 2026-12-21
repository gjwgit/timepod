/// The dialog calling a break.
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

import 'package:timepod/models/exercise.dart';
import 'package:timepod/models/rave_break.dart';
import 'package:timepod/services/exercise_store.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/utils/pick_exercise.dart';
import 'package:timepod/utils/timer_format.dart';
import 'package:timepod/widgets/exercise_view.dart';

/// What to do with [rave] and the time left of it, with buttons to postpone
/// or skip it. It closes itself once the break is taken, postponed or
/// skipped.

class BreakDialog extends StatefulWidget {
  const BreakDialog({super.key, required this.rave});

  /// The break called.

  final RaveBreak rave;

  @override
  State<BreakDialog> createState() => _BreakDialogState();
}

class _BreakDialogState extends State<BreakDialog> {
  // 20261206 gjw The exercise of the last break, kept across dialogs so the
  // next break suggests a different one.

  static Exercise? _last;

  static final _random = Random();

  var _closed = false;
  Exercise? _exercise;

  @override
  void initState() {
    super.initState();
    _exercise = pickExercise(
      exerciseStore.all,
      _random,
      rave: widget.rave,
      not: _last,
    );
    _last = _exercise ?? _last;
    raveStore.addListener(_onChange);
  }

  @override
  void dispose() {
    raveStore.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (_closed || !mounted) return;
    if (raveStore.current != widget.rave) {
      _closed = true;
      Navigator.of(context).pop();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final rave = widget.rave;
    final left = raveStore.remaining(DateTime.now());
    final length = raveStore.length(rave);
    final timed = length > Duration.zero;

    final exercise = _exercise;

    // 20261221 gjw On a landscape screen height is short, so the countdown
    // goes to the far right of the title and the exercise's picture beside
    // its steps, making the whole break more likely to fit unscrolled.

    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    final text = Theme.of(context).textTheme;

    // 20261206 gjw Scrollable, as the exercise's picture and steps can make
    // the dialog taller than a small window.

    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Expanded(child: Text(rave.title)),
          if (timed && wide) Text(formatTimer(left), style: text.displaySmall),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rave.advice),

          // 20261221 gjw The countdown comes before the exercise, which can
          // push anything below it out of view in a small window.
          if (timed) ...[
            if (!wide) ...[
              const SizedBox(height: 24),
              Text(formatTimer(left), style: text.displayMedium),
            ],
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 1 - left.inMilliseconds / length.inMilliseconds,
            ),
            const SizedBox(height: 8),
            const Text('Leave the keyboard and mouse alone until it ends.'),
          ],
          if (exercise != null) ...[
            const SizedBox(height: 16),
            ExerciseView(exercise: exercise, sideBySide: wide),
          ],
        ],
      ),
      actions: [
        MarkdownTooltip(
          message:
              '''

**Postpone**

Put the break off for another ${formatLength(rave.postpone)} at the
computer.

''',
          child: TextButton(
            onPressed: raveStore.postpone,
            child: const Text('Postpone'),
          ),
        ),
        MarkdownTooltip(
          message: '''

**Skip**

Skip this break, counting it as taken, so the next one is a full interval
away.

''',
          child: TextButton(
            onPressed: raveStore.skip,
            child: const Text('Skip'),
          ),
        ),
      ],
    );
  }
}
