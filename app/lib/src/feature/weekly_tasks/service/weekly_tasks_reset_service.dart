import 'dart:async';

import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_datasource.dart';
import 'package:meta/meta.dart';

/// Service responsible for resetting weekly tasks at the start of a new week (Monday 00:00).
final class WeeklyTasksResetService {
  WeeklyTasksResetService({
    required WeeklyTasksDatasource weeklyTasksDatasource,
    DateTime Function() now = DateTime.now,
  }) : _weeklyTasksDatasource = weeklyTasksDatasource,
       _now = now;

  final WeeklyTasksDatasource _weeklyTasksDatasource;
  final DateTime Function() _now;
  Timer? _weeklyResetTimer;

  /// Handles the weekly tasks reset service based on settings
  Future<void> handleService({required bool shouldReset}) async {
    if (shouldReset) {
      await resetTasksIfNewWeek();
      startWeeklyResetTimer();
    } else {
      stopWeeklyResetTimer();
    }
  }

  /// Reset tasks if the last reset happened before the start of the current week.
  Future<void> resetTasksIfNewWeek() async {
    final lastResetDateTimestamp = await _weeklyTasksDatasource.getLastResetDate();
    final today = _now();

    if (lastResetDateTimestamp == null ||
        _weekStart(DateTime.fromMillisecondsSinceEpoch(lastResetDateTimestamp)) != _weekStart(today)) {
      await _weeklyTasksDatasource.resetWeeklyTasks();
      await _weeklyTasksDatasource.setLastResetDate(today.millisecondsSinceEpoch);
    }
  }

  /// Force reset all tasks (for manual reset)
  Future<void> forceResetTasks() async {
    await _weeklyTasksDatasource.resetWeeklyTasks();
    await _weeklyTasksDatasource.setLastResetDate(_now().millisecondsSinceEpoch);
  }

  /// Time left until the next Monday 00:00.
  @visibleForTesting
  Duration get delayUntilNextReset {
    final now = _now();
    final weekStart = _weekStart(now);
    return DateTime(weekStart.year, weekStart.month, weekStart.day + 7).difference(now);
  }

  /// Start a timer that resets tasks at the next Monday 00:00.
  /// The timer is rescheduled after each run, so it stays at midnight across daylight saving changes.
  void startWeeklyResetTimer() {
    _weeklyResetTimer?.cancel();
    _weeklyResetTimer = Timer(delayUntilNextReset, () {
      resetTasksIfNewWeek().ignore();
      startWeeklyResetTimer();
    });
  }

  /// Stop the weekly reset timer
  void stopWeeklyResetTimer() {
    _weeklyResetTimer?.cancel();
    _weeklyResetTimer = null;
  }

  /// Dispose of resources
  void dispose() => stopWeeklyResetTimer();

  /// Monday 00:00 of the week that contains [date].
  static DateTime _weekStart(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - DateTime.monday));
}
