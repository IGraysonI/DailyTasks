import 'package:database/database.dart';
import 'package:database/src/service/stored_day.dart';
import 'package:database/src/service/synced_dao.dart';

final class WeeklyTasksDao extends SyncedDao<WeeklyTasks, WeeklyTask, SqlDatabase> {
  WeeklyTasksDao(super.db, {required super.companionType});

  @override
  TableInfo<WeeklyTasks, WeeklyTask> get table => db.weeklyTasks;

  /// Get all tasks as they are in the week that starts on [week].
  Future<List<WeeklyTaskModel>> getAllTasks({required DateTime week}) async {
    final tasks = await getAll();
    return tasks.map((task) => WeeklyTaskModel.fromTable(task, week: week)).toList();
  }

  /// Get a task by [taskId] as it is in the week that starts on [week].
  Future<WeeklyTaskModel?> getTaskById(int taskId, {required DateTime week}) async {
    final task = await getById(taskId);
    return task != null ? WeeklyTaskModel.fromTable(task, week: week) : null;
  }

  /// Insert a new task, which is not completed.
  Future<void> insertTask(WeeklyTaskModel weeklyTaskModel) async => await into(table).insert(
    WeeklyTasksCompanion.insert(
      title: weeklyTaskModel.title,
      description: Value(weeklyTaskModel.description),
      weight: weeklyTaskModel.weight,
      createdAt: weeklyTaskModel.createdAt,
      updatedAt: weeklyTaskModel.updatedAt,
    ),
  );

  /// Update the title, description and weight of a task; its completion changes only with [toggleTaskCompletion].
  Future<void> updateTask(WeeklyTaskModel task) async => await updateById(
    task.id,
    WeeklyTasksCompanion(
      title: Value(task.title),
      description: Value(task.description),
      weight: Value(task.weight),
    ),
  );

  /// Delete a task from the database
  Future<void> deleteTask(int taskId) async => await deleteById(taskId);

  /// Delete all tasks from the database
  Future<void> deleteAllTasks() async => await deleteAll();

  /// Complete the task in the week that starts on [week], or take its completion back.
  Future<void> toggleTaskCompletion(int taskId, {required DateTime week}) async {
    final task = await getById(taskId);
    if (task == null) return;
    final isCompleted = task.completedOn?.isAtSameMomentAs(storedDay(week)) ?? false;
    await updateById(taskId, WeeklyTasksCompanion(completedOn: Value(isCompleted ? null : storedDay(week))));
  }

  /// Take back the completion of every task.
  Future<void> resetTasksCompletions() async =>
      await updateWhere((tbl) => tbl.completedOn.isNotNull(), const WeeklyTasksCompanion(completedOn: Value(null)));
}
