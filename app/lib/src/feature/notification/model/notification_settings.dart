// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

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
    this.requestInitialPermissions,
  });

  /// The default notification settings.
  static const defaultSettings = NotificationSettings(
    enableDailyTasksNotifications: true,
    enableWeeklyTasksNotifications: true,
    enableDailyReminder: true,
    enableWeeklyReminder: true,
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

  /// Request initial notification permissions.
  final bool? requestInitialPermissions;

  /// Copy the [NotificationSettings] with new values.
  NotificationSettings copyWith({
    bool? enableDailyTasksNotifications,
    bool? enableWeeklyTasksNotifications,
    bool? enableDailyReminder,
    bool? enableWeeklyReminder,
    bool? requestInitialPermissions,
  }) => NotificationSettings(
    enableDailyTasksNotifications: enableDailyTasksNotifications ?? this.enableDailyTasksNotifications,
    enableWeeklyTasksNotifications: enableWeeklyTasksNotifications ?? this.enableWeeklyTasksNotifications,
    enableDailyReminder: enableDailyReminder ?? this.enableDailyReminder,
    enableWeeklyReminder: enableWeeklyReminder ?? this.enableWeeklyReminder,
    requestInitialPermissions: requestInitialPermissions ?? this.requestInitialPermissions,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationSettings &&
        other.enableDailyTasksNotifications == enableDailyTasksNotifications &&
        other.enableWeeklyTasksNotifications == enableWeeklyTasksNotifications &&
        other.enableDailyReminder == enableDailyReminder &&
        other.enableWeeklyReminder == enableWeeklyReminder &&
        other.requestInitialPermissions == requestInitialPermissions;
  }

  @override
  int get hashCode => Object.hash(
    enableDailyTasksNotifications,
    enableWeeklyTasksNotifications,
    enableDailyReminder,
    enableWeeklyReminder,
    requestInitialPermissions,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty<bool>('enableDailyTasksNotifications', enableDailyTasksNotifications))
      ..add(DiagnosticsProperty<bool>('enableWeeklyTasksNotifications', enableWeeklyTasksNotifications))
      ..add(DiagnosticsProperty<bool>('enableDailyReminder', enableDailyReminder))
      ..add(DiagnosticsProperty<bool>('enableWeeklyReminder', enableWeeklyReminder))
      ..add(DiagnosticsProperty<bool>('requestInitialPermissions', requestInitialPermissions));
    super.debugFillProperties(properties);
  }
}
