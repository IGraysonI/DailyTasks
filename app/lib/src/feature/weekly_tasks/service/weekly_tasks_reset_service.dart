import 'dart:async';

import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:meta/meta.dart';

/// Service responsible for resetting weekly tasks at the start of a new week (Monday 00:00).
/// It reports every reset in [resets], because the tasks change without the task controller.
final class WeeklyTasksResetService {
  WeeklyTasksResetService({
    required WeeklyTasksRepository weeklyTasksRepository,
    DateTime Function() now = DateTime.now,
  }) : _weeklyTasksRepository = weeklyTasksRepository,
       _now = now;

  final WeeklyTasksRepository _weeklyTasksRepository;
  final DateTime Function() _now;
  final StreamController<void> _resets = StreamController<void>.broadcast();
  Timer? _weeklyResetTimer;

  /// Emits after every reset performed by this service.
  Stream<void> get resets => _resets.stream;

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
    final lastResetDateTimestamp = await _weeklyTasksRepository.getLastResetDate();
    final today = _now();

    if (lastResetDateTimestamp == null ||
        _weekStart(DateTime.fromMillisecondsSinceEpoch(lastResetDateTimestamp)) != _weekStart(today)) {
      await _weeklyTasksRepository.resetWeeklyTasks();
      await _weeklyTasksRepository.setLastResetDate(today.millisecondsSinceEpoch);
      if (!_resets.isClosed) _resets.add(null);
    }
  }

  /// Catch up after the application returns to the foreground: the timer may be late when the device
  /// slept. Does nothing while resets are turned off.
  Future<void> resume() async {
    if (_weeklyResetTimer == null) return;
    await resetTasksIfNewWeek();
    startWeeklyResetTimer();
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
  void dispose() {
    stopWeeklyResetTimer();
    _resets.close().ignore();
  }

  /// Monday 00:00 of the week that contains [date].
  static DateTime _weekStart(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - DateTime.monday));
}
