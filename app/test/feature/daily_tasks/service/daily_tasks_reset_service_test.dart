import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:daily_tasks/src/feature/daily_tasks/service/daily_tasks_reset_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}

final _now = DateTime(2026, 12, 14, 10);

void main() {
  late _MockDailyTasksRepository repository;

  setUp(() {
    repository = _MockDailyTasksRepository();
    when(() => repository.resetDailyTasks()).thenAnswer((_) async {});
    when(() => repository.setLastResetDate(any())).thenAnswer((_) async {});
  });

  DailyTasksResetService serviceAt(DateTime now, {DateTime? lastReset}) {
    when(() => repository.getLastResetDate()).thenAnswer((_) async => lastReset?.millisecondsSinceEpoch);
    return DailyTasksResetService(dailyTasksRepository: repository, now: () => now);
  }

  group('DailyTasksResetService.resetTasksIfNewDay', () {
    test('resets tasks that were never reset and stores the reset time', () async {
      await serviceAt(_now).resetTasksIfNewDay();

      verify(() => repository.resetDailyTasks()).called(1);
      verify(() => repository.setLastResetDate(_now.millisecondsSinceEpoch)).called(1);
    });

    test('does not reset later on the same day', () async {
      await serviceAt(DateTime(2026, 12, 14, 23, 59), lastReset: DateTime(2026, 12, 14, 0, 1)).resetTasksIfNewDay();

      verifyNever(() => repository.resetDailyTasks());
    });

    test('resets on the next day', () async {
      await serviceAt(DateTime(2026, 12, 15, 0, 1), lastReset: DateTime(2026, 12, 14, 23, 59)).resetTasksIfNewDay();

      verify(() => repository.resetDailyTasks()).called(1);
    });

    test('resets on the same date a year later', () async {
      await serviceAt(_now, lastReset: DateTime(2025, 12, 14, 10)).resetTasksIfNewDay();

      verify(() => repository.resetDailyTasks()).called(1);
    });
  });

  test('delayUntilNextReset is the time until the next midnight', () {
    expect(serviceAt(DateTime(2026, 12, 14, 22)).delayUntilNextReset, const Duration(hours: 2));
  });

  test('handleService does not reset tasks when resets are turned off', () async {
    final service = serviceAt(_now);

    await service.handleService(shouldReset: false);

    verifyNever(() => repository.resetDailyTasks());
    service.dispose();
  });

  group('DailyTasksResetService.resets', () {
    test('emits after a reset', () async {
      final service = serviceAt(DateTime(2026, 12, 15, 0, 1), lastReset: _now);
      final resets = <void>[];
      service.resets.listen(resets.add);

      await service.resetTasksIfNewDay();
      await pumpEventQueue();

      expect(resets, hasLength(1));
      service.dispose();
    });

    test('does not emit when no reset is due', () async {
      final service = serviceAt(_now, lastReset: _now);
      final resets = <void>[];
      service.resets.listen(resets.add);

      await service.resetTasksIfNewDay();
      await pumpEventQueue();

      expect(resets, isEmpty);
      service.dispose();
    });
  });

  group('DailyTasksResetService.resume', () {
    test('resets tasks when a new day started while resets are turned on', () async {
      var now = _now;
      when(() => repository.getLastResetDate()).thenAnswer((_) async => _now.millisecondsSinceEpoch);
      final service = DailyTasksResetService(dailyTasksRepository: repository, now: () => now);
      await service.handleService(shouldReset: true);
      verifyNever(() => repository.resetDailyTasks());

      now = DateTime(2026, 12, 15, 0, 1);
      await service.resume();

      verify(() => repository.resetDailyTasks()).called(1);
      service.dispose();
    });

    test('does nothing while resets are turned off', () async {
      final service = serviceAt(DateTime(2026, 12, 15, 0, 1), lastReset: _now);
      await service.handleService(shouldReset: false);

      await service.resume();

      verifyNever(() => repository.resetDailyTasks());
      service.dispose();
    });
  });
}
