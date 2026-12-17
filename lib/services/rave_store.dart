/// The time at the computer, and the breaks it calls for.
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

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:timepod/models/rave_break.dart';
import 'package:timepod/services/idle_time.dart';

/// Counts the time spent at the computer and calls each break as it comes
/// due, as Workrave does. A break counts as taken once the keyboard and
/// mouse have been left alone for its length, whether it was called or
/// not. Touching them during a called break pauses its count down, which
/// resumes once they are left alone again. Where the desktop's idle time cannot be told, all the time the app
/// is open counts as time at the computer, and a called break counts down
/// from when it was called.
///
/// 20261204 gjw Kept on this device only, like the other device choices:
/// the time at one computer is not the time at another.

class RaveStore extends ChangeNotifier {
  static const _key = 'timepod_rave';
  static const _tick = Duration(seconds: 1);

  // 20261204 gjw Idle for less than this is still at the computer, reading
  // or thinking between keystrokes.

  static const _activeWithin = Duration(seconds: 5);

  // 20261204 gjw Save the times every half minute, not every second.

  static const _saveEvery = 30;

  /// Where the idle time comes from, replaced by tests.

  Future<Duration?> Function() idle = idleTime;

  // 20261204 gjw Only a break come due calls this, not one taken early from
  // the Rave page, which needs no telling.

  /// Called as a break comes due, to sound the chime.

  VoidCallback? onDue;

  final _used = {for (final b in RaveBreak.values) b: Duration.zero};
  final _due = {for (final b in RaveBreak.values) b: b.every};
  final _every = {for (final b in RaveBreak.values) b: b.every};
  final _length = {for (final b in RaveBreak.values) b: b.length};
  var _enabled = true;
  var _day = '';
  RaveBreak? _current;
  DateTime? _called;

  // 20261217 gjw The rest banked so far in the break called, from the idle
  // spells ended by touching the keyboard or mouse.

  var _banked = Duration.zero;
  DateTime? _last;
  Duration? _idle;
  Timer? _ticker;
  var _busy = false;
  var _ticks = 0;

  /// Whether breaks are being counted and called.

  bool get enabled => _enabled;

  /// The break called and not yet taken, if any.

  RaveBreak? get current => _current;

  /// Whether the time at the computer comes from the keyboard and mouse,
  /// rather than from the app being open.

  bool get measuresIdle => _idle != null;

  /// The time at the computer between one [b] and the next.

  Duration every(RaveBreak b) => _every[b]!;

  /// How long [b] lasts, zero for the daily limit.

  Duration length(RaveBreak b) => _length[b]!;

  /// The time at the computer since [b] was last taken.

  Duration used(RaveBreak b) => _used[b]!;

  /// The time at the computer at which [b] is called.

  Duration due(RaveBreak b) => _due[b]!;

  /// The time at the computer left until [b] is called.

  Duration until(RaveBreak b) {
    final left = _due[b]! - _used[b]!;
    return left.isNegative ? Duration.zero : left;
  }

  /// How far the time at the computer has come towards [b], from 0 just
  /// taken to 1 once it is called.

  double progress(RaveBreak b) {
    final due = _due[b]!.inSeconds;
    return due == 0 ? 1 : (_used[b]!.inSeconds / due).clamp(0, 1);
  }

  /// The time left of the break called, as of [now].

  Duration remaining(DateTime now) {
    final b = _current;
    if (b == null) return Duration.zero;

    final left = length(b) - _rested(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// Read the saved times, the day they were counted on, and the times
  /// chosen under Settings.

  Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(_key);
    if (saved == null) return;

    final json = jsonDecode(saved) as Map<String, dynamic>;
    _enabled = json['enabled'] as bool? ?? true;
    _day = json['day'] as String? ?? '';
    for (final b in RaveBreak.values) {
      _every[b] = _choice(json['every'], b, b.everyChoices) ?? b.every;
      _length[b] = _choice(json['length'], b, b.lengthChoices) ?? b.length;
      _used[b] = Duration(seconds: json['used']?[b.name] as int? ?? 0);
      _due[b] = Duration(
        seconds: json['due']?[b.name] as int? ?? every(b).inSeconds,
      );
    }
    notifyListeners();
  }

  /// Start counting, once a second, for as long as the app runs.

  void start() {
    _ticker ??= Timer.periodic(_tick, (_) async {
      if (_busy) return;
      _busy = true;
      final idle = await this.idle();
      _busy = false;
      step(idle, DateTime.now());
    });
  }

  /// Count the time to [now], the keyboard and mouse having been left alone
  /// for [idle], or null when that cannot be told.

  @visibleForTesting
  void step(Duration? idle, DateTime now) {
    final since = _last == null ? Duration.zero : now.difference(_last!);
    _last = now;

    // 20261217 gjw Idle time falling means the keyboard or mouse was touched.
    // During a called break bank the idle spell that ended, so the count
    // down pauses rather than starting again.

    if (_current != null && idle != null && _idle != null && idle < _idle!) {
      _banked += _idle!;
    }
    _idle = idle;

    // 20261204 gjw A new day starts a new daily limit.

    final day = now.toIso8601String().substring(0, 10);
    if (day != _day) {
      _day = day;
      _reset(RaveBreak.daily);
    }

    final rested = _rested(now);
    for (final b in RaveBreak.values) {
      if (length(b) > Duration.zero && rested >= length(b)) _reset(b);
    }

    // 20261204 gjw Count no more than two ticks at once, so a computer left
    // asleep does not wake up having been worked at all night, and nothing
    // when the clock is set back.

    if (_enabled && _current == null && (idle ?? _tick) < _activeWithin) {
      final add = since.isNegative
          ? Duration.zero
          : since > _tick * 2
          ? _tick
          : since;
      for (final b in RaveBreak.values) {
        _used[b] = _used[b]! + add;
      }
      _call(now);
    }

    if (++_ticks % _saveEvery == 0) unawaited(_save());
    notifyListeners();
  }

  /// Call [b] now, before it is due.

  void take(RaveBreak b, DateTime now) {
    _current = b;
    _called = now;

    // 20261217 gjw Rest counts from the call, not from any idle before it.

    _banked = -(_idle ?? Duration.zero);
    notifyListeners();
  }

  /// Put the break called off for a little more time at the computer.

  void postpone() {
    final b = _current;
    if (b == null) return;

    final later = _used[b]! + b.postpone;
    if (later > _due[b]!) _due[b] = later;
    _dismiss();
  }

  /// Skip the break called, counting it as taken.

  void skip() {
    final b = _current;
    if (b == null) return;

    _reset(b);
    _dismiss();
  }

  /// Call [b] after [value] at the computer, starting its count afresh.

  void setEvery(RaveBreak b, Duration value) {
    _every[b] = value;
    _reset(b);
    _changed();
  }

  /// Make [b] last [value].

  void setLength(RaveBreak b, Duration value) {
    _length[b] = value;
    _changed();
  }

  /// Count and call breaks, or not, as [value] says, dropping any break
  /// called.

  void setEnabled(bool value) {
    _enabled = value;
    _dismiss();
  }

  // 20261204 gjw The most important break that is due, the daily limit
  // before a rest break before a micro-break.

  void _call(DateTime now) {
    for (final b in RaveBreak.values.reversed) {
      if (_used[b]! >= _due[b]!) {
        take(b, now);
        onDue?.call();
        return;
      }
    }
  }

  // 20261204 gjw The rest so far: the idle time where it can be told, else
  // the time since the break was called.
  //
  // 20261217 gjw During a called break the idle time adds to the rest
  // banked, so touching the keyboard or mouse pauses the count down.

  Duration _rested(DateTime now) {
    if (_current == null) return _idle ?? Duration.zero;
    if (_idle == null) {
      return _called == null ? Duration.zero : now.difference(_called!);
    }
    final rested = _banked + _idle!;
    return rested.isNegative ? Duration.zero : rested;
  }

  void _reset(RaveBreak b) {
    _used[b] = Duration.zero;
    _due[b] = every(b);
    if (_current == b) _current = null;
  }

  void _dismiss() {
    _current = null;
    _changed();
  }

  void _changed() {
    unawaited(_save());
    notifyListeners();
  }

  // 20261204 gjw A saved time is taken only if it is still one of the
  // [choices], so Settings always has it to show.

  static Duration? _choice(dynamic saved, RaveBreak b, List<Duration> choices) {
    final seconds = saved?[b.name] as int?;
    return choices.where((choice) => choice.inSeconds == seconds).firstOrNull;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'enabled': _enabled,
        'day': _day,
        'used': {for (final b in RaveBreak.values) b.name: used(b).inSeconds},
        'due': {for (final b in RaveBreak.values) b.name: due(b).inSeconds},
        'every': {for (final b in RaveBreak.values) b.name: every(b).inSeconds},
        'length': {
          for (final b in RaveBreak.values) b.name: length(b).inSeconds,
        },
      }),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

/// The app's one count of time at the computer.

final raveStore = RaveStore();
