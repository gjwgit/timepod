/// Tests for keeping the world clocks on the Pod.

library;

import 'package:flutter_test/flutter_test.dart';

import 'package:timepod/services/pod_world_clocks.dart';

void main() {
  test('refresh from the Pod says why it cannot until connected', () {
    expect(PodWorldClocks().refresh(), throwsStateError);
  });
}
