/// Start of the task cycles that contain a date.
extension CycleStartExtension on DateTime {
  /// 00:00 of this day.
  DateTime get startOfDay => DateTime(year, month, day);

  /// Monday 00:00 of this week.
  DateTime get startOfWeek => DateTime(year, month, day - (weekday - DateTime.monday));
}
