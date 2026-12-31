import 'dart:async';

import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/controller/weekly_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/data/weekly_task_rewards_repository.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWeeklyTaskRewardsRepository extends Mock implements WeeklyTaskRewardsRepository {}

WeeklyTaskRewardModel _reward({required int id, int goalWeight = 1}) => WeeklyTaskRewardModel(
  id: id,
  title: 'Reward $id',
  description: null,
  goalWeight: goalWeight,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  late _MockWeeklyTaskRewardsRepository repository;
  late WeeklyTaskRewardsController controller;

  setUpAll(() => registerFallbackValue(_reward(id: 0)));

  setUp(() {
    repository = _MockWeeklyTaskRewardsRepository();
    controller = WeeklyTaskRewardsController(weeklyTaskRewardsRepository: repository);
  });

  tearDown(() => controller.dispose());

  group('WeeklyTaskRewardsController', () {
    test('fetchWeeklyTaskRewards loads rewards from the repository', () async {
      final rewards = [_reward(id: 1), _reward(id: 2)];
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => rewards);

      controller.fetchWeeklyTaskRewards();
      await pumpEventQueue();

      expect(controller.state, isA<WeeklyTaskRewardsState$Idle>());
      expect(controller.state.weeklyTaskRewards, rewards);
    });

    test('createWeeklyTaskReward creates a reward with the given fields and reloads the list', () async {
      final created = _reward(id: 1, goalWeight: 5);
      when(() => repository.createWeeklyTaskReward(any())).thenAnswer((_) async {});
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => [created]);

      controller.createWeeklyTaskReward(title: 'Reward 1', description: 'Description', goalWeight: 5);
      await pumpEventQueue();

      final model =
          verify(() => repository.createWeeklyTaskReward(captureAny())).captured.single as WeeklyTaskRewardModel;
      expect(model.title, 'Reward 1');
      expect(model.description, 'Description');
      expect(model.goalWeight, 5);
      expect(controller.state.weeklyTaskRewards, [created]);
    });

    test('updateWeeklyTaskReward without a description clears the stored one', () async {
      final existing = _reward(id: 1).copyWith(description: () => 'Old');
      when(() => repository.getWeeklyTaskRewardById(1)).thenAnswer((_) async => existing);
      when(() => repository.updateWeeklyTaskReward(any())).thenAnswer((_) async {});
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => [existing]);

      controller.updateWeeklyTaskReward(id: 1, title: 'Coffee', description: null, goalWeight: 1);
      await pumpEventQueue();

      final model =
          verify(() => repository.updateWeeklyTaskReward(captureAny())).captured.single as WeeklyTaskRewardModel;
      expect(model.description, isNull);
    });

    test('updateWeeklyTaskReward updates the existing reward and keeps its id', () async {
      final existing = _reward(id: 1);
      when(() => repository.getWeeklyTaskRewardById(1)).thenAnswer((_) async => existing);
      when(() => repository.updateWeeklyTaskReward(any())).thenAnswer((_) async {});
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => [existing]);

      controller.updateWeeklyTaskReward(id: 1, title: 'Renamed', description: null, goalWeight: 8);
      await pumpEventQueue();

      final model =
          verify(() => repository.updateWeeklyTaskReward(captureAny())).captured.single as WeeklyTaskRewardModel;
      expect(model.id, 1);
      expect(model.title, 'Renamed');
      expect(model.goalWeight, 8);
    });

    test('updateWeeklyTaskReward does not update a missing reward and reports an error', () async {
      when(() => repository.getWeeklyTaskRewardById(1)).thenAnswer((_) async => null);

      controller.updateWeeklyTaskReward(id: 1, title: 'Renamed', description: null, goalWeight: 8);
      await pumpEventQueue();

      verifyNever(() => repository.updateWeeklyTaskReward(any()));
      expect(controller.state.weeklyTaskRewards, isEmpty);
      expect(controller.state.error, ChangeKind.save);
    });

    test('deleteWeeklyTaskReward deletes the reward and reloads the list', () async {
      final remaining = _reward(id: 2);
      when(() => repository.deleteWeeklyTaskReward(1)).thenAnswer((_) async {});
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => [remaining]);

      controller.deleteWeeklyTaskReward(1);
      await pumpEventQueue();

      verify(() => repository.deleteWeeklyTaskReward(1)).called(1);
      expect(controller.state.weeklyTaskRewards, [remaining]);
    });

    test('deleteAllWeeklyTaskRewards deletes all rewards and empties the list', () async {
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => [_reward(id: 1)]);
      controller.fetchWeeklyTaskRewards();
      await pumpEventQueue();

      when(() => repository.deleteAllWeeklyTaskRewards()).thenAnswer((_) async {});
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => []);
      controller.deleteAllWeeklyTaskRewards();
      await pumpEventQueue();

      verify(() => repository.deleteAllWeeklyTaskRewards()).called(1);
      expect(controller.state.weeklyTaskRewards, isEmpty);
    });

    test('keeps the previous rewards and reports an error when the repository fails', () async {
      final rewards = [_reward(id: 1)];
      when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => rewards);
      controller.fetchWeeklyTaskRewards();
      await pumpEventQueue();

      when(() => repository.deleteWeeklyTaskReward(1)).thenThrow(Exception('database is closed'));
      controller.deleteWeeklyTaskReward(1);
      await pumpEventQueue();

      expect(controller.state, isA<WeeklyTaskRewardsState$Idle>());
      expect(controller.state.weeklyTaskRewards, rewards);
      expect(controller.state.error, ChangeKind.delete);
    });
  });

  test('runs an operation requested while another one is running', () async {
    // The first operation is slow, so the second one arrives while it is still running.
    final first = Completer<void>();
    var calls = 0;
    when(() => repository.getWeeklyTaskRewards()).thenAnswer((_) async => []);
    when(
      () => repository.deleteWeeklyTaskReward(any()),
    ).thenAnswer((_) => ++calls == 1 ? first.future : Future.value());

    controller
      ..deleteWeeklyTaskReward(1)
      ..deleteWeeklyTaskReward(2);
    first.complete();
    await pumpEventQueue();

    verify(() => repository.deleteWeeklyTaskReward(2)).called(1);
  });
}
