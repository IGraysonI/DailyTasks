// ignore_for_file: experimental_member_use

import 'package:daily_tasks/src/common/widget/task_form.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/widget/weekly_tasks_scope.dart';
import 'package:database/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';

/// {@template weekly_task_dialog}
/// WeeklyTaskDialog widget that allows users to create or edit a weekly task.
/// {@endtemplate}
class WeeklyTaskDialog extends StatelessWidget {
  /// {@macro weekly_task_dialog}
  const WeeklyTaskDialog({
    this.weeklyTaskModel,
    super.key,
  });

  final WeeklyTaskModel? weeklyTaskModel;

  /// Show the weekly task dialog
  static Future<void> show(BuildContext context) =>
      Octopus.of(context).showDialog<void>((context) => const WeeklyTaskDialog());

  /// Show the weekly task dialog for editing an existing task
  static Future<void> showEdit(BuildContext context, WeeklyTaskModel task) =>
      Octopus.of(context).showDialog<void>((context) => WeeklyTaskDialog(weeklyTaskModel: task));

  @override
  Widget build(BuildContext context) {
    final task = weeklyTaskModel;
    final controller = WeeklyTasksScope.controller(context);
    return TaskForm(
      initial: task == null ? null : (title: task.title, description: task.description, weight: task.weight),
      onSubmit: (values) => task == null
          ? controller.createWeeklyTask(title: values.title, description: values.description, weight: values.weight)
          : controller.updateWeeklyTask(
              weeklyTaskId: task.id,
              title: values.title,
              description: values.description,
              weight: values.weight,
            ),
    );
  }
}
