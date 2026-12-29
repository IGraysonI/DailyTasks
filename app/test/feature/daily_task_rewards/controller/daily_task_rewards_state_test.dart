import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/controller/daily_task_rewards_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DailyTaskRewardsState.copyWith', () {
    test('keeps an idle state idle and keeps its error', () {
      const state = DailyTaskRewardsState.idle(dailyTaskRewards: [], error: ChangeKind.save);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isIdle, isTrue);
      expect(copy.message, 'copied');
      expect(copy.error, ChangeKind.save);
    });

    test('keeps a processing state processing', () {
      const state = DailyTaskRewardsState.processing(dailyTaskRewards: []);

      final copy = state.copyWith(message: 'copied');

      expect(copy.isProcessing, isTrue);
      expect(copy.message, 'copied');
    });
  });
}
