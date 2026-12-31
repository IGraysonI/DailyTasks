import 'dart:async';

import 'package:database/src/schema/synced_schema.dart';
import 'package:database/src/tables/tables.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:l/l.dart';
import 'package:meta/meta.dart';

export 'package:database/src/source/sql_database_source.dart';
export 'package:database/src/sql_database.dart' show SqlDatabase;
export 'package:database/src/tables/tables.dart';
export 'package:drift/drift.dart' hide Column, JsonKey;

part 'sql_database.g.dart';

const List<Type> _driftTables = <Type>[
  CustomTaskCategories,
  CustomTasks,
  DailyTaskRewards,
  DailyTasks,
  WeeklyTaskRewards,
  WeeklyTasks,
  Logs,
];

@DriftDatabase(tables: _driftTables)
class SqlDatabase extends _$SqlDatabase {
  /// {@macro database}
  SqlDatabase.defaults()
    : super(
        driftDatabase(
          name: 'db',
          native: const DriftNativeOptions(shareAcrossIsolates: true),
          web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
        ),
      );

  /// {@macro database}
  /// Opens the database over [executor], e.g. `NativeDatabase.memory()` in tests.
  @visibleForTesting
  SqlDatabase.forTesting(super.executor);

  /// Version of the database schema. Raising it needs a step in [migration] that keeps the data of the user, and a
  /// test in `sql_database_migration_test.dart`.
  @override
  int get schemaVersion => 17;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async => l.i('Open existing schema | Upgrade schema? ${details.hadUpgrade}'),
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from >= to) return;
      l.v('Upgrading database from version $from to $to');
      // Versions before 14 were development builds without migrations.
      if (from < 14) return _recreateDb(m);
      if (from < 15) {
        await m.createTable(customTaskCategories);
        // Already with the columns of the later versions.
        await m.createTable(customTasks);
      } else if (from < 16) {
        await m.addColumn(customTasks, customTasks.dueAt);
      }
      if (from < 17) await _addSyncIds(m, withCustomTasks: from >= 15);
    },
  );

  /// Rebuilds the synchronized tables with a different random UUID (version 4) in every row. Tables that did not exist
  /// before were created with the column.
  Future<void> _addSyncIds(Migrator m, {required bool withCustomTasks}) async {
    const uuid = CustomExpression<String>(
      "lower(hex(randomblob(4)) || '-' || hex(randomblob(2)) || '-4' || substr(hex(randomblob(2)), 2) || '-' || "
      "substr('89AB', 1 + (abs(random()) % 4), 1) || substr(hex(randomblob(2)), 2) || '-' || hex(randomblob(6)))",
    );
    Future<void> rebuild(TableInfo<Table, Object?> table, GeneratedColumn<String> syncId) =>
        m.alterTable(TableMigration(table, newColumns: [syncId], columnTransformer: {syncId: uuid}));

    await rebuild(dailyTasks, dailyTasks.syncId);
    await rebuild(dailyTaskRewards, dailyTaskRewards.syncId);
    await rebuild(weeklyTasks, weeklyTasks.syncId);
    await rebuild(weeklyTaskRewards, weeklyTaskRewards.syncId);
    if (!withCustomTasks) return;
    await rebuild(customTaskCategories, customTaskCategories.syncId);
    await rebuild(customTasks, customTasks.syncId);
  }

  /// Drop all database objects and recreate them
  Future<bool> dropDatabaseAndRecreate() async {
    // ignore: no_runtimetype_tostring
    l.w('Recreating database $runtimeType');
    try {
      final migrator = Migrator(attachedDatabase);
      await _recreateDb(migrator);
    } on Exception catch (e, s) {
      l.e('Failed to recreate database: $e', s);
      return false;
    }
    return true;
  }

  Future<void> _recreateDb(Migrator m) async {
    for (final schemeEntity in attachedDatabase.allSchemaEntities) {
      l.w('${schemeEntity.entityName.padRight(48)} -> X');
      await m.deleteTable(schemeEntity.entityName);
      await m.drop(schemeEntity);
      await m.create(schemeEntity);
    }
  }
}

/// Helper to create nullable drift value
Value<T> driftNullableValue<T>(T? value) {
  if (value == null) {
    return const Value.absent();
  } else {
    return Value(value);
  }
}
