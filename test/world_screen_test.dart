/// Tests for the World page and its list of places.

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;

import 'package:timepod/screens/world_screen.dart';
import 'package:timepod/services/clock_prefs.dart';
import 'package:timepod/services/world_clocks.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await clockPrefs.load();
    await worldClocks.load();
  });

  Future<void> pump(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: Scaffold(body: WorldScreen())));

  test('places are saved, kept once, and put back where they were', () async {
    var edits = 0;
    worldClocks.onEdit = () => edits++;
    addTearDown(() => worldClocks.onEdit = null);

    await worldClocks.add('Europe/London');
    await worldClocks.add('Asia/Tokyo');
    await worldClocks.add('Europe/London');
    expect(worldClocks.zones, ['Europe/London', 'Asia/Tokyo']);

    final index = await worldClocks.remove('Europe/London');
    await worldClocks.add('Europe/London', index);
    expect(worldClocks.zones, ['Europe/London', 'Asia/Tokyo']);
    expect(edits, 4);

    await worldClocks.move(1, 0);
    expect(worldClocks.zones, ['Asia/Tokyo', 'Europe/London']);
    expect(worldClocks.snapshot.ordered, greaterThan(0));
    expect(edits, 5);

    final other = WorldClocks();
    await other.load();
    expect(other.zones, ['Asia/Tokyo', 'Europe/London']);
    expect(other.snapshot.stamps.keys, unorderedEquals(other.zones));
  });

  testWidgets('local time and a hint before any place', (tester) async {
    await pump(tester);

    expect(find.text('Local time'), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.textContaining('Tap +'), findsOneWidget);
  });

  testWidgets('a place is found by search, added and removed', (tester) async {
    await pump(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kolkata');
    await tester.pumpAndSettle();
    expect(find.text('UTC+5:30'), findsOneWidget);

    await tester.tap(find.text('Kolkata'));
    await tester.pumpAndSettle();
    expect(worldClocks.zones, ['Asia/Kolkata']);
    expect(find.textContaining('IST'), findsOneWidget);

    await tester.fling(find.text('Kolkata'), const Offset(600, 0), 1000);
    await tester.pumpAndSettle();
    expect(worldClocks.zones, isEmpty);
    expect(find.text('Removed Kolkata.'), findsOneWidget);

    // Let the SnackBar's timer run out, so none is left pending.

    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets(
    'a time chosen stops the clocks there, cleared to the current time',
    (tester) async {
      await pump(tester);
      expect(find.text('The Current Time'), findsOneWidget);

      await tester.tap(find.text('The Current Time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('The Current Time'), findsNothing);
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('The Current Time'), findsOneWidget);
    },
  );

  testWidgets('a time chosen in a city is asked for in its time', (
    tester,
  ) async {
    await worldClocks.add('Asia/Tokyo');
    await pump(tester);

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();
    expect(find.text('Date in Tokyo time'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Time in Tokyo time'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('The Current Time'), findsNothing);
  });

  testWidgets('a place dragged by its handle moves', (tester) async {
    await worldClocks.add('Europe/London');
    await worldClocks.add('Asia/Tokyo');
    await pump(tester);

    expect(find.byIcon(Icons.drag_handle), findsNWidgets(2));

    final handle = find.byIcon(Icons.drag_handle).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 300));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(worldClocks.zones, ['Asia/Tokyo', 'Europe/London']);
  });
}
