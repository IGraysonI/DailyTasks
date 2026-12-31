import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/reloading_controller.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/data/weekly_task_rewards_repository.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';

part 'weekly_task_rewards_state.dart';

/// {@template weekly_task_rewards_controller}
/// Controller for managing and viewing weekly task rewards.
/// {@endtemplate}
final class WeeklyTaskRewardsController extends ReloadingController<WeeklyTaskRewardsState> {
  /// {@macro weekly_task_rewards_controller}
  WeeklyTaskRewardsController({
    required WeeklyTaskRewardsRepository weeklyTaskRewardsRepository,
    super.initialState = const WeeklyTaskRewardsState.idle(
      weeklyTaskRewards: [],
      message: 'Initializing weekly task rewards',
    ),
  }) : _weeklyTaskRewardsRepository = weeklyTaskRewardsRepository;

  final WeeklyTaskRewardsRepository _weeklyTaskRewardsRepository;

  /// Create new weekly task reward
  void createWeeklyTaskReward({
    required String title,
    required String? description,
    required int goalWeight,
  }) => change(
    'create weekly task reward',
    () => _weeklyTaskRewardsRepository.createWeeklyTaskReward(
      WeeklyTaskRewardModel.create(title: title, description: description, goalWeight: goalWeight),
    ),
  );

  /// Update existing weekly task reward
  void updateWeeklyTaskReward({
    required int id,
    required String title,
    required String? description,
    required int goalWeight,
  }) => change('update weekly task reward', () async {
    final reward = await _weeklyTaskRewardsRepository.getWeeklyTaskRewardById(id);
    if (reward == null) throw StateError('Weekly task reward $id not found');
    await _weeklyTaskRewardsRepository.updateWeeklyTaskReward(
      reward.copyWith(title: title, description: () => description, goalWeight: goalWeight),
    );
  });

  /// Delete the existing weekly task reward
  void deleteWeeklyTaskReward(int id) => change(
    'delete weekly task reward',
    () => _weeklyTaskRewardsRepository.deleteWeeklyTaskReward(id),
    kind: ChangeKind.delete,
  );

  /// Get the list of [WeeklyTaskRewardModel]
  void fetchWeeklyTaskRewards() => change('load weekly task rewards', () async {}, kind: ChangeKind.load);

  /// Delete all [WeeklyTaskReward]
  void deleteAllWeeklyTaskRewards() => change(
    'delete all weekly task rewards',
    _weeklyTaskRewardsRepository.deleteAllWeeklyTaskRewards,
    kind: ChangeKind.delete,
  );

  @override
  @protected
  WeeklyTaskRewardsState processing(String message) =>
      WeeklyTaskRewardsState.processing(weeklyTaskRewards: state.weeklyTaskRewards, message: message);

  @override
  @protected
  WeeklyTaskRewardsState idle(String message, {ChangeKind? error}) =>
      WeeklyTaskRewardsState.idle(weeklyTaskRewards: state.weeklyTaskRewards, message: message, error: error);

  @override
  @protected
  Future<WeeklyTaskRewardsState> load(String message) async => WeeklyTaskRewardsState.idle(
    weeklyTaskRewards: await _weeklyTaskRewardsRepository.getWeeklyTaskRewards(),
    message: message,
  );
}
