/// Tests for the exercises a break suggests.

library;

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:timepod/models/custom_exercise.dart';
import 'package:timepod/models/exercise.dart';
import 'package:timepod/models/rave_break.dart';
import 'package:timepod/models/rave_exercise.dart';
import 'package:timepod/utils/pick_exercise.dart';

void main() {
  const own = CustomExercise(
    id: '1',
    title: 'Squats',
    steps: 'Ten of them.',
    breaks: {RaveBreak.rest},
    changed: 1,
  );
  final all = <Exercise>[...RaveExercise.values, own];

  test('every exercise suits a break and has its picture', () {
    for (final exercise in all) {
      if (exercise is RaveExercise) {
        expect(exercise.breaks, isNotEmpty, reason: exercise.name);
      }
      expect(File(exercise.asset).existsSync(), isTrue, reason: exercise.asset);
    }
  });

  test('a break gets only exercises that suit it', () {
    final random = Random(1);
    for (final rave in [RaveBreak.micro, RaveBreak.rest]) {
      for (var i = 0; i < 50; i++) {
        expect(pickExercise(all, random, rave: rave)!.breaks, contains(rave));
      }
    }
  });

  test('an exercise of the user\'s own comes up in its breaks', () {
    final random = Random(3);
    final rest = {
      for (var i = 0; i < 200; i++)
        pickExercise(all, random, rave: RaveBreak.rest),
    };
    final micro = {
      for (var i = 0; i < 200; i++)
        pickExercise(all, random, rave: RaveBreak.micro),
    };
    expect(rest, contains(own));
    expect(micro, isNot(contains(own)));
  });

  test('the same exercise never comes twice in a row', () {
    final random = Random(2);
    Exercise? last;
    for (var i = 0; i < 50; i++) {
      final next = pickExercise(all, random, rave: RaveBreak.micro, not: last);
      expect(next, isNot(last));
      last = next;
    }
  });

  test('the daily limit suggests no exercise, but any is shown without '
      'a break', () {
    expect(pickExercise(all, Random(), rave: RaveBreak.daily), isNull);
    expect(pickExercise(all, Random()), isNotNull);
  });
}
