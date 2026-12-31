import 'package:database/src/schema/synced_schema.dart';

@DataClassName('DailyTask', extending: BaseDataClass)
class DailyTasks extends SyncedSchema {
  @override
  String get tableName => 'DailyTasks';

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  IntColumn get weight => integer()();

  /// Day on which the task was last completed, as midnight UTC; `null` if never. The task counts as completed only while this
  /// is the current day, so a new day needs no change of the data.
  DateTimeColumn get completedOn => dateTime().nullable()();
}
