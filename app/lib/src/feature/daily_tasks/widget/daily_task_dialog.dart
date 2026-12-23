// ignore_for_file: experimental_member_use

import 'package:daily_tasks/src/common/util/snackbar_utils.dart';
import 'package:daily_tasks/src/feature/daily_tasks/widget/daily_tasks_scope.dart';
import 'package:database/database.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:ui/ui.dart';

/// {@template daily_task_dialog}
/// DailyTaskDialog widget that allows users to create or edit a daily task.
/// {@endtemplate}
class DailyTaskDialog extends StatefulWidget {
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

  /// The state from the closest instance of this class
  /// that encloses the given context, if any.
  static _DailyTaskDialogState? _maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<_DailyTaskDialogState>();

  @override
  State<DailyTaskDialog> createState() => _DailyTaskDialogState();
}

class _DailyTaskDialogState extends State<DailyTaskDialog> {
  final TextEditingController taskTitleController = TextEditingController();
  final TextEditingController taskDescriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  int taskWeight = 1;

  @override
  void initState() {
    super.initState();
    if (widget.dailyTaskModel != null) {
      taskTitleController.text = widget.dailyTaskModel!.title;
      taskDescriptionController.text = widget.dailyTaskModel!.description ?? '';
      taskWeight = widget.dailyTaskModel!.weight;
    }
  }

  @override
  void dispose() {
    taskTitleController.dispose();
    taskDescriptionController.dispose();
    super.dispose();
  }

  void setTaskWeight(int value) => setState(() => taskWeight = value);

  @override
  Widget build(BuildContext context) => AlertDialog(
    elevation: 8,
    insetPadding: const EdgeInsets.all(36),
    content: const _DialogBody(),
    title: Text(
      widget.dailyTaskModel != null
          ? Localization.of(context).taskDialogEditTitle
          : Localization.of(context).taskDialogAddTitle,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(Localization.of(context).commonCancel),
      ),
      TextButton(
        onPressed: () {
          if (formKey.currentState!.validate()) {
            if (widget.dailyTaskModel != null) {
              DailyTasksScope.controller(context).updateDailyTask(
                dailyTaskId: widget.dailyTaskModel!.id,
                title: taskTitleController.text,
                description: taskDescriptionController.text,
                weight: taskWeight,
              );
            } else {
              DailyTasksScope.controller(context).createDailyTask(
                title: taskTitleController.text,
                description: taskDescriptionController.text.isEmpty ? null : taskDescriptionController.text,
                weight: taskWeight,
              );
            }
            Navigator.of(context).pop();
          } else {
            SnackbarUtils.showSnackBar(
              context,
              SnackBar(content: Text(Localization.of(context).commonFillAllFields)),
            );
          }
        },
        child: Text(
          widget.dailyTaskModel != null ? Localization.of(context).commonSave : Localization.of(context).commonAdd,
        ),
      ),
    ],
  );
}

class _DialogBody extends StatelessWidget {
  const _DialogBody();

  @override
  Widget build(BuildContext context) {
    final formKey = DailyTaskDialog._maybeOf(context)?.formKey;
    final taskTitleController = DailyTaskDialog._maybeOf(context)?.taskTitleController;
    final taskDescriptionController = DailyTaskDialog._maybeOf(context)?.taskDescriptionController;
    final setTaskWeight = DailyTaskDialog._maybeOf(context)?.setTaskWeight;
    var taskWeight = DailyTaskDialog._maybeOf(context)?.taskWeight;
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: taskTitleController,
            decoration: InputDecoration(hintText: Localization.of(context).taskDialogTitleHint),
            validator: (value) {
              if (value == null || value.isEmpty) return Localization.of(context).taskDialogTitleRequired;
              return null;
            },
          ),
          Space.sm(),
          TextFormField(
            controller: taskDescriptionController,
            decoration: InputDecoration(hintText: Localization.of(context).taskDialogDescriptionHint),
          ),
          Space.sm(),
          DropdownButtonFormField<int>(
            initialValue: taskWeight,
            items: List.generate(
              3,
              (index) => DropdownMenuItem<int>(
                value: index + 1,
                child: Text((index + 1).toString()),
              ),
            ),
            onChanged: (value) {
              if (value != null) {
                taskWeight = value;
                setTaskWeight!(value);
              }
            },
            decoration: InputDecoration(labelText: Localization.of(context).taskDialogWeightLabel),
            validator: (value) {
              if (value == null || value == 0) return Localization.of(context).taskDialogWeightRequired;
              return null;
            },
          ),
        ],
      ),
    );
  }
}
