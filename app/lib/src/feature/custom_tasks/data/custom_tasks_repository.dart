import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_datasource.dart';
import 'package:database/database.dart';

/// {@template custom_tasks_repository}
/// [CustomTasksRepository] for working with custom tasks and their categories.
/// {@endtemplate}
abstract interface class CustomTasksRepository {
  /// Get all tasks, also those of completed categories.
  Future<List<CustomTaskModel>> getTasks();

  /// Get a task by [taskId].
  Future<CustomTaskModel?> getTaskById(CustomTaskId taskId);

  /// Create [task]; with [newCategory] also a category of this name for it, both or none.
  Future<void> createTask(CustomTaskModel task, {String? newCategory});

  /// Update [task]; with [newCategory] also create a category of this name for it, both or none.
  Future<void> updateTask(CustomTaskModel task, {String? newCategory});

  /// Delete the tasks with [taskIds].
  Future<void> deleteTasks(Iterable<CustomTaskId> taskIds);

  /// Get all categories.
  Future<List<CustomTaskCategoryModel>> getCategories();

  /// Get a category by [categoryId].
  Future<CustomTaskCategoryModel?> getCategoryById(CustomTaskCategoryId categoryId);

  /// Create [category].
  Future<void> createCategory(CustomTaskCategoryModel category);

  /// Update [category].
  Future<void> updateCategory(CustomTaskCategoryModel category);

  /// Delete a category; its tasks stay without a category when [keepTasks] is set and are deleted otherwise.
  Future<void> deleteCategory(CustomTaskCategoryId categoryId, {required bool keepTasks});
}

/// {@macro custom_tasks_repository}
final class CustomTasksRepositoryImpl implements CustomTasksRepository {
  /// {@macro custom_tasks_repository}
  CustomTasksRepositoryImpl(this._datasource);

  final CustomTasksDatasource _datasource;

  @override
  Future<List<CustomTaskModel>> getTasks() => _datasource.getTasks();

  @override
  Future<CustomTaskModel?> getTaskById(CustomTaskId taskId) => _datasource.getTaskById(taskId);

  @override
  Future<void> createTask(CustomTaskModel task, {String? newCategory}) =>
      _datasource.createTask(task, newCategory: newCategory);

  @override
  Future<void> updateTask(CustomTaskModel task, {String? newCategory}) =>
      _datasource.updateTask(task, newCategory: newCategory);

  @override
  Future<void> deleteTasks(Iterable<CustomTaskId> taskIds) => _datasource.deleteTasks(taskIds);

  @override
  Future<List<CustomTaskCategoryModel>> getCategories() => _datasource.getCategories();

  @override
  Future<CustomTaskCategoryModel?> getCategoryById(CustomTaskCategoryId categoryId) =>
      _datasource.getCategoryById(categoryId);

  @override
  Future<void> createCategory(CustomTaskCategoryModel category) => _datasource.createCategory(category);

  @override
  Future<void> updateCategory(CustomTaskCategoryModel category) => _datasource.updateCategory(category);

  @override
  Future<void> deleteCategory(CustomTaskCategoryId categoryId, {required bool keepTasks}) =>
      _datasource.deleteCategory(categoryId, keepTasks: keepTasks);
}
