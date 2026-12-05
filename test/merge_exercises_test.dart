/// Tests for merging the user's exercises with the Pod's.

library;

import 'package:flutter_test/flutter_test.dart';

import 'package:timepod/models/custom_exercise.dart';
import 'package:timepod/models/rave_break.dart';
import 'package:timepod/utils/merge_exercises.dart';

void main() {
  CustomExercise make(String id, int changed, {bool removed = false}) =>
      CustomExercise(
        id: id,
        title: 'Exercise $id',
        steps: 'Do it.',
        breaks: {RaveBreak.micro},
        changed: changed,
        removed: removed,
      );

  test('exercises added on either side are kept, in the order added', () {
    final merged = mergeExercises([make('2', 2)], [make('1', 1)]);
    expect([for (final e in merged) e.id], ['1', '2']);
  });

  test('the side that changed an exercise last wins', () {
    final removedHere = mergeExercises(
      [make('1', 5, removed: true)],
      [make('1', 1)],
    );
    expect(removedHere.single.removed, isTrue);

    final putBackThere = mergeExercises(
      [make('1', 5, removed: true)],
      [make('1', 9)],
    );
    expect(putBackThere.single.removed, isFalse);
  });

  test('an exercise round-trips through JSON', () {
    const exercise = CustomExercise(
      id: '7-ab',
      title: 'Squats',
      steps: 'Ten of them.',
      breaks: {RaveBreak.micro, RaveBreak.rest},
      changed: 42,
    );
    final back = exercisesFromJson(exercisesToJson([exercise])).single;
    expect(back.id, exercise.id);
    expect(back.title, exercise.title);
    expect(back.steps, exercise.steps);
    expect(back.breaks, exercise.breaks);
    expect(back.changed, 42);
    expect(back.removed, isFalse);
  });
}
