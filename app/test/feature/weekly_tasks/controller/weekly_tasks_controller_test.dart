import 'dart:async';

import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWeeklyTasksRepository extends Mock implements WeeklyTasksRepository {}

WeeklyTaskModel _task({required int id, int weight = 1, bool isCompleted = false}) => WeeklyTaskModel(
  id: id,
  title: 'Task $id',
  description: null,
  weight: weight,
  isCompleted: isCompleted,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

final _now = DateTime(2026, 12, 31, 22, 30);
final _week = DateTime(2026, 12, 28);

void main() {
  late _MockWeeklyTasksRepository repository;
  late WeeklyTasksController controller;

  setUpAll(() => registerFallbackValue(_task(id: 0)));

  setUp(() {
    repository = _MockWeeklyTasksRepository();
    controller = WeeklyTasksController(weeklyTasksRepository: repository, now: () => _now);
  });

  tearDown(() => controller.dispose());

  group('WeeklyTasksController', () {
    test('fetchWeeklyTasks loads tasks from the repository', () async {
      final tasks = [_task(id: 1), _task(id: 2)];
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => tasks);

      controller.fetchWeeklyTasks();
      await pumpEventQueue();

      expect(controller.state, isA<WeeklyTasksState$Idle>());
      expect(controller.state.weeklyTasks, tasks);
    });

    test('createWeeklyTask creates a task with the given fields and reloads the list', () async {
      final created = _task(id: 1, weight: 3);
      when(() => repository.createWeeklyTask(any())).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [created]);

      controller.createWeeklyTask(title: 'Task 1', description: 'Description', weight: 3);
      await pumpEventQueue();

      final model = verify(() => repository.createWeeklyTask(captureAny())).captured.single as WeeklyTaskModel;
      expect(model.title, 'Task 1');
      expect(model.description, 'Description');
      expect(model.weight, 3);
      expect(model.isCompleted, isFalse);
      expect(controller.state.weeklyTasks, [created]);
    });

    test('updateWeeklyTask updates the existing task and keeps its other fields', () async {
      final existing = _task(id: 1, isCompleted: true);
      when(() => repository.getWeeklyTaskById(1, week: _week)).thenAnswer((_) async => existing);
      when(() => repository.updateWeeklyTask(any())).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [existing]);

      controller.updateWeeklyTask(weeklyTaskId: 1, title: 'Renamed', description: null, weight: 2);
      await pumpEventQueue();

      final model = verify(() => repository.updateWeeklyTask(captureAny())).captured.single as WeeklyTaskModel;
      expect(model.id, 1);
      expect(model.title, 'Renamed');
      expect(model.weight, 2);
      expect(model.isCompleted, isTrue);
    });

    test('updateWeeklyTask without a description clears the stored one', () async {
      final existing = _task(id: 1).copyWith(description: () => 'Old');
      when(() => repository.getWeeklyTaskById(1, week: _week)).thenAnswer((_) async => existing);
      when(() => repository.updateWeeklyTask(any())).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [existing]);

      controller.updateWeeklyTask(weeklyTaskId: 1, title: 'Read', description: null, weight: 1);
      await pumpEventQueue();

      final model = verify(() => repository.updateWeeklyTask(captureAny())).captured.single as WeeklyTaskModel;
      expect(model.description, isNull);
    });

    test('updateWeeklyTask does not update a missing task and reports an error', () async {
      when(() => repository.getWeeklyTaskById(1, week: _week)).thenAnswer((_) async => null);

      controller.updateWeeklyTask(weeklyTaskId: 1, title: 'Renamed', description: null, weight: 2);
      await pumpEventQueue();

      verifyNever(() => repository.updateWeeklyTask(any()));
      expect(controller.state.weeklyTasks, isEmpty);
      expect(controller.state.error, ChangeKind.save);
    });

    test('toggleWeeklyTaskCompletion toggles the task and reloads the list', () async {
      final toggled = _task(id: 1, isCompleted: true);
      when(() => repository.toggleWeeklyTaskCompletion(1, week: _week)).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [toggled]);

      controller.toggleWeeklyTaskCompletion(1);
      await pumpEventQueue();

      verify(() => repository.toggleWeeklyTaskCompletion(1, week: _week)).called(1);
      expect(controller.state.weeklyTasks, [toggled]);
    });

    test('deleteWeeklyTask deletes the task and reloads the list', () async {
      final remaining = _task(id: 2);
      when(() => repository.deleteWeeklyTask(1)).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [remaining]);

      controller.deleteWeeklyTask(1);
      await pumpEventQueue();

      verify(() => repository.deleteWeeklyTask(1)).called(1);
      expect(controller.state.weeklyTasks, [remaining]);
    });

    test('deleteAllWeeklyTasks deletes all tasks and empties the list', () async {
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [_task(id: 1)]);
      controller.fetchWeeklyTasks();
      await pumpEventQueue();

      when(() => repository.deleteAllWeeklyTasks()).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => []);
      controller.deleteAllWeeklyTasks();
      await pumpEventQueue();

      verify(() => repository.deleteAllWeeklyTasks()).called(1);
      expect(controller.state.weeklyTasks, isEmpty);
    });

    test('resetWeeklyTasks resets the tasks and reloads the list', () async {
      final reset = _task(id: 1);
      when(() => repository.resetWeeklyTasks()).thenAnswer((_) async {});
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => [reset]);

      controller.resetWeeklyTasks();
      await pumpEventQueue();

      verify(() => repository.resetWeeklyTasks()).called(1);
      expect(controller.state.weeklyTasks, [reset]);
    });

    test('keeps the previous tasks and reports an error when the repository fails', () async {
      final tasks = [_task(id: 1)];
      when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => tasks);
      controller.fetchWeeklyTasks();
      await pumpEventQueue();

      when(() => repository.toggleWeeklyTaskCompletion(1, week: _week)).thenThrow(Exception('database is closed'));
      controller.toggleWeeklyTaskCompletion(1);
      await pumpEventQueue();

      expect(controller.state, isA<WeeklyTasksState$Idle>());
      expect(controller.state.weeklyTasks, tasks);
      expect(controller.state.error, ChangeKind.save);
    });
  });

  test('runs an operation requested while another one is running', () async {
    // The first operation is slow, so the second one arrives while it is still running.
    final first = Completer<void>();
    var calls = 0;
    when(() => repository.getWeeklyTasks(week: _week)).thenAnswer((_) async => []);
    when(
      () => repository.toggleWeeklyTaskCompletion(any(), week: _week),
    ).thenAnswer((_) => ++calls == 1 ? first.future : Future.value());

    controller
      ..toggleWeeklyTaskCompletion(1)
      ..toggleWeeklyTaskCompletion(2);
    first.complete();
    await pumpEventQueue();

    verify(() => repository.toggleWeeklyTaskCompletion(2, week: _week)).called(1);
  });
}
