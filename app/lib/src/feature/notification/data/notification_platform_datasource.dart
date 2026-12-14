import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uuid/uuid.dart';

/// {@template notification_platform_datasource}
/// [NotificationPlatformDatasource] checks and requests the notification permission and shows notifications
/// through the platform.
/// {@endtemplate}
abstract interface class NotificationPlatformDatasource {
  /// Whether the platform allows the application to show notifications.
  /// Always `false` on platforms without a permission API.
  Future<bool> areNotificationsEnabled();

  /// Ask the user for the notification permission and return whether it was granted.
  /// Always `false` on platforms without a permission API.
  Future<bool> requestNotificationsPermission();

  /// Show a notification on [channel].
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel});
}

/// {@macro notification_platform_datasource}
final class NotificationPlatformDatasourceImpl implements NotificationPlatformDatasource {
  /// {@macro notification_platform_datasource}
  const NotificationPlatformDatasourceImpl(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> areNotificationsEnabled() async => await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> requestNotificationsPermission() async => await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel}) =>
      _plugin.show(id: const Uuid().v4().hashCode, title: title, body: body, notificationDetails: channel.details);
}
