import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_repository.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCustomTasksRepository extends Mock implements CustomTasksRepository {}

CustomTaskModel _task(int id, {int? categoryId, bool isCompleted = false}) => CustomTaskModel(
  id: id,
  title: 'Task $id',
  description: 'Description',
  isCompleted: isCompleted,
  categoryId: categoryId,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

CustomTaskCategoryModel _category(int id, {DateTime? endDate, bool isCompleted = false}) => CustomTaskCategoryModel(
  id: id,
  title: 'Category $id',
  endDate: endDate,
  isCompleted: isCompleted,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  late _MockCustomTasksRepository repository;
  late CustomTasksController controller;

  setUpAll(() {
    registerFallbackValue(_task(0));
    registerFallbackValue(_category(0));
  });

  setUp(() {
    repository = _MockCustomTasksRepository();
    when(() => repository.getTasks()).thenAnswer((_) async => [_task(1, categoryId: 5)]);
    when(() => repository.getCategories()).thenAnswer((_) async => [_category(5)]);
    when(() => repository.getTaskById(1)).thenAnswer((_) async => _task(1, categoryId: 5));
    when(() => repository.getTaskById(2)).thenAnswer((_) async => null);
    when(() => repository.getCategoryById(5)).thenAnswer((_) async => _category(5, endDate: DateTime(2027, 1, 2)));
    when(() => repository.createTask(any(), newCategory: any(named: 'newCategory'))).thenAnswer((_) async {});
    when(() => repository.updateTask(any(), newCategory: any(named: 'newCategory'))).thenAnswer((_) async {});
    when(() => repository.updateCategory(any())).thenAnswer((_) async {});
    when(
      () => repository.deleteCategory(any(), keepTasks: any(named: 'keepTasks')),
    ).thenAnswer((_) async {});
    controller = CustomTasksController(customTasksRepository: repository);
  });

  tearDown(() => controller.dispose());

  CustomTaskModel updatedTask() =>
      verify(() => repository.updateTask(captureAny(), newCategory: any(named: 'newCategory'))).captured.single
          as CustomTaskModel;

  CustomTaskCategoryModel updatedCategory() =>
      verify(() => repository.updateCategory(captureAny())).captured.single as CustomTaskCategoryModel;

  group('CustomTasksController', () {
    test('fetch loads tasks and categories', () async {
      controller.fetch();
      await pumpEventQueue();

      expect(controller.state, isA<CustomTasksState$Idle>());
      expect(controller.state.tasks.single.id, 1);
      expect(controller.state.categories.single.id, 5);
    });

    test('createTask passes the new category on and reloads', () async {
      controller.createTask(title: 'Milk', description: null, newCategory: 'Shopping');
      await pumpEventQueue();

      final task =
          verify(() => repository.createTask(captureAny(), newCategory: 'Shopping')).captured.single as CustomTaskModel;
      expect((task.title, task.isCompleted, task.categoryId), ('Milk', false, null));
      expect(controller.state.tasks, hasLength(1));
    });

    test('updateTask clears the description and the category', () async {
      controller.updateTask(1, title: 'New', description: null);
      await pumpEventQueue();

      final task = updatedTask();
      expect((task.id, task.title, task.description, task.categoryId), (1, 'New', null, null));
    });

    test('toggleTask keeps everything else', () async {
      controller.toggleTask(1);
      await pumpEventQueue();

      final task = updatedTask();
      expect((task.isCompleted, task.title, task.categoryId), (true, 'Task 1', 5));
    });

    test('updateCategory removes the end date, completing keeps it', () async {
      controller.updateCategory(5, title: 'New', endDate: null);
      await pumpEventQueue();
      final renamed = updatedCategory();
      expect((renamed.title, renamed.endDate), ('New', null));

      controller.setCategoryCompleted(5, isCompleted: true);
      await pumpEventQueue();
      final completed = updatedCategory();
      expect((completed.isCompleted, completed.endDate), (true, DateTime(2027, 1, 2)));
    });

    test('deleteCategory passes on whether tasks are kept', () async {
      controller.deleteCategory(5, keepTasks: true);
      await pumpEventQueue();

      verify(() => repository.deleteCategory(5, keepTasks: true)).called(1);
    });

    test('a failed change reports an error and keeps the loaded data', () async {
      controller
        ..fetch()
        ..toggleTask(2);
      await pumpEventQueue();

      expect(controller.state.error, isNotNull);
      expect(controller.state.tasks, hasLength(1));
      verifyNever(() => repository.updateTask(any(), newCategory: any(named: 'newCategory')));
    });
  });

  group('CustomTasksState', () {
    final state = CustomTasksState.idle(
      tasks: [_task(1), _task(2, categoryId: 10), _task(3, categoryId: 13)],
      categories: [
        _category(10),
        _category(11, endDate: DateTime(2027, 1, 5)),
        _category(12, endDate: DateTime(2027, 1, 2)),
        _category(13, isCompleted: true),
      ],
    );

    test('puts categories whose end date has come first and leaves completed ones out', () {
      expect(state.openCategories(DateTime(2027, 1, 2, 12)).map((category) => category.id), [12, 10, 11]);
      expect(state.completedCategories.single.id, 13);
    });

    test('leaves the tasks of completed categories out of the open tasks', () {
      expect(state.openTasks.map((task) => task.id), [1, 2]);
      expect(state.tasksOf(null).single.id, 1);
      expect(state.tasksOf(13).single.id, 3);
    });
  });
}
