/// What every break exercise has, the app's own or one the user added.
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

import 'package:timepod/models/rave_break.dart';

/// An exercise to show: its name, how to do it, its picture and the breaks
/// it comes up in.

abstract interface class Exercise {
  /// The name of the exercise.

  String get title;

  /// How to do the exercise.

  String get steps;

  /// The asset path of its picture.

  String get asset;

  /// The breaks the exercise comes up in.

  Set<RaveBreak> get breaks;
}
