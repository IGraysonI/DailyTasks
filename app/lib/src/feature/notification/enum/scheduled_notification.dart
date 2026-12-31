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
  weeklyReminder(id: 4, channel: NotificationChannel.weeklyTasks, cycle: TaskCycle.weekly),

  /// Second reminder about incomplete daily tasks.
  dailyReminder2(id: 5, channel: NotificationChannel.dailyTasks, cycle: TaskCycle.daily),

  /// Third reminder about incomplete daily tasks.
  dailyReminder3(id: 6, channel: NotificationChannel.dailyTasks, cycle: TaskCycle.daily),

  /// Second reminder about incomplete weekly tasks.
  weeklyReminder2(id: 7, channel: NotificationChannel.weeklyTasks, cycle: TaskCycle.weekly),

  /// Third reminder about incomplete weekly tasks.
  weeklyReminder3(id: 8, channel: NotificationChannel.weeklyTasks, cycle: TaskCycle.weekly);

  /// {@macro scheduled_notification}
  const ScheduledNotification({required this.id, required this.channel, required this.cycle});

  /// Reminders of [cycle], one for each reminder time; their number limits the reminder times.
  static List<ScheduledNotification> remindersOf(TaskCycle cycle) => switch (cycle) {
    TaskCycle.daily => const [dailyReminder, dailyReminder2, dailyReminder3],
    TaskCycle.weekly => const [weeklyReminder, weeklyReminder2, weeklyReminder3],
  };

  /// Stable notification id.
  final int id;

  /// Channel the notification is shown on.
  final NotificationChannel channel;

  /// Cycle the notification is about; a tap opens its tasks.
  final TaskCycle cycle;
}
