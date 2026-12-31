import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/enum/reward_status.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';
import 'package:database/database.dart';
import 'package:flutter_test/flutter_test.dart';

WeeklyTaskModel _task({required int weight, bool isCompleted = false}) =>
    WeeklyTaskModel.create(title: 'Task', description: null, weight: weight).copyWith(isCompleted: isCompleted);

WeeklyTasksState _state(List<WeeklyTaskModel> tasks) => WeeklyTasksState.idle(weeklyTasks: tasks);

void main() {
  group('WeeklyTasksState weights', () {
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

  group('WeeklyTasksState.rewardStatus', () {
    // Total weight 5, completed weight 3.
    final state = _state([
      _task(weight: 3, isCompleted: true),
      _task(weight: 2),
    ]);

    test('is completed when completed weight reaches the goal', () {
      expect(state.rewardStatus(2), RewardStatus.completed);
      expect(state.rewardStatus(3), RewardStatus.completed);
    });

    test('is active when the goal is above completed weight but within total weight', () {
      expect(state.rewardStatus(4), RewardStatus.active);
      expect(state.rewardStatus(5), RewardStatus.active);
    });

    test('is unreachable when total weight is below the goal', () {
      expect(state.rewardStatus(6), RewardStatus.unreachable);
      expect(_state([]).rewardStatus(1), RewardStatus.unreachable);
    });
  });

  group('WeeklyTasksState.copyWith', () {
    test('keeps an idle state idle and keeps its error', () {
      const state = WeeklyTasksState.idle(weeklyTasks: [], error: ChangeKind.save);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isIdle, isTrue);
      expect(copy.message, 'copied');
      expect(copy.error, ChangeKind.save);
    });

    test('keeps a processing state processing', () {
      const state = WeeklyTasksState.processing(weeklyTasks: []);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isProcessing, isTrue);
      expect(copy.message, 'copied');
    });
  });
}
