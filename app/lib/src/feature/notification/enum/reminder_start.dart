/// {@template reminder_start}
/// From which cycle the reminder about incomplete tasks is scheduled, decided by the completion state of the cycle.
/// {@endtemplate}
enum ReminderStart {
  /// Some tasks of the cycle are incomplete: remind in the current cycle.
  currentCycle,

  /// All tasks of the cycle are completed: remind from the next cycle on.
  nextCycle,

  /// The cycle has no tasks: no reminder.
  none,
}
