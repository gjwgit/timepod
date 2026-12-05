/// The exercises a break suggests, each with a picture.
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

import 'package:timepod/models/exercise.dart';
import 'package:timepod/models/rave_break.dart';

/// An exercise for a break, in the manner of Workrave's, and the breaks it
/// suits.
///
/// 20261206 gjw A micro-break is a short pause at the desk, so it gets eye,
/// hand and neck exercises done sitting down. A rest break is long enough
/// to stand up, stretch and walk. The daily limit gets none: it is time to
/// stop. The pictures are drawn by support/exercise_images.py.

enum RaveExercise implements Exercise {
  distance(
    'Look into the distance',
    'Look out a window or across the room at something at least six '
        'metres away, and let your eyes relax on it.',
    'distance',
    {RaveBreak.micro},
  ),
  blink(
    'Blink slowly',
    'Close your eyes gently, hold them closed for a moment, then open them '
        'again. Repeat a few times to refresh tired, dry eyes.',
    'blink',
    {RaveBreak.micro},
  ),
  eyeRoll(
    'Roll your eyes',
    'Without moving your head, look up, then slowly circle your eyes right, '
        'down, left and back up. Go round a few times, then the other way.',
    'eye_roll',
    {RaveBreak.micro},
  ),
  shake(
    'Shake out your hands',
    'Let your arms hang loose and gently shake your hands and fingers for a '
        'few seconds, then let them rest.',
    'shake',
    {RaveBreak.micro},
  ),
  wristCircles(
    'Wrist circles',
    'Make loose fists and slowly circle your wrists, five times one way and '
        'five times the other.',
    'wrist_circles',
    {RaveBreak.micro},
  ),
  shrug(
    'Shoulder shrugs',
    'Lift your shoulders up towards your ears, hold for a moment, then let '
        'them drop and relax. Repeat a few times.',
    'shrug',
    {RaveBreak.micro, RaveBreak.rest},
  ),
  neckTilt(
    'Neck tilt',
    'Slowly tilt your head towards one shoulder until you feel a gentle '
        'stretch. Hold for a few breaths, then tilt to the other side.',
    'neck_tilt',
    {RaveBreak.micro, RaveBreak.rest},
  ),
  shoulderRoll(
    'Shoulder rolls',
    'Roll your shoulders up, back and down in slow circles five times, then '
        'roll them forwards five times.',
    'shoulder_roll',
    {RaveBreak.micro, RaveBreak.rest},
  ),
  wristStretch(
    'Wrist stretch',
    'Hold one arm out straight, palm forward, and with the other hand gently '
        'draw the fingers back. Hold for a few breaths, then change hands.',
    'wrist_stretch',
    {RaveBreak.rest},
  ),
  reachUp(
    'Reach for the sky',
    'Stand up, raise both arms above your head and stretch up tall. Hold for '
        'a few breaths, then relax and repeat.',
    'reach_up',
    {RaveBreak.rest},
  ),
  sideBend(
    'Side bend',
    'Stand with your feet apart, reach one arm over your head and bend '
        'gently to the other side. Hold, then change sides.',
    'side_bend',
    {RaveBreak.rest},
  ),
  backBend(
    'Back bend',
    'Stand with your hands on your lower back and lean gently backwards. '
        'Hold for a few breaths, then come back up slowly.',
    'back_bend',
    {RaveBreak.rest},
  ),
  chestOpen(
    'Chest opener',
    'Clasp your hands behind your back, straighten your arms and lift them '
        'gently as you push your chest forward. Hold for a few breaths.',
    'chest_open',
    {RaveBreak.rest},
  ),
  walk(
    'Take a walk',
    'Get up and walk around: fetch a glass of water, step outside or climb '
        'a flight of stairs. Moving is the best break of all.',
    'walk',
    {RaveBreak.rest},
  );

  const RaveExercise(this.title, this.steps, this.picture, this.breaks);

  @override
  final String title;

  @override
  final String steps;

  /// The name of its picture under assets/images/exercises.

  final String picture;

  @override
  final Set<RaveBreak> breaks;

  @override
  String get asset => 'assets/images/exercises/$picture.png';
}
