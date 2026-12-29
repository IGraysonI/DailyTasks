// ignore_for_file: experimental_member_use

import 'package:daily_tasks/src/common/widget/reward_form.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/widget/weekly_task_rewards_scope.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/widget/weekly_tasks_scope.dart';
import 'package:database/database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';

/// {@template weekly_task_reward_dialog}
/// WeeklyTaskRewardDialog widget that allows users to create or edit a weekly task reward.
/// {@endtemplate}
class WeeklyTaskRewardDialog extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    final reward = weeklyTaskRewardModel;
    final controller = WeeklyTaskRewardsScope.controller(context);
    return RewardForm(
      totalWeight: WeeklyTasksScope.controller(context).state.totalWeight,
      initial: reward == null
          ? null
          : (title: reward.title, description: reward.description, goalWeight: reward.goalWeight),
      onSubmit: (values) => reward == null
          ? controller.createWeeklyTaskReward(
              title: values.title,
              description: values.description,
              goalWeight: values.goalWeight,
            )
          : controller.updateWeeklyTaskReward(
              id: reward.id,
              title: values.title,
              description: values.description,
              goalWeight: values.goalWeight,
            ),
    );
  }
}
