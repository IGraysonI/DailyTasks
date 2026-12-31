import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

CustomTaskModel _task(String title, {int? categoryId}) =>
    CustomTaskModel.create(title: title, description: null, categoryId: categoryId);

void main() {
  late SqlDatabase database;
  late CustomTasksDatasource datasource;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = CustomTasksDatasourceImpl(SqlDatabaseSource.forTesting(database));
  });

  tearDown(() => database.close());

  Future<CustomTaskCategoryModel> createCategory(String title, {DateTime? endDate}) async {
    await datasource.createCategory(CustomTaskCategoryModel.create(title: title, endDate: endDate));
    return (await datasource.getCategories()).last;
  }

  group('CustomTasksDatasource tasks', () {
    test('creates, updates and deletes tasks', () async {
      await datasource.createTask(
        CustomTaskModel.create(title: 'Milk', description: 'Two bottles'),
      );
      await datasource.createTask(_task('Bread'));
      final [milk, bread] = await datasource.getTasks();
      expect((milk.title, milk.description, milk.isCompleted, milk.categoryId), ('Milk', 'Two bottles', false, null));

      await datasource.updateTask(milk.copyWith(title: 'Oat milk', description: () => null, isCompleted: true));
      final updated = await datasource.getTaskById(milk.id);
      expect((updated?.title, updated?.description, updated?.isCompleted), ('Oat milk', null, true));

      await datasource.deleteTasks([milk.id]);
      expect((await datasource.getTasks()).single.id, bread.id);
      expect(await datasource.getTaskById(milk.id), isNull);
    });

    test('creates a new category together with a task, also when the task is edited', () async {
      await datasource.createTask(_task('Milk'), newCategory: 'Shopping');
      final shopping = (await datasource.getCategories()).single;
      final task = (await datasource.getTasks()).single;
      expect((shopping.title, task.categoryId), ('Shopping', shopping.id));

      await datasource.updateTask(task, newCategory: 'Food');
      final food = (await datasource.getCategories()).last;
      expect((food.title, (await datasource.getTasks()).single.categoryId), ('Food', food.id));
    });
  });

  test('CustomTasksDatasource keeps the wall clock time of a task and can remove it', () async {
    final dueAt = DateTime(2027, 1, 2, 15, 30);
    await datasource.createTask(CustomTaskModel.create(title: 'Milk', description: null, dueAt: dueAt));
    final task = (await datasource.getTasks()).single;
    expect(task.dueAt, dueAt);
    // 15:30 UTC, whatever the time zone of the device is.
    expect((await database.select(database.customTasks).get()).single.dueAt?.toUtc(), DateTime.utc(2027, 1, 2, 15, 30));

    await datasource.updateTask(task.copyWith(title: 'Oat milk'));
    expect((await datasource.getTaskById(task.id))?.dueAt, dueAt);
    await datasource.updateTask(task.copyWith(dueAt: () => null));
    expect((await datasource.getTaskById(task.id))?.dueAt, isNull);
  });

  group('CustomTasksDatasource categories', () {
    test('keeps the calendar day of the end date and can remove it', () async {
      final category = await createCategory('Shopping', endDate: DateTime(2027, 1, 2, 18, 30));
      expect(category.endDate, DateTime(2027, 1, 2));
      // Midnight UTC, whatever the time zone of the device is.
      expect(
        (await database.select(database.customTaskCategories).get()).single.endDate?.toUtc(),
        DateTime.utc(2027, 1, 2),
      );

      await datasource.updateCategory(category.copyWith(endDate: () => null, isCompleted: true));
      final updated = await datasource.getCategoryById(category.id);
      expect((updated?.title, updated?.endDate, updated?.isCompleted), ('Shopping', null, true));
    });

    test('deletes a category with its tasks', () async {
      final shopping = await createCategory('Shopping');
      final work = await createCategory('Work');
      await datasource.createTask(_task('Milk', categoryId: shopping.id));
      await datasource.createTask(_task('Report', categoryId: work.id));
      await datasource.createTask(_task('Call mom'));

      await datasource.deleteCategory(shopping.id, keepTasks: false);

      expect((await datasource.getCategories()).single.id, work.id);
      expect((await datasource.getTasks()).map((task) => task.title), ['Report', 'Call mom']);
    });

    test('deletes a category and keeps its tasks without one', () async {
      final shopping = await createCategory('Shopping');
      final work = await createCategory('Work');
      await datasource.createTask(_task('Milk', categoryId: shopping.id));
      await datasource.createTask(_task('Report', categoryId: work.id));

      await datasource.deleteCategory(shopping.id, keepTasks: true);

      expect((await datasource.getTasks()).map((task) => task.categoryId), [null, work.id]);
    });
  });
}
