import 'dart:math' as math;

import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:meta/meta.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

/// {@template notification_platform_datasource}
/// [NotificationPlatformDatasource] checks and requests the notification permission, shows notifications
/// and schedules them in the operating system through the platform.
/// {@endtemplate}
abstract interface class NotificationPlatformDatasource {
  /// Whether the platform allows the application to show notifications.
  /// Always `true` on Windows and `false` on other platforms without a supported permission API.
  Future<bool> areNotificationsEnabled();

  /// Ask the user for the notification permission and return whether it was granted.
  /// Always `true` on Windows and `false` on other platforms without a supported permission API.
  Future<bool> requestNotificationsPermission();

  /// Show a notification on [channel].
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel});

  /// Show [notification] every day at [hour]:[minute] local time, replacing its previous schedule.
  /// The first occurrence is the first one after [notBefore] when it is given.
  Future<void> scheduleDaily(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int hour,
    required int minute,
    DateTime? notBefore,
  });

  /// Show [notification] every week on [weekday] ([DateTime.monday]..[DateTime.sunday]) at [hour]:[minute]
  /// local time, replacing its previous schedule.
  /// The first occurrence is the first one after [notBefore] when it is given.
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
}

/// {@macro notification_platform_datasource}
///
/// Scheduling is supported on Android and Windows; on other platforms it does nothing.
/// Android repeats a schedule itself. Windows shows a scheduled toast only once, so the next
/// [windowsDailyOccurrences] or [windowsWeeklyOccurrences] occurrences are scheduled one by one;
/// they are scheduled again on every application start.
final class NotificationPlatformDatasourceImpl implements NotificationPlatformDatasource {
  /// {@macro notification_platform_datasource}
  const NotificationPlatformDatasourceImpl(this._plugin);

  /// Daily occurrences scheduled ahead on Windows.
  static const windowsDailyOccurrences = 7;

  /// Weekly occurrences scheduled ahead on Windows.
  static const windowsWeeklyOccurrences = 4;

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Windows has no notification permission API: toasts are allowed unless the user turns them off
  /// in the system settings, which the plugin cannot read. The permission counts as granted.
  bool get _isWindows => _plugin.resolvePlatformSpecificImplementation<FlutterLocalNotificationsWindows>() != null;

  @override
  Future<bool> areNotificationsEnabled() async {
    if (_android case final android?) return await android.areNotificationsEnabled() ?? false;
    return _isWindows;
  }

  @override
  Future<bool> requestNotificationsPermission() async {
    if (_android case final android?) return await android.requestNotificationsPermission() ?? false;
    return _isWindows;
  }

  @override
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel}) =>
      _plugin.show(id: const Uuid().v4().hashCode, title: title, body: body, notificationDetails: channel.details);

  @override
  Future<void> scheduleDaily(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int hour,
    required int minute,
    DateTime? notBefore,
  }) => _schedule(
    notification,
    title: title,
    body: body,
    occurrences: scheduledOccurrences(
      _scheduleFrom(notBefore),
      hour: hour,
      minute: minute,
      count: _isWindows ? windowsDailyOccurrences : 1,
    ),
    repeat: DateTimeComponents.time,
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
  }) => _schedule(
    notification,
    title: title,
    body: body,
    occurrences: scheduledOccurrences(
      _scheduleFrom(notBefore),
      weekday: weekday,
      hour: hour,
      minute: minute,
      count: _isWindows ? windowsWeeklyOccurrences : 1,
    ),
    repeat: DateTimeComponents.dayOfWeekAndTime,
  );

  @override
  Future<void> cancelScheduled(ScheduledNotification notification) async {
    if (_android == null && !_isWindows) return;
    await _plugin.cancel(id: notification.id);
    for (var i = 0; i < math.max(windowsDailyOccurrences, windowsWeeklyOccurrences); i++) {
      await _plugin.cancel(id: occurrenceId(notification, i));
    }
  }

  Future<void> _schedule(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required List<tz.TZDateTime> occurrences,
    required DateTimeComponents repeat,
  }) async {
    if (_android == null && !_isWindows) return;
    // Scheduling the same id again may add a second toast on Windows, so the previous schedule is removed first.
    await cancelScheduled(notification);
    if (_android != null) {
      await _plugin.zonedSchedule(
        id: notification.id,
        title: title,
        body: body,
        scheduledDate: occurrences.first,
        notificationDetails: notification.channel.details,
        // Inexact scheduling needs no exact alarm permission; a delay of a few minutes is acceptable here.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: repeat,
      );
      return;
    }
    for (final (index, occurrence) in occurrences.indexed) {
      await _plugin.zonedSchedule(
        id: occurrenceId(notification, index),
        title: title,
        body: body,
        scheduledDate: occurrence,
        notificationDetails: notification.channel.details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Occurrences are searched after the current time, or after [notBefore] when it is later.
  static tz.TZDateTime _scheduleFrom(DateTime? notBefore) {
    final now = tz.TZDateTime.now(tz.local);
    if (notBefore == null) return now;
    final from = tz.TZDateTime.from(notBefore, tz.local);
    return from.isAfter(now) ? from : now;
  }

  /// Id of the [index]-th occurrence of [notification] scheduled one by one on Windows.
  @visibleForTesting
  static int occurrenceId(ScheduledNotification notification, int index) => notification.id * 100 + index;

  /// The next [count] occurrences after [now] at [hour]:[minute]: every day, or every week on [weekday].
  /// Occurrences keep the wall clock time across daylight saving changes.
  @visibleForTesting
  static List<tz.TZDateTime> scheduledOccurrences(
    tz.TZDateTime now, {
    required int hour,
    required int minute,
    int? weekday,
    int count = 1,
  }) {
    final period = weekday == null ? 1 : DateTime.daysPerWeek;
    var firstDay = weekday == null ? 0 : (weekday - now.weekday) % DateTime.daysPerWeek;
    if (!_at(now, firstDay, hour, minute).isAfter(now)) firstDay += period;
    return [for (var i = 0; i < count; i++) _at(now, firstDay + i * period, hour, minute)];
  }

  /// [hour]:[minute] on the day [dayOffset] days after [date], in the location of [date].
  static tz.TZDateTime _at(tz.TZDateTime date, int dayOffset, int hour, int minute) =>
      tz.TZDateTime(date.location, date.year, date.month, date.day + dayOffset, hour, minute);
}
