import 'package:database/src/schema/base_schema.dart';

@DataClassName('CustomTaskCategory', extending: BaseDataClass)
class CustomTaskCategories extends BaseSchema {
  @override
  String get tableName => 'CustomTaskCategories';

  TextColumn get title => text()();

  /// Calendar date stored as midnight UTC, so it does not shift with the time zone of the device.
  DateTimeColumn get endDate => dateTime().nullable()();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}
