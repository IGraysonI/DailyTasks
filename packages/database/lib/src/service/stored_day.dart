/// The calendar day of [date] as stored in the database: midnight UTC, so it does not shift with the time zone.
DateTime storedDay(DateTime date) => DateTime.utc(date.year, date.month, date.day);
