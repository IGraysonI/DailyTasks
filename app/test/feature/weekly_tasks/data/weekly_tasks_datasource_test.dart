import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

WeeklyTaskModel _newTask({String title = 'Task', int weight = 1, bool isCompleted = false}) =>
    WeeklyTaskModel.create(title: title, description: null, weight: weight, isCompleted: isCompleted);

void main() {
  late SqlDatabase database;
  late WeeklyTasksDatasource datasource;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = WeeklyTasksDatasourceImpl(
      SqlDatabaseSource.forTesting(database),
      await SharedPreferences.getInstance(),
    );
  });

  tearDown(() => database.close());

  group('WeeklyTasksDatasource', () {
    test('returns no tasks from an empty database', () async {
      expect(await datasource.getWeeklyTasks(), isEmpty);
    });

    test('creates a task with generated id and stored fields', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read', weight: 3));

      final tasks = await datasource.getWeeklyTasks();
      expect(tasks, hasLength(1));
      expect(tasks.single.id, greaterThan(0));
      expect(tasks.single.title, 'Read');
      expect(tasks.single.weight, 3);
      expect(tasks.single.isCompleted, isFalse);
    });

    test('gets a task by id and returns null for a missing id', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read'));
      final id = (await datasource.getWeeklyTasks()).single.id;

      expect((await datasource.getWeeklyTaskById(id))?.title, 'Read');
      expect(await datasource.getWeeklyTaskById(id + 1), isNull);
    });

    test('updates a task', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read'));
      final task = (await datasource.getWeeklyTasks()).single;

      await datasource.updateWeeklyTask(task.copyWith(title: 'Write', weight: 2));

      final updated = await datasource.getWeeklyTaskById(task.id);
      expect(updated?.title, 'Write');
      expect(updated?.weight, 2);
    });

    test('toggles task completion back and forth', () async {
      await datasource.createWeeklyTask(_newTask());
      final id = (await datasource.getWeeklyTasks()).single.id;

      await datasource.toggleTaskCompletion(id);
      expect((await datasource.getWeeklyTaskById(id))?.isCompleted, isTrue);

      await datasource.toggleTaskCompletion(id);
      expect((await datasource.getWeeklyTaskById(id))?.isCompleted, isFalse);
    });

    test('deletes one task and keeps the others', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read'));
      await datasource.createWeeklyTask(_newTask(title: 'Write'));
      final read = (await datasource.getWeeklyTasks()).firstWhere((t) => t.title == 'Read');

      await datasource.deleteWeeklyTask(read.id);

      final tasks = await datasource.getWeeklyTasks();
      expect(tasks.map((t) => t.title), ['Write']);
    });

    test('deletes all tasks', () async {
      await datasource.createWeeklyTask(_newTask());
      await datasource.createWeeklyTask(_newTask());

      await datasource.deleteAllWeeklyTasks();

      expect(await datasource.getWeeklyTasks(), isEmpty);
    });

    test('reset marks all tasks as not completed and keeps them', () async {
      await datasource.createWeeklyTask(_newTask(isCompleted: true));
      await datasource.createWeeklyTask(_newTask());

      await datasource.resetWeeklyTasks();

      final tasks = await datasource.getWeeklyTasks();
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
