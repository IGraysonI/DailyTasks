import 'package:database/database.dart';

/// {@template custom_tasks_datasource}
/// [CustomTasksDatasource] stores custom tasks and their categories.
/// {@endtemplate}
abstract interface class CustomTasksDatasource {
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

/// {@macro custom_tasks_datasource}
final class CustomTasksDatasourceImpl implements CustomTasksDatasource {
  /// {@macro custom_tasks_datasource}
  CustomTasksDatasourceImpl(this._dataSource);

  final SqlDatabaseSource _dataSource;

  CustomTasksDao get _tasks => _dataSource.dao<CustomTasksDao>();
  CustomTaskCategoriesDao get _categories => _dataSource.dao<CustomTaskCategoriesDao>();

  @override
  Future<List<CustomTaskModel>> getTasks() => _tasks.getAllTasks();

  @override
  Future<CustomTaskModel?> getTaskById(CustomTaskId taskId) => _tasks.getTaskById(taskId);

  @override
  Future<void> createTask(CustomTaskModel task, {String? newCategory}) =>
      _dataSource.dbTransaction(() async => _tasks.insertTask(await _withCategory(task, newCategory)));

  @override
  Future<void> updateTask(CustomTaskModel task, {String? newCategory}) =>
      _dataSource.dbTransaction(() async => _tasks.updateTask(await _withCategory(task, newCategory)));

  Future<CustomTaskModel> _withCategory(CustomTaskModel task, String? newCategory) async {
    if (newCategory == null) return task;
    final categoryId = await _categories.insertCategory(CustomTaskCategoryModel.create(title: newCategory));
    return task.copyWith(categoryId: () => categoryId);
  }

  @override
  Future<void> deleteTasks(Iterable<CustomTaskId> taskIds) => _tasks.deleteTasks(taskIds);

  @override
  Future<List<CustomTaskCategoryModel>> getCategories() => _categories.getAllCategories();

  @override
  Future<CustomTaskCategoryModel?> getCategoryById(CustomTaskCategoryId categoryId) =>
      _categories.getCategoryById(categoryId);

  @override
  Future<void> createCategory(CustomTaskCategoryModel category) => _categories.insertCategory(category);

  @override
  Future<void> updateCategory(CustomTaskCategoryModel category) => _categories.updateCategory(category);

  @override
  Future<void> deleteCategory(CustomTaskCategoryId categoryId, {required bool keepTasks}) =>
      _dataSource.dbTransaction(() async {
        if (keepTasks) {
          await _tasks.removeCategoryFromTasks(categoryId);
        } else {
          await _tasks.deleteTasksOfCategory(categoryId);
        }
        await _categories.deleteById(categoryId);
      });
}
