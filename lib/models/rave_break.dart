/// The breaks the Rave page reminds you to take.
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

/// A break and how often it comes, after so much time at the computer, in
/// the manner of Workrave. The times are Workrave's defaults.
///
/// 20261204 gjw Listed least to most important: a rest break also counts as
/// a micro-break, and the daily limit outranks both.

enum RaveBreak {
  micro(
    'Micro-break',
    'A short pause every few minutes. Look away from the screen, into the '
        'distance, and let your hands rest.',
    every: Duration(minutes: 3),
    length: Duration(seconds: 30),
    postpone: Duration(seconds: 150),
    everyChoices: [
      Duration(minutes: 2),
      Duration(minutes: 3),
      Duration(minutes: 5),
      Duration(minutes: 10),
      Duration(minutes: 15),
    ],
    lengthChoices: [
      Duration(seconds: 10),
      Duration(seconds: 20),
      Duration(seconds: 30),
      Duration(seconds: 45),
      Duration(minutes: 1),
    ],
  ),
  rest(
    'Rest break',
    'A proper break from the computer. Stand up, stretch, walk around and '
        'rest your eyes.',
    every: Duration(minutes: 45),
    length: Duration(minutes: 10),
    postpone: Duration(minutes: 3),
    everyChoices: [
      Duration(minutes: 30),
      Duration(minutes: 45),
      Duration(hours: 1),
      Duration(minutes: 90),
      Duration(hours: 2),
    ],
    lengthChoices: [
      Duration(minutes: 5),
      Duration(minutes: 10),
      Duration(minutes: 15),
      Duration(minutes: 20),
      Duration(minutes: 30),
    ],
  ),

  // 20261204 gjw The daily limit has no length. Once reached it is time to
  // stop for the day, and it starts again tomorrow.

  daily(
    'Daily limit',
    'Enough time at the computer for one day. Time to stop until tomorrow.',
    every: Duration(hours: 4),
    length: Duration.zero,
    postpone: Duration(minutes: 20),
    everyChoices: [
      Duration(hours: 2),
      Duration(hours: 3),
      Duration(hours: 4),
      Duration(hours: 5),
      Duration(hours: 6),
      Duration(hours: 8),
      Duration(hours: 10),
    ],
    lengthChoices: [],
  );

  const RaveBreak(
    this.title,
    this.advice, {
    required this.every,
    required this.length,
    required this.postpone,
    required this.everyChoices,
    required this.lengthChoices,
  });

  /// The name of the break.

  final String title;

  /// What to do with the break.

  final String advice;

  /// The time at the computer between breaks, until chosen under Settings.

  final Duration every;

  /// How long the break lasts, zero for the daily limit, until chosen under
  /// Settings.

  final Duration length;

  /// How much more time at the computer a postponed break gives.

  final Duration postpone;

  /// The times between breaks to choose from under Settings.

  final List<Duration> everyChoices;

  /// The lengths to choose from under Settings, none for the daily limit.

  final List<Duration> lengthChoices;
}
