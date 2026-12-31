import 'package:daily_tasks/src/feature/custom_tasks/enum/end_date_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('EndDateStatus follows the calendar day, not the time', () {
    final now = DateTime(2027, 1, 2, 23, 59);

    expect(EndDateStatus.of(null, now), EndDateStatus.none);
    expect(EndDateStatus.of(DateTime(2027, 1, 3), now), EndDateStatus.upcoming);
    expect(EndDateStatus.of(DateTime(2027, 1, 2), now), EndDateStatus.today);
    expect(EndDateStatus.of(DateTime(2027, 1, 2), DateTime(2027, 1, 2)), EndDateStatus.today);
    expect(EndDateStatus.of(DateTime(2027), now), EndDateStatus.overdue);
    expect(EndDateStatus.of(DateTime(2027, 1, 2), DateTime(2027, 1, 3)), EndDateStatus.overdue);
  });
}
