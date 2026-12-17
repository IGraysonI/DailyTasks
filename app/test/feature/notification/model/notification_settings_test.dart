import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NotificationSettings describes itself with set and unset values', () {
    expect(NotificationSettings.defaultSettings.toString, returnsNormally);
    expect(const NotificationSettings().toString, returnsNormally);
  });
}
