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

import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/utils/timer_format.dart';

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
  var _closed = false;

  @override
  void initState() {
    super.initState();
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

    return AlertDialog(
      title: Text(rave.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rave.advice),
          if (timed) ...[
            const SizedBox(height: 24),
            Text(
              formatTimer(left),
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 1 - left.inMilliseconds / length.inMilliseconds,
            ),
            const SizedBox(height: 8),
            const Text('Leave the keyboard and mouse alone until it ends.'),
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
