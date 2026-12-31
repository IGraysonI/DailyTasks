import 'package:database/src/schema/synced_schema.dart';
import 'package:database/src/tables/custom_task_categories.dart';

@DataClassName('CustomTask', extending: BaseDataClass)
class CustomTasks extends SyncedSchema {
  @override
  String get tableName => 'CustomTasks';

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  /// Wall clock time stored as UTC, so 15:00 stays 15:00 in every time zone; `null` for a task without a time.
  DateTimeColumn get dueAt => dateTime().nullable()();

  /// `null` for a task without a category.
  IntColumn get categoryId => integer().nullable().references(CustomTaskCategories, #id)();
}
