/// The desktop's idle time, from GNOME on Linux.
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

import 'dart:io';

// 20261204 gjw GNOME's Mutter answers how long the whole desktop has been
// idle, on Wayland as on X11, where an app sees only its own window's
// keyboard and mouse. Its reply looks like `(uint64 134,)`, in milliseconds.
// Once it fails, on another desktop or with no gdbus, stop asking.

final _number = RegExp(r'uint64 (\d+)');
var _works = Platform.isLinux;

/// The time since the keyboard or mouse was last used anywhere on the
/// desktop, or null where that cannot be told.

Future<Duration?> idleTime() async {
  if (!_works) return null;

  try {
    final result = await Process.run('gdbus', [
      'call',
      '--session',
      '--dest',
      'org.gnome.Mutter.IdleMonitor',
      '--object-path',
      '/org/gnome/Mutter/IdleMonitor/Core',
      '--method',
      'org.gnome.Mutter.IdleMonitor.GetIdletime',
    ]);
    final ms = _number.firstMatch('${result.stdout}')?.group(1);
    if (result.exitCode == 0 && ms != null) {
      return Duration(milliseconds: int.parse(ms));
    }
  } on ProcessException {
    // No gdbus to run.
  }

  _works = false;
  return null;
}
