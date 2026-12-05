/// Tests for the Exercises page and adding an exercise of one's own.

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/models/rave_exercise.dart';
import 'package:timepod/screens/exercises_screen.dart';
import 'package:timepod/services/exercise_store.dart';
import 'package:timepod/widgets/exercise_tile.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await exerciseStore.load();
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ExercisesScreen()));
  }

  testWidgets('lists every exercise with one shown', (tester) async {
    await open(tester);

    expect(
      find.byType(ExerciseTile),
      findsNWidgets(RaveExercise.values.length),
    );
    final shown = tester.widgetList<ListTile>(find.byType(ListTile));
    expect(shown.where((t) => t.selected), hasLength(1));
  });

  testWidgets('tapping an exercise shows it', (tester) async {
    await open(tester);

    await tester.tap(find.text(RaveExercise.walk.title));
    await tester.pump();

    expect(find.text(RaveExercise.walk.steps), findsOneWidget);
  });

  testWidgets('an exercise added is shown, listed and saved', (tester) async {
    await open(tester);

    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();

    final add = find.widgetWithText(FilledButton, 'Add');
    expect(tester.widget<FilledButton>(add).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'Squats');
    await tester.enterText(find.byType(TextField).last, 'Ten of them.');
    await tester.tap(find.text(RaveBreak.micro.title).last);
    await tester.pump();
    await tester.tap(add);
    await tester.pumpAndSettle();

    final added = exerciseStore.added.single;
    expect(added.title, 'Squats');
    expect(added.breaks, {RaveBreak.rest});
    expect(find.text('Ten of them.'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
  });

  testWidgets('an exercise removed is gone until Undo', (tester) async {
    await exerciseStore.add('Squats', 'Ten of them.', {RaveBreak.rest});
    await open(tester);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(exerciseStore.added, isEmpty);
    expect(find.text('Removed Squats.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(exerciseStore.added.single.title, 'Squats');

    // Past the SnackBar's own timer to hide it.

    await tester.pump(const Duration(seconds: 10));
  });
}
