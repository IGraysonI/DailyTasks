import 'package:daily_tasks/src/feature/notification/enum/task_reminder_kind.dart';
import 'package:flutter/foundation.dart';

/// {@template task_reminder}
/// Reminder about a custom task or a category, reported to the notification controller.
/// {@endtemplate}
@immutable
class TaskReminder {
  /// {@macro task_reminder}
  const TaskReminder({required this.kind, required this.title, required this.at, this.description});

  /// What the reminder is about.
  final TaskReminderKind kind;

  /// Title of the task or category.
  final String title;

  /// Description of the task; without it the notification has a general text.
  final String? description;

  /// Local time of the reminder; only the day counts for [TaskReminderKind.categoryEnd].
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskReminder &&
          other.kind == kind &&
          other.title == title &&
          other.description == description &&
          other.at == at;

  @override
  int get hashCode => Object.hash(kind, title, description, at);

  @override
  String toString() => 'TaskReminder(${kind.name}, $title, $at)';
}
