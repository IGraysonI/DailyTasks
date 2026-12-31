import 'dart:async';

import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}

DailyTaskModel _task({required int id, int weight = 1, bool isCompleted = false}) => DailyTaskModel(
  id: id,
  title: 'Task $id',
  description: null,
  weight: weight,
  isCompleted: isCompleted,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

final _now = DateTime(2026, 12, 31, 22, 30);
final _day = DateTime(2026, 12, 31);

void main() {
  late _MockDailyTasksRepository repository;
  late DailyTasksController controller;

  setUpAll(() => registerFallbackValue(_task(id: 0)));

  setUp(() {
    repository = _MockDailyTasksRepository();
    controller = DailyTasksController(dailyTasksRepository: repository, now: () => _now);
  });

  tearDown(() => controller.dispose());

  group('DailyTasksController', () {
    test('fetchDailyTasks loads tasks from the repository', () async {
      final tasks = [_task(id: 1), _task(id: 2)];
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => tasks);

      controller.fetchDailyTasks();
      await pumpEventQueue();

      expect(controller.state, isA<DailyTasksState$Idle>());
      expect(controller.state.dailyTasks, tasks);
    });

    test('createDailyTask creates a task with the given fields and reloads the list', () async {
      final created = _task(id: 1, weight: 3);
      when(() => repository.createDailyTask(any())).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [created]);

      controller.createDailyTask(title: 'Task 1', description: 'Description', weight: 3);
      await pumpEventQueue();

      final model = verify(() => repository.createDailyTask(captureAny())).captured.single as DailyTaskModel;
      expect(model.title, 'Task 1');
      expect(model.description, 'Description');
      expect(model.weight, 3);
      expect(model.isCompleted, isFalse);
      expect(controller.state.dailyTasks, [created]);
    });

    test('updateDailyTask updates the existing task and keeps its other fields', () async {
      final existing = _task(id: 1, isCompleted: true);
      when(() => repository.getDailyTaskById(1, day: _day)).thenAnswer((_) async => existing);
      when(() => repository.updateDailyTask(any())).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [existing]);

      controller.updateDailyTask(dailyTaskId: 1, title: 'Renamed', description: null, weight: 2);
      await pumpEventQueue();

      final model = verify(() => repository.updateDailyTask(captureAny())).captured.single as DailyTaskModel;
      expect(model.id, 1);
      expect(model.title, 'Renamed');
      expect(model.weight, 2);
      expect(model.isCompleted, isTrue);
    });

    test('updateDailyTask without a description clears the stored one', () async {
      final existing = _task(id: 1).copyWith(description: () => 'Old');
      when(() => repository.getDailyTaskById(1, day: _day)).thenAnswer((_) async => existing);
      when(() => repository.updateDailyTask(any())).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [existing]);

      controller.updateDailyTask(dailyTaskId: 1, title: 'Read', description: null, weight: 1);
      await pumpEventQueue();

      final model = verify(() => repository.updateDailyTask(captureAny())).captured.single as DailyTaskModel;
      expect(model.description, isNull);
    });

    test('updateDailyTask does not update a missing task and reports an error', () async {
      when(() => repository.getDailyTaskById(1, day: _day)).thenAnswer((_) async => null);

      controller.updateDailyTask(dailyTaskId: 1, title: 'Renamed', description: null, weight: 2);
      await pumpEventQueue();

      verifyNever(() => repository.updateDailyTask(any()));
      expect(controller.state.dailyTasks, isEmpty);
      expect(controller.state.error, ChangeKind.save);
    });

    test('toggleTaskCompletion toggles the task and reloads the list', () async {
      final toggled = _task(id: 1, isCompleted: true);
      when(() => repository.toggleTaskCompletion(1, day: _day)).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [toggled]);

      controller.toggleTaskCompletion(1);
      await pumpEventQueue();

      verify(() => repository.toggleTaskCompletion(1, day: _day)).called(1);
      expect(controller.state.dailyTasks, [toggled]);
    });

    test('deleteDailyTask deletes the task and reloads the list', () async {
      final remaining = _task(id: 2);
      when(() => repository.deleteDailyTask(1)).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [remaining]);

      controller.deleteDailyTask(1);
      await pumpEventQueue();

      verify(() => repository.deleteDailyTask(1)).called(1);
      expect(controller.state.dailyTasks, [remaining]);
    });

    test('deleteAllDailyTasks deletes all tasks and empties the list', () async {
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [_task(id: 1)]);
      controller.fetchDailyTasks();
      await pumpEventQueue();

      when(() => repository.deleteAllDailyTasks()).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => []);
      controller.deleteAllDailyTasks();
      await pumpEventQueue();

      verify(() => repository.deleteAllDailyTasks()).called(1);
      expect(controller.state.dailyTasks, isEmpty);
    });

    test('resetDailyTasks resets the tasks and reloads the list', () async {
      final reset = _task(id: 1);
      when(() => repository.resetDailyTasks()).thenAnswer((_) async {});
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => [reset]);

      controller.resetDailyTasks();
      await pumpEventQueue();

      verify(() => repository.resetDailyTasks()).called(1);
      expect(controller.state.dailyTasks, [reset]);
    });

    test('keeps the previous tasks and reports an error when the repository fails', () async {
      final tasks = [_task(id: 1)];
      when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => tasks);
      controller.fetchDailyTasks();
      await pumpEventQueue();

      when(() => repository.toggleTaskCompletion(1, day: _day)).thenThrow(Exception('database is closed'));
      controller.toggleTaskCompletion(1);
      await pumpEventQueue();

      expect(controller.state, isA<DailyTasksState$Idle>());
      expect(controller.state.dailyTasks, tasks);
      expect(controller.state.error, ChangeKind.save);
    });
  });

  test('runs an operation requested while another one is running', () async {
    // The first operation is slow, so the second one arrives while it is still running.
    final first = Completer<void>();
    var calls = 0;
    when(() => repository.getDailyTasks(day: _day)).thenAnswer((_) async => []);
    when(
      () => repository.toggleTaskCompletion(any(), day: _day),
    ).thenAnswer((_) => ++calls == 1 ? first.future : Future.value());

    controller
      ..toggleTaskCompletion(1)
      ..toggleTaskCompletion(2);
    first.complete();
    await pumpEventQueue();

    verify(() => repository.toggleTaskCompletion(2, day: _day)).called(1);
  });
}
