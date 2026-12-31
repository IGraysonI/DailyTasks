import 'package:database/src/schema/synced_schema.dart';

@DataClassName('DailyTask', extending: BaseDataClass)
class DailyTasks extends SyncedSchema {
  @override
  String get tableName => 'DailyTasks';

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  IntColumn get weight => integer()();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}
