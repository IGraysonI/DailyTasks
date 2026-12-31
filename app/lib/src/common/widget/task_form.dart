import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// Values entered in a [TaskForm]; an empty description is `null`.
typedef TaskFormValues = ({String title, String? description, int weight});

/// {@template task_form}
/// Dialog content for creating or editing a task of any cycle. It validates the fields and returns the values;
/// saving them is up to the feature.
/// {@endtemplate}
class TaskForm extends StatefulWidget {
  /// {@macro task_form}
  const TaskForm({
    required this.onSubmit,
    this.initial,
    super.key,
  });

  /// Weights a task can have.
  static const weights = [1, 2, 3, 4, 5];

  /// Values of the edited task; `null` creates a new one.
  final TaskFormValues? initial;

  /// Called with valid values before the dialog closes.
  final ValueChanged<TaskFormValues> onSubmit;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(text: widget.initial?.description);
  late int _weight = widget.initial?.weight ?? TaskForm.weights.first;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final description = _description.text.trim();
    widget.onSubmit((
      title: _title.text.trim(),
      description: description.isEmpty ? null : description,
      weight: _weight,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final isNew = widget.initial == null;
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
            ArkSegmentedField(
              label: l.taskDialogWeightLabel,
              values: TaskForm.weights,
              value: _weight,
              onChanged: (value) => setState(() => _weight = value),
            ),
          ],
        ),
      ),
    );
  }
}
