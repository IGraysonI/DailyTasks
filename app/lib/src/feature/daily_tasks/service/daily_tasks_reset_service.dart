import 'dart:async';

import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:meta/meta.dart';

/// Service responsible for resetting daily tasks at the start of a new day (00:00).
/// It reports every reset in [resets], because the tasks change without the task controller.
final class DailyTasksResetService {
  DailyTasksResetService({
    required DailyTasksRepository dailyTasksRepository,
    DateTime Function() now = DateTime.now,
  }) : _dailyTasksRepository = dailyTasksRepository,
       _now = now;

  final DailyTasksRepository _dailyTasksRepository;
  final DateTime Function() _now;
  final StreamController<void> _resets = StreamController<void>.broadcast();
  Timer? _dailyResetTimer;

  /// Emits after every reset performed by this service.
  Stream<void> get resets => _resets.stream;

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
    final lastResetDateTimestamp = await _dailyTasksRepository.getLastResetDate();
    final today = _now();

    if (lastResetDateTimestamp == null ||
        _dayStart(DateTime.fromMillisecondsSinceEpoch(lastResetDateTimestamp)) != _dayStart(today)) {
      await _dailyTasksRepository.resetDailyTasks();
      await _dailyTasksRepository.setLastResetDate(today.millisecondsSinceEpoch);
      if (!_resets.isClosed) _resets.add(null);
    }
  }

  /// Catch up after the application returns to the foreground: the timer may be late when the device
  /// slept. Does nothing while resets are turned off.
  Future<void> resume() async {
    if (_dailyResetTimer == null) return;
    await resetTasksIfNewDay();
    startDailyResetTimer();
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
  void dispose() {
    stopDailyResetTimer();
    _resets.close().ignore();
  }

  /// 00:00 of the day that contains [date].
  static DateTime _dayStart(DateTime date) => DateTime(date.year, date.month, date.day);
}
