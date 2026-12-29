import 'package:daily_tasks/src/feature/notification/data/notification_settings_datasource.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late NotificationSettingsDatasource datasource;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    datasource = NotificationSettingsDatasourceImpl(await SharedPreferences.getInstance());
  });

  group('NotificationSettingsDatasource', () {
    test('returns null when nothing is stored', () async {
      expect(await datasource.getNotificationSettings(), isNull);
    });

    test('stores and reads all persisted fields', () async {
      const settings = NotificationSettings(
        enableDailyTasksNotifications: true,
        enableWeeklyTasksNotifications: false,
        enableDailyReminder: false,
        enableCustomTaskReminders: false,
        enableWeeklyReminder: true,
        dayStartTime: NotificationTime(0),
        weekStartTime: NotificationTime(7, 5),
        dailyReminderTimes: [NotificationTime(14), NotificationTime(23, 59)],
        weeklyReminderTimes: [NotificationTime(17, 30)],
        requestInitialPermissions: false,
        isFirstNotificationShown: true,
      );

      await datasource.setNotificationSettings(settings);

      expect(await datasource.getNotificationSettings(), settings);
    });

    test('reads a stored value that is not a time of day as missing', () async {
      SharedPreferences.setMockInitialValues({
        'notification_settings.dayStartTime': 24 * 60,
        'notification_settings.weekStartTime': -1,
        'notification_settings.dailyReminderTime': 21 * 60 + 30,
      });
      datasource = NotificationSettingsDatasourceImpl(await SharedPreferences.getInstance());

      expect(
        await datasource.getNotificationSettings(),
        const NotificationSettings(dailyReminderTimes: [NotificationTime(21, 30)]),
      );
    });

    test('a stored list replaces the single time of an earlier version, invalid times are skipped', () async {
      SharedPreferences.setMockInitialValues({
        'notification_settings.dailyReminderTime': 21 * 60,
        'notification_settings.dailyReminderTimes': ['${14 * 60}', 'x', '${24 * 60}', '${20 * 60}'],
        'notification_settings.weeklyReminderTime': 17 * 60,
        'notification_settings.weeklyReminderTimes': <String>[],
      });
      datasource = NotificationSettingsDatasourceImpl(await SharedPreferences.getInstance());

      expect(
        await datasource.getNotificationSettings(),
        const NotificationSettings(
          dailyReminderTimes: [NotificationTime(14), NotificationTime(20)],
          weeklyReminderTimes: [NotificationTime(17)],
        ),
      );
    });

    test('keeps stored values that the new settings leave null', () async {
      await datasource.setNotificationSettings(
        const NotificationSettings(enableDailyTasksNotifications: true, requestInitialPermissions: true),
      );

      await datasource.setNotificationSettings(const NotificationSettings(requestInitialPermissions: false));

      final settings = await datasource.getNotificationSettings();
      expect(settings?.enableDailyTasksNotifications, isTrue);
      expect(settings?.requestInitialPermissions, isFalse);
    });
  });
}
