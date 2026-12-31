import 'package:database/database.dart';

/// {@template daily_tasks_datasource}
/// [DailyTasksDatasource] is responsible for managing daily tasks data.
/// {@endtemplate}
abstract interface class DailyTasksDatasource {
  /// Gel all [DailyTaskModel] from the local database.
  Future<List<DailyTaskModel>> getDailyTasks({required DateTime day});

  /// Get the [DailyTaskModel] by [dailyTaskId] from the local database.
  Future<DailyTaskModel?> getDailyTaskById(int dailyTaskId, {required DateTime day});

  /// Create [DailyTaskModel] to the local database.
  Future<void> createDailyTask(DailyTaskModel dailyTask);

  /// Update [DailyTaskModel] in the local database.
  Future<void> updateDailyTask(DailyTaskModel dailyTask);

  /// Remove [DailyTaskModel] from the local database.
  Future<void> deleteDailyTask(int dailyTaskId);

  /// Remove all [DailyTask] from the local database.
  Future<void> deleteAllDailyTasks();

  /// Mark [DailyTaskModel] as done in the local database.
  Future<void> toggleTaskCompletion(int dailyTaskId, {required DateTime day});

  /// Take back the completion of every daily task.
  Future<void> resetDailyTasks();
}

/// {@macro daily_tasks_datasource}
final class DailyTasksDatasourceImpl implements DailyTasksDatasource {
  /// {@macro daily_tasks_datasource}
  const DailyTasksDatasourceImpl(this.dataSource);

  /// [SqlDatabase] for working with [DailyTaskModel] data from local storage.
  final SqlDatabaseSource dataSource;

  @override
  Future<List<DailyTaskModel>> getDailyTasks({required DateTime day}) =>
      dataSource.dao<DailyTasksDao>().getAllTasks(day: day);

  @override
  Future<DailyTaskModel?> getDailyTaskById(int dailyTaskId, {required DateTime day}) =>
      dataSource.dao<DailyTasksDao>().getTaskById(dailyTaskId, day: day);

  @override
  Future<void> createDailyTask(DailyTaskModel dailyTask) => dataSource.dao<DailyTasksDao>().insertTask(dailyTask);

  @override
  Future<void> updateDailyTask(DailyTaskModel dailyTask) => dataSource.dao<DailyTasksDao>().updateTask(dailyTask);

  @override
  Future<void> deleteDailyTask(int dailyTaskId) => dataSource.dao<DailyTasksDao>().deleteTask(dailyTaskId);

  @override
  Future<void> deleteAllDailyTasks() => dataSource.dao<DailyTasksDao>().deleteAllTasks();

  @override
  Future<void> toggleTaskCompletion(int dailyTaskId, {required DateTime day}) =>
      dataSource.dao<DailyTasksDao>().toggleTaskCompletion(dailyTaskId, day: day);

  @override
  Future<void> resetDailyTasks() => dataSource.dao<DailyTasksDao>().resetTasksCompletions();
}
