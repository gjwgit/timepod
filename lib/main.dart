/// Main program for TimePod, a privacy-first time manager.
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

import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart';
import 'package:solidui/solidui.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:window_manager/window_manager.dart';

import 'package:timepod/app.dart';
import 'package:timepod/constants/app.dart';
import 'package:timepod/services/break_chime.dart';
import 'package:timepod/services/clock_prefs.dart';
import 'package:timepod/services/exercise_store.dart';
import 'package:timepod/services/pod_timers.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/services/rave_tray.dart';
import 'package:timepod/services/timer_store.dart';
import 'package:timepod/services/world_clocks.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SolidSecurityKeyCentralManager.instance;

  // 20261101 gjw Read the display choices before the first frame, so the
  // clock opens as it was left rather than redrawing a moment later.

  await clockPrefs.load();

  // 20261124 gjw Read the timers too, so any left running carry on, and
  // ring, whichever page the app opens on.

  await timerStore.load();

  // 20261130 gjw Load the time zone database, built into the app, and the
  // places chosen for the World page.

  tzdata.initializeTimeZones();
  await worldClocks.load();

  // 20261206 gjw And the exercises the user added, for the breaks.

  await exerciseStore.load();

  // 20261204 gjw Count the time at the computer from the start, whichever
  // page the app opens on, carrying on today's count.

  await raveStore.load();
  // 20261207 gjw A countdown is the sound that matters while it runs, so a
  // break called meanwhile comes in silence, its dialog alone calling it,
  // and never confuses or drowns a timer ringing.

  raveStore.onDue = () {
    if (!timerStore.isCounting) breakChime.play();
  };
  raveStore.start();

  // 20260913 gjw Open at the size the window was last left at, and keep that
  // size up to date as it is resized. The user sets the size, and turns off
  // remembering it, under Settings in the profile menu. Until a size has been
  // remembered the window opens at the default in `linux/my_application.cc`.

  if (isDesktop) {
    await windowManager.ensureInitialized();
    await SolidWindowSize.show(const WindowOptions(title: appTitle));
  }

  // 20261206 gjw The Rave rings in the GNOME top bar, filling towards each
  // break, as Workrave's applet did. Linux only, where it was tried.

  if (isDesktop && defaultTargetPlatform == TargetPlatform.linux) {
    await raveTray.start();
  }

  // 20261223 gjw Skip the login page only on a device that has never synced
  // with a Pod. Once it has, a session that cannot be restored stops at the
  // login page, whose close button goes into the app without the Pod.

  var usedPod = false;
  try {
    usedPod = await PodTimers.wasConnected();
  } on Object catch (e) {
    debugPrint('[main] could not read whether a Pod was used: $e');
  }

  runApp(App(skipLogin: !usedPod));
}
