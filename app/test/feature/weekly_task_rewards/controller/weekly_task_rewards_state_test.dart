import 'package:daily_tasks/src/feature/weekly_task_rewards/controller/weekly_task_rewards_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WeeklyTaskRewardsState.copyWith', () {
    test('keeps an idle state idle and keeps its error', () {
      const state = WeeklyTaskRewardsState.idle(weeklyTaskRewards: [], error: 'error');

      final copy = state.copyWith(message: 'copied');

      expect(copy.isIdle, isTrue);
      expect(copy.message, 'copied');
      expect(copy.error, 'error');
    });

    test('keeps a processing state processing', () {
      const state = WeeklyTaskRewardsState.processing(weeklyTaskRewards: []);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isProcessing, isTrue);
      expect(copy.message, 'copied');
    });
  });
}
