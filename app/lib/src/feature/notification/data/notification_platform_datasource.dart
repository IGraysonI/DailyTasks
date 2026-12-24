import 'dart:async';
import 'dart:math' as math;

import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:meta/meta.dart';
import 'package:timezone/timezone.dart' as tz;

/// {@template notification_platform_datasource}
/// [NotificationPlatformDatasource] checks and requests the notification permission, shows notifications
/// and schedules them in the operating system through the platform.
/// {@endtemplate}
abstract interface class NotificationPlatformDatasource {
  /// Initialize the platform plugin, register the notification channels and start listening to taps.
  /// Called once before any other method.
  Future<void> initialize();

  /// Whether [initialize] succeeded. Until then no operation reaches the platform: checks report notifications as
  /// disabled, the launch notification is `null`, and showing, scheduling and cancelling do nothing.
  bool get isAvailable;

  /// Whether the platform drops scheduled notifications until the application has shown one directly.
  bool get requiresFirstNotification;

  /// Taps on scheduled notifications while the application runs.
  Stream<ScheduledNotification> get taps;

  /// The scheduled notification whose tap launched the application, if any.
  Future<ScheduledNotification?> getLaunchNotification();

  /// Whether the platform allows the application to show notifications.
  /// Always `true` on Windows and `false` on other platforms without a supported permission API.
  Future<bool> areNotificationsEnabled();

  /// Ask the user for the notification permission and return whether it was granted.
  /// Always `true` on Windows and `false` on other platforms without a supported permission API.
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

  /// Show [notification] every week on [weekday] ([DateTime.monday]..[DateTime.sunday]) at [hour]:[minute]
  /// local time, replacing its previous schedule.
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
}

/// {@macro notification_platform_datasource}
///
/// Scheduling is supported on Android and Windows; on other platforms it does nothing.
/// Android repeats a schedule without `notBefore` itself. Windows shows a scheduled toast only once, and Android cannot
/// delay the start of a repeating schedule, so in these cases the next [dailyOccurrences] or [weeklyOccurrences]
/// occurrences are scheduled one by one; they are scheduled again on every application start.
final class NotificationPlatformDatasourceImpl implements NotificationPlatformDatasource {
  /// {@macro notification_platform_datasource}
  NotificationPlatformDatasourceImpl(this._plugin, {required InitializationSettings initializationSettings})
    : _initializationSettings = initializationSettings;

  /// Id of notifications shown at once; scheduled notifications use the ids of [ScheduledNotification].
  static const shownNotificationId = 0;

  /// Daily occurrences scheduled ahead when they are scheduled one by one.
  static const dailyOccurrences = 30;

  /// Weekly occurrences scheduled ahead when they are scheduled one by one.
  static const weeklyOccurrences = 5;

  final FlutterLocalNotificationsPlugin _plugin;
  final InitializationSettings _initializationSettings;
  final StreamController<ScheduledNotification> _taps = StreamController<ScheduledNotification>.broadcast();
  bool _isAvailable = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Windows has no notification permission API: toasts are allowed unless the user turns them off
  /// in the system settings, which the plugin cannot read. The permission counts as granted.
  bool get _isWindows => _plugin.resolvePlatformSpecificImplementation<FlutterLocalNotificationsWindows>() != null;

  @override
  Future<void> initialize() async {
    await _plugin.initialize(
      settings: _initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        if (scheduledNotificationFromPayload(response.payload) case final notification?) _taps.add(notification);
      },
    );
    if (_android case final android?) {
      for (final channel in NotificationChannel.values) {
        await android.createNotificationChannel(channel.androidChannel);
      }
    }
    _isAvailable = true;
  }

  @override
  bool get isAvailable => _isAvailable;

  /// Windows does not know the id of an application that is not MSIX-packaged until it shows a toast: scheduled toasts
  /// are accepted, then fail with "Element not found" when their time comes.
  @override
  bool get requiresFirstNotification => _isAvailable && _isWindows;

  @override
  Stream<ScheduledNotification> get taps => _taps.stream;

  @override
  Future<ScheduledNotification?> getLaunchNotification() async {
    if (!_isAvailable) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return scheduledNotificationFromPayload(details.notificationResponse?.payload);
  }

  /// The scheduled notification a payload names; `null` for notifications without a target.
  @visibleForTesting
  static ScheduledNotification? scheduledNotificationFromPayload(String? payload) =>
      payload == null ? null : ScheduledNotification.values.asNameMap()[payload];

  @override
  Future<bool> areNotificationsEnabled() async {
    if (!_isAvailable) return false;
    if (_android case final android?) return await android.areNotificationsEnabled() ?? false;
    return _isWindows;
  }

  @override
  Future<bool> requestNotificationsPermission() async {
    if (!_isAvailable) return false;
    if (_android case final android?) return await android.requestNotificationsPermission() ?? false;
    return _isWindows;
  }

  @override
  Future<void> showNotification({
    required String title,
    required String body,
    required NotificationChannel channel,
  }) async {
    if (!_isAvailable) return;
    await _plugin.show(id: shownNotificationId, title: title, body: body, notificationDetails: channel.details);
  }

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
  }) => _schedule(
    notification,
    title: title,
    body: body,
    weekday: weekday,
    hour: hour,
    minute: minute,
    notBefore: notBefore,
  );

  @override
  Future<void> cancelScheduled(ScheduledNotification notification) async {
    if (!_isAvailable || (_android == null && !_isWindows)) return;
    for (final id in await _idsToCancel(notification)) {
      await _plugin.cancel(id: id);
      await _letUiRun();
    }
  }

  /// Ids to cancel to remove [notification]. On Windows these are only the queued ones: cancelling an id that is not
  /// queued searches the whole queue. Android gets every id, because cancelling also dismisses a shown notification.
  Future<Set<int>> _idsToCancel(ScheduledNotification notification) async {
    final ids = {
      notification.id,
      for (var i = 0; i < math.max(dailyOccurrences, weeklyOccurrences); i++) occurrenceId(notification, i),
    };
    if (!_isWindows) return ids;
    final pending = await _plugin.pendingNotificationRequests();
    return ids.intersection({for (final request in pending) request.id});
  }

  /// The Windows plugin works synchronously, so without a pause a series of calls freezes the UI.
  Future<void> _letUiRun() async {
    if (_isWindows) await Future<void>.delayed(Duration.zero);
  }

  /// Schedule [notification] every day, or every week on [weekday].
  Future<void> _schedule(
    ScheduledNotification notification, {
    required String title,
    required String body,
    required int hour,
    required int minute,
    int? weekday,
    DateTime? notBefore,
  }) async {
    if (!_isAvailable || (_android == null && !_isWindows)) return;
    // The Android plugin ignores the date of a repeating schedule and starts it at the next matching time, so a
    // schedule with [notBefore] cannot repeat itself.
    final repeats = _android != null && notBefore == null;
    final occurrences = scheduledOccurrences(
      tz.TZDateTime.now(tz.local),
      notBefore: notBefore == null ? null : tz.TZDateTime.from(notBefore, tz.local),
      weekday: weekday,
      hour: hour,
      minute: minute,
      count: switch (weekday) {
        _ when repeats => 1,
        null => dailyOccurrences,
        _ => weeklyOccurrences,
      },
    );
    final dates = {
      for (final (index, occurrence) in occurrences.indexed)
        repeats ? notification.id : occurrenceId(notification, index): occurrence,
    };
    // Scheduling the same id again may add a second toast on Windows, so the previous one is removed first. They are
    // replaced one by one: closing the application in between loses one occurrence, not the whole schedule.
    final idsToCancel = await _idsToCancel(notification);
    for (final id in idsToCancel.difference(dates.keys.toSet())) {
      await _plugin.cancel(id: id);
      await _letUiRun();
    }
    for (final MapEntry(key: id, value: occurrence) in dates.entries) {
      if (idsToCancel.contains(id)) await _plugin.cancel(id: id);
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: occurrence,
        notificationDetails: notification.channel.details,
        // The payload names the notification, so a tap can open its tasks.
        payload: notification.name,
        // Inexact scheduling needs no exact alarm permission; a delay of a few minutes is acceptable here.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: switch (weekday) {
          _ when !repeats => null,
          null => DateTimeComponents.time,
          _ => DateTimeComponents.dayOfWeekAndTime,
        },
      );
      await _letUiRun();
    }
  }

  /// Id of the [index]-th occurrence of [notification] when the occurrences are scheduled one by one.
  @visibleForTesting
  static int occurrenceId(ScheduledNotification notification, int index) => notification.id * 100 + index;

  /// The next [count] occurrences at [hour]:[minute], every day or every week on [weekday]:
  /// after [now] and, when [notBefore] is given, not earlier than it.
  /// Occurrences keep the wall clock time across daylight saving changes.
  @visibleForTesting
  static List<tz.TZDateTime> scheduledOccurrences(
    tz.TZDateTime now, {
    required int hour,
    required int minute,
    tz.TZDateTime? notBefore,
    int? weekday,
    int count = 1,
  }) {
    final from = notBefore != null && notBefore.isAfter(now) ? notBefore : now;
    final period = weekday == null ? 1 : DateTime.daysPerWeek;
    var firstDay = weekday == null ? 0 : (weekday - from.weekday) % DateTime.daysPerWeek;
    final first = _at(from, firstDay, hour, minute);
    if (!first.isAfter(now) || first.isBefore(from)) firstDay += period;
    return [for (var i = 0; i < count; i++) _at(from, firstDay + i * period, hour, minute)];
  }

  /// [hour]:[minute] on the day [dayOffset] days after [date], in the location of [date].
  static tz.TZDateTime _at(tz.TZDateTime date, int dayOffset, int hour, int minute) =>
      tz.TZDateTime(date.location, date.year, date.month, date.day + dayOffset, hour, minute);
}
