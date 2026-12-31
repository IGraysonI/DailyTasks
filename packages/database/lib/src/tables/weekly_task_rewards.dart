import 'package:database/src/schema/synced_schema.dart';

@DataClassName('WeeklyTaskReward', extending: BaseDataClass)
class WeeklyTaskRewards extends SyncedSchema {
  @override
  String get tableName => 'WeeklyTaskRewards';

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  IntColumn get goalWeight => integer()();
}
