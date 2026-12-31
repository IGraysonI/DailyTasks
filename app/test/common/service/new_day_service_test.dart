import 'package:daily_tasks/src/common/service/new_day_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late NewDayService service;
  late int newDays;

  void startAt(DateTime start) {
    now = start;
    newDays = 0;
    service = NewDayService(now: () => now)..newDays.listen((_) => newDays++);
  }

  tearDown(() => service.dispose());

  test('reports nothing later on the same day', () async {
    startAt(DateTime(2026, 12, 31, 0, 1));

    now = DateTime(2026, 12, 31, 23, 59);
    service.check();
    await pumpEventQueue();

    expect(newDays, 0);
  });

  test('reports a new day once', () async {
    startAt(DateTime(2026, 12, 31, 23, 59));

    now = DateTime(2027);
    service
      ..check()
      ..check();
    await pumpEventQueue();

    expect(newDays, 1);
  });

  test('reports the same date a year later', () async {
    startAt(DateTime(2025, 12, 31, 10));

    now = DateTime(2026, 12, 31, 10);
    service.check();
    await pumpEventQueue();

    expect(newDays, 1);
  });

  test('delayUntilNextDay is the time until the next midnight', () {
    startAt(DateTime(2026, 12, 31, 22));

    expect(service.delayUntilNextDay, const Duration(hours: 2));
  });

  testWidgets('the timer reports each new day while the application stays open', (tester) async {
    startAt(DateTime(2026, 12, 31, 22));

    now = DateTime(2027);
    await tester.pump(const Duration(hours: 2));
    expect(newDays, 1);

    now = DateTime(2027, 1, 2);
    await tester.pump(const Duration(days: 1));
    expect(newDays, 2);

    // A pending timer would fail the test.
    service.dispose();
  });
}
