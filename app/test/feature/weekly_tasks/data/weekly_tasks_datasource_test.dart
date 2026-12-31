import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

WeeklyTaskModel _newTask({String title = 'Task', int weight = 1}) =>
    WeeklyTaskModel.create(title: title, description: null, weight: weight);

final _week = DateTime(2026, 12, 28);

void main() {
  late SqlDatabase database;
  late WeeklyTasksDatasource datasource;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = WeeklyTasksDatasourceImpl(SqlDatabaseSource.forTesting(database));
  });

  tearDown(() => database.close());

  group('WeeklyTasksDatasource', () {
    test('returns no tasks from an empty database', () async {
      expect(await datasource.getWeeklyTasks(week: _week), isEmpty);
    });

    test('creates a task with generated id and stored fields', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read', weight: 3));

      final tasks = await datasource.getWeeklyTasks(week: _week);
      expect(tasks, hasLength(1));
      expect(tasks.single.id, greaterThan(0));
      expect(tasks.single.title, 'Read');
      expect(tasks.single.weight, 3);
      expect(tasks.single.isCompleted, isFalse);
    });

    test('gets a task by id and returns null for a missing id', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read'));
      final id = (await datasource.getWeeklyTasks(week: _week)).single.id;

      expect((await datasource.getWeeklyTaskById(id, week: _week))?.title, 'Read');
      expect(await datasource.getWeeklyTaskById(id + 1, week: _week), isNull);
    });

    test('updates a task', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read'));
      final task = (await datasource.getWeeklyTasks(week: _week)).single;

      await datasource.updateWeeklyTask(task.copyWith(title: 'Write', weight: 2));

      final updated = await datasource.getWeeklyTaskById(task.id, week: _week);
      expect(updated?.title, 'Write');
      expect(updated?.weight, 2);
    });

    test('toggles task completion back and forth', () async {
      await datasource.createWeeklyTask(_newTask());
      final id = (await datasource.getWeeklyTasks(week: _week)).single.id;

      await datasource.toggleTaskCompletion(id, week: _week);
      expect((await datasource.getWeeklyTaskById(id, week: _week))?.isCompleted, isTrue);

      await datasource.toggleTaskCompletion(id, week: _week);
      expect((await datasource.getWeeklyTaskById(id, week: _week))?.isCompleted, isFalse);
    });

    test('a completion does not count in another week', () async {
      await datasource.createWeeklyTask(_newTask());
      final id = (await datasource.getWeeklyTasks(week: _week)).single.id;

      await datasource.toggleTaskCompletion(id, week: DateTime(2026, 12, 21));

      expect((await datasource.getWeeklyTasks(week: _week)).single.isCompleted, isFalse);
      expect((await datasource.getWeeklyTasks(week: DateTime(2026, 12, 21))).single.isCompleted, isTrue);
    });

    test('deletes one task and keeps the others', () async {
      await datasource.createWeeklyTask(_newTask(title: 'Read'));
      await datasource.createWeeklyTask(_newTask(title: 'Write'));
      final read = (await datasource.getWeeklyTasks(week: _week)).firstWhere((t) => t.title == 'Read');

      await datasource.deleteWeeklyTask(read.id);

      final tasks = await datasource.getWeeklyTasks(week: _week);
      expect(tasks.map((t) => t.title), ['Write']);
    });

    test('deletes all tasks', () async {
      await datasource.createWeeklyTask(_newTask());
      await datasource.createWeeklyTask(_newTask());

      await datasource.deleteAllWeeklyTasks();

      expect(await datasource.getWeeklyTasks(week: _week), isEmpty);
    });

    test('reset marks all tasks as not completed and keeps them', () async {
      await datasource.createWeeklyTask(_newTask());
      await datasource.createWeeklyTask(_newTask());
      await datasource.toggleTaskCompletion((await datasource.getWeeklyTasks(week: _week)).first.id, week: _week);

      await datasource.resetWeeklyTasks();

      final tasks = await datasource.getWeeklyTasks(week: _week);
      expect(tasks, hasLength(2));
      expect(tasks.every((t) => !t.isCompleted), isTrue);
    });
  });
}
