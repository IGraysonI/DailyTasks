import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

DailyTaskModel _newTask({String title = 'Task', int weight = 1}) =>
    DailyTaskModel.create(title: title, description: null, weight: weight);

final _day = DateTime(2026, 12, 31);

void main() {
  late SqlDatabase database;
  late DailyTasksDatasource datasource;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = DailyTasksDatasourceImpl(SqlDatabaseSource.forTesting(database));
  });

  tearDown(() => database.close());

  group('DailyTasksDatasource', () {
    test('returns no tasks from an empty database', () async {
      expect(await datasource.getDailyTasks(day: _day), isEmpty);
    });

    test('creates a task with generated id and stored fields', () async {
      await datasource.createDailyTask(_newTask(title: 'Read', weight: 3));

      final tasks = await datasource.getDailyTasks(day: _day);
      expect(tasks, hasLength(1));
      expect(tasks.single.id, greaterThan(0));
      expect(tasks.single.title, 'Read');
      expect(tasks.single.weight, 3);
      expect(tasks.single.isCompleted, isFalse);
    });

    test('gets a task by id and returns null for a missing id', () async {
      await datasource.createDailyTask(_newTask(title: 'Read'));
      final id = (await datasource.getDailyTasks(day: _day)).single.id;

      expect((await datasource.getDailyTaskById(id, day: _day))?.title, 'Read');
      expect(await datasource.getDailyTaskById(id + 1, day: _day), isNull);
    });

    test('updates a task', () async {
      await datasource.createDailyTask(_newTask(title: 'Read'));
      final task = (await datasource.getDailyTasks(day: _day)).single;

      await datasource.updateDailyTask(task.copyWith(title: 'Write', weight: 2));

      final updated = await datasource.getDailyTaskById(task.id, day: _day);
      expect(updated?.title, 'Write');
      expect(updated?.weight, 2);
    });

    test('toggles task completion back and forth', () async {
      await datasource.createDailyTask(_newTask());
      final id = (await datasource.getDailyTasks(day: _day)).single.id;

      await datasource.toggleTaskCompletion(id, day: _day);
      expect((await datasource.getDailyTaskById(id, day: _day))?.isCompleted, isTrue);

      await datasource.toggleTaskCompletion(id, day: _day);
      expect((await datasource.getDailyTaskById(id, day: _day))?.isCompleted, isFalse);
    });

    test('a completion does not count in another day', () async {
      await datasource.createDailyTask(_newTask());
      final id = (await datasource.getDailyTasks(day: _day)).single.id;

      await datasource.toggleTaskCompletion(id, day: DateTime(2026, 12, 30));

      expect((await datasource.getDailyTasks(day: _day)).single.isCompleted, isFalse);
      expect((await datasource.getDailyTasks(day: DateTime(2026, 12, 30))).single.isCompleted, isTrue);
    });

    test('deletes one task and keeps the others', () async {
      await datasource.createDailyTask(_newTask(title: 'Read'));
      await datasource.createDailyTask(_newTask(title: 'Write'));
      final read = (await datasource.getDailyTasks(day: _day)).firstWhere((t) => t.title == 'Read');

      await datasource.deleteDailyTask(read.id);

      final tasks = await datasource.getDailyTasks(day: _day);
      expect(tasks.map((t) => t.title), ['Write']);
    });

    test('deletes all tasks', () async {
      await datasource.createDailyTask(_newTask());
      await datasource.createDailyTask(_newTask());

      await datasource.deleteAllDailyTasks();

      expect(await datasource.getDailyTasks(day: _day), isEmpty);
    });

    test('reset marks all tasks as not completed and keeps them', () async {
      await datasource.createDailyTask(_newTask());
      await datasource.createDailyTask(_newTask());
      await datasource.toggleTaskCompletion((await datasource.getDailyTasks(day: _day)).first.id, day: _day);

      await datasource.resetDailyTasks();

      final tasks = await datasource.getDailyTasks(day: _day);
      expect(tasks, hasLength(2));
      expect(tasks.every((t) => !t.isCompleted), isTrue);
    });
  });
}
