import 'package:database/database.dart';
import 'package:database/src/service/synced_dao.dart';

final class DailyTasksDao extends SyncedDao<DailyTasks, DailyTask, SqlDatabase> {
  DailyTasksDao(super.db, {required super.companionType});

  @override
  TableInfo<DailyTasks, DailyTask> get table => db.dailyTasks;

  /// Get all tasks and return as a list of [DailyTaskModel]
  Future<List<DailyTaskModel>> getAllTasks() async {
    final tasks = await getAll();
    return tasks.map(DailyTaskModel.fromTable).toList();
  }

  /// Get a task by [taskId] and return as a [DailyTaskModel]
  Future<DailyTaskModel?> getTaskById(int taskId) async {
    final task = await getById(taskId);
    return task != null ? DailyTaskModel.fromTable(task) : null;
  }

  /// Insert a new task into the database
  Future<void> insertTask(DailyTaskModel dailyTaskModel) async => await into(table).insert(
    DailyTasksCompanion.insert(
      title: dailyTaskModel.title,
      description: Value(dailyTaskModel.description),
      weight: dailyTaskModel.weight,
      isCompleted: Value(dailyTaskModel.isCompleted),
      createdAt: dailyTaskModel.createdAt,
      updatedAt: dailyTaskModel.updatedAt,
    ),
  );

  /// Update a task in the database
  Future<void> updateTask(DailyTaskModel task) async => await updateById(
    task.id,
    DailyTasksCompanion(
      title: Value(task.title),
      description: Value(task.description),
      weight: Value(task.weight),
      isCompleted: Value(task.isCompleted),
    ),
  );

  /// Delete a task from the database
  Future<void> deleteTask(int taskId) async => await deleteById(taskId);

  /// Delete all tasks from the database
  Future<void> deleteAllTasks() async => await deleteAll();

  /// Toggle task completion status
  Future<void> toggleTaskCompletion(int taskId) async {
    final task = await getTaskById(taskId);
    if (task == null) return;
    await updateTask(
      task.copyWith(isCompleted: !task.isCompleted),
    );
  }

  /// Set all tasks as not completed on new day
  Future<void> resetTasksCompletions() async => await updateWhere(
    (tbl) => tbl.isCompleted.equals(true),
    const DailyTasksCompanion(isCompleted: Value(false)),
  );
}
