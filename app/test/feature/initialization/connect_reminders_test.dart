import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_repository.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:daily_tasks/src/feature/initialization/connect_reminders.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_repository.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/task_notification.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../custom_tasks/fake_custom_tasks_repository.dart';

class _MockNotificationRepository extends Mock implements NotificationRepository {}

class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}

class _MockWeeklyTasksRepository extends Mock implements WeeklyTasksRepository {}

class _MockCustomTasksRepository extends Mock implements CustomTasksRepository {}

void main() {
  setUpAll(() => registerFallbackValue(DateTime(2026)));

  late _MockNotificationRepository notifications;
  late _MockDailyTasksRepository daily;
  late _MockWeeklyTasksRepository weekly;

  setUpAll(() => registerFallbackValue(ScheduledNotification.dayStart));

  setUp(() {
    notifications = _MockNotificationRepository();
    daily = _MockDailyTasksRepository();
    weekly = _MockWeeklyTasksRepository();
    when(() => notifications.isAvailable).thenReturn(true);
    when(() => notifications.requiresFirstNotification).thenReturn(false);
    when(() => notifications.areNotificationsEnabled()).thenAnswer((_) async => true);
    when(
      () => notifications.getNotificationSettings(),
    ).thenAnswer((_) async => const NotificationSettings(requestInitialPermissions: false));
    when(
      () => notifications.scheduleDaily(
        any(),
        title: any(named: 'title'),
        body: any(named: 'body'),
        hour: any(named: 'hour'),
        minute: any(named: 'minute'),
        notBefore: any(named: 'notBefore'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => notifications.scheduleWeekly(
        any(),
        title: any(named: 'title'),
        body: any(named: 'body'),
        weekday: any(named: 'weekday'),
        hour: any(named: 'hour'),
        minute: any(named: 'minute'),
        notBefore: any(named: 'notBefore'),
      ),
    ).thenAnswer((_) async {});
    when(() => notifications.cancelScheduled(any())).thenAnswer((_) async {});
    when(() => notifications.scheduleTaskNotifications(any())).thenAnswer((_) async {});
  });

  Future<(DailyTasksController, WeeklyTasksController, CustomTasksController)> connect(
    CustomTasksRepository custom,
  ) async {
    final controller = NotificationSettingsController(notificationRepository: notifications);
    final dailyTasks = DailyTasksController(dailyTasksRepository: daily);
    final weeklyTasks = WeeklyTasksController(weeklyTasksRepository: weekly);
    final customTasks = CustomTasksController(customTasksRepository: custom);
    for (final item in [controller, dailyTasks, weeklyTasks, customTasks]) {
      addTearDown(item.dispose);
    }
    connectReminders(
      notifications: controller,
      dailyTasks: dailyTasks,
      weeklyTasks: weeklyTasks,
      customTasks: customTasks,
    );
    controller.checkNotificationPermissions();
    await pumpEventQueue();
    clearInteractions(notifications);
    return (dailyTasks, weeklyTasks, customTasks);
  }

  test('a failed load of any list does not touch the reminders', () async {
    final custom = _MockCustomTasksRepository();
    when(() => daily.getDailyTasks(day: any(named: 'day'))).thenThrow(Exception('database is closed'));
    when(() => weekly.getWeeklyTasks(week: any(named: 'week'))).thenThrow(Exception('database is closed'));
    when(custom.getTasks).thenThrow(Exception('database is closed'));
    final (dailyTasks, weeklyTasks, customTasks) = await connect(custom);

    dailyTasks.fetchDailyTasks();
    weeklyTasks.fetchWeeklyTasks();
    customTasks.fetch();
    await pumpEventQueue();

    expect([dailyTasks.state.error, weeklyTasks.state.error, customTasks.state.error], everyElement(isNotNull));
    verifyNever(() => notifications.cancelScheduled(any()));
    verifyNever(() => notifications.scheduleTaskNotifications(any()));
  });

  test('unfinished tasks with a time and end dates of open categories are reported', () async {
    final custom = FakeCustomTasksRepository();
    final time = DateTime(2100, 1, 2, 15);
    final shopping = custom.addCategory('Shopping', endDate: DateTime(2100, 1, 3));
    final trip = custom.addCategory('Trip', endDate: DateTime(2100, 1, 4), isCompleted: true);
    custom
      ..addCategory('Work')
      ..addTask('Milk', categoryId: shopping, dueAt: time)
      ..addTask('Bread', categoryId: shopping, dueAt: time, isCompleted: true)
      ..addTask('Tickets', categoryId: trip, dueAt: time)
      ..addTask('Report');
    final (_, _, customTasks) = await connect(custom);

    customTasks.fetch();
    await pumpEventQueue();

    final reported =
        verify(() => notifications.scheduleTaskNotifications(captureAny())).captured.single as List<TaskNotification>;
    expect(reported.map((item) => item.title), ['Milk', 'Shopping']);
    expect(reported.map((item) => item.at), [time, DateTime(2100, 1, 3, 9)]);

    customTasks.toggleTask(custom.tasks.first.id);
    await pumpEventQueue();
    final afterCompletion =
        verify(() => notifications.scheduleTaskNotifications(captureAny())).captured.single as List<TaskNotification>;
    expect(afterCompletion.map((item) => item.title), ['Shopping']);
  });
}
