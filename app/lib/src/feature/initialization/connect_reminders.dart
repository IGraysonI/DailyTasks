import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_reminder_kind.dart';
import 'package:daily_tasks/src/feature/notification/model/task_reminder.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';

/// Report every loaded task list to the notification controller, which decides about the reminders.
/// The task features do not know about notifications.
///
/// A state with an error is not reported: after a failed load the list may be empty although there are tasks, and
/// their reminders would be cancelled.
void connectReminders({
  required NotificationSettingsController notifications,
  required DailyTasksController dailyTasks,
  required WeeklyTasksController weeklyTasks,
  required CustomTasksController customTasks,
}) {
  dailyTasks.addListener(() {
    final state = dailyTasks.state;
    if (!state.isIdle || state.hasError) return;
    notifications.updateCycleProgress(
      TaskCycle.daily,
      total: state.dailyTasks.length,
      completed: state.dailyTasks.where((task) => task.isCompleted).length,
    );
  });
  weeklyTasks.addListener(() {
    final state = weeklyTasks.state;
    if (!state.isIdle || state.hasError) return;
    notifications.updateCycleProgress(
      TaskCycle.weekly,
      total: state.weeklyTasks.length,
      completed: state.weeklyTasks.where((task) => task.isCompleted).length,
    );
  });
  customTasks.addListener(() {
    final state = customTasks.state;
    if (!state.isIdle || state.hasError) return;
    notifications.updateTaskReminders([
      for (final task in state.openTasks)
        if (task.dueAt case final dueAt? when !task.isCompleted)
          TaskReminder(kind: TaskReminderKind.task, title: task.title, description: task.description, at: dueAt),
      for (final category in state.categories)
        if (category.endDate case final endDate? when !category.isCompleted)
          TaskReminder(kind: TaskReminderKind.categoryEnd, title: category.title, at: endDate),
    ]);
  });
}
