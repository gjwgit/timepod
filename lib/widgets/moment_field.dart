/// The date and time the World page shows, the current time or one chosen.
//
// Time-stamp: <Tuesday 2026-12-01 06:58:51 +1100 Graham Williams>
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

import 'package:intl/intl.dart';
import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timepod/models/clock_option.dart';
import 'package:timepod/services/clock_prefs.dart';
import 'package:timepod/utils/pick_moment.dart';
import 'package:timepod/utils/time_format.dart';

/// A field showing The Current Time, or the local [moment] chosen, tapped to
/// choose a date and then a time, with a button to go back to the current
/// time.

class MomentField extends StatelessWidget {
  const MomentField({super.key, required this.moment, required this.onChanged});

  /// The local date and time chosen, or null for the current time.

  final DateTime? moment;

  /// Called with the date and time chosen, or null to go back to the current
  /// time.

  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final chosen = moment;
    final label = chosen == null
        ? 'The Current Time'
        : '${DateFormat('EEE d MMM yyyy').format(chosen)}, '
              '${formatTime(chosen, use24Hour: clockPrefs[ClockOption.hour24], showSeconds: false)}';

    return Card(
      child: MarkdownTooltip(
        message: '''

**Choose a Time**

Tap to choose a local date and time, and every clock shows the time in its
city at that moment, as for a meeting. Tap a city's clock instead to choose
the time there. Clear it to go back to the current time.

''',
        child: ListTile(
          leading: const Icon(Icons.event_outlined),
          title: Text(label),
          subtitle: Text(
            chosen == null
                ? 'Tap to see the clocks at another date and time'
                : 'Local time chosen, the clocks stopped at it',
          ),
          onTap: () async {
            final picked = await pickMoment(context, moment);
            if (picked != null) onChanged(picked);
          },
          trailing: chosen == null
              ? null
              : MarkdownTooltip(
                  message: '''

**Back to The Current Time**

Clear the time chosen, and the clocks tick on from the current time again.

''',
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => onChanged(null),
                  ),
                ),
        ),
      ),
    );
  }
}
