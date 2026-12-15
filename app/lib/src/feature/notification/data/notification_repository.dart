import 'package:daily_tasks/src/feature/notification/data/notification_platform_datasource.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_settings_datasource.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';

/// {@template notification_repository}
/// [NotificationRepository] for stored notification settings, the notification permission and showing notifications.
/// {@endtemplate}
abstract interface class NotificationRepository {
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
}

/// {@macro notification_repository}
final class NotificationRepositoryImpl implements NotificationRepository {
  /// {@macro notification_repository}
  const NotificationRepositoryImpl(this._settingsDatasource, this._platformDatasource);

  final NotificationSettingsDatasource _settingsDatasource;
  final NotificationPlatformDatasource _platformDatasource;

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
}
