// ignore_for_file: experimental_member_use

import 'package:daily_tasks/src/common/util/snackbar_utils.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/widget/weekly_task_rewards_scope.dart';
import 'package:database/database.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:ui/ui.dart';

/// {@template weekly_task_reward_dialog}
/// WeeklyTaskRewardDialog widget that allows users to create or edit a weekly task reward.
/// {@endtemplate}
class WeeklyTaskRewardDialog extends StatefulWidget {
  /// {@macro weekly_task_reward_dialog}
  const WeeklyTaskRewardDialog({
    this.weeklyTaskRewardModel,
    super.key,
  });

  final WeeklyTaskRewardModel? weeklyTaskRewardModel;

  /// Show the weekly task reward dialog
  static Future<void> show(BuildContext context) =>
      Octopus.of(context).showDialog<void>((context) => const WeeklyTaskRewardDialog());

  /// Show the weekly task reward dialog for editing an existing task
  static Future<void> showEdit(BuildContext context, WeeklyTaskRewardModel reward) =>
      Octopus.of(context).showDialog<void>((context) => WeeklyTaskRewardDialog(weeklyTaskRewardModel: reward));

  /// The state from the closest instance of this class
  /// that encloses the given context, if any.
  static _WeeklyTaskRewardDialogState? _maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<_WeeklyTaskRewardDialogState>();

  @override
  State<WeeklyTaskRewardDialog> createState() => _WeeklyTaskRewardDialogState();
}

class _WeeklyTaskRewardDialogState extends State<WeeklyTaskRewardDialog> {
  final TextEditingController rewardTitleController = TextEditingController();
  final TextEditingController rewardDescriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final TextEditingController rewardGoalWeightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.weeklyTaskRewardModel != null) {
      rewardTitleController.text = widget.weeklyTaskRewardModel!.title;
      rewardDescriptionController.text = widget.weeklyTaskRewardModel!.description ?? '';
      rewardGoalWeightController.text = widget.weeklyTaskRewardModel!.goalWeight.toString();
    }
  }

  @override
  void dispose() {
    rewardTitleController.dispose();
    rewardDescriptionController.dispose();
    rewardGoalWeightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    elevation: 8,
    insetPadding: const EdgeInsets.all(36),
    content: const _DialogBody(),
    title: Text(
      widget.weeklyTaskRewardModel != null
          ? Localization.of(context).rewardDialogEditTitle
          : Localization.of(context).rewardDialogAddTitle,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(Localization.of(context).commonCancel),
      ),
      TextButton(
        onPressed: () {
          if (formKey.currentState!.validate()) {
            if (widget.weeklyTaskRewardModel != null) {
              WeeklyTaskRewardsScope.controller(context).updateWeeklyTaskReward(
                id: widget.weeklyTaskRewardModel!.id,
                title: rewardTitleController.text,
                description: rewardDescriptionController.text,
                goalWeight: int.parse(rewardGoalWeightController.text),
              );
            } else {
              WeeklyTaskRewardsScope.controller(context).createWeeklyTaskReward(
                title: rewardTitleController.text,
                description: rewardDescriptionController.text.isNotEmpty ? rewardDescriptionController.text : null,
                goalWeight: int.parse(rewardGoalWeightController.text),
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
          widget.weeklyTaskRewardModel != null
              ? Localization.of(context).commonSave
              : Localization.of(context).commonAdd,
        ),
      ),
    ],
  );
}

class _DialogBody extends StatelessWidget {
  const _DialogBody();

  @override
  Widget build(BuildContext context) {
    final formKey = WeeklyTaskRewardDialog._maybeOf(context)?.formKey;
    final rewardTitleController = WeeklyTaskRewardDialog._maybeOf(context)?.rewardTitleController;
    final rewardDescriptionController = WeeklyTaskRewardDialog._maybeOf(context)?.rewardDescriptionController;
    final rewardGoalWeightController = WeeklyTaskRewardDialog._maybeOf(context)?.rewardGoalWeightController;
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: rewardTitleController,
            decoration: InputDecoration(hintText: Localization.of(context).rewardDialogTitleHint),
            validator: (value) {
              if (value == null || value.isEmpty) return Localization.of(context).rewardDialogTitleRequired;
              return null;
            },
          ),
          Space.sm(),
          TextFormField(
            controller: rewardDescriptionController,
            decoration: InputDecoration(hintText: Localization.of(context).rewardDialogDescriptionHint),
          ),
          Space.sm(),
          TextFormField(
            controller: rewardGoalWeightController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: Localization.of(context).rewardDialogGoalHint),
            validator: (value) {
              if (value == null || value.isEmpty) return Localization.of(context).rewardDialogGoalRequired;
              final intValue = int.tryParse(value);
              if (intValue == null || intValue <= 0) return Localization.of(context).rewardDialogGoalInvalid;
              return null;
            },
          ),
        ],
      ),
    );
  }
}
