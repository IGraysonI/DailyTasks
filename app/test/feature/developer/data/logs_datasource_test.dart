import 'package:daily_tasks/src/feature/developer/data/logs_datasource.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l/l.dart';

LogMessage _info(String message, DateTime timestamp) =>
    LogMessageVerbose(message: message, level: const LogLevel.info(), timestamp: timestamp);

void main() {
  late SqlDatabase database;
  late LogsDatasource datasource;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
    datasource = LogsDatasourceImpl(SqlDatabaseSource.forTesting(database));
  });

  tearDown(() => database.close());

  group('LogsDatasource', () {
    test('returns no logs from an empty database', () async {
      expect(await datasource.getLogs(), isEmpty);
    });

    test('stores a regular log and reads it back with its level, message and time', () async {
      final timestamp = DateTime(2026, 12, 15, 10, 30);

      await datasource.insertLogs([_info('Task created', timestamp)]);

      final log = (await datasource.getLogs()).single;
      expect(log, isA<LogMessageVerbose>());
      expect(log.level, const LogLevel.info());
      expect(log.message, 'Task created');
      expect(log.timestamp, timestamp);
    });

    test('stores an error log and reads it back with its stack trace', () async {
      final stackTrace = StackTrace.current;

      await datasource.insertLogs([
        LogMessageError(
          message: 'Database is closed',
          level: const LogLevel.error(),
          timestamp: DateTime(2026, 12, 15),
          stackTrace: stackTrace,
        ),
      ]);

      final log = (await datasource.getLogs()).single;
      expect(log, isA<LogMessageError>());
      expect(log.level, const LogLevel.error());
      expect((log as LogMessageError).stackTrace.toString(), stackTrace.toString());
    });

    test('returns the newest logs first', () async {
      await datasource.insertLogs([
        _info('first', DateTime(2026, 12, 15, 9)),
        _info('second', DateTime(2026, 12, 15, 10)),
      ]);

      expect((await datasource.getLogs()).map((log) => log.message), ['second', 'first']);
    });

    test('deletes all logs', () async {
      await datasource.insertLogs([_info('log', DateTime(2026, 12, 15))]);

      await datasource.deleteAllLogs();

      expect(await datasource.getLogs(), isEmpty);
    });

    test('deleteOldLogs keeps the newest 1000 logs', () async {
      final start = DateTime(2026, 12, 15);
      await datasource.insertLogs([for (var i = 0; i < 1005; i++) _info('log $i', start.add(Duration(seconds: i)))]);

      await datasource.deleteOldLogs();

      final logs = await datasource.getLogs();
      expect(logs, hasLength(1000));
      expect(logs.first.message, 'log 1004');
      expect(logs.last.message, 'log 5');
    });

    test('deleteOldLogs keeps everything when there are at most 1000 logs', () async {
      await datasource.insertLogs([for (var i = 0; i < 3; i++) _info('log $i', DateTime(2026, 12, 15, 0, i))]);

      await datasource.deleteOldLogs();

      expect(await datasource.getLogs(), hasLength(3));
    });
  });
}
