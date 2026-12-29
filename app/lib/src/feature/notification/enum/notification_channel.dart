import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// {@template notification_channel}
/// Notification channels of the application.
///
/// Each channel describes its Android channel configuration
/// and builds platform-specific [NotificationDetails].
/// {@endtemplate}
enum NotificationChannel {
  /// Reminders about unfinished daily tasks.
  dailyTasks(
    id: 'daily_tasks',
    name: 'Daily tasks',
    description: 'Reminders about unfinished daily tasks',
    importance: Importance.high,
  ),

  /// Reminders about unfinished weekly tasks.
  weeklyTasks(
    id: 'weekly_tasks',
    name: 'Weekly tasks',
    description: 'Reminders about unfinished weekly tasks',
    importance: Importance.high,
  ),

  /// Reminders about custom tasks and their categories.
  customTasks(
    id: 'custom_tasks',
    name: 'Custom tasks',
    description: 'Reminders about custom tasks and the end dates of categories',
    importance: Importance.high,
  ),

  /// Service and test notifications.
  general(
    id: 'general',
    name: 'General',
    description: 'Service and test notifications',
    importance: Importance.defaultImportance,
  );

  /// {@macro notification_channel}
  const NotificationChannel({
    required this.id,
    required this.name,
    required this.description,
    required this.importance,
  });

  /// Unique channel identifier.
  final String id;

  /// Channel name displayed in the system settings.
  final String name;

  /// Channel description displayed in the system settings.
  final String description;

  /// Channel importance.
  final Importance importance;

  /// Android channel used for registration in the system.
  AndroidNotificationChannel get androidChannel =>
      AndroidNotificationChannel(id, name, description: description, importance: importance);

  /// Platform-specific notification details for this channel.
  NotificationDetails get details => NotificationDetails(
    android: AndroidNotificationDetails(
      id,
      name,
      channelDescription: description,
      importance: importance,
      priority: importance == Importance.high ? Priority.high : Priority.defaultPriority,
    ),
    windows: const WindowsNotificationDetails(),
  );
}
