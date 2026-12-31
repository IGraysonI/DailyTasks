/// {@template task_reminder_kind}
/// What a reminder about custom tasks is about.
/// {@endtemplate}
enum TaskReminderKind {
  /// A task is due at its time.
  task,

  /// The last day of a category; the notification comes at the time of the start of day notification.
  categoryEnd,
}
