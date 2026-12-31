import 'package:daily_tasks/src/common/extensions/cycle_start_extension.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('startOfDay is midnight of the same day', () {
    expect(DateTime(2026, 12, 31, 23, 59).startOfDay, DateTime(2026, 12, 31));
  });

  test('startOfWeek is the Monday before or on the day', () {
    expect(DateTime(2026, 12, 28).startOfWeek, DateTime(2026, 12, 28));
    expect(DateTime(2026, 12, 27, 23, 59).startOfWeek, DateTime(2026, 12, 21));
    // A week that began last year.
    expect(DateTime(2027, 1, 3, 12).startOfWeek, DateTime(2026, 12, 28));
  });
}
