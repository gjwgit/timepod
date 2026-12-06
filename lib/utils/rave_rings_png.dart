/// Draw the Rave rings as a PNG for the desktop panel.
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

import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

// 20261206 gjw Bright on the dark GNOME top bar: the banners' orange for the
// micro-break, then green and sky blue. The track beneath each ring is the
// same colour, faint.

const _colours = [Color(0xFFF5A93A), Color(0xFF7BC67E), Color(0xFF6FA8DC)];

/// A square PNG [size] pixels across of a ring for each of [progress],
/// outermost first, each filled clockwise from the top as far as its value
/// from 0 to 1. [dim] fades them all, as when breaks are turned off.

Future<Uint8List> raveRingsPng(
  List<double> progress, {
  int size = 64,
  bool dim = false,
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final centre = Offset(size / 2, size / 2);
  final stroke = size / 9;
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeCap = StrokeCap.round;

  for (final (i, value) in progress.indexed) {
    final colour = _colours[i % _colours.length];
    final alpha = dim ? 0.4 : 1.0;
    final radius = size / 2 - stroke * (0.5 + 1.4 * i);

    canvas.drawCircle(
      centre,
      radius,
      paint..color = colour.withValues(alpha: 0.25 * alpha),
    );
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        -pi / 2,
        2 * pi * value.clamp(0, 1),
        false,
        paint..color = colour.withValues(alpha: alpha),
      );
    }
  }

  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ImageByteFormat.png);
  image.dispose();

  return bytes!.buffer.asUint8List();
}
