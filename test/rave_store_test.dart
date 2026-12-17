/// Tests for the count of time at the computer and the breaks it calls.

library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/services/rave_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final start = DateTime(2026, 12, 4, 9);

  // Work for [seconds], a step a second, idle for [idle] each step, or not
  // known when null.

  DateTime work(RaveStore store, DateTime from, int seconds, {Duration? idle}) {
    var now = from;
    for (var i = 0; i < seconds; i++) {
      now = now.add(const Duration(seconds: 1));
      store.step(idle, now);
    }
    return now;
  }

  test('a micro-break is called after three minutes at work', () {
    var chimes = 0;
    final store = RaveStore()
      ..onDue = (() => chimes++)
      ..step(Duration.zero, start);

    final now = work(store, start, 179, idle: Duration.zero);
    expect(store.current, isNull);
    expect(store.until(RaveBreak.micro), const Duration(seconds: 1));

    work(store, now, 1, idle: Duration.zero);
    expect(store.current, RaveBreak.micro);
    expect(chimes, 1);

    // Taken early from the page, a break does not chime.

    store
      ..skip()
      ..take(RaveBreak.rest, now);
    expect(chimes, 1);
  });

  test('progress fills towards each break, the daily limit slowest', () {
    final store = RaveStore()..step(Duration.zero, start);
    expect(store.progress(RaveBreak.micro), 0);

    work(store, start, 90, idle: Duration.zero);
    expect(store.progress(RaveBreak.micro), closeTo(0.5, 0.01));
    expect(store.progress(RaveBreak.rest), closeTo(90 / 2700, 0.01));
    expect(
      store.progress(RaveBreak.daily),
      lessThan(store.progress(RaveBreak.rest)),
    );
  });

  test('leaving the keyboard alone takes the break', () {
    final store = RaveStore()..step(Duration.zero, start);
    var now = work(store, start, 180, idle: Duration.zero);
    expect(store.current, RaveBreak.micro);

    store.step(const Duration(seconds: 10), now);
    expect(store.remaining(now), const Duration(seconds: 20));

    now = now.add(const Duration(seconds: 20));
    store.step(const Duration(seconds: 30), now);
    expect(store.current, isNull);
    expect(store.used(RaveBreak.micro), Duration.zero);
    expect(store.used(RaveBreak.rest), const Duration(seconds: 180));
  });

  test('touching the keyboard pauses a called break', () {
    final store = RaveStore()..step(Duration.zero, start);
    var now = work(store, start, 180, idle: Duration.zero);
    expect(store.current, RaveBreak.micro);

    now = now.add(const Duration(seconds: 10));
    store.step(const Duration(seconds: 10), now);
    expect(store.remaining(now), const Duration(seconds: 20));

    // Busy for a while: the count down holds at 20 seconds.

    now = work(store, now, 15, idle: Duration.zero);
    expect(store.remaining(now), const Duration(seconds: 20));

    // Left alone again, it resumes and finishes.

    now = now.add(const Duration(seconds: 15));
    store.step(const Duration(seconds: 15), now);
    expect(store.remaining(now), const Duration(seconds: 5));

    store.step(
      const Duration(seconds: 20),
      now.add(const Duration(seconds: 5)),
    );
    expect(store.current, isNull);
    expect(store.used(RaveBreak.micro), Duration.zero);
  });

  test('idle time counts as a break taken without being called', () {
    final store = RaveStore()..step(Duration.zero, start);
    final now = work(store, start, 100, idle: Duration.zero);

    store.step(
      const Duration(seconds: 30),
      now.add(const Duration(seconds: 30)),
    );
    expect(store.used(RaveBreak.micro), Duration.zero);
    expect(store.used(RaveBreak.daily), const Duration(seconds: 100));
  });

  test('postpone gives more time and skip resets the break', () {
    final store = RaveStore()..step(Duration.zero, start);
    var now = work(store, start, 180, idle: Duration.zero);

    store.postpone();
    expect(store.current, isNull);
    expect(store.until(RaveBreak.micro), RaveBreak.micro.postpone);

    now = work(store, now, 150, idle: Duration.zero);
    expect(store.current, RaveBreak.micro);

    store.skip();
    expect(store.current, isNull);
    expect(store.until(RaveBreak.micro), RaveBreak.micro.every);
  });

  test('without idle time a called break counts down from the call', () {
    final store = RaveStore()..step(null, start);
    var now = work(store, start, 180);
    expect(store.current, RaveBreak.micro);

    now = work(store, now, 29);
    expect(store.current, RaveBreak.micro);
    expect(store.used(RaveBreak.rest), const Duration(seconds: 180));

    work(store, now, 1);
    expect(store.current, isNull);
  });

  test('nothing is counted while a break is called', () {
    final store = RaveStore()..step(Duration.zero, start);
    store.take(RaveBreak.rest, start);
    expect(store.current, RaveBreak.rest);

    work(store, start, 5, idle: Duration.zero);
    expect(store.used(RaveBreak.micro), Duration.zero);
  });

  test('turned off, nothing is counted or called', () {
    final store = RaveStore()..step(Duration.zero, start);
    store.setEnabled(false);

    work(store, start, 300, idle: Duration.zero);
    expect(store.current, isNull);
    expect(store.used(RaveBreak.micro), Duration.zero);
  });

  test('a new day starts a new daily limit', () async {
    final store = RaveStore()..step(Duration.zero, start);
    work(store, start, 60, idle: Duration.zero);
    expect(store.used(RaveBreak.daily), const Duration(minutes: 1));

    // Overnight counts as just the one tick.

    store.step(Duration.zero, DateTime(2026, 12, 5, 9));
    expect(store.used(RaveBreak.daily), const Duration(seconds: 1));
    expect(store.used(RaveBreak.rest), const Duration(seconds: 61));
  });

  test('times chosen under Settings are used, saved and read back', () async {
    final store = RaveStore()..step(Duration.zero, start);
    work(store, start, 60, idle: Duration.zero);

    store.setEvery(RaveBreak.micro, const Duration(minutes: 10));
    store.setLength(RaveBreak.micro, const Duration(seconds: 10));
    expect(store.used(RaveBreak.micro), Duration.zero);
    expect(store.until(RaveBreak.micro), const Duration(minutes: 10));

    // Ten seconds idle now takes the micro-break.

    store.step(
      const Duration(seconds: 10),
      start.add(const Duration(minutes: 2)),
    );
    expect(store.used(RaveBreak.micro), Duration.zero);
    await Future<void>.delayed(Duration.zero);

    final copy = RaveStore();
    await copy.load();
    expect(copy.every(RaveBreak.micro), const Duration(minutes: 10));
    expect(copy.length(RaveBreak.micro), const Duration(seconds: 10));
    expect(copy.every(RaveBreak.rest), RaveBreak.rest.every);
  });

  test('a saved time no longer offered falls back to the default', () async {
    SharedPreferences.setMockInitialValues({
      'timepod_rave': '{"every": {"micro": 7}, "length": {"rest": 1}}',
    });

    final store = RaveStore();
    await store.load();
    expect(store.every(RaveBreak.micro), RaveBreak.micro.every);
    expect(store.length(RaveBreak.rest), RaveBreak.rest.length);
  });

  test('the times are saved and read back', () async {
    final store = RaveStore()..step(Duration.zero, start);
    work(store, start, 60, idle: Duration.zero);
    store.setEnabled(false);
    await Future<void>.delayed(Duration.zero);

    final copy = RaveStore();
    await copy.load();
    expect(copy.enabled, isFalse);
    expect(copy.used(RaveBreak.rest), const Duration(minutes: 1));
  });
}
