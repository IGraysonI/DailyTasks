import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';

/// The time of a task as "Today, 15:00", or with the date on other days.
String formatTaskTime(BuildContext context, DateTime dueAt) {
  final texts = MaterialLocalizations.of(context);
  final now = DateTime.now();
  final day = switch (dueAt) {
    _ when DateUtils.isSameDay(dueAt, now) => Localization.of(context).customTasksToday,
    _ when dueAt.year == now.year => texts.formatShortMonthDay(dueAt),
    _ => texts.formatShortDate(dueAt),
  };
  return '$day, ${TimeOfDay.fromDateTime(dueAt).format(context)}';
}

/// Let the user pick a day from today on and then the time; `null` when one of the dialogs is cancelled.
/// Without a [current] time the next full hour is suggested.
Future<DateTime?> pickTaskTime(BuildContext context, DateTime? current) async {
  final now = DateTime.now();
  final today = DateUtils.dateOnly(now);
  final suggested = current ?? DateTime(now.year, now.month, now.day, now.hour + 1);
  final date = await showDatePicker(
    context: context,
    initialDate: suggested.isBefore(today) ? today : suggested,
    firstDate: today,
    lastDate: DateTime(now.year + 10, 12, 31),
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(suggested));
  return time == null ? null : DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
