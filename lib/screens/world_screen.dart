/// The World page, the time in places around the world.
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
import 'package:solidui/solidui.dart' show showPositiveSnackBar;
import 'package:timezone/timezone.dart' as tz;

import 'package:timepod/services/clock_prefs.dart';
import 'package:timepod/services/world_clocks.dart';
import 'package:timepod/utils/pick_moment.dart';
import 'package:timepod/utils/zone_format.dart';
import 'package:timepod/widgets/clock_ticker.dart';
import 'package:timepod/widgets/moment_field.dart';
import 'package:timepod/widgets/world_clock_tile.dart';
import 'package:timepod/widgets/zone_picker.dart';

/// Local time and then a clock for each place chosen, ticking each second,
/// each dragged by its handle to reorder them, with a + button to add
/// another place. A date and time chosen above them, or as the time in a
/// city by tapping its clock, stops every clock at that moment.

class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key});

  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen> {
  /// The local date and time chosen, or null to tick with now.

  DateTime? _moment;

  Future<void> _pickIn(BuildContext context, [String? zone]) async {
    final picked = await pickMoment(context, _moment, zone);
    if (picked != null) setState(() => _moment = picked);
  }

  Future<void> _add(BuildContext context) async {
    final zone = await pickZone(context, worldClocks.zones);
    if (zone != null) await worldClocks.add(zone);
  }

  Future<void> _remove(BuildContext context, String zone) async {
    final index = await worldClocks.remove(zone);
    if (!context.mounted) return;

    showPositiveSnackBar(
      context,
      'Removed ${zoneCity(zone)}.',
      actionLabel: 'Undo',
      onAction: () => worldClocks.add(zone, index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: MarkdownTooltip(
        message: '''

**Add Place**

Choose a city to show its time, searching by its name or region.

''',
        child: FloatingActionButton(
          heroTag: null,
          backgroundColor: scheme.tertiaryContainer,
          foregroundColor: scheme.onTertiaryContainer,
          onPressed: () => _add(context),
          child: const Icon(Icons.add),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([worldClocks, clockPrefs]),
        builder: (context, _) => ClockTicker(
          builder: (context, ticked) {
            final now = _moment ?? ticked;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ReorderableListView(
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
                  onReorderItem: worldClocks.move,
                  header: Column(
                    children: [
                      MomentField(
                        moment: _moment,
                        onChanged: (m) => setState(() => _moment = m),
                      ),
                      WorldClockTile(
                        title: 'Local time',
                        region: '',
                        here: now,
                        there: now,
                        onTap: () => _pickIn(context),
                      ),
                    ],
                  ),
                  footer: worldClocks.zones.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Tap + to add the time in another place.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : null,
                  children: [
                    for (final (i, zone) in worldClocks.zones.indexed)
                      WorldClockTile(
                        key: ValueKey(zone),
                        title: zoneCity(zone),
                        region: zoneRegion(zone),
                        here: now,
                        there: tz.TZDateTime.from(now, tz.getLocation(zone)),
                        onRemove: () => _remove(context, zone),
                        onTap: () => _pickIn(context, zone),
                        index: i,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
