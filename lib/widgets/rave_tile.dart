/// The times chosen for one break, under Settings.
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

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/utils/timer_format.dart';

/// Menus for how much time at the computer comes between one [rave] and
/// the next and, but for the daily limit, how long it lasts.

class RaveTile extends StatelessWidget {
  const RaveTile({super.key, required this.rave});

  /// The break whose times are chosen.

  final RaveBreak rave;

  @override
  Widget build(BuildContext context) {
    Widget menu(
      String label,
      Duration value,
      List<Duration> choices,
      void Function(RaveBreak, Duration) set,
    ) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label '),
        DropdownButton<Duration>(
          value: value,
          onChanged: (choice) => set(rave, choice!),
          items: [
            for (final choice in choices)
              DropdownMenuItem(
                value: choice,
                child: Text(formatLength(choice)),
              ),
          ],
        ),
      ],
    );

    // 20261204 gjw Listen here, as AlarmTile does, since the page builds
    // this tile as a constant.

    return ListenableBuilder(
      listenable: raveStore,
      builder: (context, _) => ListTile(
        title: Text(rave.title),
        subtitle: Wrap(
          spacing: 24,
          children: [
            menu(
              rave.lengthChoices.isEmpty ? 'At most' : 'Every',
              raveStore.every(rave),
              rave.everyChoices,
              raveStore.setEvery,
            ),
            if (rave.lengthChoices.isNotEmpty)
              menu(
                'Lasting',
                raveStore.length(rave),
                rave.lengthChoices,
                raveStore.setLength,
              ),
          ],
        ),
      ),
    );
  }
}
