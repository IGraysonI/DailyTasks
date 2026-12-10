import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DailyTaskModel _newTask({String title = 'Task', int weight = 1, bool isCompleted = false}) =>
    DailyTaskModel.create(title: title, description: null, weight: weight, isCompleted: isCompleted);

void main() {
  late SqlDatabase database;
  late DailyTasksDatasource datasource;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = DailyTasksDatasourceImpl(
      SqlDatabaseSource.forTesting(database),
      await SharedPreferences.getInstance(),
    );
  });

  tearDown(() => database.close());

  group('DailyTasksDatasource', () {
    test('returns no tasks from an empty database', () async {
      expect(await datasource.getDailyTasks(), isEmpty);
    });

    test('creates a task with generated id and stored fields', () async {
      await datasource.createDailyTask(_newTask(title: 'Read', weight: 3));

      final tasks = await datasource.getDailyTasks();
      expect(tasks, hasLength(1));
      expect(tasks.single.id, greaterThan(0));
      expect(tasks.single.title, 'Read');
      expect(tasks.single.weight, 3);
      expect(tasks.single.isCompleted, isFalse);
    });

    test('gets a task by id and returns null for a missing id', () async {
      await datasource.createDailyTask(_newTask(title: 'Read'));
      final id = (await datasource.getDailyTasks()).single.id;

      expect((await datasource.getDailyTaskById(id))?.title, 'Read');
      expect(await datasource.getDailyTaskById(id + 1), isNull);
    });

    test('updates a task', () async {
      await datasource.createDailyTask(_newTask(title: 'Read'));
      final task = (await datasource.getDailyTasks()).single;

      await datasource.updateDailyTask(task.copyWith(title: 'Write', weight: 2));

      final updated = await datasource.getDailyTaskById(task.id);
      expect(updated?.title, 'Write');
      expect(updated?.weight, 2);
    });

    test('toggles task completion back and forth', () async {
      await datasource.createDailyTask(_newTask());
      final id = (await datasource.getDailyTasks()).single.id;

      await datasource.toggleTaskCompletetion(id);
      expect((await datasource.getDailyTaskById(id))?.isCompleted, isTrue);

      await datasource.toggleTaskCompletetion(id);
      expect((await datasource.getDailyTaskById(id))?.isCompleted, isFalse);
    });

    test('deletes one task and keeps the others', () async {
      await datasource.createDailyTask(_newTask(title: 'Read'));
      await datasource.createDailyTask(_newTask(title: 'Write'));
      final read = (await datasource.getDailyTasks()).firstWhere((t) => t.title == 'Read');

      await datasource.deleteDailyTask(read.id);

      final tasks = await datasource.getDailyTasks();
      expect(tasks.map((t) => t.title), ['Write']);
    });

    test('deletes all tasks', () async {
      await datasource.createDailyTask(_newTask());
      await datasource.createDailyTask(_newTask());

      await datasource.deleteAllDailyTasks();

      expect(await datasource.getDailyTasks(), isEmpty);
    });

    test('reset marks all tasks as not completed and keeps them', () async {
      await datasource.createDailyTask(_newTask(isCompleted: true));
      await datasource.createDailyTask(_newTask());

      await datasource.resetDailyTasks();

      final tasks = await datasource.getDailyTasks();
      expect(tasks, hasLength(2));
      expect(tasks.every((t) => !t.isCompleted), isTrue);
    });

    test('stores the last reset date', () async {
      expect(await datasource.getLastResetDate(), isNull);

      await datasource.setLastResetDate(1700000000000);

      expect(await datasource.getLastResetDate(), 1700000000000);
    });
  });
}
