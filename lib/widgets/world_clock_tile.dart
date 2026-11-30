/// A place's clock on the World page.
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

import 'package:intl/intl.dart';
import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timepod/models/clock_option.dart';
import 'package:timepod/services/clock_prefs.dart';
import 'package:timepod/utils/time_format.dart';
import 'package:timepod/utils/zone_format.dart';
import 'package:timepod/widgets/analog_clock.dart';

/// A small clock face for [there], the place's name and where it is, its
/// zone and offset from UTC, then its time and date and how far it is ahead
/// of or behind [here], with a handle to drag it to another place in the
/// list. Tapped, the time there is chosen for every clock. Swiped right it
/// is removed. Local time has no [onRemove], so no
/// swipe and no difference, and a home icon in place of the handle.

class WorldClockTile extends StatelessWidget {
  const WorldClockTile({
    super.key,
    required this.title,
    required this.region,
    required this.here,
    required this.there,
    this.onRemove,
    this.onTap,
    this.index,
  });

  /// The name of the place.

  final String title;

  /// Where the place is, or empty.

  final String region;

  /// The time here.

  final DateTime here;

  /// The time at the place, carrying its zone's name and offset.

  final DateTime there;

  /// Removes the place from the page.

  final VoidCallback? onRemove;

  /// Chooses the date and time the clocks show, as the time at the place.

  final VoidCallback? onTap;

  /// Where the place is in the reorderable list, for its drag handle.

  final int? index;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final seconds = clockPrefs[ClockOption.seconds];
    final diff = there.timeZoneOffset - here.timeZoneOffset;
    final day = relativeDay(here, there);
    final details = [
      region,
      there.timeZoneName,
      formatUtcOffset(there.timeZoneOffset),
    ].where((s) => s.isNotEmpty).join(' · ');

    // 20261201 gjw No tooltip on the row: it would hold the drag handle, whose
    // tooltip trips a layout assertion. The date and time field and the
    // World menu tooltips say a clock can be tapped.

    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 56,
                child: AnalogClock(time: there, showSeconds: seconds),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleLarge),
                    Text(details, style: text.bodySmall),
                    if (onRemove != null)
                      Text(
                        [
                          if (day != 'Today') day,
                          formatDifference(diff),
                        ].join(' · '),
                        style: text.bodySmall,
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatTime(
                      there,
                      use24Hour: clockPrefs[ClockOption.hour24],
                      showSeconds: seconds,
                    ),
                    style: text.headlineMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(DateFormat('EEE d MMM').format(there)),
                ],
              ),

              // 20261130 gjw No tooltip on the handle: a tooltip showing as its
              // row is dragged trips a layout assertion, as found in todopod.
              // The World menu tooltip says how to reorder instead.
              //
              // 20261130 gjw Local time has a home icon the size of a handle,
              // so its digits line up with the cities' below.
              if (index case final index?)
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_handle),
                  ),
                )
              else
                const MarkdownTooltip(
                  message: '''

**Local Time**

The time on this device. Each city below says how far it is ahead of or
behind this time.

''',
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.home_outlined),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    // 20261130 gjw Swipe right to remove, in place of a close button, the
    // Undo SnackBar putting a city back if swiped by mistake.

    final remove = onRemove;
    if (remove == null) return card;

    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(title),
      direction: DismissDirection.startToEnd,
      onDismissed: (_) => remove(),
      background: Card(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
          ),
        ),
      ),
      child: card,
    );
  }
}
