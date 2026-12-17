import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';

/// {@template scheduled_notification}
/// Notifications scheduled in the operating system ahead of time.
///
/// [id] is the stable notification id, so a notification can be rescheduled and cancelled.
/// {@endtemplate}
enum ScheduledNotification {
  /// Start of a new day.
  dayStart(id: 1, channel: NotificationChannel.dailyTasks, cycle: TaskCycle.daily),

  /// Start of a new week.
  weekStart(id: 2, channel: NotificationChannel.weeklyTasks, cycle: TaskCycle.weekly),

  /// Reminder about incomplete daily tasks.
  dailyReminder(id: 3, channel: NotificationChannel.dailyTasks, cycle: TaskCycle.daily),

  /// Reminder about incomplete weekly tasks.
  weeklyReminder(id: 4, channel: NotificationChannel.weeklyTasks, cycle: TaskCycle.weekly);

  /// {@macro scheduled_notification}
  const ScheduledNotification({required this.id, required this.channel, required this.cycle});

  /// Stable notification id.
  final int id;

  /// Channel the notification is shown on.
  final NotificationChannel channel;

  /// Cycle the notification is about; a tap opens its tasks.
  final TaskCycle cycle;
}
