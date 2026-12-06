/// The Rave rings in the desktop panel.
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

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:tray_manager/tray_manager.dart' as tray;
import 'package:window_manager/window_manager.dart';

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/utils/rave_rings_png.dart';
import 'package:timepod/utils/timer_format.dart';

/// An icon in the desktop panel of three rings, filling with the time at
/// the computer towards the micro-break (outermost), the rest break and
/// the daily limit (innermost), in the manner of Workrave's applet. Its
/// menu gives the time left until each and brings TimePod to the front.
///
/// 20261206 gjw On GNOME the panel shows it through the AppIndicator
/// extension, which Ubuntu ships turned on. tray_manager talks to the panel
/// over D-Bus as a StatusNotifierItem, so no appindicator library is needed.

class RaveTray {
  // 20261206 gjw Redrawn only as a ring moves on a step, a fiftieth of the
  // way round, not with every tick of the store.

  static const _steps = 50;

  tray.TrayIcon? _icon;
  tray.Menu? _menu;
  final _items = <RaveBreak, tray.MenuItem>{};
  List<int>? _drawn;
  bool _drawing = false;

  /// Show the icon, if the desktop has a panel for it, and keep it up to
  /// date.

  Future<void> start() async {
    if (_icon != null || !tray.TrayManager.instance.isSupported()) return;

    final icon = tray.TrayIcon.create();
    final menu = tray.Menu.create();
    final show = tray.MenuItem.createWithLabelAndType(
      'Show TimePod',
      tray.MenuItemType.normal,
    );
    if (icon == null || menu == null || show == null) return;

    show.addListener((event) async {
      if (event is! tray.MenuItemClickedEvent) return;
      await windowManager.show();
      await windowManager.focus();
    });
    menu
      ..addItem(show)
      ..addSeparator();

    for (final rave in RaveBreak.values) {
      final item = tray.MenuItem.createWithLabelAndType(
        rave.title,
        tray.MenuItemType.normal,
      );
      if (item == null) continue;
      item.isEnabled = false;
      _items[rave] = item;
      menu.addItem(item);
    }

    // 20261206 gjw The panel opens the menu itself on Linux, but only once
    // a trigger is set.

    icon
      ..setContextMenu(menu)
      ..setContextMenuTrigger(tray.ContextMenuTrigger.clicked);
    _icon = icon;
    _menu = menu;

    raveStore.addListener(_update);
    await _update();
    icon.setVisible(true);
  }

  Future<void> _update() async {
    final icon = _icon;
    if (icon == null || _menu == null || _drawing) return;

    final progress = [
      for (final rave in RaveBreak.values) raveStore.progress(rave),
    ];
    final steps = [
      for (final value in progress) (value * _steps).round(),
      if (!raveStore.enabled) -1,
    ];
    if (listEquals(steps, _drawn)) return;

    _drawing = true;
    try {
      final png = await raveRingsPng(progress, dim: !raveStore.enabled);
      icon.icon = tray.Image.fromBase64(
        'data:image/png;base64,${base64Encode(png)}',
      );

      final lines = [
        for (final rave in RaveBreak.values)
          '${rave.title} in ${formatTimer(raveStore.until(rave))}',
      ];
      for (final (i, rave) in RaveBreak.values.indexed) {
        _items[rave]?.label = lines[i];
      }
      icon.setTooltip(
        raveStore.enabled ? lines.join('\n') : 'Break reminders are off.',
      );
      _drawn = steps;
    } finally {
      _drawing = false;
    }
  }
}

/// The app's one panel icon.

final raveTray = RaveTray();
