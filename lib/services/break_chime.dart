/// The chime as a break comes due.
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

import 'package:audioplayers/audioplayers.dart';

/// Plays two soft bell strikes, once, so a break called while the app is
/// out of sight is still noticed.

class BreakChime {
  // 20261204 gjw Play as media, as the timer alarm does, so the media
  // volume and the volume keys govern it rather than the alarm volume.

  static const _android = AudioContextAndroid(
    usageType: AndroidUsageType.media,
    contentType: AndroidContentType.music,
    audioFocus: AndroidAudioFocus.gainTransientMayDuck,
  );

  // 20261204 gjw A reminder, not an alarm: quieter than a timer ringing.

  static const _volume = 0.5;

  // 20261204 gjw Made on the first chime, so a test, or an app in which no
  // break comes due, never loads the plugin.

  AudioPlayer? _player;

  /// Play the chime once.

  Future<void> play() async {
    final player = _player ??= AudioPlayer();
    await player.setAudioContext(AudioContext(android: _android));
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setVolume(_volume);
    await player.play(AssetSource('sounds/break_chime.wav'));
  }
}

/// The app's one break chime.

final breakChime = BreakChime();
