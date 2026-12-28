/// {@template end_date_status}
/// State of the end date of a category.
/// {@endtemplate}
enum EndDateStatus {
  /// No end date is set.
  none,

  /// The end date is after today.
  upcoming,

  /// The end date is today.
  today,

  /// The end date has passed.
  overdue;

  /// The status of [endDate] at the moment [now]; the time of day does not matter.
  static EndDateStatus of(DateTime? endDate, DateTime now) {
    if (endDate == null) return none;
    final days = DateTime.utc(
      endDate.year,
      endDate.month,
      endDate.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return switch (days) {
      0 => today,
      > 0 => upcoming,
      _ => overdue,
    };
  }

  /// Whether the end date has come, so the user has to decide about the category.
  bool get isDue => this == today || this == overdue;
}
