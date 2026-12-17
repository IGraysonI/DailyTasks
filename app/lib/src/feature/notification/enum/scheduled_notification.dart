import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';

/// {@template scheduled_notification}
/// Notifications scheduled in the operating system ahead of time.
///
/// [id] is the stable notification id, so a notification can be rescheduled and cancelled.
/// {@endtemplate}
enum ScheduledNotification {
  /// Start of a new day.
  dayStart(id: 1, channel: NotificationChannel.dailyTasks),

  /// Start of a new week.
  weekStart(id: 2, channel: NotificationChannel.weeklyTasks),

  /// Reminder about incomplete daily tasks.
  dailyReminder(id: 3, channel: NotificationChannel.dailyTasks),

  /// Reminder about incomplete weekly tasks.
  weeklyReminder(id: 4, channel: NotificationChannel.weeklyTasks);

  /// {@macro scheduled_notification}
  const ScheduledNotification({required this.id, required this.channel});

  /// Stable notification id.
  final int id;

  /// Channel the notification is shown on.
  final NotificationChannel channel;
}
