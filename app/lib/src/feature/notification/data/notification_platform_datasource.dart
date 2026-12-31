import 'dart:async';

import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_target.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/model/task_notification.dart';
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

  /// Tasks to open after taps on scheduled notifications while the application runs.
  Stream<NotificationTarget> get taps;

  /// Tasks to open when a tap on a scheduled notification launched the application.
  Future<NotificationTarget?> getLaunchTarget();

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

  /// Schedule [notifications] about custom tasks, replacing the previous ones; those whose time has passed are not
  /// shown again. An empty list cancels all of them.
  Future<void> scheduleTaskNotifications(List<TaskNotification> notifications);
}

/// What is queued under an id: an occurrence with the same content is not scheduled again.
typedef _Occurrence = ({tz.TZDateTime date, String title, String body});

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

  /// Notifications about custom tasks scheduled ahead, the closest ones; the others follow on later starts and changes.
  static const maxTaskNotifications = 50;

  /// Payload of notifications about custom tasks.
  @visibleForTesting
  static const taskPayload = 'customTasks';

  /// Notifications about custom tasks use the ids from here on, [_windowsIdRange] of them, after every
  /// [ScheduledNotification].
  static const _firstTaskId = 9 * _windowsIdRange;

  final FlutterLocalNotificationsPlugin _plugin;
  final InitializationSettings _initializationSettings;
  final StreamController<NotificationTarget> _taps = StreamController<NotificationTarget>.broadcast();
  bool _isAvailable = false;

  /// Ids queued by an earlier start, read from the platform once: every call to the Windows plugin blocks the UI.
  List<int>? _idsOfEarlierStart;

  /// Queued occurrences by id; `null` for those of an earlier start, whose content only the id tells.
  final Map<ScheduledNotification, Map<int, _Occurrence?>> _queued = {};

  /// Queued ids of notifications about custom tasks; the value tells whether this start scheduled them.
  Map<int, bool>? _queuedTasks;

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
        if (targetFromPayload(response.payload) case final target?) _taps.add(target);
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
  Stream<NotificationTarget> get taps => _taps.stream;

  @override
  Future<NotificationTarget?> getLaunchTarget() async {
    if (!_isAvailable) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return targetFromPayload(details.notificationResponse?.payload);
  }

  /// The tasks a notification with [payload] opens; `null` for notifications without a target.
  @visibleForTesting
  static NotificationTarget? targetFromPayload(String? payload) => switch (payload) {
    null => null,
    taskPayload => NotificationTarget.custom,
    _ => switch (ScheduledNotification.values.asNameMap()[payload]) {
      final notification? => NotificationTarget.ofCycle(notification.cycle),
      null => null,
    },
  };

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
    final queued = await _queuedOccurrences(notification);
    for (final id in {...queued.keys, ...await _shownIds(notification)}) {
      await _cancel(id, queued);
    }
  }

  Future<Map<int, _Occurrence?>> _queuedOccurrences(ScheduledNotification notification) async =>
      _queued[notification] ??= {
        for (final id in await _earlierIds())
          if (_belongsTo(notification, id)) id: null,
      };

  Future<List<int>> _earlierIds() async => _idsOfEarlierStart ??= [
    for (final request in await _plugin.pendingNotificationRequests()) request.id,
  ];

  @override
  Future<void> scheduleTaskNotifications(List<TaskNotification> notifications) async {
    if (!_isAvailable || (_android == null && !_isWindows)) return;
    final now = tz.TZDateTime.now(tz.local);
    final byDate = [
      for (final (:at, :title, :body) in notifications)
        (date: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute), title: title, body: body),
    ]..sort((a, b) => a.date.compareTo(b.date));
    final passed = {
      for (final item in byDate)
        if (!item.date.isAfter(now)) taskNotificationId(item.date, title: item.title, body: item.body),
    };
    final upcoming = {
      for (final item in byDate.where((item) => item.date.isAfter(now)).take(maxTaskNotifications))
        taskNotificationId(item.date, title: item.title, body: item.body): item,
    };
    final queued = _queuedTasks ??= {
      for (final id in await _earlierIds())
        if (_isTaskId(id)) id: false,
    };
    for (final MapEntry(key: id, value: item) in upcoming.entries) {
      // The id tells the content. Android schedules again once after a start, see [_schedule].
      if (queued[id] case final isOfThisStart? when _isWindows || isOfThisStart) continue;
      await _plugin.zonedSchedule(
        id: id,
        title: item.title,
        body: item.body,
        scheduledDate: item.date,
        notificationDetails: NotificationChannel.customTasks.details,
        payload: taskPayload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      queued[id] = true;
      await _letUiRun();
    }
    // A shown notification stays as long as its task is unfinished.
    final outdated = {
      ...queued.keys,
      for (final shown in await _android?.getActiveNotifications() ?? const <ActiveNotification>[])
        if (shown.id case final id? when _isTaskId(id)) id,
    }.difference({...upcoming.keys, ...passed});
    for (final id in outdated) {
      await _plugin.cancel(id: id);
      queued.remove(id);
      await _letUiRun();
    }
  }

  /// Ids of [notification] in the Android notification shade; cancelling dismisses them.
  /// Windows does not report shown toasts of an application that is not MSIX-packaged.
  Future<Set<int>> _shownIds(ScheduledNotification notification) async => {
    for (final shown in await _android?.getActiveNotifications() ?? const <ActiveNotification>[])
      if (shown.id case final id? when _belongsTo(notification, id)) id,
  };

  Future<void> _cancel(int id, Map<int, _Occurrence?> queued) async {
    await _plugin.cancel(id: id);
    queued.remove(id);
    await _letUiRun();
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
    final occurrencesById = <int, _Occurrence>{
      for (final date in occurrences)
        switch (repeats) {
          true => notification.id,
          false when _isWindows => windowsOccurrenceId(notification, date, title: title, body: body),
          false => occurrenceId(notification, date),
        }: (
          date: date,
          title: title,
          body: body,
        ),
    };
    final queued = await _queuedOccurrences(notification);
    final outdated = {
      ...queued.keys,
      // The cycle is completed, so its reminder in the notification shade is outdated too. Otherwise shown
      // notifications stay: scheduling runs on every start.
      if (notBefore != null) ...await _shownIds(notification),
    }.difference(occurrencesById.keys.toSet());
    for (final MapEntry(key: id, value: occurrence) in occurrencesById.entries) {
      // On Windows the id tells the content, so what an earlier start queued is kept. Android schedules again after a
      // start: the system drops the alarms of a force-stopped application, while the plugin still lists them.
      if (queued.containsKey(id) && (_isWindows || queued[id] == occurrence)) continue;
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: occurrence.date,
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
      queued[id] = occurrence;
      await _letUiRun();
    }
    // Cancelled last: closing the application in between leaves duplicates, which the next start removes, and not a gap.
    for (final id in outdated) {
      await _cancel(id, queued);
    }
  }

  /// Id of the occurrence of [notification] on the day of [date] when the occurrences are scheduled one by one.
  /// It follows from the day, so moving the schedule by a day keeps the ids of the other days. The ids repeat after
  /// 100 days, longer than anything is scheduled ahead.
  @visibleForTesting
  static int occurrenceId(ScheduledNotification notification, tz.TZDateTime date) =>
      notification.id * 100 + DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(1970)).inDays % 100;

  /// Id of an occurrence on Windows. It also follows from the exact time and the texts, so the next start recognises
  /// an unchanged occurrence by its id and leaves it in the queue.
  @visibleForTesting
  static int windowsOccurrenceId(
    ScheduledNotification notification,
    tz.TZDateTime date, {
    required String title,
    required String body,
  }) {
    final hash = _contentHash(date, title, body);
    return notification.id * _windowsIdRange +
        hash % (_windowsIdRange ~/ 100) * 100 +
        occurrenceId(notification, date) % 100;
  }

  /// Id of a notification about a custom task: it follows from the time and the texts, so an unchanged one is
  /// recognised, also after a start.
  @visibleForTesting
  static int taskNotificationId(tz.TZDateTime date, {required String title, required String body}) =>
      _firstTaskId + _contentHash(date, title, body) % _windowsIdRange;

  static bool _isTaskId(int id) => id ~/ _windowsIdRange == _firstTaskId ~/ _windowsIdRange;

  /// FNV-1a: `String.hashCode` may differ between runs.
  static int _contentHash(tz.TZDateTime date, String title, String body) {
    var hash = 0x811c9dc5;
    for (final unit in '${date.millisecondsSinceEpoch}\n$title\n$body'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash;
  }

  /// Ids of one notification on Windows; 21 ranges fit into the 32 bits of an id, and [taskNotificationId] uses the
  /// ninth.
  static const _windowsIdRange = 100000000;

  /// Includes the ids of [occurrenceId] on Windows, where earlier versions used them.
  static bool _belongsTo(ScheduledNotification notification, int id) =>
      id == notification.id || id ~/ 100 == notification.id || id ~/ _windowsIdRange == notification.id;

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
