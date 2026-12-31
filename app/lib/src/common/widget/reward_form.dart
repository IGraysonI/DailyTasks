import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// Values entered in a [RewardForm]; an empty description is `null`.
typedef RewardFormValues = ({String title, String? description, int goalWeight});

/// {@template reward_form}
/// Dialog content for creating or editing a reward of any cycle. It validates the fields and returns the values;
/// saving them is up to the feature.
/// {@endtemplate}
class RewardForm extends StatefulWidget {
  /// {@macro reward_form}
  const RewardForm({
    required this.totalWeight,
    required this.onSubmit,
    this.initial,
    super.key,
  });

  /// Weight of all tasks in the cycle of the reward, completed or not.
  final int totalWeight;

  /// Values of the edited reward; `null` creates a new one.
  final RewardFormValues? initial;

  /// Called with valid values before the dialog closes.
  final ValueChanged<RewardFormValues> onSubmit;

  @override
  State<RewardForm> createState() => _RewardFormState();
}

class _RewardFormState extends State<RewardForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(text: widget.initial?.description);
  late final _goalWeight = TextEditingController(text: widget.initial?.goalWeight.toString());

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _goalWeight.dispose();
    super.dispose();
  }

  String? _validateGoalWeight(String? value) {
    final l = Localization.of(context);
    if (value == null || value.trim().isEmpty) return l.rewardDialogGoalRequired;
    final goalWeight = int.tryParse(value.trim());
    return goalWeight == null || goalWeight <= 0 ? l.rewardDialogGoalInvalid : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final description = _description.text.trim();
    widget.onSubmit((
      title: _title.text.trim(),
      description: description.isEmpty ? null : description,
      goalWeight: int.parse(_goalWeight.text.trim()),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final isNew = widget.initial == null;
    return ArkDialog(
      title: isNew ? l.rewardDialogAddTitle : l.rewardDialogEditTitle,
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
              decoration: InputDecoration(labelText: l.rewardDialogTitleLabel),
              validator: (value) => value == null || value.trim().isEmpty ? l.rewardDialogTitleRequired : null,
            ),
            TextFormField(
              controller: _description,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.rewardDialogDescriptionLabel),
            ),
            ValueListenableBuilder(
              valueListenable: _goalWeight,
              builder: (context, goal, _) => TextFormField(
                controller: _goalWeight,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.rewardDialogGoalLabel,
                  // Only a hint: the tasks for a high goal may be added later.
                  helperText: (int.tryParse(goal.text.trim()) ?? 0) > widget.totalWeight
                      ? l.rewardDialogTotalWeightBelowGoal(widget.totalWeight)
                      : l.rewardDialogTotalWeight(widget.totalWeight),
                  helperMaxLines: 2,
                ),
                validator: _validateGoalWeight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
