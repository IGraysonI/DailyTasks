import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_datasource.dart';
import 'package:daily_tasks/src/feature/daily_tasks/service/daily_tasks_reset_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyTasksDatasource extends Mock implements DailyTasksDatasource {}

final _now = DateTime(2026, 12, 14, 10);

void main() {
  late _MockDailyTasksDatasource datasource;

  setUp(() {
    datasource = _MockDailyTasksDatasource();
    when(() => datasource.resetDailyTasks()).thenAnswer((_) async {});
    when(() => datasource.setLastResetDate(any())).thenAnswer((_) async {});
  });

  DailyTasksResetService serviceAt(DateTime now, {DateTime? lastReset}) {
    when(() => datasource.getLastResetDate()).thenAnswer((_) async => lastReset?.millisecondsSinceEpoch);
    return DailyTasksResetService(dailyTasksDatasource: datasource, now: () => now);
  }

  group('DailyTasksResetService.resetTasksIfNewDay', () {
    test('resets tasks that were never reset and stores the reset time', () async {
      await serviceAt(_now).resetTasksIfNewDay();

      verify(() => datasource.resetDailyTasks()).called(1);
      verify(() => datasource.setLastResetDate(_now.millisecondsSinceEpoch)).called(1);
    });

    test('does not reset later on the same day', () async {
      await serviceAt(DateTime(2026, 12, 14, 23, 59), lastReset: DateTime(2026, 12, 14, 0, 1)).resetTasksIfNewDay();

      verifyNever(() => datasource.resetDailyTasks());
    });

    test('resets on the next day', () async {
      await serviceAt(DateTime(2026, 12, 15, 0, 1), lastReset: DateTime(2026, 12, 14, 23, 59)).resetTasksIfNewDay();

      verify(() => datasource.resetDailyTasks()).called(1);
    });

    test('resets on the same date a year later', () async {
      await serviceAt(_now, lastReset: DateTime(2025, 12, 14, 10)).resetTasksIfNewDay();

      verify(() => datasource.resetDailyTasks()).called(1);
    });
  });

  test('delayUntilNextReset is the time until the next midnight', () {
    expect(serviceAt(DateTime(2026, 12, 14, 22)).delayUntilNextReset, const Duration(hours: 2));
  });

  test('handleService does not reset tasks when resets are turned off', () async {
    final service = serviceAt(_now);

    await service.handleService(shouldReset: false);

    verifyNever(() => datasource.resetDailyTasks());
    service.dispose();
  });
}
