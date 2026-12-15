import 'package:daily_tasks/src/feature/notification/data/notification_settings_datasource.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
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
        requestInitialPermissions: false,
      );

      await datasource.setNotificationSettings(settings);

      expect(await datasource.getNotificationSettings(), settings);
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

    test('does not store the runtime permission fields', () async {
      await datasource.setNotificationSettings(
        const NotificationSettings(
          enableDailyTasksNotifications: true,
          isAndroidPermissionGranted: true,
          shouldRequestPermission: true,
        ),
      );

      final settings = await datasource.getNotificationSettings();
      expect(settings?.isAndroidPermissionGranted, isNull);
      expect(settings?.shouldRequestPermission, isNull);
    });
  });
}
