import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';

/// {@template notification_target}
/// Tasks that a tap on a notification opens.
/// {@endtemplate}
enum NotificationTarget {
  /// Daily tasks.
  daily,

  /// Weekly tasks.
  weekly,

  /// Custom tasks.
  custom;

  /// The tasks of [cycle].
  static NotificationTarget ofCycle(TaskCycle cycle) => switch (cycle) {
    TaskCycle.daily => daily,
    TaskCycle.weekly => weekly,
  };
}
