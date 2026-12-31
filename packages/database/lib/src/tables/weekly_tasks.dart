import 'package:database/src/schema/synced_schema.dart';

@DataClassName('WeeklyTask', extending: BaseDataClass)
class WeeklyTasks extends SyncedSchema {
  @override
  String get tableName => 'WeeklyTasks';

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  IntColumn get weight => integer()();

  /// Monday of the week in which the task was last completed, as midnight UTC; `null` if never. The task counts as
  /// completed only while this is the current week, so a new week needs no change of the data.
  DateTimeColumn get completedOn => dateTime().nullable()();
}
