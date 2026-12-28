import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_repository.dart';
import 'package:daily_tasks/src/feature/custom_tasks/enum/end_date_status.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';

part 'custom_tasks_state.dart';

/// {@template custom_tasks_controller}
/// Controller for custom tasks and their categories.
/// {@endtemplate}
final class CustomTasksController extends StateController<CustomTasksState> with SequentialControllerHandler {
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
  void fetch() => _change('load custom tasks', () async {});

  /// Create a task in the category [categoryId], or in a new category named [newCategory].
  void createTask({
    required String title,
    required String? description,
    CustomTaskCategoryId? categoryId,
    String? newCategory,
  }) => _change(
    'create custom task',
    () => _repository.createTask(
      CustomTaskModel.create(title: title, description: description, categoryId: categoryId),
      newCategory: newCategory,
    ),
  );

  /// Change a task and move it to the category [categoryId], or to a new category named [newCategory].
  void updateTask(
    CustomTaskId taskId, {
    required String title,
    required String? description,
    CustomTaskCategoryId? categoryId,
    String? newCategory,
  }) => _change('update custom task', () async {
    final task = await _requireTask(taskId);
    await _repository.updateTask(
      task.copyWith(
        title: title,
        description: () => description,
        categoryId: () => categoryId,
        updatedAt: DateTime.now(),
      ),
      newCategory: newCategory,
    );
  });

  /// Complete a task, or make a completed one unfinished again.
  void toggleTask(CustomTaskId taskId) => _change('toggle custom task', () async {
    final task = await _requireTask(taskId);
    await _repository.updateTask(task.copyWith(isCompleted: !task.isCompleted, updatedAt: DateTime.now()));
  });

  /// Delete the tasks with [taskIds].
  void deleteTasks(Iterable<CustomTaskId> taskIds) =>
      _change('delete custom tasks', () => _repository.deleteTasks(taskIds));

  /// Create a category.
  void createCategory({required String title, DateTime? endDate}) => _change(
    'create category',
    () => _repository.createCategory(CustomTaskCategoryModel.create(title: title, endDate: endDate)),
  );

  /// Change the name and the end date of a category; without [endDate] it has none.
  void updateCategory(CustomTaskCategoryId categoryId, {required String title, required DateTime? endDate}) => _change(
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
  void setCategoryCompleted(CustomTaskCategoryId categoryId, {required bool isCompleted}) => _change(
    'complete category',
    () async => _repository.updateCategory(
      (await _requireCategory(categoryId)).copyWith(isCompleted: isCompleted, updatedAt: DateTime.now()),
    ),
  );

  /// Delete a category; its tasks stay without a category when [keepTasks] is set and are deleted otherwise.
  void deleteCategory(CustomTaskCategoryId categoryId, {required bool keepTasks}) =>
      _change('delete category', () => _repository.deleteCategory(categoryId, keepTasks: keepTasks));

  Future<CustomTaskModel> _requireTask(CustomTaskId taskId) async =>
      await _repository.getTaskById(taskId) ?? (throw StateError('Custom task $taskId not found'));

  Future<CustomTaskCategoryModel> _requireCategory(CustomTaskCategoryId categoryId) async =>
      await _repository.getCategoryById(categoryId) ?? (throw StateError('Category $categoryId not found'));

  // TODO: Move and make it generic in StateController, so that it can be used in other controllers as well.
  /// Run [change] and load the result. [action] names the change in messages.
  void _change(String action, Future<void> Function() change) => handle(
    () async {
      setState(
        CustomTasksState.processing(tasks: state.tasks, categories: state.categories, message: 'Started: $action'),
      );
      await change();
      final tasks = await _repository.getTasks();
      final categories = await _repository.getCategories();
      setState(CustomTasksState.idle(tasks: tasks, categories: categories, message: 'Finished: $action'));
    },
    error: (error, _) async => setState(
      CustomTasksState.idle(
        tasks: state.tasks,
        categories: state.categories,
        error: kDebugMode ? 'Failed to $action: $error' : 'Failed to $action',
        message: 'Failed to $action',
      ),
    ),
  );
}
