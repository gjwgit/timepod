/// Tests for the Rave rings drawn for the desktop panel.

library;

import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:timepod/utils/rave_rings_png.dart';

void main() {
  testWidgets('the rings are a square PNG of the size asked', (tester) async {
    await tester.runAsync(() async {
      final png = await raveRingsPng([0.25, 0.5, 1], size: 48);
      expect(png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

      final codec = await ui.instantiateImageCodec(png);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 48);
      expect(frame.image.height, 48);
    });
  });

  testWidgets('a full ring differs from an empty one', (tester) async {
    await tester.runAsync(() async {
      final empty = await raveRingsPng([0, 0, 0]);
      final full = await raveRingsPng([1, 1, 1]);
      final dim = await raveRingsPng([1, 1, 1], dim: true);
      expect(full, isNot(equals(empty)));
      expect(dim, isNot(equals(full)));
    });
  });
}
