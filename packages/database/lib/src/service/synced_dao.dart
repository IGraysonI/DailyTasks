import 'package:database/src/schema/synced_schema.dart';
import 'package:database/src/service/basic_dao.dart';

/// {@template synced_dao}
/// DAO of a [SyncedSchema]. Another device has to learn about every change, so:
/// - a deletion only marks the row, and marked rows are never returned;
/// - every change sets `updatedAt`, because the later change of a record wins.
/// {@endtemplate}
abstract base class SyncedDao<Tbl extends SyncedSchema, Row extends DataClass, DB extends GeneratedDatabase>
    extends BasicDao<Tbl, Row, DB> {
  /// {@macro synced_dao}
  SyncedDao(super.db, {required super.companionType});

  /// Rows that are not deleted. Rows of older versions have `null` in `isDeleted`.
  SimpleSelectStatement<Tbl, Row> selectExisting() => select(table)..where(_exists);

  /// Change the existing rows that match [filter].
  Future<int> updateWhere(Expression<bool> Function(Tbl tbl) filter, Insertable<Row> patch) =>
      (update(table)..where((tbl) => _exists(tbl) & filter(tbl))).write(
        RawValuesInsertable<Row>({
          ...patch.toColumns(true),
          table.asDslTable.updatedAt.name: Variable<DateTime>(DateTime.now()),
        }),
      );

  /// Mark the existing rows that match [filter] as deleted.
  Future<int> deleteWhere(Expression<bool> Function(Tbl tbl) filter) => updateWhere(
    filter,
    RawValuesInsertable<Row>({table.asDslTable.isDeleted.name: const Constant<bool>(true)}),
  );

  /// Mark every row as deleted.
  Future<int> deleteAll() => deleteWhere((_) => const Constant(true));

  @override
  Future<Row?> getById(IdentificatorType id) => (selectExisting()..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

  @override
  Future<List<Row>> getAll({List<IdentificatorType>? ids}) {
    final query = selectExisting();
    if (ids != null && ids.isNotEmpty) query.where((tbl) => tbl.id.isIn(ids));
    return query.get();
  }

  @override
  Future<int> updateById(IdentificatorType id, Insertable<Row> patch) => updateWhere((tbl) => tbl.id.equals(id), patch);

  @override
  Future<Row> updateByIdReturning(IdentificatorType id, Insertable<Row> changes) async {
    await updateById(id, changes);
    return (selectExisting()..where((tbl) => tbl.id.equals(id))).getSingle();
  }

  @override
  Future<int> deleteById(IdentificatorType id) => deleteWhere((tbl) => tbl.id.equals(id));

  /// Not supported: replacing a whole row would give it a new `syncId`.
  @override
  Future<bool> replaceRow(Insertable<Row> row) => throw UnsupportedError('Use updateById for synchronized tables');

  /// Not supported: it would erase the row.
  @override
  Future<int> deleteRow(Insertable<Row> row) => throw UnsupportedError('Use deleteById for synchronized tables');

  Expression<bool> _exists(Tbl tbl) => tbl.isDeleted.isNull() | tbl.isDeleted.equals(false);
}
