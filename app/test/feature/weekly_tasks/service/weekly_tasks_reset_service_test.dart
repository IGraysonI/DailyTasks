import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/service/weekly_tasks_reset_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWeeklyTasksRepository extends Mock implements WeeklyTasksRepository {}

// 2026-12-14 is a Monday.
final _monday = DateTime(2026, 12, 14, 10);

void main() {
  late _MockWeeklyTasksRepository repository;

  setUp(() {
    repository = _MockWeeklyTasksRepository();
    when(() => repository.resetWeeklyTasks()).thenAnswer((_) async {});
    when(() => repository.setLastResetDate(any())).thenAnswer((_) async {});
  });

  WeeklyTasksResetService serviceAt(DateTime now, {DateTime? lastReset}) {
    when(() => repository.getLastResetDate()).thenAnswer((_) async => lastReset?.millisecondsSinceEpoch);
    return WeeklyTasksResetService(weeklyTasksRepository: repository, now: () => now);
  }

  group('WeeklyTasksResetService.resetTasksIfNewWeek', () {
    test('resets tasks that were never reset and stores the reset time', () async {
      await serviceAt(_monday).resetTasksIfNewWeek();

      verify(() => repository.resetWeeklyTasks()).called(1);
      verify(() => repository.setLastResetDate(_monday.millisecondsSinceEpoch)).called(1);
    });

    test('does not reset on the next day of the same week', () async {
      await serviceAt(DateTime(2026, 12, 15, 9), lastReset: _monday).resetTasksIfNewWeek();

      verifyNever(() => repository.resetWeeklyTasks());
    });

    test('does not reset on the last day of the same week', () async {
      await serviceAt(DateTime(2026, 12, 20, 23, 59), lastReset: _monday).resetTasksIfNewWeek();

      verifyNever(() => repository.resetWeeklyTasks());
    });

    test('resets on Monday of the next week', () async {
      await serviceAt(_monday, lastReset: DateTime(2026, 12, 7, 10)).resetTasksIfNewWeek();

      verify(() => repository.resetWeeklyTasks()).called(1);
    });

    test('resets on Monday after a reset late on Sunday', () async {
      await serviceAt(DateTime(2026, 12, 14, 0, 1), lastReset: DateTime(2026, 12, 13, 23)).resetTasksIfNewWeek();

      verify(() => repository.resetWeeklyTasks()).called(1);
    });

    test('does not reset within a week that spans the new year', () async {
      // Monday 2026-12-28 starts the week; Friday 2027-01-01 is in the same week.
      await serviceAt(DateTime(2027, 1, 1, 12), lastReset: DateTime(2026, 12, 30, 12)).resetTasksIfNewWeek();

      verifyNever(() => repository.resetWeeklyTasks());
    });
  });

  group('WeeklyTasksResetService.delayUntilNextReset', () {
    test('is the time until the next Monday midnight on a Monday', () {
      expect(serviceAt(_monday).delayUntilNextReset, const Duration(days: 6, hours: 14));
    });

    test('is the time until midnight on a Sunday evening', () {
      expect(serviceAt(DateTime(2026, 12, 20, 23)).delayUntilNextReset, const Duration(hours: 1));
    });
  });

  test('handleService does not reset tasks when resets are turned off', () async {
    final service = serviceAt(_monday);

    await service.handleService(shouldReset: false);

    verifyNever(() => repository.resetWeeklyTasks());
    service.dispose();
  });

  group('WeeklyTasksResetService.resets', () {
    test('emits after a reset', () async {
      final service = serviceAt(DateTime(2026, 12, 21, 0, 1), lastReset: _monday);
      final resets = <void>[];
      service.resets.listen(resets.add);

      await service.resetTasksIfNewWeek();
      await pumpEventQueue();

      expect(resets, hasLength(1));
      service.dispose();
    });

    test('does not emit when no reset is due', () async {
      final service = serviceAt(_monday, lastReset: _monday);
      final resets = <void>[];
      service.resets.listen(resets.add);

      await service.resetTasksIfNewWeek();
      await pumpEventQueue();

      expect(resets, isEmpty);
      service.dispose();
    });
  });

  group('WeeklyTasksResetService.resume', () {
    test('resets tasks when a new week started while resets are turned on', () async {
      var now = _monday;
      when(() => repository.getLastResetDate()).thenAnswer((_) async => _monday.millisecondsSinceEpoch);
      final service = WeeklyTasksResetService(weeklyTasksRepository: repository, now: () => now);
      await service.handleService(shouldReset: true);
      verifyNever(() => repository.resetWeeklyTasks());

      now = DateTime(2026, 12, 21, 0, 1);
      await service.resume();

      verify(() => repository.resetWeeklyTasks()).called(1);
      service.dispose();
    });

    test('does nothing while resets are turned off', () async {
      final service = serviceAt(DateTime(2026, 12, 21, 0, 1), lastReset: _monday);
      await service.handleService(shouldReset: false);

      await service.resume();

      verifyNever(() => repository.resetWeeklyTasks());
      service.dispose();
    });
  });
}
