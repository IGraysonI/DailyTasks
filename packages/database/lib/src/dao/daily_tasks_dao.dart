import 'package:database/database.dart';
import 'package:database/src/service/stored_day.dart';
import 'package:database/src/service/synced_dao.dart';

final class DailyTasksDao extends SyncedDao<DailyTasks, DailyTask, SqlDatabase> {
  DailyTasksDao(super.db, {required super.companionType});

  @override
  TableInfo<DailyTasks, DailyTask> get table => db.dailyTasks;

  /// Get all tasks as they are on [day].
  Future<List<DailyTaskModel>> getAllTasks({required DateTime day}) async {
    final tasks = await getAll();
    return tasks.map((task) => DailyTaskModel.fromTable(task, day: day)).toList();
  }

  /// Get a task by [taskId] as it is on [day].
  Future<DailyTaskModel?> getTaskById(int taskId, {required DateTime day}) async {
    final task = await getById(taskId);
    return task != null ? DailyTaskModel.fromTable(task, day: day) : null;
  }

  /// Insert a new task, which is not completed.
  Future<void> insertTask(DailyTaskModel dailyTaskModel) async => await into(table).insert(
    DailyTasksCompanion.insert(
      title: dailyTaskModel.title,
      description: Value(dailyTaskModel.description),
      weight: dailyTaskModel.weight,
      createdAt: dailyTaskModel.createdAt,
      updatedAt: dailyTaskModel.updatedAt,
    ),
  );

  /// Update the title, description and weight of a task; its completion changes only with [toggleTaskCompletion].
  Future<void> updateTask(DailyTaskModel task) async => await updateById(
    task.id,
    DailyTasksCompanion(
      title: Value(task.title),
      description: Value(task.description),
      weight: Value(task.weight),
    ),
  );

  /// Delete a task from the database
  Future<void> deleteTask(int taskId) async => await deleteById(taskId);

  /// Delete all tasks from the database
  Future<void> deleteAllTasks() async => await deleteAll();

  /// Complete the task on [day], or take its completion back.
  Future<void> toggleTaskCompletion(int taskId, {required DateTime day}) async {
    final task = await getById(taskId);
    if (task == null) return;
    final isCompleted = task.completedOn?.isAtSameMomentAs(storedDay(day)) ?? false;
    await updateById(taskId, DailyTasksCompanion(completedOn: Value(isCompleted ? null : storedDay(day))));
  }

  /// Take back the completion of every task.
  Future<void> resetTasksCompletions() async =>
      await updateWhere((tbl) => tbl.completedOn.isNotNull(), const DailyTasksCompanion(completedOn: Value(null)));
}
