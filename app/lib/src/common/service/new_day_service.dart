import 'dart:async';

import 'package:daily_tasks/src/common/extensions/cycle_start_extension.dart';
import 'package:meta/meta.dart';

/// {@template new_day_service}
/// Reports every new day in [newDays] while the application runs. A new week starts with a new day too.
/// It changes no data: whether a task is completed depends on the day for which the tasks are loaded.
/// {@endtemplate}
final class NewDayService {
  /// {@macro new_day_service}
  NewDayService({DateTime Function() now = DateTime.now}) : _now = now, _day = now().startOfDay {
    _startTimer();
  }

  final DateTime Function() _now;
  final StreamController<void> _newDays = StreamController<void>.broadcast();
  DateTime _day;
  Timer? _timer;

  /// Emits when a new day has started.
  Stream<void> get newDays => _newDays.stream;

  /// Time left until the next 00:00.
  @visibleForTesting
  Duration get delayUntilNextDay {
    final now = _now();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  /// Report a new day if one has started since the last check. Also called when the application returns to the
  /// foreground, because the timer may be late after the device slept.
  void check() {
    _startTimer();
    final today = _now().startOfDay;
    if (today == _day) return;
    _day = today;
    _newDays.add(null);
  }

  /// Dispose of resources
  void dispose() {
    _timer?.cancel();
    _newDays.close().ignore();
  }

  /// The timer is started again after each run, so it stays at midnight across daylight saving changes.
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(delayUntilNextDay, check);
  }
}
