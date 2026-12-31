// ignore_for_file: experimental_member_use

import 'package:daily_tasks/src/common/widget/task_form.dart';
import 'package:daily_tasks/src/feature/daily_tasks/widget/daily_tasks_scope.dart';
import 'package:database/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';

/// {@template daily_task_dialog}
/// DailyTaskDialog widget that allows users to create or edit a daily task.
/// {@endtemplate}
class DailyTaskDialog extends StatelessWidget {
  /// {@macro daily_task_dialog}
  const DailyTaskDialog({
    this.dailyTaskModel,
    super.key,
  });

  final DailyTaskModel? dailyTaskModel;

  /// Show the daily task dialog
  static Future<void> show(BuildContext context) =>
      Octopus.of(context).showDialog<void>((context) => const DailyTaskDialog());

  /// Show the daily task dialog for editing an existing task
  static Future<void> showEdit(BuildContext context, DailyTaskModel task) =>
      Octopus.of(context).showDialog<void>((context) => DailyTaskDialog(dailyTaskModel: task));

  @override
  Widget build(BuildContext context) {
    final task = dailyTaskModel;
    final controller = DailyTasksScope.controller(context);
    return TaskForm(
      initial: task == null ? null : (title: task.title, description: task.description, weight: task.weight),
      onSubmit: (values) => task == null
          ? controller.createDailyTask(title: values.title, description: values.description, weight: values.weight)
          : controller.updateDailyTask(
              dailyTaskId: task.id,
              title: values.title,
              description: values.description,
              weight: values.weight,
            ),
    );
  }
}
