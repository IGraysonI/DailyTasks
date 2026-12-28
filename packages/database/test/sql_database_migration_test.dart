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

    // The tables of version 15 work.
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
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        );
    expect((await database.select(database.customTasks).get()).single.categoryId, categoryId);
  });
}
