import 'package:daily_tasks/src/feature/daily_task_rewards/data/daily_task_rewards_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

DailyTaskRewardModel _newReward({String title = 'Reward', int goalWeight = 1}) =>
    DailyTaskRewardModel.create(title: title, description: null, goalWeight: goalWeight);

void main() {
  late SqlDatabase database;
  late DailyTaskRewardsDatasource datasource;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = DailyTaskRewardsDatasourceImpl(SqlDatabaseSource.forTesting(database));
  });

  tearDown(() => database.close());

  group('DailyTaskRewardsDatasource', () {
    test('returns no rewards from an empty database', () async {
      expect(await datasource.getDailyTaskRewards(), isEmpty);
    });

    test('creates a reward with generated id and stored fields', () async {
      await datasource.createDailyTaskReward(_newReward(title: 'Coffee', goalWeight: 5));

      final rewards = await datasource.getDailyTaskRewards();
      expect(rewards, hasLength(1));
      expect(rewards.single.id, greaterThan(0));
      expect(rewards.single.title, 'Coffee');
      expect(rewards.single.goalWeight, 5);
    });

    test('gets a reward by id and returns null for a missing id', () async {
      await datasource.createDailyTaskReward(_newReward(title: 'Coffee'));
      final id = (await datasource.getDailyTaskRewards()).single.id;

      expect((await datasource.getDailyTaskRewardById(id))?.title, 'Coffee');
      expect(await datasource.getDailyTaskRewardById(id + 1), isNull);
    });

    test('updates a reward', () async {
      await datasource.createDailyTaskReward(_newReward(title: 'Coffee'));
      final reward = (await datasource.getDailyTaskRewards()).single;

      await datasource.updateDailyTaskReward(reward.copyWith(title: 'Cake', goalWeight: 8));

      final updated = await datasource.getDailyTaskRewardById(reward.id);
      expect(updated?.title, 'Cake');
      expect(updated?.goalWeight, 8);
    });

    test('deletes one reward and keeps the others', () async {
      await datasource.createDailyTaskReward(_newReward(title: 'Coffee'));
      await datasource.createDailyTaskReward(_newReward(title: 'Cake'));
      final coffee = (await datasource.getDailyTaskRewards()).firstWhere((r) => r.title == 'Coffee');

      await datasource.deleteDailyTaskReward(coffee.id);

      expect((await datasource.getDailyTaskRewards()).map((r) => r.title), ['Cake']);
    });

    test('deletes all rewards', () async {
      await datasource.createDailyTaskReward(_newReward());
      await datasource.createDailyTaskReward(_newReward());

      await datasource.deleteAllDailyTaskRewards();

      expect(await datasource.getDailyTaskRewards(), isEmpty);
    });
  });
}
