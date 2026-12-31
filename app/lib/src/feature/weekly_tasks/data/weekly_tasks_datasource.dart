import 'package:database/database.dart';

/// {@template weekly_tasks_datasource}
/// [WeeklyTasksDatasource] is responsible for managing weekly tasks data.
/// {@endtemplate}
abstract interface class WeeklyTasksDatasource {
  /// Gel all [WeeklyTaskModel] from the local database.
  Future<List<WeeklyTaskModel>> getWeeklyTasks({required DateTime week});

  /// Get the [WeeklyTaskModel] by [weeklyTaskId] from the local database.
  Future<WeeklyTaskModel?> getWeeklyTaskById(int weeklyTaskId, {required DateTime week});

  /// Create [WeeklyTaskModel] to the local database.
  Future<void> createWeeklyTask(WeeklyTaskModel weeklyTask);

  /// Update [WeeklyTaskModel] in the local database.
  Future<void> updateWeeklyTask(WeeklyTaskModel weeklyTask);

  /// Remove [WeeklyTaskModel] from the local database.
  Future<void> deleteWeeklyTask(int weeklyTaskId);

  /// Remove all [WeeklyTask] from the local database.
  Future<void> deleteAllWeeklyTasks();

  /// Mark [WeeklyTaskModel] as done in the local database.
  Future<void> toggleTaskCompletion(int weeklyTaskId, {required DateTime week});

  /// Take back the completion of every weekly task.
  Future<void> resetWeeklyTasks();
}

/// {@macro weekly_tasks_datasource}
final class WeeklyTasksDatasourceImpl implements WeeklyTasksDatasource {
  /// {@macro weekly_tasks_datasource}
  const WeeklyTasksDatasourceImpl(this.dataSource);

  /// [SqlDatabase] for working with [WeeklyTaskModel] data from local storage.
  final SqlDatabaseSource dataSource;

  @override
  Future<List<WeeklyTaskModel>> getWeeklyTasks({required DateTime week}) =>
      dataSource.dao<WeeklyTasksDao>().getAllTasks(week: week);

  @override
  Future<WeeklyTaskModel?> getWeeklyTaskById(int weeklyTaskId, {required DateTime week}) =>
      dataSource.dao<WeeklyTasksDao>().getTaskById(weeklyTaskId, week: week);

  @override
  Future<void> createWeeklyTask(WeeklyTaskModel weeklyTask) => dataSource.dao<WeeklyTasksDao>().insertTask(weeklyTask);

  @override
  Future<void> updateWeeklyTask(WeeklyTaskModel weeklyTask) => dataSource.dao<WeeklyTasksDao>().updateTask(weeklyTask);

  @override
  Future<void> deleteWeeklyTask(int weeklyTaskId) => dataSource.dao<WeeklyTasksDao>().deleteTask(weeklyTaskId);

  @override
  Future<void> deleteAllWeeklyTasks() => dataSource.dao<WeeklyTasksDao>().deleteAllTasks();

  @override
  Future<void> toggleTaskCompletion(int weeklyTaskId, {required DateTime week}) =>
      dataSource.dao<WeeklyTasksDao>().toggleTaskCompletion(weeklyTaskId, week: week);

  @override
  Future<void> resetWeeklyTasks() => dataSource.dao<WeeklyTasksDao>().resetTasksCompletions();
}
