import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/enum/reward_status.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:database/database.dart';
import 'package:flutter_test/flutter_test.dart';

DailyTaskModel _task({required int weight, bool isCompleted = false}) =>
    DailyTaskModel.create(title: 'Task', description: null, weight: weight).copyWith(isCompleted: isCompleted);

DailyTasksState _state(List<DailyTaskModel> tasks) => DailyTasksState.idle(dailyTasks: tasks);

void main() {
  group('DailyTasksState weights', () {
    test('are zero without tasks', () {
      final state = _state([]);

      expect(state.totalWeight, 0);
      expect(state.weightOfCompletedTasks, 0);
    });

    test('total weight sums all tasks, completed weight sums only completed ones', () {
      final state = _state([
        _task(weight: 1, isCompleted: true),
        _task(weight: 2),
        _task(weight: 3, isCompleted: true),
      ]);

      expect(state.totalWeight, 6);
      expect(state.weightOfCompletedTasks, 4);
    });
  });

  group('DailyTasksState.rewardStatus', () {
    // Total weight 5, completed weight 3.
    final state = _state([
      _task(weight: 3, isCompleted: true),
      _task(weight: 2),
    ]);

    test('is completed when completed weight exceeds the goal', () {
      expect(state.rewardStatus(2), RewardStatus.completed);
    });

    test('is completed when completed weight equals the goal', () {
      expect(state.rewardStatus(3), RewardStatus.completed);
    });

    test('is active when the goal is between completed and total weight', () {
      expect(state.rewardStatus(4), RewardStatus.active);
    });

    test('is active when total weight equals the goal', () {
      expect(state.rewardStatus(5), RewardStatus.active);
    });

    test('is unreachable when total weight is below the goal', () {
      expect(state.rewardStatus(6), RewardStatus.unreachable);
    });

    test('is unreachable without tasks for a positive goal', () {
      expect(_state([]).rewardStatus(1), RewardStatus.unreachable);
    });

    test('is completed when all tasks are completed and their weight equals the goal', () {
      final allDone = _state([_task(weight: 2, isCompleted: true), _task(weight: 3, isCompleted: true)]);

      expect(allDone.rewardStatus(5), RewardStatus.completed);
    });
  });

  group('DailyTasksState.copyWith', () {
    test('keeps an idle state idle and keeps its error', () {
      const state = DailyTasksState.idle(dailyTasks: [], error: ChangeKind.save);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isIdle, isTrue);
      expect(copy.message, 'copied');
      expect(copy.error, ChangeKind.save);
    });

    test('keeps a processing state processing', () {
      const state = DailyTasksState.processing(dailyTasks: []);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isProcessing, isTrue);
      expect(copy.message, 'copied');
    });
  });
}
