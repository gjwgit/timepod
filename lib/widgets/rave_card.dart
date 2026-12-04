/// One break on the Rave page.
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
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/utils/timer_format.dart';

/// A ring filling with the time at the computer towards [rave], the time
/// left until it is called and, but for the daily limit, a button to take
/// it now.

class RaveCard extends StatelessWidget {
  const RaveCard({super.key, required this.rave});

  /// The break shown.

  final RaveBreak rave;

  @override
  Widget build(BuildContext context) {
    final due = raveStore.due(rave).inSeconds;
    final length = raveStore.length(rave);

    return Card(
      child: ListTile(
        leading: SizedBox.square(
          dimension: 40,
          child: CircularProgressIndicator(
            value: due == 0 ? 1 : raveStore.used(rave).inSeconds / due,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
          ),
        ),
        title: Text(rave.title),
        subtitle: Text(
          'In ${formatTimer(raveStore.until(rave))} at the computer. '
          '${rave.advice}',
        ),
        trailing: length == Duration.zero
            ? null
            : MarkdownTooltip(
                message:
                    '''

**Take Now**

Take the ${rave.title.toLowerCase()} now, before it is due. It counts down
${formatLength(length)} while the keyboard and mouse are left alone.

''',
                child: TextButton(
                  onPressed: raveStore.enabled
                      ? () => raveStore.take(rave, DateTime.now())
                      : null,
                  child: const Text('Take now'),
                ),
              ),
        isThreeLine: true,
      ),
    );
  }
}
