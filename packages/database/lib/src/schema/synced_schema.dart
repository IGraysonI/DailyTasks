import 'package:database/src/schema/base_schema.dart';
import 'package:uuid/uuid.dart';

export 'package:database/src/schema/base_schema.dart';

/// Creates a value for [SyncedSchema.syncId].
String newSyncId() => const Uuid().v4();

/// {@template synced_schema}
/// Base schema of the tables whose rows can be exchanged between the devices of a user. Their DAOs extend `SyncedDao`.
/// {@endtemplate}
abstract class SyncedSchema extends BaseSchema {
  /// Id of the record on every device. The `id` numbers the rows of this device only.
  TextColumn get syncId => text().unique().clientDefault(newSyncId)();
}
