import 'package:daily_tasks/src/common/widget/reward_form.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/widget/daily_task_rewards_scope.dart';
import 'package:daily_tasks/src/feature/daily_tasks/widget/daily_tasks_scope.dart';
import 'package:database/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';

/// {@template daily_task_reward_dialog}
/// DailyTaskRewardDialog widget that allows users to create or edit a daily task reward.
/// {@endtemplate}
class DailyTaskRewardDialog extends StatelessWidget {
  /// {@macro daily_task_reward_dialog}
  const DailyTaskRewardDialog({
    this.dailyTaskRewardModel,
    super.key,
  });

  final DailyTaskRewardModel? dailyTaskRewardModel;

  /// Show the daily task reward dialog
  static Future<void> show(BuildContext context) =>
      // ignore: experimental_member_use
      Octopus.of(context).showDialog<void>((context) => const DailyTaskRewardDialog());

  /// Show the daily task reward dialog for editing an existing task
  static Future<void> showEdit(BuildContext context, DailyTaskRewardModel reward) =>
      Octopus.of(context).showDialog<void>((context) => DailyTaskRewardDialog(dailyTaskRewardModel: reward));

  @override
  Widget build(BuildContext context) {
    final reward = dailyTaskRewardModel;
    final controller = DailyTaskRewardsScope.controller(context);
    return RewardForm(
      totalWeight: DailyTasksScope.controller(context).state.totalWeight,
      initial: reward == null
          ? null
          : (title: reward.title, description: reward.description, goalWeight: reward.goalWeight),
      onSubmit: (values) => reward == null
          ? controller.createDailyTaskReward(
              title: values.title,
              description: values.description,
              goalWeight: values.goalWeight,
            )
          : controller.updateDailyTaskReward(
              id: reward.id,
              title: values.title,
              description: values.description,
              goalWeight: values.goalWeight,
            ),
    );
  }
}
