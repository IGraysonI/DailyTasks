import 'package:daily_tasks/src/feature/notification/data/notification_platform_datasource.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  late tz.Location berlin;

  setUpAll(() {
    tz_data.initializeTimeZones();
    berlin = tz.getLocation('Europe/Berlin');
  });

  tz.TZDateTime at(int year, int month, int day, [int hour = 0, int minute = 0]) =>
      tz.TZDateTime(berlin, year, month, day, hour, minute);

  List<tz.TZDateTime> occurrences(tz.TZDateTime now, {int? weekday, int count = 1}) =>
      NotificationPlatformDatasourceImpl.scheduledOccurrences(now, hour: 9, minute: 0, weekday: weekday, count: count);

  group('NotificationPlatformDatasourceImpl.scheduledOccurrences daily', () {
    test('is today when the time has not come yet', () {
      expect(occurrences(at(2026, 12, 15, 8, 59)), [at(2026, 12, 15, 9)]);
    });

    test('is tomorrow when the time has passed or is now', () {
      expect(occurrences(at(2026, 12, 15, 9)), [at(2026, 12, 16, 9)]);
      expect(occurrences(at(2026, 12, 15, 23, 30)), [at(2026, 12, 16, 9)]);
    });

    test('rolls over to the next month and year', () {
      expect(occurrences(at(2026, 12, 31, 10)), [at(2027, 1, 1, 9)]);
    });

    test('keeps the local time across a daylight saving change', () {
      // Berlin moves the clocks forward on 2027-03-28.
      final result = occurrences(at(2027, 3, 26, 10), count: 3);

      expect(result, [at(2027, 3, 27, 9), at(2027, 3, 28, 9), at(2027, 3, 29, 9)]);
      expect(result.map((date) => date.hour), everyElement(9));
      expect(result[0].timeZoneOffset, isNot(result[1].timeZoneOffset));
    });
  });

  group('NotificationPlatformDatasourceImpl.scheduledOccurrences weekly', () {
    test('is the next Monday from the middle of the week', () {
      // 2026-12-16 is a Wednesday.
      expect(occurrences(at(2026, 12, 16, 12), weekday: DateTime.monday), [at(2026, 12, 21, 9)]);
    });

    test('is today on Monday before the time and next Monday after it', () {
      // 2026-12-14 is a Monday.
      expect(occurrences(at(2026, 12, 14, 8), weekday: DateTime.monday), [at(2026, 12, 14, 9)]);
      expect(occurrences(at(2026, 12, 14, 10), weekday: DateTime.monday), [at(2026, 12, 21, 9)]);
    });

    test('returns consecutive weeks', () {
      expect(occurrences(at(2026, 12, 16), weekday: DateTime.monday, count: 3), [
        at(2026, 12, 21, 9),
        at(2026, 12, 28, 9),
        at(2027, 1, 4, 9),
      ]);
    });
  });

  group('NotificationPlatformDatasourceImpl.scheduledOccurrences from the next cycle', () {
    test('a daily reminder searched from tomorrow 00:00 is tomorrow', () {
      expect(
        NotificationPlatformDatasourceImpl.scheduledOccurrences(at(2026, 12, 17), hour: 20, minute: 0),
        [at(2026, 12, 17, 20)],
      );
    });

    test('a Sunday reminder searched from next Monday 00:00 is the Sunday after it', () {
      expect(
        NotificationPlatformDatasourceImpl.scheduledOccurrences(
          at(2026, 12, 21),
          weekday: DateTime.sunday,
          hour: 18,
          minute: 0,
        ),
        [at(2026, 12, 27, 18)],
      );
    });
  });

  group('NotificationPlatformDatasourceImpl.scheduledNotificationFromPayload', () {
    test('returns the notification the payload names', () {
      for (final notification in ScheduledNotification.values) {
        expect(NotificationPlatformDatasourceImpl.scheduledNotificationFromPayload(notification.name), notification);
      }
    });

    test('returns null without a payload or for an unknown one', () {
      expect(NotificationPlatformDatasourceImpl.scheduledNotificationFromPayload(null), isNull);
      expect(NotificationPlatformDatasourceImpl.scheduledNotificationFromPayload('unknown'), isNull);
    });
  });

  test('occurrence ids do not overlap with each other or with the id of shown notifications', () {
    final ids = [
      NotificationPlatformDatasourceImpl.shownNotificationId,
      for (final notification in ScheduledNotification.values) ...[
        notification.id,
        for (var i = 0; i < NotificationPlatformDatasourceImpl.windowsDailyOccurrences; i++)
          NotificationPlatformDatasourceImpl.occurrenceId(notification, i),
      ],
    ];

    expect(ids.toSet(), hasLength(ids.length));
  });
}
