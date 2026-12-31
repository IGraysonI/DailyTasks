import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_date_field.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_time.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:database/database.dart' show CustomTaskCategoryId, CustomTaskModel;
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// {@template custom_task_dialog}
/// Creates or edits a custom task; a new category can be created together with it.
/// {@endtemplate}
class CustomTaskDialog extends StatefulWidget {
  /// {@macro custom_task_dialog}
  const CustomTaskDialog({this.task, this.categoryId, super.key});

  /// Open the dialog for [task], or for a new task in the category [categoryId].
  static Future<void> show(BuildContext context, {CustomTaskModel? task, CustomTaskCategoryId? categoryId}) =>
      showDialog<void>(
        context: context,
        builder: (context) => CustomTaskDialog(task: task, categoryId: categoryId),
      );

  /// The edited task; `null` creates a new one.
  final CustomTaskModel? task;

  /// Category chosen for a new task.
  final CustomTaskCategoryId? categoryId;

  @override
  State<CustomTaskDialog> createState() => _CustomTaskDialogState();
}

class _CustomTaskDialogState extends State<CustomTaskDialog> {
  // Values of the category field that are not the id of a category; ids start at 1.
  static const _noCategory = 0;
  static const _newCategory = -1;

  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(text: widget.task?.description);
  final _newCategoryTitle = TextEditingController();
  late DateTime? _dueAt = widget.task?.dueAt;
  late int _category = (widget.task == null ? widget.categoryId : widget.task!.categoryId) ?? _noCategory;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _newCategoryTitle.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final dueAt = await pickTaskTime(context, _dueAt);
    if (dueAt != null && mounted) setState(() => _dueAt = dueAt);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final controller = CustomTasksScope.controller(context);
    final title = _title.text.trim();
    final descriptionText = _description.text.trim();
    final description = descriptionText.isEmpty ? null : descriptionText;
    final categoryId = _category > 0 ? _category : null;
    final newCategory = _category == _newCategory ? _newCategoryTitle.text.trim() : null;
    if (widget.task case final task?) {
      controller.updateTask(
        task.id,
        title: title,
        description: description,
        dueAt: _dueAt,
        categoryId: categoryId,
        newCategory: newCategory,
      );
    } else {
      controller.createTask(
        title: title,
        description: description,
        dueAt: _dueAt,
        categoryId: categoryId,
        newCategory: newCategory,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final isNew = widget.task == null;
    final dueAt = _dueAt;
    return ArkDialog(
      title: isNew ? l.taskDialogAddTitle : l.taskDialogEditTitle,
      actions: [
        ArkAction(icon: Icons.close, label: l.commonCancel, onPressed: () => Navigator.of(context).pop()),
        ArkAction(
          icon: isNew ? Icons.add : Icons.check,
          label: isNew ? l.commonAdd : l.commonSave,
          tone: ArkTone.primary,
          onPressed: _submit,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            TextFormField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.taskDialogTitleLabel),
              validator: (value) => value == null || value.trim().isEmpty ? l.taskDialogTitleRequired : null,
            ),
            TextFormField(
              controller: _description,
              decoration: InputDecoration(labelText: l.taskDialogDescriptionLabel),
            ),
            CustomTaskDateField(
              label: l.customTaskDialogTimeLabel,
              value: dueAt == null ? null : formatTaskTime(context, dueAt),
              emptyText: l.customTaskDialogTimeNone,
              removeTooltip: l.customTaskDialogTimeRemove,
              onPick: _pickTime,
              onRemove: () => setState(() => _dueAt = null),
            ),
            DropdownButtonFormField<int>(
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.customTaskDialogCategoryLabel),
              items: [
                DropdownMenuItem(value: _noCategory, child: Text(l.customTasksNoCategory)),
                for (final category in CustomTasksScope.controller(context).state.openCategories(DateTime.now()))
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.title, overflow: TextOverflow.ellipsis),
                  ),
                DropdownMenuItem(value: _newCategory, child: Text(l.customTaskDialogNewCategory)),
              ],
              onChanged: (value) => setState(() => _category = value ?? _noCategory),
            ),
            if (_category == _newCategory)
              TextFormField(
                controller: _newCategoryTitle,
                autofocus: true,
                decoration: InputDecoration(labelText: l.customTaskDialogNewCategoryLabel),
                validator: (value) => value == null || value.trim().isEmpty ? l.categoryDialogNameRequired : null,
              ),
          ],
        ),
      ),
    );
  }
}
