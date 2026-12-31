import 'dart:async';
import 'dart:ui' show Locale;

import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:daily_tasks/src/feature/daily_tasks/service/daily_tasks_reset_service.dart';
import 'package:daily_tasks/src/feature/settings/controller/application_settings_controller.dart';
import 'package:daily_tasks/src/feature/settings/data/application_settings_repository.dart';
import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/service/weekly_tasks_reset_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApplicationSettingsRepository extends Mock implements ApplicationSettingsRepository {}

class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}

class _MockWeeklyTasksRepository extends Mock implements WeeklyTasksRepository {}

const _noReset = ApplicationSettings(resetDailyTasksOnNewDayStart: false, resetWeeklyTasksOnNewWeekStart: false);

void main() {
  late _MockApplicationSettingsRepository repository;
  late _MockDailyTasksRepository dailyTasksRepository;
  late _MockWeeklyTasksRepository weeklyTasksRepository;
  // The reset services are final classes and cannot be mocked; they run for real over mocked datasources.
  late DailyTasksResetService dailyTasksResetService;
  late WeeklyTasksResetService weeklyTasksResetService;
  late ApplicationSettingsController controller;

  setUpAll(() => registerFallbackValue(const ApplicationSettings()));

  setUp(() {
    repository = _MockApplicationSettingsRepository();
    dailyTasksRepository = _MockDailyTasksRepository();
    weeklyTasksRepository = _MockWeeklyTasksRepository();
    dailyTasksResetService = DailyTasksResetService(dailyTasksRepository: dailyTasksRepository);
    weeklyTasksResetService = WeeklyTasksResetService(weeklyTasksRepository: weeklyTasksRepository);
    controller = ApplicationSettingsController(
      applicationSettingsRepository: repository,
      dailyTasksResetService: dailyTasksResetService,
      weeklyTasksResetService: weeklyTasksResetService,
    );
  });

  tearDown(() {
    controller.dispose();
    dailyTasksResetService.dispose();
    weeklyTasksResetService.dispose();
  });

  group('ApplicationSettingsController', () {
    test('updateApplicationSettings stores the settings and exposes them in the state', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});

      controller.updateApplicationSettings(resetDailyTasksOnNewDayStart: false, resetWeeklyTasksOnNewWeekStart: false);
      await pumpEventQueue();

      verify(() => repository.setApplicationSettings(_noReset)).called(1);
      expect(controller.state, isA<ApplicationSettingState$Idle>());
      expect(controller.state.applicationSettings, _noReset);
      expect(controller.state.error, isNull);
    });

    test('does not reset tasks when resets are turned off', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});

      controller.updateApplicationSettings(resetDailyTasksOnNewDayStart: false, resetWeeklyTasksOnNewWeekStart: false);
      await pumpEventQueue();

      verifyNever(() => dailyTasksRepository.resetDailyTasks());
      verifyNever(() => weeklyTasksRepository.resetWeeklyTasks());
    });

    test('resets tasks that were never reset when resets are turned on', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});
      when(() => dailyTasksRepository.getLastResetDate()).thenAnswer((_) async => null);
      when(() => dailyTasksRepository.resetDailyTasks()).thenAnswer((_) async {});
      when(() => dailyTasksRepository.setLastResetDate(any())).thenAnswer((_) async {});
      when(() => weeklyTasksRepository.getLastResetDate()).thenAnswer((_) async => null);
      when(() => weeklyTasksRepository.resetWeeklyTasks()).thenAnswer((_) async {});
      when(() => weeklyTasksRepository.setLastResetDate(any())).thenAnswer((_) async {});

      controller.updateApplicationSettings(resetDailyTasksOnNewDayStart: true, resetWeeklyTasksOnNewWeekStart: true);
      await pumpEventQueue();

      // Wiring only; reset rules are covered by the reset service tests.
      verify(() => dailyTasksRepository.resetDailyTasks()).called(1);
      verify(() => weeklyTasksRepository.resetWeeklyTasks()).called(1);
    });

    test('followDeviceLanguage removes the stored language and keeps the other settings', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});
      when(() => repository.removeLocale()).thenAnswer((_) async {});
      // Resets off, so the reset services stay idle.
      controller.updateApplicationSettings(
        locale: const Locale('ru'),
        textScale: 1.5,
        resetDailyTasksOnNewDayStart: false,
        resetWeeklyTasksOnNewWeekStart: false,
      );
      await pumpEventQueue();

      controller.followDeviceLanguage();
      await pumpEventQueue();

      verify(() => repository.removeLocale()).called(1);
      expect(controller.state.applicationSettings?.locale, isNull);
      expect(controller.state.applicationSettings?.textScale, 1.5);
      expect(controller.state.error, isNull);
    });

    test('fetchServiceStatuses applies the settings without storing them', () async {
      await controller.fetchServiceStatuses(_noReset);
      await pumpEventQueue();

      verifyNever(() => repository.setApplicationSettings(any()));
      expect(controller.state.applicationSettings, _noReset);
    });

    test('keeps the previous settings and reports an error when storing fails', () async {
      when(() => repository.setApplicationSettings(any())).thenAnswer((_) async {});
      controller.updateApplicationSettings(resetDailyTasksOnNewDayStart: false, resetWeeklyTasksOnNewWeekStart: false);
      await pumpEventQueue();

      when(() => repository.setApplicationSettings(any())).thenThrow(Exception('storage is unavailable'));
      controller.updateApplicationSettings(textScale: 2);
      await pumpEventQueue();

      expect(controller.state.applicationSettings, _noReset);
      expect(controller.state.error, isNotNull);
    });

    test('applies both of two quick settings updates', () async {
      // Storing is slow, so the second update arrives while the first is still running.
      final firstWrite = Completer<void>();
      var writes = 0;
      when(
        () => repository.setApplicationSettings(any()),
      ).thenAnswer((_) => ++writes == 1 ? firstWrite.future : Future.value());
      // The first update leaves the weekly reset on; a reset done today keeps the service from resetting.
      when(
        () => weeklyTasksRepository.getLastResetDate(),
      ).thenAnswer((_) async => DateTime.now().millisecondsSinceEpoch);

      controller
        ..updateApplicationSettings(resetDailyTasksOnNewDayStart: false)
        ..updateApplicationSettings(resetWeeklyTasksOnNewWeekStart: false);
      firstWrite.complete();
      await pumpEventQueue();

      expect(controller.state.applicationSettings, _noReset);
      verify(() => repository.setApplicationSettings(_noReset)).called(1);
    });
  });
}
