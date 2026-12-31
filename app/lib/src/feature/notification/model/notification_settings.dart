// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:flutter/foundation.dart';

/// {@template notification_settings}
/// Notification settings stored on the device.
/// {@endtemplate}
class NotificationSettings with Diagnosticable {
  /// {@macro notification_settings}
  const NotificationSettings({
    this.enableDailyTasksNotifications,
    this.enableWeeklyTasksNotifications,
    this.enableDailyReminder,
    this.enableWeeklyReminder,
    this.enableCustomTaskReminders,
    this.dayStartTime,
    this.weekStartTime,
    this.dailyReminderTimes,
    this.weeklyReminderTimes,
    this.requestInitialPermissions,
    this.isFirstNotificationShown,
  });

  /// Default time of the start of day notification.
  static const defaultDayStartTime = NotificationTime(9);

  /// Default time of the start of week notification.
  static const defaultWeekStartTime = NotificationTime(9);

  /// Default times of the reminder about incomplete daily tasks.
  static const defaultDailyReminderTimes = [NotificationTime(20)];

  /// Default times of the reminder about incomplete weekly tasks.
  static const defaultWeeklyReminderTimes = [NotificationTime(18)];

  /// The default notification settings.
  static const defaultSettings = NotificationSettings(
    enableDailyTasksNotifications: true,
    enableWeeklyTasksNotifications: true,
    enableDailyReminder: true,
    enableWeeklyReminder: true,
    enableCustomTaskReminders: true,
    dayStartTime: defaultDayStartTime,
    weekStartTime: defaultWeekStartTime,
    dailyReminderTimes: defaultDailyReminderTimes,
    weeklyReminderTimes: defaultWeeklyReminderTimes,
    requestInitialPermissions: true,
  );

  /// Enable the start of day notification.
  final bool? enableDailyTasksNotifications;

  /// Enable the start of week notification.
  final bool? enableWeeklyTasksNotifications;

  /// Enable the reminder about incomplete daily tasks.
  final bool? enableDailyReminder;

  /// Enable the reminder about incomplete weekly tasks.
  final bool? enableWeeklyReminder;

  /// Enable the reminders about custom tasks and the end dates of their categories.
  final bool? enableCustomTaskReminders;

  /// Time of the start of day notification.
  final NotificationTime? dayStartTime;

  /// Time of the start of week notification, on Monday.
  final NotificationTime? weekStartTime;

  /// Times of the reminder about incomplete daily tasks, in ascending order.
  final List<NotificationTime>? dailyReminderTimes;

  /// Times of the reminder about incomplete weekly tasks on Sunday, in ascending order.
  final List<NotificationTime>? weeklyReminderTimes;

  /// Request initial notification permissions.
  final bool? requestInitialPermissions;

  /// Whether the notification a platform needs before scheduled ones was shown (see
  /// `NotificationPlatformDatasource.requiresFirstNotification`).
  final bool? isFirstNotificationShown;

  /// Reminder times of [cycle]; the default ones when none are stored.
  List<NotificationTime> reminderTimesOf(TaskCycle cycle) => switch (cycle) {
    TaskCycle.daily => dailyReminderTimes ?? defaultDailyReminderTimes,
    TaskCycle.weekly => weeklyReminderTimes ?? defaultWeeklyReminderTimes,
  };

  /// Copy the [NotificationSettings] with new values.
  NotificationSettings copyWith({
    bool? enableDailyTasksNotifications,
    bool? enableWeeklyTasksNotifications,
    bool? enableDailyReminder,
    bool? enableWeeklyReminder,
    bool? enableCustomTaskReminders,
    NotificationTime? dayStartTime,
    NotificationTime? weekStartTime,
    List<NotificationTime>? dailyReminderTimes,
    List<NotificationTime>? weeklyReminderTimes,
    bool? requestInitialPermissions,
    bool? isFirstNotificationShown,
  }) => NotificationSettings(
    enableDailyTasksNotifications: enableDailyTasksNotifications ?? this.enableDailyTasksNotifications,
    enableWeeklyTasksNotifications: enableWeeklyTasksNotifications ?? this.enableWeeklyTasksNotifications,
    enableDailyReminder: enableDailyReminder ?? this.enableDailyReminder,
    enableWeeklyReminder: enableWeeklyReminder ?? this.enableWeeklyReminder,
    enableCustomTaskReminders: enableCustomTaskReminders ?? this.enableCustomTaskReminders,
    dayStartTime: dayStartTime ?? this.dayStartTime,
    weekStartTime: weekStartTime ?? this.weekStartTime,
    dailyReminderTimes: dailyReminderTimes ?? this.dailyReminderTimes,
    weeklyReminderTimes: weeklyReminderTimes ?? this.weeklyReminderTimes,
    requestInitialPermissions: requestInitialPermissions ?? this.requestInitialPermissions,
    isFirstNotificationShown: isFirstNotificationShown ?? this.isFirstNotificationShown,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationSettings &&
        other.enableDailyTasksNotifications == enableDailyTasksNotifications &&
        other.enableWeeklyTasksNotifications == enableWeeklyTasksNotifications &&
        other.enableDailyReminder == enableDailyReminder &&
        other.enableWeeklyReminder == enableWeeklyReminder &&
        other.enableCustomTaskReminders == enableCustomTaskReminders &&
        other.dayStartTime == dayStartTime &&
        other.weekStartTime == weekStartTime &&
        listEquals(other.dailyReminderTimes, dailyReminderTimes) &&
        listEquals(other.weeklyReminderTimes, weeklyReminderTimes) &&
        other.requestInitialPermissions == requestInitialPermissions &&
        other.isFirstNotificationShown == isFirstNotificationShown;
  }

  @override
  int get hashCode => Object.hash(
    enableDailyTasksNotifications,
    enableWeeklyTasksNotifications,
    enableDailyReminder,
    enableWeeklyReminder,
    enableCustomTaskReminders,
    dayStartTime,
    weekStartTime,
    Object.hashAll(dailyReminderTimes ?? const []),
    Object.hashAll(weeklyReminderTimes ?? const []),
    requestInitialPermissions,
    isFirstNotificationShown,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty<bool>('enableDailyTasksNotifications', enableDailyTasksNotifications))
      ..add(DiagnosticsProperty<bool>('enableWeeklyTasksNotifications', enableWeeklyTasksNotifications))
      ..add(DiagnosticsProperty<bool>('enableDailyReminder', enableDailyReminder))
      ..add(DiagnosticsProperty<bool>('enableWeeklyReminder', enableWeeklyReminder))
      ..add(DiagnosticsProperty<bool>('enableCustomTaskReminders', enableCustomTaskReminders))
      ..add(DiagnosticsProperty<NotificationTime>('dayStartTime', dayStartTime))
      ..add(DiagnosticsProperty<NotificationTime>('weekStartTime', weekStartTime))
      ..add(IterableProperty<NotificationTime>('dailyReminderTimes', dailyReminderTimes))
      ..add(IterableProperty<NotificationTime>('weeklyReminderTimes', weeklyReminderTimes))
      ..add(DiagnosticsProperty<bool>('requestInitialPermissions', requestInitialPermissions))
      ..add(DiagnosticsProperty<bool>('isFirstNotificationShown', isFirstNotificationShown));
    super.debugFillProperties(properties);
  }
}
