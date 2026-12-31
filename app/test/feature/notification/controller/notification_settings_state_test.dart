import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationSettingsState.copyWith', () {
    test('keeps an idle state idle with its error and permission request', () {
      const state = NotificationSettingsState.idle(
        notificationSettings: NotificationSettings.defaultSettings,
        isPermissionGranted: false,
        shouldRequestPermission: true,
        error: 'error',
      );

      final copy = state.copyWith(isPermissionGranted: true, message: 'copied');

      expect(copy.isIdle, isTrue);
      expect(copy.isPermissionGranted, isTrue);
      expect(copy.shouldRequestPermission, isTrue);
      expect(copy.message, 'copied');
      expect(copy.error, 'error');
    });

    test('keeps a processing state processing', () {
      const state = NotificationSettingsState.processing(
        notificationSettings: NotificationSettings.defaultSettings,
        isPermissionGranted: false,
      );

      final copy = state.copyWith(message: 'copied');

      expect(copy.isProcessing, isTrue);
      expect(copy.message, 'copied');
    });
  });
}
