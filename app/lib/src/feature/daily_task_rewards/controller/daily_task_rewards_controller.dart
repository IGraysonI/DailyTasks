import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/reloading_controller.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/data/daily_task_rewards_repository.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';

part 'daily_task_rewards_state.dart';

/// {@template daily_task_rewards_controller}
/// Controller for managing and viewing daily task rewards.
/// {@endtemplate}
final class DailyTaskRewardsController extends ReloadingController<DailyTaskRewardsState> {
  /// {@macro daily_task_rewards_controller}
  DailyTaskRewardsController({
    required DailyTaskRewardsRepository dailyTaskRewardsRepository,
    super.initialState = const DailyTaskRewardsState.idle(
      dailyTaskRewards: [],
      message: 'Initializing daily task rewards',
    ),
  }) : _dailyTaskRewardsRepository = dailyTaskRewardsRepository;

  final DailyTaskRewardsRepository _dailyTaskRewardsRepository;

  /// Create new daily task reward
  void createDailyTaskReward({
    required String title,
    required String? description,
    required int goalWeight,
  }) => change(
    'create daily task reward',
    () => _dailyTaskRewardsRepository.createDailyTaskReward(
      DailyTaskRewardModel.create(title: title, description: description, goalWeight: goalWeight),
    ),
  );

  /// Update existing daily task reward
  void updateDailyTaskReward({
    required int id,
    required String title,
    required String? description,
    required int goalWeight,
  }) => change('update daily task reward', () async {
    final reward = await _dailyTaskRewardsRepository.getDailyTaskRewardById(id);
    if (reward == null) throw StateError('Daily task reward $id not found');
    await _dailyTaskRewardsRepository.updateDailyTaskReward(
      reward.copyWith(title: title, description: () => description, goalWeight: goalWeight),
    );
  });

  /// Delete the existing daily task reward
  void deleteDailyTaskReward(int id) => change(
    'delete daily task reward',
    () => _dailyTaskRewardsRepository.deleteDailyTaskReward(id),
    kind: ChangeKind.delete,
  );

  /// Get the list of [DailyTaskRewardModel]
  void fetchDailyTaskRewards() => change('load daily task rewards', () async {}, kind: ChangeKind.load);

  /// Delete all [DailyTaskReward]
  void deleteAllDailyTaskRewards() => change(
    'delete all daily task rewards',
    _dailyTaskRewardsRepository.deleteAllDailyTaskRewards,
    kind: ChangeKind.delete,
  );

  @override
  @protected
  DailyTaskRewardsState processing(String message) =>
      DailyTaskRewardsState.processing(dailyTaskRewards: state.dailyTaskRewards, message: message);

  @override
  @protected
  DailyTaskRewardsState idle(String message, {ChangeKind? error}) =>
      DailyTaskRewardsState.idle(dailyTaskRewards: state.dailyTaskRewards, message: message, error: error);

  @override
  @protected
  Future<DailyTaskRewardsState> load(String message) async => DailyTaskRewardsState.idle(
    dailyTaskRewards: await _dailyTaskRewardsRepository.getDailyTaskRewards(),
    message: message,
  );
}
