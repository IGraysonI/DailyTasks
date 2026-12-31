import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_datasource.dart';
import 'package:database/database.dart';

/// {@template daily_tasks_repository}
/// [DailyTasksRepository] for working with [DailyTaskModel].
/// {@endtemplate}
abstract interface class DailyTasksRepository {
  /// Get the [DailyTaskModel] as list from the source of truth.
  Future<List<DailyTaskModel>> getDailyTasks({required DateTime day});

  /// Get the [DailyTaskModel] as by [dailyTaskId] from the source of truth.
  Future<DailyTaskModel?> getDailyTaskById(int dailyTaskId, {required DateTime day});

  /// Create the [DailyTaskModel].
  Future<void> createDailyTask(DailyTaskModel dailyTask);

  /// Update the [DailyTaskModel].
  Future<void> updateDailyTask(DailyTaskModel dailyTask);

  /// Delete the [DailyTaskModel] by [dailyTaskId] from the source of truth.
  Future<void> deleteDailyTask(int dailyTaskId);

  /// Toggle the completion status of a [DailyTaskModel] by [dailyTaskId].
  Future<void> toggleTaskCompletion(int dailyTaskId, {required DateTime day});

  /// Delete all [DailyTask] from the source of truth.
  Future<void> deleteAllDailyTasks();

  /// Take back the completion of every daily task.
  Future<void> resetDailyTasks();
}

/// {@macro daily_tasks_repository}
final class DailyTasksRepositoryImpl implements DailyTasksRepository {
  /// {@macro daily_tasks_repository}
  const DailyTasksRepositoryImpl(this.dailyTasksDatasource);

  /// The instance of [DailyTasksDatasource] used to interact with the source of truth.
  final DailyTasksDatasource dailyTasksDatasource;

  @override
  Future<List<DailyTaskModel>> getDailyTasks({required DateTime day}) async =>
      dailyTasksDatasource.getDailyTasks(day: day);

  @override
  Future<DailyTaskModel?> getDailyTaskById(int dailyTaskId, {required DateTime day}) async =>
      await dailyTasksDatasource.getDailyTaskById(dailyTaskId, day: day);

  @override
  Future<void> createDailyTask(DailyTaskModel dailyTask) => dailyTasksDatasource.createDailyTask(dailyTask);

  @override
  Future<void> updateDailyTask(DailyTaskModel dailyTask) => dailyTasksDatasource.updateDailyTask(dailyTask);

  @override
  Future<void> deleteDailyTask(int dailyTaskId) => dailyTasksDatasource.deleteDailyTask(dailyTaskId);

  @override
  Future<void> toggleTaskCompletion(int dailyTaskId, {required DateTime day}) =>
      dailyTasksDatasource.toggleTaskCompletion(dailyTaskId, day: day);

  @override
  Future<void> deleteAllDailyTasks() => dailyTasksDatasource.deleteAllDailyTasks();

  @override
  Future<void> resetDailyTasks() => dailyTasksDatasource.resetDailyTasks();
}
