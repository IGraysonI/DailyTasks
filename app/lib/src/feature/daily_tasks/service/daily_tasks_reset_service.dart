import 'dart:async';

import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_datasource.dart';
import 'package:meta/meta.dart';

/// Service responsible for resetting daily tasks at the start of a new day (00:00).
final class DailyTasksResetService {
  DailyTasksResetService({
    required DailyTasksDatasource dailyTasksDatasource,
    DateTime Function() now = DateTime.now,
  }) : _dailyTasksDatasource = dailyTasksDatasource,
       _now = now;

  final DailyTasksDatasource _dailyTasksDatasource;
  final DateTime Function() _now;
  Timer? _dailyResetTimer;

  /// Handles the daily tasks reset service based on settings
  Future<void> handleService({required bool shouldReset}) async {
    if (shouldReset) {
      await resetTasksIfNewDay();
      startDailyResetTimer();
    } else {
      stopDailyResetTimer();
    }
  }

  /// Reset tasks if the last reset happened before the start of the current day.
  Future<void> resetTasksIfNewDay() async {
    final lastResetDateTimestamp = await _dailyTasksDatasource.getLastResetDate();
    final today = _now();

    if (lastResetDateTimestamp == null ||
        _dayStart(DateTime.fromMillisecondsSinceEpoch(lastResetDateTimestamp)) != _dayStart(today)) {
      await _dailyTasksDatasource.resetDailyTasks();
      await _dailyTasksDatasource.setLastResetDate(today.millisecondsSinceEpoch);
    }
  }

  /// Force reset all tasks (for manual reset)
  Future<void> forceResetTasks() async {
    await _dailyTasksDatasource.resetDailyTasks();
    await _dailyTasksDatasource.setLastResetDate(_now().millisecondsSinceEpoch);
  }

  /// Time left until the next 00:00.
  @visibleForTesting
  Duration get delayUntilNextReset {
    final now = _now();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  /// Start a timer that resets tasks at the next 00:00.
  /// The timer is rescheduled after each run, so it stays at midnight across daylight saving changes.
  void startDailyResetTimer() {
    _dailyResetTimer?.cancel();
    _dailyResetTimer = Timer(delayUntilNextReset, () {
      resetTasksIfNewDay().ignore();
      startDailyResetTimer();
    });
  }

  /// Stop the daily reset timer
  void stopDailyResetTimer() {
    _dailyResetTimer?.cancel();
    _dailyResetTimer = null;
  }

  /// Dispose of resources
  void dispose() => stopDailyResetTimer();

  /// 00:00 of the day that contains [date].
  static DateTime _dayStart(DateTime date) => DateTime(date.year, date.month, date.day);
}
