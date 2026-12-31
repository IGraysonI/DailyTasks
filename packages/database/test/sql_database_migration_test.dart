import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _base =
    '"id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"local_created_at" INTEGER NULL, "is_deleted" INTEGER NULL CHECK ("is_deleted" IN (0, 1))';
const _task =
    '$_base, "title" TEXT NOT NULL, "description" TEXT NULL, "weight" INTEGER NOT NULL, '
    '"is_completed" INTEGER NOT NULL DEFAULT 0 CHECK ("is_completed" IN (0, 1))';
const _reward = '$_base, "title" TEXT NOT NULL, "description" TEXT NULL, "goal_weight" INTEGER NOT NULL';

// ignore_for_file: no_adjacent_strings_in_list

/// Schema version 14 as installed on devices, with one row in every table. Never changed: it is history.
const _version14 = [
  'CREATE TABLE "DailyTaskRewards" ($_reward)',
  'CREATE TABLE "DailyTasks" ($_task)',
  'CREATE TABLE "WeeklyTaskRewards" ($_reward)',
  'CREATE TABLE "WeeklyTasks" ($_task)',
  'CREATE TABLE "Logs" ($_base, "timestamp" INTEGER NOT NULL, "level" INTEGER NOT NULL, "message" TEXT NOT NULL, '
      '"stack_trace" TEXT NULL)',
  'INSERT INTO "DailyTaskRewards" (created_at, updated_at, title, goal_weight) VALUES (1, 1, \'Daily reward\', 2)',
  'INSERT INTO "DailyTasks" (created_at, updated_at, title, weight, is_completed) VALUES (1, 1, \'Daily task\', 3, 1)',
  'INSERT INTO "WeeklyTaskRewards" (created_at, updated_at, title, goal_weight) VALUES (1, 1, \'Weekly reward\', 2)',
  'INSERT INTO "WeeklyTasks" (created_at, updated_at, title, weight) VALUES (1, 1, \'Weekly task\', 1)',
  'INSERT INTO "Logs" (created_at, updated_at, timestamp, level, message) VALUES (1, 1, 1, 1, \'Message\')',
];

/// Tables that version 15 added to [_version14], with one row in each. Never changed either.
const _version15 = [
  ..._version14,
  'CREATE TABLE "CustomTaskCategories" ($_base, "title" TEXT NOT NULL, "end_date" INTEGER NULL, '
      '"is_completed" INTEGER NOT NULL DEFAULT 0 CHECK ("is_completed" IN (0, 1)))',
  'CREATE TABLE "CustomTasks" ($_base, "title" TEXT NOT NULL, "description" TEXT NULL, '
      '"is_completed" INTEGER NOT NULL DEFAULT 0 CHECK ("is_completed" IN (0, 1)), '
      '"category_id" INTEGER NULL REFERENCES "CustomTaskCategories" (id))',
  'INSERT INTO "CustomTaskCategories" (created_at, updated_at, title) VALUES (1, 1, \'Shopping\')',
  'INSERT INTO "CustomTasks" (created_at, updated_at, title, category_id, is_completed) VALUES (1, 1, \'Milk\', 1, 1)',
];

/// Column that version 16 added to [_version15]. Never changed either.
const _version16 = [
  ..._version15,
  'ALTER TABLE "CustomTasks" ADD COLUMN "due_at" INTEGER NULL',
  'INSERT INTO "CustomTasks" (created_at, updated_at, title, due_at, is_deleted) VALUES (2, 3, \'Report\', 4, 0)',
];

final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

/// Sync ids of all rows in the tables that are synchronized.
Future<List<String>> _syncIds(SqlDatabase database) async => [
  for (final row in await database.select(database.dailyTasks).get()) row.syncId,
  for (final row in await database.select(database.dailyTaskRewards).get()) row.syncId,
  for (final row in await database.select(database.weeklyTasks).get()) row.syncId,
  for (final row in await database.select(database.weeklyTaskRewards).get()) row.syncId,
  for (final row in await database.select(database.customTasks).get()) row.syncId,
  for (final row in await database.select(database.customTaskCategories).get()) row.syncId,
];

void _expectUniqueSyncIds(List<String> ids, {required int count}) {
  expect(ids, hasLength(count));
  expect(ids.toSet(), hasLength(count));
  expect(ids, everyElement(matches(_uuid)));
}

void main() {
  test('an upgrade from version 14 keeps every row', () async {
    final database = SqlDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          _version14.forEach(raw.execute);
          raw.userVersion = 14;
        },
      ),
    );
    addTearDown(database.close);

    final dailyTask = (await database.select(database.dailyTasks).get()).single;
    expect((dailyTask.title, dailyTask.weight, dailyTask.isCompleted), ('Daily task', 3, true));
    expect((await database.select(database.weeklyTasks).get()).single.title, 'Weekly task');
    expect((await database.select(database.dailyTaskRewards).get()).single.title, 'Daily reward');
    expect((await database.select(database.weeklyTaskRewards).get()).single.title, 'Weekly reward');
    expect((await database.select(database.logs).get()).single.message, 'Message');
    _expectUniqueSyncIds(await _syncIds(database), count: 4);

    // The tables added since then work.
    final categoryId = await database
        .into(database.customTaskCategories)
        .insert(
          CustomTaskCategoriesCompanion.insert(title: 'Work', createdAt: DateTime(2026), updatedAt: DateTime(2026)),
        );
    await database
        .into(database.customTasks)
        .insert(
          CustomTasksCompanion.insert(
            title: 'Report',
            categoryId: Value(categoryId),
            dueAt: Value(DateTime.utc(2027, 1, 2, 15)),
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        );
    expect((await database.select(database.customTasks).get()).single.categoryId, categoryId);
  });

  test('an upgrade from version 15 keeps custom tasks and gives them no time', () async {
    final database = SqlDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          _version15.forEach(raw.execute);
          raw.userVersion = 15;
        },
      ),
    );
    addTearDown(database.close);

    final task = (await database.select(database.customTasks).get()).single;
    expect((task.title, task.categoryId, task.isCompleted, task.dueAt), ('Milk', 1, true, null));
    expect((await database.select(database.customTaskCategories).get()).single.title, 'Shopping');
    expect((await database.select(database.dailyTasks).get()).single.title, 'Daily task');
    _expectUniqueSyncIds(await _syncIds(database), count: 6);
  });

  test('an upgrade from version 16 keeps every value and gives every row its own sync id', () async {
    final database = SqlDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          _version16.forEach(raw.execute);
          raw.userVersion = 16;
        },
      ),
    );
    addTearDown(database.close);

    final [milk, report] = await database.select(database.customTasks).get();
    expect((milk.id, milk.title, milk.categoryId, milk.isCompleted), (1, 'Milk', 1, true));
    expect((report.id, report.title, report.categoryId, report.isDeleted), (2, 'Report', null, false));
    expect(
      [report.createdAt, report.updatedAt, report.dueAt].map((time) => time!.millisecondsSinceEpoch ~/ 1000),
      [2, 3, 4],
    );
    expect((await database.select(database.customTaskCategories).get()).single.title, 'Shopping');
    expect((await database.select(database.dailyTasks).get()).single.isCompleted, isTrue);
    expect((await database.select(database.logs).get()).single.message, 'Message');
    _expectUniqueSyncIds(await _syncIds(database), count: 7);
  });
}
