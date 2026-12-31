import 'package:database/database.dart';
import 'package:database/src/service/synced_dao.dart';

final class DailyTaskRewardsDao extends SyncedDao<DailyTaskRewards, DailyTaskReward, SqlDatabase> {
  DailyTaskRewardsDao(super.db, {required super.companionType});

  @override
  TableInfo<DailyTaskRewards, DailyTaskReward> get table => db.dailyTaskRewards;

  /// Get all tasks and return as a list of [DailyTaskRewardModel]
  Future<List<DailyTaskRewardModel>> getAllDailyRewards() async {
    final rewards = await getAll();
    return rewards.map(DailyTaskRewardModel.fromTable).toList();
  }

  /// Get a task by [taskId] and return as a [DailyTaskRewardModel]
  Future<DailyTaskRewardModel?> getDailyRewardById(int taskId) async {
    final task = await getById(taskId);
    return task != null ? DailyTaskRewardModel.fromTable(task) : null;
  }

  /// Insert a new task into the database
  Future<void> insertDailyReward(DailyTaskRewardModel dailyTaskModel) async => await into(table).insert(
    DailyTaskRewardsCompanion.insert(
      title: dailyTaskModel.title,
      description: Value(dailyTaskModel.description),
      goalWeight: dailyTaskModel.goalWeight,
      createdAt: dailyTaskModel.createdAt,
      updatedAt: dailyTaskModel.updatedAt,
    ),
  );

  /// Update a task in the database
  Future<void> updateDailyReward(DailyTaskRewardModel task) async => await updateById(
    task.id,
    DailyTaskRewardsCompanion(
      title: Value(task.title),
      description: Value(task.description),
      goalWeight: Value(task.goalWeight),
    ),
  );

  /// Delete a task from the database
  Future<void> deleteDailyReward(int taskId) async => await deleteById(taskId);

  /// Delete all tasks from the database
  Future<void> deleteAllDailyRewards() async => await deleteAll();
}
