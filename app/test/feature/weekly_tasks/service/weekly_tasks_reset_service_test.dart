import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_datasource.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/service/weekly_tasks_reset_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWeeklyTasksDatasource extends Mock implements WeeklyTasksDatasource {}

// 2026-12-14 is a Monday.
final _monday = DateTime(2026, 12, 14, 10);

void main() {
  late _MockWeeklyTasksDatasource datasource;

  setUp(() {
    datasource = _MockWeeklyTasksDatasource();
    when(() => datasource.resetWeeklyTasks()).thenAnswer((_) async {});
    when(() => datasource.setLastResetDate(any())).thenAnswer((_) async {});
  });

  WeeklyTasksResetService serviceAt(DateTime now, {DateTime? lastReset}) {
    when(() => datasource.getLastResetDate()).thenAnswer((_) async => lastReset?.millisecondsSinceEpoch);
    return WeeklyTasksResetService(weeklyTasksDatasource: datasource, now: () => now);
  }

  group('WeeklyTasksResetService.resetTasksIfNewWeek', () {
    test('resets tasks that were never reset and stores the reset time', () async {
      await serviceAt(_monday).resetTasksIfNewWeek();

      verify(() => datasource.resetWeeklyTasks()).called(1);
      verify(() => datasource.setLastResetDate(_monday.millisecondsSinceEpoch)).called(1);
    });

    test('does not reset on the next day of the same week', () async {
      await serviceAt(DateTime(2026, 12, 15, 9), lastReset: _monday).resetTasksIfNewWeek();

      verifyNever(() => datasource.resetWeeklyTasks());
    });

    test('does not reset on the last day of the same week', () async {
      await serviceAt(DateTime(2026, 12, 20, 23, 59), lastReset: _monday).resetTasksIfNewWeek();

      verifyNever(() => datasource.resetWeeklyTasks());
    });

    test('resets on Monday of the next week', () async {
      await serviceAt(_monday, lastReset: DateTime(2026, 12, 7, 10)).resetTasksIfNewWeek();

      verify(() => datasource.resetWeeklyTasks()).called(1);
    });

    test('resets on Monday after a reset late on Sunday', () async {
      await serviceAt(DateTime(2026, 12, 14, 0, 1), lastReset: DateTime(2026, 12, 13, 23)).resetTasksIfNewWeek();

      verify(() => datasource.resetWeeklyTasks()).called(1);
    });

    test('does not reset within a week that spans the new year', () async {
      // Monday 2026-12-28 starts the week; Friday 2027-01-01 is in the same week.
      await serviceAt(DateTime(2027, 1, 1, 12), lastReset: DateTime(2026, 12, 30, 12)).resetTasksIfNewWeek();

      verifyNever(() => datasource.resetWeeklyTasks());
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

    verifyNever(() => datasource.resetWeeklyTasks());
    service.dispose();
  });
}
