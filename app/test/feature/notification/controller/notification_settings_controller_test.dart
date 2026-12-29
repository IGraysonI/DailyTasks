import 'dart:async';
import 'dart:ui' show Locale;

import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_repository.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_target.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_reminder_kind.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:daily_tasks/src/feature/notification/model/task_notification.dart';
import 'package:daily_tasks/src/feature/notification/model/task_reminder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotificationRepository extends Mock implements NotificationRepository {}

// A Wednesday.
final _now = DateTime(2026, 12, 16, 12);

void main() {
  late _MockNotificationRepository repository;
  late NotificationSettingsController controller;

  setUpAll(() {
    registerFallbackValue(const NotificationSettings());
    registerFallbackValue(NotificationChannel.general);
    registerFallbackValue(ScheduledNotification.dayStart);
  });

  setUp(() {
    repository = _MockNotificationRepository();
    when(() => repository.isAvailable).thenReturn(true);
    when(() => repository.requiresFirstNotification).thenReturn(false);
    when(() => repository.setNotificationSettings(any())).thenAnswer((_) async {});
    when(
      () => repository.scheduleDaily(
        any(),
        title: any(named: 'title'),
        body: any(named: 'body'),
        hour: any(named: 'hour'),
        minute: any(named: 'minute'),
        notBefore: any(named: 'notBefore'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => repository.scheduleWeekly(
        any(),
        title: any(named: 'title'),
        body: any(named: 'body'),
        weekday: any(named: 'weekday'),
        hour: any(named: 'hour'),
        minute: any(named: 'minute'),
        notBefore: any(named: 'notBefore'),
      ),
    ).thenAnswer((_) async {});
    when(() => repository.cancelScheduled(any())).thenAnswer((_) async {});
    when(() => repository.scheduleTaskNotifications(any())).thenAnswer((_) async {});
    controller = NotificationSettingsController(notificationRepository: repository, now: () => _now);
  });

  void verifyDailyScheduled() => verify(
    () => repository.scheduleDaily(
      ScheduledNotification.dayStart,
      title: any(named: 'title'),
      body: any(named: 'body'),
      hour: 9,
      minute: 0,
    ),
  ).called(1);

  void verifyWeeklyScheduled() => verify(
    () => repository.scheduleWeekly(
      ScheduledNotification.weekStart,
      title: any(named: 'title'),
      body: any(named: 'body'),
      weekday: DateTime.monday,
      hour: 9,
      minute: 0,
    ),
  ).called(1);

  tearDown(() => controller.dispose());

  Future<void> check({required bool isGranted, NotificationSettings? stored}) async {
    when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => isGranted);
    when(() => repository.getNotificationSettings()).thenAnswer((_) async => stored);
    controller.checkNotificationPermissions();
    await pumpEventQueue();
  }

  group('NotificationSettingsController.checkNotificationPermissions', () {
    test('neither asks for the permission nor schedules when notifications are not available', () async {
      when(() => repository.isAvailable).thenReturn(false);

      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: true));

      expect(controller.state.shouldRequestPermission, isFalse);
      expect(controller.state.isPermissionGranted, isFalse);
      expect(controller.state.error, isNull);
      verifyNever(
        () => repository.scheduleDaily(
          any(),
          title: any(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      );
    });

    test('requests permission on the first launch and clears the first launch flag', () async {
      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: true));

      expect(controller.state.shouldRequestPermission, isTrue);
      verify(
        () => repository.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false)),
      ).called(1);
    });

    test('requests permission when daily or weekly notifications are enabled', () async {
      await check(
        isGranted: false,
        stored: const NotificationSettings(enableWeeklyTasksNotifications: true, requestInitialPermissions: false),
      );

      expect(controller.state.shouldRequestPermission, isTrue);
      verifyNever(() => repository.setNotificationSettings(any()));
    });

    test('does not request permission when notifications are disabled', () async {
      await check(
        isGranted: false,
        stored: const NotificationSettings(
          enableDailyTasksNotifications: false,
          enableWeeklyTasksNotifications: false,
          requestInitialPermissions: false,
        ),
      );

      expect(controller.state.shouldRequestPermission, isFalse);
    });

    test('requests permission on a fresh install and stores the cleared first launch flag', () async {
      await check(isGranted: false);

      expect(controller.state.shouldRequestPermission, isTrue);
      expect(controller.state.notificationSettings.requestInitialPermissions, isFalse);
      verify(
        () => repository.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false)),
      ).called(1);
    });

    test('treats a missing first launch flag as the first launch when other settings are stored', () async {
      await check(isGranted: false, stored: const NotificationSettings(enableDailyTasksNotifications: false));

      expect(controller.state.shouldRequestPermission, isTrue);
      verify(
        () => repository.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false)),
      ).called(1);
    });

    test('does not request a granted permission and still clears the first launch flag', () async {
      await check(isGranted: true, stored: const NotificationSettings(requestInitialPermissions: true));

      expect(controller.state.shouldRequestPermission, isFalse);
      expect(controller.state.isPermissionGranted, isTrue);
      verify(() => repository.setNotificationSettings(any())).called(1);
    });

    test('exposes the stored settings in the state', () async {
      await check(
        isGranted: true,
        stored: const NotificationSettings(enableDailyTasksNotifications: false, requestInitialPermissions: false),
      );

      final settings = controller.state.notificationSettings;
      expect(settings.enableDailyTasksNotifications, isFalse);
      expect(settings.requestInitialPermissions, isFalse);
      // Values that are not stored keep their defaults.
      expect(settings.enableWeeklyTasksNotifications, isTrue);
    });

    test('exposes the cleared first launch flag in the state', () async {
      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: true));

      expect(controller.state.notificationSettings.requestInitialPermissions, isFalse);
    });

    test('keeps the previous settings and reports an error when the check fails', () async {
      when(() => repository.areNotificationsEnabled()).thenThrow(Exception('platform error'));

      controller.checkNotificationPermissions();
      await pumpEventQueue();

      expect(controller.state.notificationSettings, NotificationSettings.defaultSettings);
      expect(controller.state.error, isNotNull);
    });
  });

  group('NotificationSettingsController first notification', () {
    const flag = NotificationSettings(isFirstNotificationShown: true);
    const seen = NotificationSettings(requestInitialPermissions: false, isFirstNotificationShown: true);

    Future<void> show() => repository.showNotification(
      title: any(named: 'title'),
      body: any(named: 'body'),
      channel: any(named: 'channel'),
    );

    Future<void> scheduleDayStart() => repository.scheduleDaily(
      ScheduledNotification.dayStart,
      title: any(named: 'title'),
      body: any(named: 'body'),
      hour: any(named: 'hour'),
      minute: any(named: 'minute'),
      notBefore: any(named: 'notBefore'),
    );

    setUp(() {
      when(() => repository.requiresFirstNotification).thenReturn(true);
      when(show).thenAnswer((_) async {});
    });

    test('is shown in the language of the application before anything is scheduled, then remembered', () async {
      controller.updateLocale(const Locale('en'));
      await check(isGranted: true);

      verifyInOrder([
        () => repository.showNotification(
          title: 'Notifications are on',
          body: 'Task reminders will appear here.',
          channel: NotificationChannel.general,
        ),
        () => repository.setNotificationSettings(flag),
        scheduleDayStart,
      ]);
    });

    test('is shown on an install that stored settings before the flag existed', () async {
      await check(isGranted: true, stored: const NotificationSettings(requestInitialPermissions: false));

      verify(show).called(1);
      verify(() => repository.setNotificationSettings(flag)).called(1);
    });

    test('is not shown again', () async {
      await check(isGranted: true, stored: seen);

      verifyNever(show);
      verify(scheduleDayStart).called(1);
    });

    test('is not shown when the platform does not require it', () async {
      when(() => repository.requiresFirstNotification).thenReturn(false);

      await check(isGranted: true);

      verifyNever(show);
      verifyNever(() => repository.setNotificationSettings(flag));
      verify(scheduleDayStart).called(1);
    });

    test('is not remembered when showing it fails, so the next start tries again', () async {
      when(show).thenThrow(Exception('platform error'));

      await check(isGranted: true);

      verifyNever(() => repository.setNotificationSettings(flag));
      expect(controller.state.error, isNotNull);
    });
  });

  group('NotificationSettingsController', () {
    test('requestNotificationPermissions stores the result of the request', () async {
      when(() => repository.requestNotificationsPermission()).thenAnswer((_) async => true);

      controller.requestNotificationPermissions();
      await pumpEventQueue();

      expect(controller.state.isPermissionGranted, isTrue);
    });

    test('showNotification shows the notification on the given channel', () async {
      when(
        () => repository.showNotification(
          title: any(named: 'title'),
          body: any(named: 'body'),
          channel: any(named: 'channel'),
        ),
      ).thenAnswer((_) async {});

      controller.showNotification(title: 'Title', body: 'Body', channel: NotificationChannel.dailyTasks);
      await pumpEventQueue();

      verify(
        () => repository.showNotification(title: 'Title', body: 'Body', channel: NotificationChannel.dailyTasks),
      ).called(1);
    });

    test('showNotification uses the general channel by default', () async {
      when(
        () => repository.showNotification(
          title: any(named: 'title'),
          body: any(named: 'body'),
          channel: any(named: 'channel'),
        ),
      ).thenAnswer((_) async {});

      controller.showNotification(title: 'Title', body: 'Body');
      await pumpEventQueue();

      verify(
        () => repository.showNotification(title: 'Title', body: 'Body', channel: NotificationChannel.general),
      ).called(1);
    });

    test('updateNotificationSettings stores the settings and exposes them in the state', () async {
      controller.updateNotificationSettings(enableDailyTasksNotifications: false);
      await pumpEventQueue();

      verify(
        () => repository.setNotificationSettings(const NotificationSettings(enableDailyTasksNotifications: false)),
      ).called(1);
      expect(
        controller.state.notificationSettings,
        NotificationSettings.defaultSettings.copyWith(enableDailyTasksNotifications: false),
      );
    });

    test('keeps the previous settings and reports an error when storing fails', () async {
      when(() => repository.setNotificationSettings(any())).thenThrow(Exception('storage is unavailable'));

      controller.updateNotificationSettings(enableDailyTasksNotifications: false);
      await pumpEventQueue();

      expect(controller.state.notificationSettings, NotificationSettings.defaultSettings);
      expect(controller.state.error, isNotNull);
    });
  });

  group('NotificationSettingsController schedules', () {
    test('schedules the start of day and start of week notifications on start when they are enabled', () async {
      await check(isGranted: true);

      verifyDailyScheduled();
      verifyWeeklyScheduled();
      verifyNever(() => repository.cancelScheduled(ScheduledNotification.dayStart));
      verifyNever(() => repository.cancelScheduled(ScheduledNotification.weekStart));
    });

    test('cancels a disabled notification on start and schedules the enabled one', () async {
      await check(
        isGranted: true,
        stored: const NotificationSettings(enableDailyTasksNotifications: false, requestInitialPermissions: false),
      );

      verify(() => repository.cancelScheduled(ScheduledNotification.dayStart)).called(1);
      verifyWeeklyScheduled();
    });

    test('schedules regardless of the permission', () async {
      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: false));

      verifyDailyScheduled();
      verifyWeeklyScheduled();
    });

    test('cancels a notification when it is turned off', () async {
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => true);

      controller.updateNotificationSettings(enableWeeklyTasksNotifications: false);
      await pumpEventQueue();

      verify(() => repository.cancelScheduled(ScheduledNotification.weekStart)).called(1);
      verifyDailyScheduled();
    });

    test('schedules a notification when it is turned on', () async {
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => true);
      controller.updateNotificationSettings(enableDailyTasksNotifications: false);
      await pumpEventQueue();
      clearInteractions(repository);

      controller.updateNotificationSettings(enableDailyTasksNotifications: true);
      await pumpEventQueue();

      verifyDailyScheduled();
      verifyNever(() => repository.cancelScheduled(ScheduledNotification.dayStart));
    });

    test('keeps the settings and reports an error when scheduling fails', () async {
      when(
        () => repository.scheduleDaily(
          any(),
          title: any(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
        ),
      ).thenThrow(Exception('platform error'));

      await check(
        isGranted: true,
        stored: const NotificationSettings(enableWeeklyTasksNotifications: false, requestInitialPermissions: false),
      );

      expect(controller.state.notificationSettings.enableWeeklyTasksNotifications, isFalse);
      expect(controller.state.error, isNotNull);
    });
  });

  group('NotificationSettingsController reminders', () {
    setUp(() async {
      await check(isGranted: true);
      clearInteractions(repository);
    });

    Future<void> report(TaskCycle cycle, {required int total, required int completed}) async {
      controller.updateCycleProgress(cycle, total: total, completed: completed);
      await pumpEventQueue();
    }

    void verifyDailyReminder({DateTime? notBefore, int times = 1}) => verify(
      () => repository.scheduleDaily(
        ScheduledNotification.dailyReminder,
        title: any(named: 'title'),
        body: any(named: 'body'),
        hour: 20,
        minute: 0,
        notBefore: notBefore,
      ),
    ).called(times);

    void verifyWeeklyReminder({DateTime? notBefore}) => verify(
      () => repository.scheduleWeekly(
        ScheduledNotification.weeklyReminder,
        title: any(named: 'title'),
        body: any(named: 'body'),
        weekday: DateTime.sunday,
        hour: 18,
        minute: 0,
        notBefore: notBefore,
      ),
    ).called(1);

    test('are scheduled from the current cycle on start before any tasks are reported', () async {
      await check(isGranted: true);

      verifyDailyReminder();
      verifyWeeklyReminder();
    });

    test('move to the next cycle when all tasks of the cycle are completed', () async {
      await report(TaskCycle.daily, total: 2, completed: 2);
      await report(TaskCycle.weekly, total: 3, completed: 3);

      // Tomorrow 00:00 and next Monday 00:00 after Wednesday 2026-12-16.
      verifyDailyReminder(notBefore: DateTime(2026, 12, 17));
      verifyWeeklyReminder(notBefore: DateTime(2026, 12, 21));
    });

    test('return to the current cycle when a task becomes incomplete again', () async {
      await report(TaskCycle.daily, total: 2, completed: 2);
      await report(TaskCycle.daily, total: 2, completed: 1);

      verifyDailyReminder(notBefore: DateTime(2026, 12, 17));
      verifyDailyReminder();
    });

    test('are cancelled when the cycle has no tasks', () async {
      await report(TaskCycle.daily, total: 0, completed: 0);

      verify(() => repository.cancelScheduled(ScheduledNotification.dailyReminder)).called(1);
    });

    test('are not rescheduled when the completion state does not change', () async {
      await report(TaskCycle.daily, total: 2, completed: 1);
      await report(TaskCycle.daily, total: 3, completed: 1);

      verifyDailyReminder();
    });

    test('are cancelled when turned off and stay cancelled on later reports', () async {
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => true);
      controller.updateNotificationSettings(enableDailyReminder: false);
      await pumpEventQueue();
      await report(TaskCycle.daily, total: 2, completed: 2);

      verify(() => repository.cancelScheduled(ScheduledNotification.dailyReminder)).called(2);
      verifyNever(
        () => repository.scheduleDaily(
          ScheduledNotification.dailyReminder,
          title: any(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      );
    });

    test('keep the reported completion state when the schedules are synchronised again', () async {
      await report(TaskCycle.daily, total: 2, completed: 2);
      await check(isGranted: true);

      verifyDailyReminder(notBefore: DateTime(2026, 12, 17), times: 2);
    });

    test('reported before the settings are loaded are scheduled only according to the stored settings', () async {
      controller.dispose();
      controller = NotificationSettingsController(notificationRepository: repository, now: () => _now);
      await report(TaskCycle.daily, total: 2, completed: 2);
      await report(TaskCycle.weekly, total: 3, completed: 3);
      verifyNoMoreInteractions(repository);

      await check(isGranted: true, stored: const NotificationSettings(enableDailyReminder: false));

      verify(() => repository.cancelScheduled(ScheduledNotification.dailyReminder)).called(1);
      verifyWeeklyReminder(notBefore: DateTime(2026, 12, 21));
    });

    test('are rescheduled on the next report after a failure', () async {
      when(
        () => repository.scheduleDaily(
          ScheduledNotification.dailyReminder,
          title: any(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      ).thenThrow(Exception('platform error'));
      await report(TaskCycle.daily, total: 2, completed: 1);
      expect(controller.state.error, isNotNull);

      await report(TaskCycle.daily, total: 2, completed: 1);

      verifyDailyReminder(times: 2);
    });
  });

  group('NotificationSettingsController.updateLocale', () {
    /// Titles of the scheduled notifications, in the order they were scheduled.
    List<String> scheduledTitles() => [
      ...verify(
        () => repository.scheduleDaily(
          any(),
          title: captureAny(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      ).captured.cast<String>(),
      ...verify(
        () => repository.scheduleWeekly(
          any(),
          title: captureAny(named: 'title'),
          body: any(named: 'body'),
          weekday: any(named: 'weekday'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      ).captured.cast<String>(),
    ];

    test('schedules in the language reported before the settings are loaded', () async {
      controller.updateLocale(const Locale('en'));
      await check(isGranted: true);

      expect(scheduledTitles(), ['New day', 'Daily tasks', 'New week', 'Weekly tasks']);
    });

    test('schedules in Russian until a language is reported', () async {
      await check(isGranted: true);

      expect(scheduledTitles(), ['Новый день', 'Ежедневные задачи', 'Новая неделя', 'Еженедельные задачи']);
    });

    test('schedules every notification again when the language changes', () async {
      await check(isGranted: true);
      clearInteractions(repository);

      controller.updateLocale(const Locale('en'));
      await pumpEventQueue();

      expect(scheduledTitles(), ['New day', 'Daily tasks', 'New week', 'Weekly tasks']);
    });

    test('schedules nothing when the same language is reported again', () async {
      controller.updateLocale(const Locale('en'));
      await check(isGranted: true);
      clearInteractions(repository);

      controller.updateLocale(const Locale('en', 'US'));
      await pumpEventQueue();

      verifyNever(
        () => repository.scheduleDaily(
          any(),
          title: any(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      );
    });

    test('only remembers a language reported before the settings are loaded', () async {
      controller.updateLocale(const Locale('en'));
      await pumpEventQueue();

      verifyNever(
        () => repository.scheduleDaily(
          any(),
          title: any(named: 'title'),
          body: any(named: 'body'),
          hour: any(named: 'hour'),
          minute: any(named: 'minute'),
          notBefore: any(named: 'notBefore'),
        ),
      );
    });
  });

  group('NotificationSettingsController.listenToTaps', () {
    late StreamController<NotificationTarget> taps;

    setUp(() {
      taps = StreamController<NotificationTarget>.broadcast();
      when(() => repository.taps).thenAnswer((_) => taps.stream);
      when(() => repository.getLaunchTarget()).thenAnswer((_) async => null);
    });

    tearDown(() => taps.close());

    test('opens the tasks of the notification that launched the application once', () async {
      when(() => repository.getLaunchTarget()).thenAnswer((_) async => NotificationTarget.weekly);

      controller.listenToTaps();
      await pumpEventQueue();
      expect(controller.state.openTarget, NotificationTarget.weekly);

      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => true);
      controller.refreshPermissionStatus();
      await pumpEventQueue();
      expect(controller.state.openTarget, isNull);
    });

    test('opens nothing when the application was not launched by a notification', () async {
      controller.listenToTaps();
      await pumpEventQueue();

      expect(controller.state.openTarget, isNull);
    });

    test('opens the tasks of a notification tapped while the application runs', () async {
      controller.listenToTaps();
      await pumpEventQueue();

      taps.add(NotificationTarget.daily);
      await pumpEventQueue();

      expect(controller.state.openTarget, NotificationTarget.daily);
    });

    test('reads the launch notification and subscribes only on the first call', () async {
      controller
        ..listenToTaps()
        ..listenToTaps();
      await pumpEventQueue();

      verify(() => repository.getLaunchTarget()).called(1);
      verify(() => repository.taps).called(1);
    });

    test('stops listening to taps when disposed', () async {
      final controller = NotificationSettingsController(notificationRepository: repository)..listenToTaps();
      await pumpEventQueue();
      expect(taps.hasListener, isTrue);

      controller.dispose();
      await pumpEventQueue();

      expect(taps.hasListener, isFalse);
    });
  });

  group('NotificationSettingsController notification times', () {
    void verifyDaily(ScheduledNotification notification, NotificationTime time) => verify(
      () => repository.scheduleDaily(
        notification,
        title: any(named: 'title'),
        body: any(named: 'body'),
        hour: time.hour,
        minute: time.minute,
        notBefore: any(named: 'notBefore'),
      ),
    ).called(1);

    void verifyWeekly(ScheduledNotification notification, int weekday, NotificationTime time) => verify(
      () => repository.scheduleWeekly(
        notification,
        title: any(named: 'title'),
        body: any(named: 'body'),
        weekday: weekday,
        hour: time.hour,
        minute: time.minute,
        notBefore: any(named: 'notBefore'),
      ),
    ).called(1);

    test('stored times are used on start', () async {
      await check(
        isGranted: true,
        stored: const NotificationSettings(
          dayStartTime: NotificationTime(6, 10),
          weekStartTime: NotificationTime(7, 20),
          dailyReminderTimes: [NotificationTime(21, 30)],
          weeklyReminderTimes: [NotificationTime(17, 40)],
          requestInitialPermissions: false,
        ),
      );

      verifyDaily(ScheduledNotification.dayStart, const NotificationTime(6, 10));
      verifyWeekly(ScheduledNotification.weekStart, DateTime.monday, const NotificationTime(7, 20));
      verifyDaily(ScheduledNotification.dailyReminder, const NotificationTime(21, 30));
      verifyWeekly(ScheduledNotification.weeklyReminder, DateTime.sunday, const NotificationTime(17, 40));
    });

    test('a changed time is stored and rescheduled without asking for the permission', () async {
      controller.updateReminderTimes(
        TaskCycle.daily,
        remove: const NotificationTime(20),
        add: const NotificationTime(21, 30),
      );
      await pumpEventQueue();

      verify(
        () => repository.setNotificationSettings(
          const NotificationSettings(dailyReminderTimes: [NotificationTime(21, 30)]),
        ),
      ).called(1);
      verifyDaily(ScheduledNotification.dailyReminder, const NotificationTime(21, 30));
      verifyNever(() => repository.areNotificationsEnabled());
      expect(controller.state.shouldRequestPermission, isFalse);
    });

    test('every reminder time is scheduled and the unused reminders are cancelled', () async {
      await check(
        isGranted: true,
        stored: const NotificationSettings(
          dailyReminderTimes: [NotificationTime(14), NotificationTime(20)],
          weeklyReminderTimes: [NotificationTime(10), NotificationTime(14), NotificationTime(18)],
          requestInitialPermissions: false,
        ),
      );

      verifyDaily(ScheduledNotification.dailyReminder, const NotificationTime(14));
      verifyDaily(ScheduledNotification.dailyReminder2, const NotificationTime(20));
      verifyWeekly(ScheduledNotification.weeklyReminder, DateTime.sunday, const NotificationTime(10));
      verifyWeekly(ScheduledNotification.weeklyReminder2, DateTime.sunday, const NotificationTime(14));
      verifyWeekly(ScheduledNotification.weeklyReminder3, DateTime.sunday, const NotificationTime(18));
      final cancelled = verify(() => repository.cancelScheduled(captureAny())).captured;
      expect(cancelled, [ScheduledNotification.dailyReminder3]);
    });

    test('a completed cycle moves every reminder to the next cycle', () async {
      await check(
        isGranted: true,
        stored: const NotificationSettings(
          dailyReminderTimes: [NotificationTime(14), NotificationTime(20)],
          requestInitialPermissions: false,
        ),
      );
      clearInteractions(repository);

      controller.updateCycleProgress(TaskCycle.daily, total: 2, completed: 2);
      await pumpEventQueue();

      for (final (reminder, hour) in [
        (ScheduledNotification.dailyReminder, 14),
        (ScheduledNotification.dailyReminder2, 20),
      ]) {
        verify(
          () => repository.scheduleDaily(
            reminder,
            title: any(named: 'title'),
            body: any(named: 'body'),
            hour: hour,
            minute: 0,
            notBefore: DateTime(2026, 12, 17),
          ),
        ).called(1);
      }
    });

    test('an added time is stored in ascending order, a removed one cancels its reminder', () async {
      controller.updateReminderTimes(TaskCycle.daily, add: const NotificationTime(14));
      await pumpEventQueue();

      verify(
        () => repository.setNotificationSettings(
          const NotificationSettings(dailyReminderTimes: [NotificationTime(14), NotificationTime(20)]),
        ),
      ).called(1);
      verifyDaily(ScheduledNotification.dailyReminder, const NotificationTime(14));
      verifyDaily(ScheduledNotification.dailyReminder2, const NotificationTime(20));
      clearInteractions(repository);

      controller.updateReminderTimes(TaskCycle.daily, remove: const NotificationTime(14));
      await pumpEventQueue();

      verifyDaily(ScheduledNotification.dailyReminder, const NotificationTime(20));
      verify(() => repository.cancelScheduled(ScheduledNotification.dailyReminder2)).called(1);
    });

    test('two quickly added times are both kept, a duplicate and a fourth time are not', () async {
      controller
        ..updateReminderTimes(TaskCycle.weekly, add: const NotificationTime(10))
        ..updateReminderTimes(TaskCycle.weekly, add: const NotificationTime(18))
        ..updateReminderTimes(TaskCycle.weekly, add: const NotificationTime(14))
        ..updateReminderTimes(TaskCycle.weekly, add: const NotificationTime(16));
      await pumpEventQueue();

      expect(controller.state.notificationSettings.weeklyReminderTimes, const [
        NotificationTime(10),
        NotificationTime(14),
        NotificationTime(18),
      ]);
    });

    test('the last time is not removed', () async {
      controller.updateReminderTimes(TaskCycle.daily, remove: const NotificationTime(20));
      await pumpEventQueue();

      expect(controller.state.notificationSettings.reminderTimesOf(TaskCycle.daily), const [NotificationTime(20)]);
      verifyDaily(ScheduledNotification.dailyReminder, const NotificationTime(20));
    });

    test('two quick time changes are both applied', () async {
      controller
        ..updateNotificationSettings(dayStartTime: const NotificationTime(6))
        ..updateNotificationSettings(weekStartTime: const NotificationTime(7));
      await pumpEventQueue();

      expect(controller.state.notificationSettings.dayStartTime, const NotificationTime(6));
      expect(controller.state.notificationSettings.weekStartTime, const NotificationTime(7));
    });
  });

  group('NotificationSettingsController concurrent operations', () {
    test('applies both of two quick settings updates', () async {
      // Storing is slow, so the second update arrives while the first is still running.
      final firstWrite = Completer<void>();
      var writes = 0;
      when(
        () => repository.setNotificationSettings(any()),
      ).thenAnswer((_) => ++writes == 1 ? firstWrite.future : Future.value());

      controller
        ..updateNotificationSettings(enableDailyTasksNotifications: false)
        ..updateNotificationSettings(enableWeeklyTasksNotifications: false);
      firstWrite.complete();
      await pumpEventQueue();

      expect(controller.state.notificationSettings.enableDailyTasksNotifications, isFalse);
      expect(controller.state.notificationSettings.enableWeeklyTasksNotifications, isFalse);
    });

    test('shows a notification requested while the permission check is running', () async {
      final permission = Completer<bool>();
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) => permission.future);
      when(() => repository.getNotificationSettings()).thenAnswer((_) async => null);
      when(
        () => repository.showNotification(
          title: any(named: 'title'),
          body: any(named: 'body'),
          channel: any(named: 'channel'),
        ),
      ).thenAnswer((_) async {});

      controller
        ..checkNotificationPermissions()
        ..showNotification(title: 'Title', body: 'Body');
      permission.complete(true);
      await pumpEventQueue();

      verify(
        () => repository.showNotification(title: 'Title', body: 'Body', channel: NotificationChannel.general),
      ).called(1);
    });
  });

  group('NotificationSettingsController.refreshPermissionStatus', () {
    test('updates the permission status without asking for the permission', () async {
      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: false));
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => true);

      controller.refreshPermissionStatus();
      await pumpEventQueue();

      expect(controller.state.isPermissionGranted, isTrue);
      expect(controller.state.shouldRequestPermission, isFalse);
      verifyNever(() => repository.requestNotificationsPermission());
    });

    test('keeps the previous status and reports an error when the platform fails', () async {
      when(() => repository.areNotificationsEnabled()).thenThrow(Exception('platform error'));

      controller.refreshPermissionStatus();
      await pumpEventQueue();

      expect(controller.state.isPermissionGranted, isFalse);
      expect(controller.state.error, isNotNull);
    });
  });

  group('NotificationSettingsController permission dialog', () {
    const allOff = NotificationSettings(
      enableDailyTasksNotifications: false,
      enableWeeklyTasksNotifications: false,
      requestInitialPermissions: false,
    );

    NotificationSettingsController controllerWith(NotificationSettings settings, {required bool isGranted}) {
      final controller = NotificationSettingsController(
        notificationRepository: repository,
        initialState: NotificationSettingsState.idle(notificationSettings: settings, isPermissionGranted: isGranted),
      );
      addTearDown(controller.dispose);
      return controller;
    }

    test('is not requested again after the permission request', () async {
      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: true));
      expect(controller.state.shouldRequestPermission, isTrue);
      when(() => repository.requestNotificationsPermission()).thenAnswer((_) async => false);

      controller.requestNotificationPermissions();
      await pumpEventQueue();

      expect(controller.state.shouldRequestPermission, isFalse);
    });

    test('is requested when notifications are turned on without the permission', () async {
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => false);
      final controller = controllerWith(allOff, isGranted: false)
        ..updateNotificationSettings(enableDailyTasksNotifications: true);
      await pumpEventQueue();

      expect(controller.state.shouldRequestPermission, isTrue);
      expect(controller.state.isPermissionGranted, isFalse);
    });

    test('is not requested when notifications are turned on with the permission granted', () async {
      // The stored state says not granted; the platform reports a permission granted in the system settings.
      when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => true);
      final controller = controllerWith(allOff, isGranted: false)
        ..updateNotificationSettings(enableWeeklyTasksNotifications: true);
      await pumpEventQueue();

      expect(controller.state.shouldRequestPermission, isFalse);
      expect(controller.state.isPermissionGranted, isTrue);
    });

    test('is not requested and the platform is not queried when notifications are turned off', () async {
      final controller = controllerWith(NotificationSettings.defaultSettings, isGranted: false)
        ..updateNotificationSettings(enableDailyTasksNotifications: false);
      await pumpEventQueue();

      expect(controller.state.shouldRequestPermission, isFalse);
      verifyNever(() => repository.areNotificationsEnabled());
    });
  });

  group('NotificationSettingsController.updateTaskReminders', () {
    final task = TaskReminder(kind: TaskReminderKind.task, title: 'Milk', at: DateTime(2027, 1, 2, 15));
    final categoryEnd = TaskReminder(kind: TaskReminderKind.categoryEnd, title: 'Shopping', at: DateTime(2027, 1, 3));
    const taskBody = 'Пора выполнить задачу.';
    const categoryBody = 'Сегодня последний день категории.';

    List<List<TaskNotification>> scheduled() =>
        verify(() => repository.scheduleTaskNotifications(captureAny())).captured.cast<List<TaskNotification>>();

    Future<void> report(List<TaskReminder> reminders) async {
      controller.updateTaskReminders(reminders);
      await pumpEventQueue();
    }

    test('schedules tasks at their time and categories at the start of day time', () async {
      await check(isGranted: true, stored: const NotificationSettings(dayStartTime: NotificationTime(7, 30)));

      await report([
        task,
        TaskReminder(kind: TaskReminderKind.task, title: 'Bread', description: 'Rye', at: DateTime(2027, 1, 2, 16)),
        categoryEnd,
      ]);

      expect(scheduled().single, [
        (at: DateTime(2027, 1, 2, 15), title: 'Milk', body: taskBody),
        (at: DateTime(2027, 1, 2, 16), title: 'Bread', body: 'Rye'),
        (at: DateTime(2027, 1, 3, 7, 30), title: 'Shopping', body: categoryBody),
      ]);
    });

    test('keeps the queue until reminders are reported, and ignores an unchanged report', () async {
      await check(isGranted: true);
      verifyNever(() => repository.scheduleTaskNotifications(any()));

      await report([task]);
      await report([task]);
      expect(scheduled(), hasLength(1));
    });

    test('schedules reminders reported before the settings are loaded once they are', () async {
      await report([task]);
      verifyNever(() => repository.scheduleTaskNotifications(any()));

      await check(isGranted: true);
      expect(scheduled().single, hasLength(1));
    });

    test('cancels them when turned off and schedules them again when turned on', () async {
      await check(isGranted: true);
      await report([task]);
      scheduled();

      controller.updateNotificationSettings(enableCustomTaskReminders: false);
      await pumpEventQueue();
      expect(scheduled().single, isEmpty);

      await report([task, categoryEnd]);
      expect(scheduled().single, isEmpty);

      controller.updateNotificationSettings(enableCustomTaskReminders: true);
      await pumpEventQueue();
      expect(scheduled().single, hasLength(2));
    });

    test('uses the new start of day time and language', () async {
      await check(isGranted: true);
      await report([categoryEnd]);
      scheduled();

      controller.updateNotificationSettings(dayStartTime: const NotificationTime(8));
      await pumpEventQueue();
      expect(scheduled().single.single.at, DateTime(2027, 1, 3, 8));

      controller.updateLocale(const Locale('en'));
      await pumpEventQueue();
      expect(scheduled().single.single.body, 'Today is the last day of this category.');
    });

    test('tries again on the next report after a failure', () async {
      await check(isGranted: true);
      when(() => repository.scheduleTaskNotifications(any())).thenThrow(Exception('failed'));
      await report([task]);
      expect(controller.state.error, isNotNull);

      when(() => repository.scheduleTaskNotifications(any())).thenAnswer((_) async {});
      await report([task]);
      expect(controller.state.error, isNull);
      expect(scheduled(), hasLength(2));
    });
  });
}
