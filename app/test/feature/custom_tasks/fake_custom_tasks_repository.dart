import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_repository.dart';
import 'package:database/database.dart';

/// Keeps tasks and categories in memory for widget tests.
class FakeCustomTasksRepository implements CustomTasksRepository {
  final List<CustomTaskModel> tasks = [];
  final List<CustomTaskCategoryModel> categories = [];
  int _lastId = 0;

  CustomTaskCategoryId addCategory(String title, {DateTime? endDate, bool isCompleted = false}) {
    final now = DateTime.now();
    categories.add(
      CustomTaskCategoryModel(
        id: ++_lastId,
        title: title,
        endDate: endDate,
        isCompleted: isCompleted,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return _lastId;
  }

  void addTask(String title, {CustomTaskCategoryId? categoryId, bool isCompleted = false, DateTime? dueAt}) {
    final now = DateTime.now();
    tasks.add(
      CustomTaskModel(
        id: ++_lastId,
        title: title,
        description: null,
        isCompleted: isCompleted,
        categoryId: categoryId,
        dueAt: dueAt,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<List<CustomTaskModel>> getTasks() async => [...tasks];

  @override
  Future<CustomTaskModel?> getTaskById(CustomTaskId taskId) async =>
      tasks.where((task) => task.id == taskId).firstOrNull;

  @override
  Future<void> createTask(CustomTaskModel task, {String? newCategory}) async => addTask(
    task.title,
    categoryId: newCategory == null ? task.categoryId : addCategory(newCategory),
    dueAt: task.dueAt,
  );

  @override
  Future<void> updateTask(CustomTaskModel task, {String? newCategory}) async =>
      tasks[tasks.indexWhere((item) => item.id == task.id)] = task;

  @override
  Future<void> deleteTasks(Iterable<CustomTaskId> taskIds) async =>
      tasks.removeWhere((task) => taskIds.contains(task.id));

  @override
  Future<List<CustomTaskCategoryModel>> getCategories() async => [...categories];

  @override
  Future<CustomTaskCategoryModel?> getCategoryById(CustomTaskCategoryId categoryId) async =>
      categories.where((category) => category.id == categoryId).firstOrNull;

  @override
  Future<void> createCategory(CustomTaskCategoryModel category) async =>
      addCategory(category.title, endDate: category.endDate);

  @override
  Future<void> updateCategory(CustomTaskCategoryModel category) async =>
      categories[categories.indexWhere((item) => item.id == category.id)] = category;

  @override
  Future<void> deleteCategory(CustomTaskCategoryId categoryId, {required bool keepTasks}) async {
    categories.removeWhere((category) => category.id == categoryId);
    if (!keepTasks) return tasks.removeWhere((task) => task.categoryId == categoryId);
    for (final (index, task) in tasks.indexed) {
      if (task.categoryId == categoryId) tasks[index] = task.copyWith(categoryId: () => null);
    }
  }
}
