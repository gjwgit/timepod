/// The Rave page, break reminders in the manner of Workrave.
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
import 'package:timepod/screens/exercises_screen.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/widgets/rave_card.dart';

/// A switch to turn the reminders on and off, then each break with the time
/// at the computer left until it is called, and a button for the page of
/// exercises.

class RaveScreen extends StatelessWidget {
  const RaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: raveStore,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Remind me to take breaks'),
            subtitle: Text(
              raveStore.measuresIdle
                  ? 'Time at the computer is counted while the keyboard or '
                        'mouse is in use anywhere on the desktop.'
                  : 'Time at the computer is counted while TimePod is open, '
                        'as the keyboard and mouse cannot be watched here.',
            ),
            value: raveStore.enabled,
            onChanged: raveStore.setEnabled,
          ),
          for (final rave in RaveBreak.values) RaveCard(rave: rave),
          const SizedBox(height: 16),
          Center(
            child: MarkdownTooltip(
              message: '''

**Exercises**

See an exercise for a break, chosen at random, browse them all, and add
exercises of your own to come up in the breaks.

''',
              child: FilledButton.tonalIcon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ExercisesScreen(),
                  ),
                ),
                icon: const Icon(Icons.self_improvement),
                label: const Text('Exercises'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
