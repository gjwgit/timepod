/// Tests for the Rave page and the break dialog.

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/screens/rave_screen.dart';
import 'package:timepod/services/rave_store.dart';
import 'package:timepod/widgets/break_dialog.dart';
import 'package:timepod/widgets/exercise_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    raveStore.setEnabled(true);
  });

  testWidgets('each break, and Take now but for the daily limit', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RaveScreen())),
    );

    for (final rave in RaveBreak.values) {
      expect(find.text(rave.title), findsOneWidget);
    }
    expect(find.text('Take now'), findsNWidgets(2));

    await tester.tap(find.text('Take now').first);
    expect(raveStore.current, RaveBreak.micro);
    raveStore.skip();
  });

  testWidgets('turned off, Take now is disabled', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RaveScreen())),
    );

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(raveStore.enabled, isFalse);
    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Take now').first,
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('the dialog closes itself once the break is skipped', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const BreakDialog(rave: RaveBreak.rest),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    raveStore.take(RaveBreak.rest, DateTime.now());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(RaveBreak.rest.advice), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.byType(ExerciseView), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(BreakDialog), findsNothing);
    expect(raveStore.current, isNull);
  });

  for (final (name, size, wide) in [
    ('landscape', const Size(1600, 1000), true),
    ('portrait', const Size(800, 1600), false),
  ]) {
    testWidgets(
      '$name, the dialog lays the countdown and exercise out to fit',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const BreakDialog(rave: RaveBreak.rest),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );

        raveStore.take(RaveBreak.rest, DateTime.now());
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final clock = tester.getTopLeft(find.text('10:00')).dy;
        final advice = tester.getTopLeft(find.text(RaveBreak.rest.advice)).dy;
        expect(clock < advice, wide);
        expect(
          tester.widget<ExerciseView>(find.byType(ExerciseView)).sideBySide,
          wide,
        );

        raveStore.skip();
        await tester.pumpAndSettle();
      },
    );
  }
}
