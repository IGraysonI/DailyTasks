import 'package:database/src/schema/base_schema.dart';
import 'package:database/src/tables/custom_task_categories.dart';

@DataClassName('CustomTask', extending: BaseDataClass)
class CustomTasks extends BaseSchema {
  @override
  String get tableName => 'CustomTasks';

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  /// `null` for a task without a category.
  IntColumn get categoryId => integer().nullable().references(CustomTaskCategories, #id)();
}
