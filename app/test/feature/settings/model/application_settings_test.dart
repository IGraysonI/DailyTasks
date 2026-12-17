import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ApplicationSettings describes itself with set and unset values', () {
    expect(ApplicationSettings.defaultSettings.toString, returnsNormally);
    expect(const ApplicationSettings().toString, returnsNormally);
  });
}
