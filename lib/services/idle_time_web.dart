/// The web's idle time: how long the page has been hidden.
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

import 'package:web/web.dart' as web;

// 20261209 gjw A page cannot see the keyboard and mouse outside itself, but
// it can tell when its tab is hidden. A forgotten tab in the background
// then rests rather than counting time at the computer and calling breaks.
// The idle time runs from when the page was first seen hidden, which the
// once-a-second Rave tick catches closely enough.

DateTime? _hiddenSince;

// 20261206 gjw Reached through idle_time.dart's conditional export, which
// the unused-code check does not follow (it only sees the native branch).
// ignore: unused-code
/// The time the page has been hidden, or null while it is in view, when
/// the keyboard and mouse cannot be told.

Future<Duration?> idleTime() async {
  if (!web.document.hidden) {
    _hiddenSince = null;
    return null;
  }

  final now = DateTime.now();
  return now.difference(_hiddenSince ??= now);
}
