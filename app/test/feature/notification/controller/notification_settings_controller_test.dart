import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_repository.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotificationRepository extends Mock implements NotificationRepository {}

void main() {
  late _MockNotificationRepository repository;
  late NotificationSettingsController controller;

  setUpAll(() {
    registerFallbackValue(const NotificationSettings());
    registerFallbackValue(NotificationChannel.general);
  });

  setUp(() {
    repository = _MockNotificationRepository();
    when(() => repository.setNotificationSettings(any())).thenAnswer((_) async {});
    controller = NotificationSettingsController(notificationRepository: repository);
  });

  tearDown(() => controller.dispose());

  Future<void> check({required bool isGranted, NotificationSettings? stored}) async {
    when(() => repository.areNotificationsEnabled()).thenAnswer((_) async => isGranted);
    when(() => repository.getNotificationSettings()).thenAnswer((_) async => stored);
    controller.checkNotificationPermissions();
    await pumpEventQueue();
  }

  group('NotificationSettingsController.checkNotificationPermissions', () {
    test('requests permission on the first launch and clears the first launch flag', () async {
      await check(isGranted: false, stored: const NotificationSettings(requestInitialPermissions: true));

      expect(controller.state.notificationSettings.shouldRequestPermission, isTrue);
      verify(
        () => repository.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false)),
      ).called(1);
    });

    test('requests permission when daily or weekly notifications are enabled', () async {
      await check(
        isGranted: false,
        stored: const NotificationSettings(enableWeeklyTasksNotifications: true, requestInitialPermissions: false),
      );

      expect(controller.state.notificationSettings.shouldRequestPermission, isTrue);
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

      expect(controller.state.notificationSettings.shouldRequestPermission, isFalse);
    });

    test('requests permission on a fresh install and stores the cleared first launch flag', () async {
      await check(isGranted: false);

      expect(controller.state.notificationSettings.shouldRequestPermission, isTrue);
      expect(controller.state.notificationSettings.requestInitialPermissions, isFalse);
      verify(
        () => repository.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false)),
      ).called(1);
    });

    test('treats a missing first launch flag as the first launch when other settings are stored', () async {
      await check(isGranted: false, stored: const NotificationSettings(enableDailyTasksNotifications: false));

      expect(controller.state.notificationSettings.shouldRequestPermission, isTrue);
      verify(
        () => repository.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false)),
      ).called(1);
    });

    test('does not request a granted permission and still clears the first launch flag', () async {
      await check(isGranted: true, stored: const NotificationSettings(requestInitialPermissions: true));

      expect(controller.state.notificationSettings.shouldRequestPermission, isFalse);
      expect(controller.state.notificationSettings.isAndroidPermissionGranted, isTrue);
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

  group('NotificationSettingsController', () {
    test('requestNotificationPermissions stores the result of the request', () async {
      when(() => repository.requestNotificationsPermission()).thenAnswer((_) async => true);

      controller.requestNotificationPermissions();
      await pumpEventQueue();

      expect(controller.state.notificationSettings.isAndroidPermissionGranted, isTrue);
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
      const settings = NotificationSettings(enableDailyTasksNotifications: false);

      controller.updateNotificationSettings(settings);
      await pumpEventQueue();

      verify(() => repository.setNotificationSettings(settings)).called(1);
      expect(controller.state.notificationSettings, settings);
    });

    test('keeps the previous settings and reports an error when storing fails', () async {
      when(() => repository.setNotificationSettings(any())).thenThrow(Exception('storage is unavailable'));

      controller.updateNotificationSettings(const NotificationSettings(enableDailyTasksNotifications: false));
      await pumpEventQueue();

      expect(controller.state.notificationSettings, NotificationSettings.defaultSettings);
      expect(controller.state.error, isNotNull);
    });
  });
}
