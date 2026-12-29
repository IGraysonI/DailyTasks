import 'dart:async';

import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/reloading_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:database/database.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';

DailyTaskModel _task(String title) => DailyTaskModel.create(title: title, description: null, weight: 1);

final class _Controller extends ReloadingController<DailyTasksState> {
  _Controller() : super(initialState: const DailyTasksState.idle(dailyTasks: []));

  final List<DailyTaskModel> stored = [];
  bool failLoad = false;

  void run(String name, Future<void> Function() action, {ChangeKind kind = ChangeKind.save}) =>
      change(name, action, kind: kind);

  @override
  DailyTasksState processing(String message) =>
      DailyTasksState.processing(dailyTasks: state.dailyTasks, message: message);

  @override
  DailyTasksState idle(String message, {ChangeKind? error}) =>
      DailyTasksState.idle(dailyTasks: state.dailyTasks, message: message, error: error);

  @override
  Future<DailyTasksState> load(String message) async {
    if (failLoad) throw StateError('load');
    return DailyTasksState.idle(dailyTasks: [...stored], message: message);
  }
}

void main() {
  late _Controller controller;
  late List<DailyTasksState> states;

  setUp(() {
    controller = _Controller();
    states = [];
    controller.addListener(() => states.add(controller.state));
  });

  tearDown(() => controller.dispose());

  test('shows processing with the current data, then the loaded data', () async {
    controller.run('add task', () async => controller.stored.add(_task('a')));
    await pumpEventQueue();

    expect(states.map((state) => state.message), ['Started: add task', 'Finished: add task']);
    expect(states.map((state) => state.isProcessing), [true, false]);
    expect(states.map((state) => state.dailyTasks.length), [0, 1]);
    expect(states.last.error, isNull);
  });

  test('keeps the data and reports an error when the action or the loading fails', () async {
    controller
      ..stored.add(_task('a'))
      ..run('load', () async {});
    await pumpEventQueue();

    controller.run('delete task', () async => throw StateError('broken'), kind: ChangeKind.delete);
    await pumpEventQueue();
    expect(controller.state.isIdle, isTrue);
    expect(controller.state.error, ChangeKind.delete);
    expect(controller.state.dailyTasks, hasLength(1));

    controller
      ..failLoad = true
      ..run('reset tasks', () async {});
    await pumpEventQueue();
    expect(controller.state.isIdle, isTrue);
    // The change itself succeeded, only loading failed.
    expect(controller.state.error, ChangeKind.load);
    expect(controller.state.dailyTasks, hasLength(1));
  });

  test('runs queued changes one after another, also after a failure', () async {
    final first = Completer<void>();
    final started = <String>[];
    controller
      ..run('first', () async {
        started.add('first');
        await first.future;
        throw StateError('broken');
      })
      ..run('second', () async => started.add('second'));
    await pumpEventQueue();
    expect(started, ['first']);

    first.complete();
    await pumpEventQueue();
    expect(started, ['first', 'second']);
    expect(states.map((state) => state.error), contains(ChangeKind.save));
    expect(controller.state.message, 'Finished: second');
    expect(controller.state.error, isNull);
  });
}
