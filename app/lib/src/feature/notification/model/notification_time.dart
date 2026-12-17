import 'package:flutter/foundation.dart';

/// {@template notification_time}
/// Local time of day at which a notification is shown.
/// {@endtemplate}
@immutable
final class NotificationTime {
  /// {@macro notification_time}
  const NotificationTime(this.hour, [this.minute = 0])
    : assert(hour >= 0 && hour < 24, 'hour must be in 0..23'),
      assert(minute >= 0 && minute < 60, 'minute must be in 0..59');

  /// The time [minutesOfDay] minutes after midnight; `null` when the value is not a time of day.
  static NotificationTime? fromMinutesOfDay(int? minutesOfDay) =>
      minutesOfDay == null || minutesOfDay < 0 || minutesOfDay >= 24 * 60
      ? null
      : NotificationTime(minutesOfDay ~/ 60, minutesOfDay % 60);

  /// Hour, 0..23.
  final int hour;

  /// Minute, 0..59.
  final int minute;

  /// Minutes since midnight.
  int get minutesOfDay => hour * 60 + minute;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is NotificationTime && other.minutesOfDay == minutesOfDay;

  @override
  int get hashCode => minutesOfDay.hashCode;

  @override
  String toString() => '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}';
}
