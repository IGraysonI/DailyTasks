import 'dart:async';

import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/controller/daily_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/data/daily_task_rewards_repository.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyTaskRewardsRepository extends Mock implements DailyTaskRewardsRepository {}

DailyTaskRewardModel _reward({required int id, int goalWeight = 1}) => DailyTaskRewardModel(
  id: id,
  title: 'Reward $id',
  description: null,
  goalWeight: goalWeight,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  late _MockDailyTaskRewardsRepository repository;
  late DailyTaskRewardsController controller;

  setUpAll(() => registerFallbackValue(_reward(id: 0)));

  setUp(() {
    repository = _MockDailyTaskRewardsRepository();
    controller = DailyTaskRewardsController(dailyTaskRewardsRepository: repository);
  });

  tearDown(() => controller.dispose());

  group('DailyTaskRewardsController', () {
    test('fetchDailyTaskRewards loads rewards from the repository', () async {
      final rewards = [_reward(id: 1), _reward(id: 2)];
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => rewards);

      controller.fetchDailyTaskRewards();
      await pumpEventQueue();

      expect(controller.state, isA<DailyTaskRewardsState$Idle>());
      expect(controller.state.dailyTaskRewards, rewards);
    });

    test('createDailyTaskReward creates a reward with the given fields and reloads the list', () async {
      final created = _reward(id: 1, goalWeight: 5);
      when(() => repository.createDailyTaskReward(any())).thenAnswer((_) async {});
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => [created]);

      controller.createDailyTaskReward(title: 'Reward 1', description: 'Description', goalWeight: 5);
      await pumpEventQueue();

      final model =
          verify(() => repository.createDailyTaskReward(captureAny())).captured.single as DailyTaskRewardModel;
      expect(model.title, 'Reward 1');
      expect(model.description, 'Description');
      expect(model.goalWeight, 5);
      expect(controller.state.dailyTaskRewards, [created]);
    });

    test('updateDailyTaskReward without a description clears the stored one', () async {
      final existing = _reward(id: 1).copyWith(description: () => 'Old');
      when(() => repository.getDailyTaskRewardById(1)).thenAnswer((_) async => existing);
      when(() => repository.updateDailyTaskReward(any())).thenAnswer((_) async {});
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => [existing]);

      controller.updateDailyTaskReward(id: 1, title: 'Coffee', description: null, goalWeight: 1);
      await pumpEventQueue();

      final model =
          verify(() => repository.updateDailyTaskReward(captureAny())).captured.single as DailyTaskRewardModel;
      expect(model.description, isNull);
    });

    test('updateDailyTaskReward updates the existing reward and keeps its id', () async {
      final existing = _reward(id: 1);
      when(() => repository.getDailyTaskRewardById(1)).thenAnswer((_) async => existing);
      when(() => repository.updateDailyTaskReward(any())).thenAnswer((_) async {});
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => [existing]);

      controller.updateDailyTaskReward(id: 1, title: 'Renamed', description: null, goalWeight: 8);
      await pumpEventQueue();

      final model =
          verify(() => repository.updateDailyTaskReward(captureAny())).captured.single as DailyTaskRewardModel;
      expect(model.id, 1);
      expect(model.title, 'Renamed');
      expect(model.goalWeight, 8);
    });

    test('updateDailyTaskReward does not update a missing reward and reports an error', () async {
      when(() => repository.getDailyTaskRewardById(1)).thenAnswer((_) async => null);

      controller.updateDailyTaskReward(id: 1, title: 'Renamed', description: null, goalWeight: 8);
      await pumpEventQueue();

      verifyNever(() => repository.updateDailyTaskReward(any()));
      expect(controller.state.dailyTaskRewards, isEmpty);
      expect(controller.state.error, ChangeKind.save);
    });

    test('deleteDailyTaskReward deletes the reward and reloads the list', () async {
      final remaining = _reward(id: 2);
      when(() => repository.deleteDailyTaskReward(1)).thenAnswer((_) async {});
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => [remaining]);

      controller.deleteDailyTaskReward(1);
      await pumpEventQueue();

      verify(() => repository.deleteDailyTaskReward(1)).called(1);
      expect(controller.state.dailyTaskRewards, [remaining]);
    });

    test('deleteAllDailyTaskRewards deletes all rewards and empties the list', () async {
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => [_reward(id: 1)]);
      controller.fetchDailyTaskRewards();
      await pumpEventQueue();

      when(() => repository.deleteAllDailyTaskRewards()).thenAnswer((_) async {});
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => []);
      controller.deleteAllDailyTaskRewards();
      await pumpEventQueue();

      verify(() => repository.deleteAllDailyTaskRewards()).called(1);
      expect(controller.state.dailyTaskRewards, isEmpty);
    });

    test('keeps the previous rewards and reports an error when the repository fails', () async {
      final rewards = [_reward(id: 1)];
      when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => rewards);
      controller.fetchDailyTaskRewards();
      await pumpEventQueue();

      when(() => repository.deleteDailyTaskReward(1)).thenThrow(Exception('database is closed'));
      controller.deleteDailyTaskReward(1);
      await pumpEventQueue();

      expect(controller.state, isA<DailyTaskRewardsState$Idle>());
      expect(controller.state.dailyTaskRewards, rewards);
      expect(controller.state.error, ChangeKind.delete);
    });
  });

  test('runs an operation requested while another one is running', () async {
    // The first operation is slow, so the second one arrives while it is still running.
    final first = Completer<void>();
    var calls = 0;
    when(() => repository.getDailyTaskRewards()).thenAnswer((_) async => []);
    when(() => repository.deleteDailyTaskReward(any())).thenAnswer((_) => ++calls == 1 ? first.future : Future.value());

    controller
      ..deleteDailyTaskReward(1)
      ..deleteDailyTaskReward(2);
    first.complete();
    await pumpEventQueue();

    verify(() => repository.deleteDailyTaskReward(2)).called(1);
  });
}
