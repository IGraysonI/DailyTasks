import 'dart:async';

import 'package:daily_tasks/src/feature/notification/data/notification_platform_datasource.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_target.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/model/task_notification.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _FakeAndroidPlugin extends Fake implements AndroidFlutterLocalNotificationsPlugin {
  _FakeAndroidPlugin(this._shown);

  final Set<int> _shown;

  @override
  Future<List<ActiveNotification>> getActiveNotifications() async => [
    for (final id in _shown) ActiveNotification(id: id),
  ];

  @override
  Future<void> createNotificationChannel(AndroidNotificationChannel notificationChannel) async {}
}

typedef _Scheduled = ({int id, tz.TZDateTime date, DateTimeComponents? repeat});

class _FakeWindowsPlugin extends Fake implements FlutterLocalNotificationsWindows {}

/// Records what reaches the plugin on Android, or on Windows.
class _FakePlugin extends Fake implements FlutterLocalNotificationsPlugin {
  _FakePlugin({this.isWindows = false});

  final bool isWindows;
  final List<_Scheduled> scheduled = [];

  /// Fails `initialize`, as a missing notification icon does.
  bool failsToInitialize = false;

  /// Payload of the notification whose tap started the application.
  String? tappedBeforeStart;

  /// Number of calls that reached the plugin after `initialize`.
  int calls = 0;

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback? onDidReceiveBackgroundNotificationResponse,
  }) async {
    if (failsToInitialize) throw Exception('invalid_icon');
    return true;
  }

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async => calls++;

  @override
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async {
    calls++;
    final payload = tappedBeforeStart;
    if (payload == null) return null;
    return NotificationAppLaunchDetails(
      true,
      notificationResponse: NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: payload,
      ),
    );
  }

  @override
  T? resolvePlatformSpecificImplementation<T extends FlutterLocalNotificationsPlatform>() => switch (T) {
    const (AndroidFlutterLocalNotificationsPlugin) when !isWindows => _FakeAndroidPlugin(shown) as T,
    const (FlutterLocalNotificationsWindows) when isWindows => _FakeWindowsPlugin() as T,
    _ => null,
  };

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async => [
    for (final item in scheduled) PendingNotificationRequest(item.id, null, null, null),
  ];

  /// Ids of notifications in the notification shade; `cancel` dismisses them, as on Android.
  final Set<int> shown = {};

  /// Called before a notification is cancelled.
  void Function()? onCancel;

  /// Ids passed to `cancel`.
  final List<int> cancelled = [];

  @override
  Future<void> cancel({required int id, String? tag}) async {
    onCancel?.call();
    calls++;
    cancelled.add(id);
    shown.remove(id);
    scheduled.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    calls++;
    // Android replaces an alarm with the same id; Windows adds a second toast.
    if (!isWindows) scheduled.removeWhere((item) => item.id == id);
    scheduled.add((id: id, date: scheduledDate, repeat: matchDateTimeComponents));
  }
}

void main() {
  late tz.Location berlin;

  setUpAll(() {
    tz_data.initializeTimeZones();
    berlin = tz.getLocation('Europe/Berlin');
  });

  tz.TZDateTime at(int year, int month, int day, [int hour = 0, int minute = 0]) =>
      tz.TZDateTime(berlin, year, month, day, hour, minute);

  List<tz.TZDateTime> occurrences(tz.TZDateTime now, {int? weekday, int count = 1}) =>
      NotificationPlatformDatasourceImpl.scheduledOccurrences(now, hour: 9, minute: 0, weekday: weekday, count: count);

  group('NotificationPlatformDatasourceImpl.scheduledOccurrences daily', () {
    test('is today when the time has not come yet', () {
      expect(occurrences(at(2026, 12, 15, 8, 59)), [at(2026, 12, 15, 9)]);
    });

    test('is tomorrow when the time has passed or is now', () {
      expect(occurrences(at(2026, 12, 15, 9)), [at(2026, 12, 16, 9)]);
      expect(occurrences(at(2026, 12, 15, 23, 30)), [at(2026, 12, 16, 9)]);
    });

    test('rolls over to the next month and year', () {
      expect(occurrences(at(2026, 12, 31, 10)), [at(2027, 1, 1, 9)]);
    });

    test('keeps the local time across a daylight saving change', () {
      // Berlin moves the clocks forward on 2027-03-28.
      final result = occurrences(at(2027, 3, 26, 10), count: 3);

      expect(result, [at(2027, 3, 27, 9), at(2027, 3, 28, 9), at(2027, 3, 29, 9)]);
      expect(result.map((date) => date.hour), everyElement(9));
      expect(result[0].timeZoneOffset, isNot(result[1].timeZoneOffset));
    });
  });

  group('NotificationPlatformDatasourceImpl.scheduledOccurrences weekly', () {
    test('is the next Monday from the middle of the week', () {
      // 2026-12-16 is a Wednesday.
      expect(occurrences(at(2026, 12, 16, 12), weekday: DateTime.monday), [at(2026, 12, 21, 9)]);
    });

    test('is today on Monday before the time and next Monday after it', () {
      // 2026-12-14 is a Monday.
      expect(occurrences(at(2026, 12, 14, 8), weekday: DateTime.monday), [at(2026, 12, 14, 9)]);
      expect(occurrences(at(2026, 12, 14, 10), weekday: DateTime.monday), [at(2026, 12, 21, 9)]);
    });

    test('returns consecutive weeks', () {
      expect(occurrences(at(2026, 12, 16), weekday: DateTime.monday, count: 3), [
        at(2026, 12, 21, 9),
        at(2026, 12, 28, 9),
        at(2027, 1, 4, 9),
      ]);
    });
  });

  group('NotificationPlatformDatasourceImpl.scheduledOccurrences with notBefore', () {
    final now = DateTime(2026, 12, 16, 12);

    List<tz.TZDateTime> from(tz.TZDateTime notBefore, {required int hour, int? weekday}) =>
        NotificationPlatformDatasourceImpl.scheduledOccurrences(
          at(now.year, now.month, now.day, now.hour),
          notBefore: notBefore,
          weekday: weekday,
          hour: hour,
          minute: 0,
        );

    test('a daily reminder from tomorrow 00:00 is tomorrow', () {
      expect(from(at(2026, 12, 17), hour: 20), [at(2026, 12, 17, 20)]);
    });

    test('an occurrence exactly at notBefore counts', () {
      expect(from(at(2026, 12, 17), hour: 0), [at(2026, 12, 17)]);
    });

    test('a Sunday reminder from next Monday 00:00 is the Sunday after it', () {
      expect(from(at(2026, 12, 21), hour: 18, weekday: DateTime.sunday), [at(2026, 12, 27, 18)]);
    });

    test('notBefore in the past has no effect', () {
      expect(from(at(2026, 12, 1), hour: 20), [at(2026, 12, 16, 20)]);
      expect(from(at(2026, 12, 1), hour: 12), [at(2026, 12, 17, 12)]);
    });
  });

  group('NotificationPlatformDatasourceImpl.targetFromPayload', () {
    test('returns the tasks of the notification the payload names', () {
      for (final notification in ScheduledNotification.values) {
        expect(
          NotificationPlatformDatasourceImpl.targetFromPayload(notification.name),
          NotificationTarget.ofCycle(notification.cycle),
        );
      }
      expect(
        NotificationPlatformDatasourceImpl.targetFromPayload(NotificationPlatformDatasourceImpl.taskPayload),
        NotificationTarget.custom,
      );
    });

    test('returns null without a payload or for an unknown one', () {
      expect(NotificationPlatformDatasourceImpl.targetFromPayload(null), isNull);
      expect(NotificationPlatformDatasourceImpl.targetFromPayload('unknown'), isNull);
    });
  });

  group('NotificationPlatformDatasourceImpl on Android', () {
    late _FakePlugin plugin;
    late NotificationPlatformDatasource datasource;

    setUp(() async {
      tz.setLocalLocation(berlin);
      plugin = _FakePlugin();
      datasource = NotificationPlatformDatasourceImpl(plugin, initializationSettings: const InitializationSettings());
      await datasource.initialize();
    });

    Future<void> scheduleDaily({DateTime? notBefore}) => datasource.scheduleDaily(
      ScheduledNotification.dailyReminder,
      title: 'Title',
      body: 'Body',
      hour: 20,
      minute: 0,
      notBefore: notBefore,
    );

    test('repeats a schedule without notBefore itself', () async {
      await scheduleDaily();

      expect(plugin.scheduled.single.repeat, DateTimeComponents.time);
    });

    test('does not repeat a schedule with notBefore, because the plugin would ignore its date', () async {
      final now = tz.TZDateTime.now(berlin);
      final tomorrow = tz.TZDateTime(berlin, now.year, now.month, now.day + 1);

      await scheduleDaily(notBefore: tomorrow);

      expect(plugin.scheduled, hasLength(NotificationPlatformDatasourceImpl.dailyOccurrences));
      expect(plugin.scheduled.map((item) => item.repeat), everyElement(isNull));
      expect(plugin.scheduled.first.date, tz.TZDateTime(berlin, now.year, now.month, now.day + 1, 20));
    });

    test('scheduling again on the next start keeps shown notifications', () async {
      await scheduleDaily();
      plugin.shown.addAll([ScheduledNotification.dailyReminder.id, ScheduledNotification.dayStart.id]);
      // A new start of the application over the same system state.
      datasource = NotificationPlatformDatasourceImpl(plugin, initializationSettings: const InitializationSettings());
      await datasource.initialize();

      await scheduleDaily();

      expect(plugin.shown, {ScheduledNotification.dailyReminder.id, ScheduledNotification.dayStart.id});
      expect(plugin.scheduled, hasLength(1));
    });

    test('a completed cycle dismisses its shown reminder and no other notification', () async {
      final today = tz.TZDateTime.now(berlin);
      final shownReminder = NotificationPlatformDatasourceImpl.occurrenceId(ScheduledNotification.dailyReminder, today);
      plugin.shown.addAll([shownReminder, ScheduledNotification.dayStart.id]);

      await scheduleDaily(notBefore: tz.TZDateTime(berlin, today.year, today.month, today.day + 1));

      expect(plugin.shown, {ScheduledNotification.dayStart.id});
    });

    test('scheduling again replaces the occurrences scheduled one by one', () async {
      await scheduleDaily(notBefore: tz.TZDateTime.now(berlin).add(const Duration(days: 1)));
      await scheduleDaily();

      expect(plugin.scheduled, hasLength(1));
    });
  });

  test('a tap that started the application is kept until it is asked for', () async {
    for (final isWindows in [false, true]) {
      final plugin = _FakePlugin(isWindows: isWindows);
      final datasource = NotificationPlatformDatasourceImpl(
        plugin,
        initializationSettings: const InitializationSettings(),
      );
      await datasource.initialize();
      expect(await datasource.getLaunchTarget(), isNull);

      plugin.tappedBeforeStart = NotificationPlatformDatasourceImpl.taskPayload;
      expect(await datasource.getLaunchTarget(), NotificationTarget.custom);
    }
  });

  test('only Windows requires a first notification, once the plugin is initialized', () async {
    for (final isWindows in [true, false]) {
      final datasource = NotificationPlatformDatasourceImpl(
        _FakePlugin(isWindows: isWindows),
        initializationSettings: const InitializationSettings(),
      );
      expect(datasource.requiresFirstNotification, isFalse);
      await datasource.initialize();
      expect(datasource.requiresFirstNotification, isWindows);
    }
  });

  group('NotificationPlatformDatasourceImpl on Windows', () {
    late _FakePlugin plugin;
    late NotificationPlatformDatasource datasource;

    setUp(() async {
      tz.setLocalLocation(berlin);
      plugin = _FakePlugin(isWindows: true);
      datasource = NotificationPlatformDatasourceImpl(plugin, initializationSettings: const InitializationSettings());
      await datasource.initialize();
    });

    Future<void> schedule(ScheduledNotification notification) =>
        datasource.scheduleDaily(notification, title: 'Title', body: 'Body', hour: 20, minute: 0);

    test('schedules at least 30 days ahead', () async {
      await schedule(ScheduledNotification.dailyReminder);
      expect(plugin.scheduled, hasLength(30));

      plugin.scheduled.clear();
      await datasource.scheduleWeekly(
        ScheduledNotification.weekStart,
        title: 'Title',
        body: 'Body',
        weekday: DateTime.monday,
        hour: 9,
        minute: 0,
      );
      expect(plugin.scheduled.last.date.difference(plugin.scheduled.first.date).inDays, greaterThanOrEqualTo(27));
    });

    /// Start the application again over the same system queue.
    Future<void> restart() async {
      datasource = NotificationPlatformDatasourceImpl(plugin, initializationSettings: const InitializationSettings());
      await datasource.initialize();
      plugin
        ..calls = 0
        ..cancelled.clear();
    }

    test('keeps the unchanged queue of an earlier start', () async {
      await schedule(ScheduledNotification.dayStart);
      await schedule(ScheduledNotification.dailyReminder);
      await restart();

      await schedule(ScheduledNotification.dayStart);
      await schedule(ScheduledNotification.dailyReminder);

      expect(plugin.calls, 0);
      expect(plugin.scheduled, hasLength(60));
    });

    test('replaces the queue of an earlier start when the time, a text or the time zone differs', () async {
      Future<void> remind({int minute = 0, String title = 'Title', String body = 'Body'}) => datasource.scheduleDaily(
        ScheduledNotification.dailyReminder,
        title: title,
        body: body,
        hour: 20,
        minute: minute,
      );
      for (final change in [
        () => remind(minute: 1),
        () => remind(title: 'New title'),
        () => remind(body: 'New body'),
        () {
          tz.setLocalLocation(tz.getLocation('America/New_York'));
          return remind();
        },
      ]) {
        tz.setLocalLocation(berlin);
        plugin.scheduled.clear();
        await restart();
        await remind();
        final before = plugin.scheduled.map((item) => item.id).toSet();
        await restart();

        await change();

        expect(plugin.cancelled.toSet(), before);
        expect(plugin.scheduled, hasLength(30));
        expect(plugin.scheduled.map((item) => item.id).toSet().intersection(before), isEmpty);
      }
    });

    test('replaces the queue of an earlier version, whose ids tell only the day', () async {
      final now = tz.TZDateTime.now(berlin);
      for (var day = 1; day <= 30; day++) {
        final date = tz.TZDateTime(berlin, now.year, now.month, now.day + day, 20);
        for (final notification in [ScheduledNotification.dailyReminder, ScheduledNotification.dayStart]) {
          final id = NotificationPlatformDatasourceImpl.occurrenceId(notification, date);
          plugin.scheduled.add((id: id, date: date, repeat: null));
        }
      }
      await restart();

      await schedule(ScheduledNotification.dailyReminder);

      expect(plugin.cancelled, hasLength(30));
      expect(plugin.scheduled, hasLength(60));
    });

    test('adds the new occurrences before it cancels the outdated ones', () async {
      await schedule(ScheduledNotification.dailyReminder);
      await restart();
      int? queuedAtFirstCancel;
      plugin.onCancel = () => queuedAtFirstCancel ??= plugin.scheduled.length;

      await datasource.scheduleDaily(
        ScheduledNotification.dailyReminder,
        title: 'New title',
        body: 'Body',
        hour: 20,
        minute: 0,
      );

      expect(queuedAtFirstCancel, 60);
    });

    test('moving a reminder to the next day and back changes only the affected days', () async {
      final now = tz.TZDateTime.now(berlin);
      Future<void> remind({required bool isCompleted, String title = 'Title'}) => datasource.scheduleDaily(
        ScheduledNotification.dailyReminder,
        title: title,
        body: 'Body',
        hour: 23,
        minute: 59,
        notBefore: isCompleted ? DateTime(now.year, now.month, now.day + 1) : null,
      );
      await remind(isCompleted: false);
      final before = plugin.scheduled.map((item) => item.date).toSet();
      plugin.calls = 0;

      await remind(isCompleted: true);
      expect(plugin.calls, lessThanOrEqualTo(2));
      expect(plugin.scheduled, hasLength(30));

      await remind(isCompleted: false);
      expect(plugin.calls, lessThanOrEqualTo(4));
      expect(plugin.scheduled.map((item) => item.date).toSet(), before);

      // Other texts replace every occurrence.
      await remind(isCompleted: false, title: 'New title');
      expect(plugin.calls, greaterThanOrEqualTo(60));
      expect(plugin.scheduled, hasLength(30));
    });

    test('cancelScheduled removes only the given notification', () async {
      await schedule(ScheduledNotification.dayStart);
      await schedule(ScheduledNotification.dailyReminder);

      await datasource.cancelScheduled(ScheduledNotification.dailyReminder);

      expect(plugin.scheduled, hasLength(30));
      expect(plugin.scheduled.map((item) => item.id ~/ 100000000), everyElement(ScheduledNotification.dayStart.id));
    });

    test('lets the UI run while it schedules', () async {
      int? scheduledWhenUiRan;
      Timer.run(() => scheduledWhenUiRan = plugin.scheduled.length);

      await schedule(ScheduledNotification.dailyReminder);

      expect(scheduledWhenUiRan, lessThan(30));
    });
  });

  test('occurrence ids do not overlap with each other or with the id of shown notifications', () {
    final ids = [
      NotificationPlatformDatasourceImpl.shownNotificationId,
      for (var day = 0; day < 7; day++)
        NotificationPlatformDatasourceImpl.taskNotificationId(
          tz.TZDateTime(berlin, 2026, 12, 20 + day),
          title: 'Title',
          body: 'Body',
        ),
      for (final notification in ScheduledNotification.values) ...[
        notification.id,
        for (var day = 0; day < 7 * NotificationPlatformDatasourceImpl.weeklyOccurrences; day++) ...[
          NotificationPlatformDatasourceImpl.occurrenceId(notification, tz.TZDateTime(berlin, 2026, 12, 20 + day)),
          NotificationPlatformDatasourceImpl.windowsOccurrenceId(
            notification,
            tz.TZDateTime(berlin, 2026, 12, 20 + day),
            title: 'Title',
            body: 'Body',
          ),
        ],
      ],
    ];

    expect(ids.toSet(), hasLength(ids.length));
    // Ids are 32-bit integers on both platforms.
    expect(ids, everyElement(lessThan(1 << 31)));
  });

  for (final isWindows in [false, true]) {
    group('NotificationPlatformDatasourceImpl.scheduleTaskNotifications on ${isWindows ? 'Windows' : 'Android'}', () {
      late _FakePlugin plugin;
      late NotificationPlatformDatasource datasource;

      Future<NotificationPlatformDatasource> start() async {
        final started = NotificationPlatformDatasourceImpl(
          plugin,
          initializationSettings: const InitializationSettings(),
        );
        await started.initialize();
        return started;
      }

      setUp(() async {
        tz.setLocalLocation(berlin);
        plugin = _FakePlugin(isWindows: isWindows);
        datasource = await start();
      });

      TaskNotification milk([int minute = 0]) => (at: DateTime(2100, 1, 2, 15, minute), title: 'Milk', body: 'Body');
      final bread = (at: DateTime(2100, 1, 3, 9), title: 'Bread', body: 'Body');
      final passed = (at: DateTime(2020), title: 'Report', body: 'Body');

      int idOf(TaskNotification item) => NotificationPlatformDatasourceImpl.taskNotificationId(
        tz.TZDateTime(berlin, item.at.year, item.at.month, item.at.day, item.at.hour, item.at.minute),
        title: item.title,
        body: item.body,
      );

      test('schedules each once at its local time, but none in the past', () async {
        await datasource.scheduleTaskNotifications([bread, milk(), passed]);

        expect(plugin.scheduled.map((item) => item.date), [at(2100, 1, 2, 15), at(2100, 1, 3, 9)]);
        expect(plugin.scheduled.map((item) => item.repeat), everyElement(isNull));
      });

      test('changes only what differs', () async {
        await datasource.scheduleTaskNotifications([milk(), bread]);
        final calls = plugin.calls;

        await datasource.scheduleTaskNotifications([milk(), bread]);
        expect(plugin.calls, calls);

        await datasource.scheduleTaskNotifications([milk(30), bread]);
        expect(plugin.calls, calls + 2);
        expect(plugin.scheduled.map((item) => item.id).toSet(), {idOf(milk(30)), idOf(bread)});
      });

      test('an empty list cancels all of them and no other notification', () async {
        await datasource.scheduleDaily(ScheduledNotification.dayStart, title: 'T', body: 'B', hour: 9, minute: 0);
        final others = plugin.scheduled.length;
        await datasource.scheduleTaskNotifications([milk(), bread]);

        await datasource.scheduleTaskNotifications([]);

        expect(plugin.scheduled, hasLength(others));
        await datasource.scheduleTaskNotifications([milk()]);
        await datasource.cancelScheduled(ScheduledNotification.dayStart);
        expect(plugin.scheduled.single.id, idOf(milk()));
      });

      test('removes on the next start what is no longer wanted', () async {
        await datasource.scheduleTaskNotifications([milk(), bread]);

        await (await start()).scheduleTaskNotifications([bread]);

        expect(plugin.scheduled.single.id, idOf(bread));
      });

      test('schedules only the closest ones', () async {
        const limit = NotificationPlatformDatasourceImpl.maxTaskNotifications;
        final all = [for (var day = limit + 10; day > 0; day--) (at: DateTime(2100, 1, day), title: 'T', body: 'B')];

        await datasource.scheduleTaskNotifications(all);

        expect(plugin.scheduled, hasLength(limit));
        expect(plugin.scheduled.last.date, at(2100, 1, limit));
      });

      if (!isWindows) {
        test('a shown notification stays until its task is no longer reported', () async {
          plugin.shown.add(idOf(passed));

          await datasource.scheduleTaskNotifications([passed, milk()]);
          expect(plugin.shown, {idOf(passed)});

          await datasource.scheduleTaskNotifications([milk()]);
          expect(plugin.shown, isEmpty);
        });
      }
    });
  }

  group('NotificationPlatformDatasourceImpl without a successful initialize', () {
    late _FakePlugin plugin;
    late NotificationPlatformDatasource datasource;

    setUp(() {
      tz.setLocalLocation(berlin);
      plugin = _FakePlugin()..failsToInitialize = true;
      datasource = NotificationPlatformDatasourceImpl(plugin, initializationSettings: const InitializationSettings());
    });

    Future<void> useEveryOperation() async {
      expect(await datasource.areNotificationsEnabled(), isFalse);
      expect(await datasource.requestNotificationsPermission(), isFalse);
      expect(await datasource.getLaunchTarget(), isNull);
      await datasource.showNotification(title: 'Title', body: 'Body', channel: NotificationChannel.general);
      await datasource.scheduleDaily(ScheduledNotification.dayStart, title: 'Title', body: 'Body', hour: 9, minute: 0);
      await datasource.scheduleWeekly(
        ScheduledNotification.weekStart,
        title: 'Title',
        body: 'Body',
        weekday: DateTime.monday,
        hour: 9,
        minute: 0,
      );
      await datasource.scheduleTaskNotifications([(at: DateTime(2100), title: 'Title', body: 'Body')]);
      await datasource.cancelScheduled(ScheduledNotification.dailyReminder);
    }

    test('is not available and leaves the plugin alone before initialize', () async {
      expect(datasource.isAvailable, isFalse);
      await useEveryOperation();

      expect(plugin.calls, 0);
    });

    test('is not available and leaves the plugin alone after a failed initialize', () async {
      await expectLater(datasource.initialize(), throwsException);
      expect(datasource.isAvailable, isFalse);
      await useEveryOperation();

      expect(plugin.calls, 0);
    });
  });
}
