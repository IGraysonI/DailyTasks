import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:database/database.dart' show CustomTaskCategoryModel;
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// Let the user pick an end date from today on.
Future<DateTime?> _pickEndDate(BuildContext context, DateTime? current) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return showDatePicker(
    context: context,
    initialDate: current == null || current.isBefore(today) ? today : current,
    firstDate: today,
    lastDate: DateTime(now.year + 10, 12, 31),
  );
}

/// {@template custom_task_category_dialog}
/// Creates or edits a category with its end date.
/// {@endtemplate}
class CustomTaskCategoryDialog extends StatefulWidget {
  /// {@macro custom_task_category_dialog}
  const CustomTaskCategoryDialog({this.category, super.key});

  /// Open the dialog for [category], or for a new one.
  static Future<void> show(BuildContext context, {CustomTaskCategoryModel? category}) => showDialog<void>(
    context: context,
    builder: (context) => CustomTaskCategoryDialog(category: category),
  );

  /// Pick another end date for [category] without opening the whole dialog.
  static Future<void> changeEndDate(BuildContext context, CustomTaskCategoryModel category) async {
    final controller = CustomTasksScope.controller(context);
    final endDate = await _pickEndDate(context, category.endDate);
    if (endDate != null) controller.updateCategory(category.id, title: category.title, endDate: endDate);
  }

  /// Ask what happens to the [taskCount] tasks of [category] and delete it.
  static Future<void> delete(BuildContext context, CustomTaskCategoryModel category, {required int taskCount}) async {
    final controller = CustomTasksScope.controller(context);
    final l = Localization.of(context);
    final keepTasks = await showDialog<bool>(
      context: context,
      builder: (context) => ArkDialog(
        title: l.categoryDeleteTitle,
        actions: [
          ArkAction(icon: Icons.close, label: l.commonCancel, onPressed: () => Navigator.of(context).pop()),
          if (taskCount > 0)
            ArkAction(
              icon: Icons.drive_file_move_outline,
              label: l.categoryDeleteKeepTasks,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ArkAction(
            icon: Icons.delete_forever_outlined,
            label: taskCount > 0 ? l.categoryDeleteWithTasks : l.commonDelete,
            tone: ArkTone.danger,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
        child: Text(taskCount > 0 ? l.categoryDeleteMessage(category.title, taskCount) : category.title),
      ),
    );
    if (keepTasks != null) controller.deleteCategory(category.id, keepTasks: keepTasks);
  }

  /// The edited category; `null` creates a new one.
  final CustomTaskCategoryModel? category;

  @override
  State<CustomTaskCategoryDialog> createState() => _CustomTaskCategoryDialogState();
}

class _CustomTaskCategoryDialogState extends State<CustomTaskCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.category?.title);
  late DateTime? _endDate = widget.category?.endDate;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final endDate = await _pickEndDate(context, _endDate);
    if (endDate != null && mounted) setState(() => _endDate = endDate);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final controller = CustomTasksScope.controller(context);
    final title = _title.text.trim();
    if (widget.category case final category?) {
      controller.updateCategory(category.id, title: title, endDate: _endDate);
    } else {
      controller.createCategory(title: title, endDate: _endDate);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final isNew = widget.category == null;
    final endDate = _endDate;
    return ArkDialog(
      title: isNew ? l.categoryDialogAddTitle : l.categoryDialogEditTitle,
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
              decoration: InputDecoration(labelText: l.categoryDialogNameLabel),
              validator: (value) => value == null || value.trim().isEmpty ? l.categoryDialogNameRequired : null,
            ),
            InkWell(
              onTap: _pick,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l.categoryDialogEndDateLabel,
                  suffixIcon: endDate == null
                      ? const Icon(Icons.event)
                      : IconButton(
                          onPressed: () => setState(() => _endDate = null),
                          icon: const Icon(Icons.close),
                          tooltip: l.categoryDialogEndDateRemove,
                        ),
                ),
                child: Text(
                  endDate == null
                      ? l.categoryDialogEndDateNone
                      : MaterialLocalizations.of(context).formatMediumDate(endDate),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
