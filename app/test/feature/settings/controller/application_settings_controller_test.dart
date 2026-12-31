import 'dart:async';
import 'dart:ui' show Locale;

import 'package:daily_tasks/src/feature/settings/controller/application_settings_controller.dart';
import 'package:daily_tasks/src/feature/settings/data/application_settings_repository.dart';
import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApplicationSettingsRepository extends Mock implements ApplicationSettingsRepository {}

const _russian = ApplicationSettings(locale: Locale('ru'));

void main() {
  late _MockApplicationSettingsRepository repository;
  late ApplicationSettingsController controller;

  setUpAll(() => registerFallbackValue(const ApplicationSettings()));

  setUp(() {
    repository = _MockApplicationSettingsRepository();
    controller = ApplicationSettingsController(
      applicationSettingsRepository: repository,
    );
  });

  tearDown(() {
    controller.dispose();
  });

  group('ApplicationSettingsController', () {
    test('updateApplicationSettings stores the settings and exposes them in the state', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});

      controller.updateApplicationSettings(locale: const Locale('ru'));
      await pumpEventQueue();

      verify(() => repository.setApplicationSettings(_russian)).called(1);
      expect(controller.state, isA<ApplicationSettingState$Idle>());
      expect(controller.state.applicationSettings, _russian);
      expect(controller.state.error, isNull);
    });

    test('followDeviceLanguage removes the stored language and keeps the other settings', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});
      when(() => repository.removeLocale()).thenAnswer((_) async {});
      controller.updateApplicationSettings(
        locale: const Locale('ru'),
        textScale: 1.5,
      );
      await pumpEventQueue();

      controller.followDeviceLanguage();
      await pumpEventQueue();

      verify(() => repository.removeLocale()).called(1);
      expect(controller.state.applicationSettings?.locale, isNull);
      expect(controller.state.applicationSettings?.textScale, 1.5);
      expect(controller.state.error, isNull);
    });

    test('keeps the previous settings and reports an error when storing fails', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});
      controller.updateApplicationSettings(locale: const Locale('ru'));
      await pumpEventQueue();

      when(() => repository.setApplicationSettings(any())).thenThrow(Exception('storage is unavailable'));
      controller.updateApplicationSettings(textScale: 2);
      await pumpEventQueue();

      expect(controller.state.applicationSettings, _russian);
      expect(controller.state.error, isNotNull);
    });

    test('applies both of two quick settings updates', () async {
      // Storing is slow, so the second update arrives while the first is still running.
      final firstWrite = Completer<void>();
      var writes = 0;
      when(
        () => repository.setApplicationSettings(any()),
      ).thenAnswer((_) => ++writes == 1 ? firstWrite.future : Future.value());

      controller
        ..updateApplicationSettings(locale: const Locale('ru'))
        ..updateApplicationSettings(textScale: 1.5);
      firstWrite.complete();
      await pumpEventQueue();

      const both = ApplicationSettings(locale: Locale('ru'), textScale: 1.5);
      expect(controller.state.applicationSettings, both);
      verify(() => repository.setApplicationSettings(both)).called(1);
    });
  });
}
