import 'package:daily_tasks/src/feature/weekly_task_rewards/data/weekly_task_rewards_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

WeeklyTaskRewardModel _newReward({String title = 'Reward', int goalWeight = 1}) =>
    WeeklyTaskRewardModel.create(title: title, description: null, goalWeight: goalWeight);

void main() {
  late SqlDatabase database;
  late WeeklyTaskRewardsDatasource datasource;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = WeeklyTaskRewardsDatasourceImpl(SqlDatabaseSource.forTesting(database));
  });

  tearDown(() => database.close());

  group('WeeklyTaskRewardsDatasource', () {
    test('returns no rewards from an empty database', () async {
      expect(await datasource.getWeeklyTaskRewards(), isEmpty);
    });

    test('creates a reward with generated id and stored fields', () async {
      await datasource.createWeeklyTaskReward(_newReward(title: 'Coffee', goalWeight: 5));

      final rewards = await datasource.getWeeklyTaskRewards();
      expect(rewards, hasLength(1));
      expect(rewards.single.id, greaterThan(0));
      expect(rewards.single.title, 'Coffee');
      expect(rewards.single.goalWeight, 5);
    });

    test('gets a reward by id and returns null for a missing id', () async {
      await datasource.createWeeklyTaskReward(_newReward(title: 'Coffee'));
      final id = (await datasource.getWeeklyTaskRewards()).single.id;

      expect((await datasource.getWeeklyTaskRewardById(id))?.title, 'Coffee');
      expect(await datasource.getWeeklyTaskRewardById(id + 1), isNull);
    });

    test('updates a reward', () async {
      await datasource.createWeeklyTaskReward(_newReward(title: 'Coffee'));
      final reward = (await datasource.getWeeklyTaskRewards()).single;

      await datasource.updateWeeklyTaskReward(reward.copyWith(title: 'Cake', goalWeight: 8));

      final updated = await datasource.getWeeklyTaskRewardById(reward.id);
      expect(updated?.title, 'Cake');
      expect(updated?.goalWeight, 8);
    });

    test('deletes one reward and keeps the others', () async {
      await datasource.createWeeklyTaskReward(_newReward(title: 'Coffee'));
      await datasource.createWeeklyTaskReward(_newReward(title: 'Cake'));
      final coffee = (await datasource.getWeeklyTaskRewards()).firstWhere((r) => r.title == 'Coffee');

      await datasource.deleteWeeklyTaskReward(coffee.id);

      expect((await datasource.getWeeklyTaskRewards()).map((r) => r.title), ['Cake']);
    });

    test('deletes all rewards', () async {
      await datasource.createWeeklyTaskReward(_newReward());
      await datasource.createWeeklyTaskReward(_newReward());

      await datasource.deleteAllWeeklyTaskRewards();

      expect(await datasource.getWeeklyTaskRewards(), isEmpty);
    });
  });
}
