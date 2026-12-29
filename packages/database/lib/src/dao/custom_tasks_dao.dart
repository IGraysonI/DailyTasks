import 'package:database/database.dart';
import 'package:database/src/service/basic_dao.dart';

final class CustomTasksDao extends BasicDao<CustomTasks, CustomTask, SqlDatabase> {
  CustomTasksDao(super.db, {required super.companionType});

  @override
  TableInfo<CustomTasks, CustomTask> get table => db.customTasks;

  /// Get all tasks in the order of creation.
  Future<List<CustomTaskModel>> getAllTasks() async {
    final tasks = await (select(table)..orderBy([(tbl) => OrderingTerm.asc(tbl.id)])).get();
    return tasks.map(CustomTaskModel.fromTable).toList();
  }

  /// Get a task by [taskId].
  Future<CustomTaskModel?> getTaskById(CustomTaskId taskId) async {
    final task = await getById(taskId);
    return task == null ? null : CustomTaskModel.fromTable(task);
  }

  /// Insert a new task and return its id.
  Future<CustomTaskId> insertTask(CustomTaskModel task) => insert(
    CustomTasksCompanion.insert(
      title: task.title,
      description: Value(task.description),
      isCompleted: Value(task.isCompleted),
      dueAt: Value(_storedTime(task.dueAt)),
      categoryId: Value(task.categoryId),
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    ),
  );

  /// Update the task with the id of [task].
  Future<void> updateTask(CustomTaskModel task) => updateById(
    task.id,
    CustomTasksCompanion(
      title: Value(task.title),
      description: Value(task.description),
      isCompleted: Value(task.isCompleted),
      dueAt: Value(_storedTime(task.dueAt)),
      categoryId: Value(task.categoryId),
      updatedAt: Value(task.updatedAt),
    ),
  );

  /// Delete the tasks with [taskIds].
  Future<void> deleteTasks(Iterable<CustomTaskId> taskIds) async =>
      await (delete(table)..where((tbl) => tbl.id.isIn(taskIds))).go();

  /// Delete the tasks of a category.
  Future<void> deleteTasksOfCategory(CustomTaskCategoryId categoryId) async =>
      await (delete(table)..where((tbl) => tbl.categoryId.equals(categoryId))).go();

  /// Leave the tasks of a category without one.
  Future<void> removeCategoryFromTasks(CustomTaskCategoryId categoryId) async =>
      await (update(table)..where((tbl) => tbl.categoryId.equals(categoryId))).write(
        const CustomTasksCompanion(categoryId: Value(null)),
      );

  static DateTime? _storedTime(DateTime? time) =>
      time == null ? null : DateTime.utc(time.year, time.month, time.day, time.hour, time.minute);
}
