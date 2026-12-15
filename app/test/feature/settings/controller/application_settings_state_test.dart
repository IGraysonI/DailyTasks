import 'package:daily_tasks/src/feature/settings/controller/application_settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApplicationSettingsState.copyWith', () {
    test('keeps an idle state idle and keeps its error', () {
      const state = ApplicationSettingsState.idle(applicationSettings: null, error: 'error');

      final copy = state.copyWith(message: 'copied');

      expect(copy.isIdle, isTrue);
      expect(copy.message, 'copied');
      expect(copy.error, 'error');
    });

    test('keeps a processing state processing', () {
      const state = ApplicationSettingsState.processing(applicationSettings: null);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isProcessing, isTrue);
      expect(copy.message, 'copied');
    });
  });
}
