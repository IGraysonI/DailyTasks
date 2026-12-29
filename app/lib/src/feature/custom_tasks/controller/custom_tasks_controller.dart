import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/reloading_controller.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_repository.dart';
import 'package:daily_tasks/src/feature/custom_tasks/enum/end_date_status.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';

part 'custom_tasks_state.dart';

/// {@template custom_tasks_controller}
/// Controller for custom tasks and their categories.
/// {@endtemplate}
final class CustomTasksController extends ReloadingController<CustomTasksState> {
  /// {@macro custom_tasks_controller}
  CustomTasksController({
    required CustomTasksRepository customTasksRepository,
    super.initialState = const CustomTasksState.idle(
      tasks: [],
      categories: [],
      message: 'Initializing custom tasks',
    ),
  }) : _repository = customTasksRepository;

  final CustomTasksRepository _repository;

  /// Load the tasks and categories.
  void fetch() => change('load custom tasks', () async {}, kind: ChangeKind.load);

  /// Create a task in the category [categoryId], or in a new category named [newCategory].
  void createTask({
    required String title,
    required String? description,
    CustomTaskCategoryId? categoryId,
    String? newCategory,
    DateTime? dueAt,
  }) => change(
    'create custom task',
    () => _repository.createTask(
      CustomTaskModel.create(title: title, description: description, categoryId: categoryId, dueAt: dueAt),
      newCategory: newCategory,
    ),
  );

  /// Change a task and move it to the category [categoryId], or to a new category named [newCategory].
  /// Without [dueAt] it has no time.
  void updateTask(
    CustomTaskId taskId, {
    required String title,
    required String? description,
    required DateTime? dueAt,
    CustomTaskCategoryId? categoryId,
    String? newCategory,
  }) => change('update custom task', () async {
    final task = await _requireTask(taskId);
    await _repository.updateTask(
      task.copyWith(
        title: title,
        description: () => description,
        categoryId: () => categoryId,
        dueAt: () => dueAt,
        updatedAt: DateTime.now(),
      ),
      newCategory: newCategory,
    );
  });

  /// Complete a task, or make a completed one unfinished again.
  void toggleTask(CustomTaskId taskId) => change('toggle custom task', () async {
    final task = await _requireTask(taskId);
    await _repository.updateTask(task.copyWith(isCompleted: !task.isCompleted, updatedAt: DateTime.now()));
  });

  /// Delete the tasks with [taskIds].
  void deleteTasks(Iterable<CustomTaskId> taskIds) =>
      change('delete custom tasks', () => _repository.deleteTasks(taskIds), kind: ChangeKind.delete);

  /// Create a category.
  void createCategory({required String title, DateTime? endDate}) => change(
    'create category',
    () => _repository.createCategory(CustomTaskCategoryModel.create(title: title, endDate: endDate)),
  );

  /// Change the name and the end date of a category; without [endDate] it has none.
  void updateCategory(CustomTaskCategoryId categoryId, {required String title, required DateTime? endDate}) => change(
    'update category',
    () async => _repository.updateCategory(
      (await _requireCategory(categoryId)).copyWith(
        title: title,
        endDate: () => endDate,
        updatedAt: DateTime.now(),
      ),
    ),
  );

  /// Complete a category, or reopen a completed one. Its tasks stay as they are.
  void setCategoryCompleted(CustomTaskCategoryId categoryId, {required bool isCompleted}) => change(
    'complete category',
    () async => _repository.updateCategory(
      (await _requireCategory(categoryId)).copyWith(isCompleted: isCompleted, updatedAt: DateTime.now()),
    ),
  );

  /// Delete a category; its tasks stay without a category when [keepTasks] is set and are deleted otherwise.
  void deleteCategory(CustomTaskCategoryId categoryId, {required bool keepTasks}) => change(
    'delete category',
    () => _repository.deleteCategory(categoryId, keepTasks: keepTasks),
    kind: ChangeKind.delete,
  );

  Future<CustomTaskModel> _requireTask(CustomTaskId taskId) async =>
      await _repository.getTaskById(taskId) ?? (throw StateError('Custom task $taskId not found'));

  Future<CustomTaskCategoryModel> _requireCategory(CustomTaskCategoryId categoryId) async =>
      await _repository.getCategoryById(categoryId) ?? (throw StateError('Category $categoryId not found'));

  @override
  @protected
  CustomTasksState processing(String message) =>
      CustomTasksState.processing(tasks: state.tasks, categories: state.categories, message: message);

  @override
  @protected
  CustomTasksState idle(String message, {ChangeKind? error}) =>
      CustomTasksState.idle(tasks: state.tasks, categories: state.categories, message: message, error: error);

  @override
  @protected
  Future<CustomTasksState> load(String message) async => CustomTasksState.idle(
    tasks: await _repository.getTasks(),
    categories: await _repository.getCategories(),
    message: message,
  );
}
