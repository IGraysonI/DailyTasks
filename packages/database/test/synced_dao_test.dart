import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _longAgo = DateTime(2020);

void main() {
  late SqlDatabase database;
  late DailyTasksDao dao;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    dao = SqlDatabaseSource.forTesting(database).dao<DailyTasksDao>();
  });

  tearDown(() => database.close());

  Future<int> insertTask(String title) => dao.insert(
    DailyTasksCompanion.insert(title: title, weight: 1, createdAt: _longAgo, updatedAt: _longAgo),
  );

  /// The row as stored, also when it is deleted.
  Future<DailyTask> stored(int id) =>
      (database.select(database.dailyTasks)..where((tbl) => tbl.id.equals(id))).getSingle();

  test('new rows get different sync ids', () async {
    final first = await stored(await insertTask('Read'));
    final second = await stored(await insertTask('Read'));

    expect(first.syncId, hasLength(36));
    expect(first.syncId, isNot(second.syncId));
  });

  test('a change sets updatedAt and keeps the sync id and the time of creation', () async {
    final id = await insertTask('Read');
    final before = await stored(id);

    await dao.updateTask((await dao.getTaskById(id))!.copyWith(title: 'Write'));

    final after = await stored(id);
    expect((after.title, after.syncId, after.createdAt), ('Write', before.syncId, _longAgo));
    expect(after.updatedAt.isAfter(_longAgo), isTrue);
    expect(after.localCreatedAt, before.localCreatedAt);
  });

  test('a deleted row stays marked in the table but is no longer returned or changed', () async {
    final deleted = await insertTask('Read');
    final kept = await insertTask('Write');

    await dao.deleteTask(deleted);

    final row = await stored(deleted);
    expect((row.title, row.isDeleted), ('Read', true));
    expect(row.updatedAt.isAfter(_longAgo), isTrue);
    expect(await dao.getTaskById(deleted), isNull);
    expect((await dao.getAllTasks()).single.id, kept);
    expect((await dao.getAll(ids: [deleted, kept])).single.id, kept);
    expect(await dao.updateById(deleted, const DailyTasksCompanion(title: Value('Changed'))), 0);
    expect((await stored(kept)).updatedAt, _longAgo);
  });

  test('deleting all marks every row', () async {
    await insertTask('Read');
    await insertTask('Write');

    await dao.deleteAllTasks();

    expect(await dao.getAllTasks(), isEmpty);
    expect((await database.select(database.dailyTasks).get()).map((row) => row.isDeleted), [true, true]);
  });

  test('rows without a value in isDeleted exist', () async {
    final id = await insertTask('Read');
    await database.customStatement('UPDATE "DailyTasks" SET is_deleted = NULL');

    expect((await dao.getAllTasks()).single.id, id);
  });

  test('operations that would lose the sync id or erase a row are refused', () async {
    final row = await stored(await insertTask('Read'));

    expect(() => dao.replaceRow(row), throwsUnsupportedError);
    expect(() => dao.deleteRow(row), throwsUnsupportedError);
  });
}
