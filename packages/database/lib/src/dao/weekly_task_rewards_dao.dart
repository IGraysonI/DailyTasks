import 'package:database/database.dart';
import 'package:database/src/service/synced_dao.dart';

final class WeeklyTaskRewardsDao extends SyncedDao<WeeklyTaskRewards, WeeklyTaskReward, SqlDatabase> {
  WeeklyTaskRewardsDao(super.db, {required super.companionType});

  @override
  TableInfo<WeeklyTaskRewards, WeeklyTaskReward> get table => db.weeklyTaskRewards;

  /// Get all tasks and return as a list of [WeeklyTaskRewardModel]
  Future<List<WeeklyTaskRewardModel>> getAllWeeklyRewards() async {
    final rewards = await getAll();
    return rewards.map(WeeklyTaskRewardModel.fromTable).toList();
  }

  /// Get a task by [taskId] and return as a [WeeklyTaskRewardModel]
  Future<WeeklyTaskRewardModel?> getWeeklyRewardById(int taskId) async {
    final task = await getById(taskId);
    return task != null ? WeeklyTaskRewardModel.fromTable(task) : null;
  }

  /// Insert a new task into the database
  Future<void> insertWeeklyReward(WeeklyTaskRewardModel weeklyTaskModel) async => await into(table).insert(
    WeeklyTaskRewardsCompanion.insert(
      title: weeklyTaskModel.title,
      description: Value(weeklyTaskModel.description),
      goalWeight: weeklyTaskModel.goalWeight,
      createdAt: weeklyTaskModel.createdAt,
      updatedAt: weeklyTaskModel.updatedAt,
    ),
  );

  /// Update a task in the database
  Future<void> updateWeeklyReward(WeeklyTaskRewardModel task) async => await updateById(
    task.id,
    WeeklyTaskRewardsCompanion(
      title: Value(task.title),
      description: Value(task.description),
      goalWeight: Value(task.goalWeight),
    ),
  );

  /// Delete a task from the database
  Future<void> deleteWeeklyReward(int taskId) async => await deleteById(taskId);

  /// Delete all tasks from the database
  Future<void> deleteAllWeeklyRewards() async => await deleteAll();
}
