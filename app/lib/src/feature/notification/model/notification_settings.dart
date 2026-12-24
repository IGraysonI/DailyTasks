// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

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
    this.dayStartTime,
    this.weekStartTime,
    this.dailyReminderTime,
    this.weeklyReminderTime,
    this.requestInitialPermissions,
    this.isFirstNotificationShown,
  });

  /// Default time of the start of day notification.
  static const defaultDayStartTime = NotificationTime(9);

  /// Default time of the start of week notification.
  static const defaultWeekStartTime = NotificationTime(9);

  /// Default time of the reminder about incomplete daily tasks.
  static const defaultDailyReminderTime = NotificationTime(20);

  /// Default time of the reminder about incomplete weekly tasks.
  static const defaultWeeklyReminderTime = NotificationTime(18);

  /// The default notification settings.
  static const defaultSettings = NotificationSettings(
    enableDailyTasksNotifications: true,
    enableWeeklyTasksNotifications: true,
    enableDailyReminder: true,
    enableWeeklyReminder: true,
    dayStartTime: defaultDayStartTime,
    weekStartTime: defaultWeekStartTime,
    dailyReminderTime: defaultDailyReminderTime,
    weeklyReminderTime: defaultWeeklyReminderTime,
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

  /// Time of the start of day notification.
  final NotificationTime? dayStartTime;

  /// Time of the start of week notification, on Monday.
  final NotificationTime? weekStartTime;

  /// Time of the reminder about incomplete daily tasks.
  final NotificationTime? dailyReminderTime;

  /// Time of the reminder about incomplete weekly tasks, on Sunday.
  final NotificationTime? weeklyReminderTime;

  /// Request initial notification permissions.
  final bool? requestInitialPermissions;

  /// Whether the notification a platform needs before scheduled ones was shown (see
  /// `NotificationPlatformDatasource.requiresFirstNotification`).
  final bool? isFirstNotificationShown;

  /// Copy the [NotificationSettings] with new values.
  NotificationSettings copyWith({
    bool? enableDailyTasksNotifications,
    bool? enableWeeklyTasksNotifications,
    bool? enableDailyReminder,
    bool? enableWeeklyReminder,
    NotificationTime? dayStartTime,
    NotificationTime? weekStartTime,
    NotificationTime? dailyReminderTime,
    NotificationTime? weeklyReminderTime,
    bool? requestInitialPermissions,
    bool? isFirstNotificationShown,
  }) => NotificationSettings(
    enableDailyTasksNotifications: enableDailyTasksNotifications ?? this.enableDailyTasksNotifications,
    enableWeeklyTasksNotifications: enableWeeklyTasksNotifications ?? this.enableWeeklyTasksNotifications,
    enableDailyReminder: enableDailyReminder ?? this.enableDailyReminder,
    enableWeeklyReminder: enableWeeklyReminder ?? this.enableWeeklyReminder,
    dayStartTime: dayStartTime ?? this.dayStartTime,
    weekStartTime: weekStartTime ?? this.weekStartTime,
    dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
    weeklyReminderTime: weeklyReminderTime ?? this.weeklyReminderTime,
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
        other.dayStartTime == dayStartTime &&
        other.weekStartTime == weekStartTime &&
        other.dailyReminderTime == dailyReminderTime &&
        other.weeklyReminderTime == weeklyReminderTime &&
        other.requestInitialPermissions == requestInitialPermissions &&
        other.isFirstNotificationShown == isFirstNotificationShown;
  }

  @override
  int get hashCode => Object.hash(
    enableDailyTasksNotifications,
    enableWeeklyTasksNotifications,
    enableDailyReminder,
    enableWeeklyReminder,
    dayStartTime,
    weekStartTime,
    dailyReminderTime,
    weeklyReminderTime,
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
      ..add(DiagnosticsProperty<NotificationTime>('dayStartTime', dayStartTime))
      ..add(DiagnosticsProperty<NotificationTime>('weekStartTime', weekStartTime))
      ..add(DiagnosticsProperty<NotificationTime>('dailyReminderTime', dailyReminderTime))
      ..add(DiagnosticsProperty<NotificationTime>('weeklyReminderTime', weeklyReminderTime))
      ..add(DiagnosticsProperty<bool>('requestInitialPermissions', requestInitialPermissions))
      ..add(DiagnosticsProperty<bool>('isFirstNotificationShown', isFirstNotificationShown));
    super.debugFillProperties(properties);
  }
}
