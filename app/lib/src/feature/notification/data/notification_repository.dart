import 'package:daily_tasks/src/feature/notification/data/notification_platform_datasource.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_settings_datasource.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_target.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/task_notification.dart';

/// {@template notification_repository}
/// [NotificationRepository] for stored notification settings, the notification permission and showing notifications.
/// {@endtemplate}
abstract interface class NotificationRepository {
  /// Whether the platform notifications could be set up; when not, showing and scheduling do nothing.
  bool get isAvailable;

  /// Whether the platform drops scheduled notifications until the application has shown one directly.
  bool get requiresFirstNotification;

  /// Tasks to open after taps on scheduled notifications while the application runs.
  Stream<NotificationTarget> get taps;

  /// Tasks to open when a tap on a scheduled notification launched the application.
  Future<NotificationTarget?> getLaunchTarget();

  /// Load the stored [NotificationSettings], `null` when nothing is stored.
  Future<NotificationSettings?> getNotificationSettings();

  /// Store the non-null fields of [notificationSettings].
  Future<void> setNotificationSettings(NotificationSettings notificationSettings);

  /// Whether the platform allows the application to show notifications.
  Future<bool> areNotificationsEnabled();

  /// Ask the user for the notification permission and return whether it was granted.
  Future<bool> requestNotificationsPermission();

  /// Show a notification on [channel].
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel});

  /// Show [notification] every day at [hour]:[minute] local time, replacing its previous schedule.
  /// The first occurrence is not earlier than [notBefore] when it is given.
  Future<void> scheduleDaily(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int hour,
    required int minute,
    DateTime? notBefore,
  });

  /// Show [notification] every week on [weekday] at [hour]:[minute] local time, replacing its previous schedule.
  /// The first occurrence is not earlier than [notBefore] when it is given.
  Future<void> scheduleWeekly(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
    DateTime? notBefore,
  });

  /// Cancel every scheduled occurrence of [notification].
  Future<void> cancelScheduled(ScheduledNotification notification);

  /// Schedule [notifications] about custom tasks, replacing the previous ones; those whose time has passed are not
  /// shown again. An empty list cancels all of them.
  Future<void> scheduleTaskNotifications(List<TaskNotification> notifications);
}

/// {@macro notification_repository}
final class NotificationRepositoryImpl implements NotificationRepository {
  /// {@macro notification_repository}
  const NotificationRepositoryImpl(this._settingsDatasource, this._platformDatasource);

  final NotificationSettingsDatasource _settingsDatasource;
  final NotificationPlatformDatasource _platformDatasource;

  @override
  bool get isAvailable => _platformDatasource.isAvailable;

  @override
  bool get requiresFirstNotification => _platformDatasource.requiresFirstNotification;

  @override
  Stream<NotificationTarget> get taps => _platformDatasource.taps;

  @override
  Future<NotificationTarget?> getLaunchTarget() => _platformDatasource.getLaunchTarget();

  @override
  Future<NotificationSettings?> getNotificationSettings() => _settingsDatasource.getNotificationSettings();

  @override
  Future<void> setNotificationSettings(NotificationSettings notificationSettings) =>
      _settingsDatasource.setNotificationSettings(notificationSettings);

  @override
  Future<bool> areNotificationsEnabled() => _platformDatasource.areNotificationsEnabled();

  @override
  Future<bool> requestNotificationsPermission() => _platformDatasource.requestNotificationsPermission();

  @override
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel}) =>
      _platformDatasource.showNotification(title: title, body: body, channel: channel);

  @override
  Future<void> scheduleDaily(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int hour,
    required int minute,
    DateTime? notBefore,
  }) => _platformDatasource.scheduleDaily(
    notification,
    title: title,
    body: body,
    hour: hour,
    minute: minute,
    notBefore: notBefore,
  );

  @override
  Future<void> scheduleWeekly(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
    DateTime? notBefore,
  }) => _platformDatasource.scheduleWeekly(
    notification,
    title: title,
    body: body,
    weekday: weekday,
    hour: hour,
    minute: minute,
    notBefore: notBefore,
  );

  @override
  Future<void> cancelScheduled(ScheduledNotification notification) => _platformDatasource.cancelScheduled(notification);

  @override
  Future<void> scheduleTaskNotifications(List<TaskNotification> notifications) =>
      _platformDatasource.scheduleTaskNotifications(notifications);
}
