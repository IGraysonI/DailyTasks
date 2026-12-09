import 'package:database/database.dart';
import 'package:l/l.dart';

/// {@template logs_datasource}
/// [LogsDatasource] stores and reads application logs.
/// {@endtemplate}
abstract interface class LogsDatasource {
  /// Get stored logs, newest first.
  Future<List<LogMessage>> getLogs();

  /// Store [logs].
  Future<void> insertLogs(List<LogMessage> logs);

  /// Delete all stored logs.
  Future<void> deleteAllLogs();

  /// Delete logs beyond the retention limit.
  Future<void> deleteOldLogs();
}

/// {@macro logs_datasource}
final class LogsDatasourceImpl implements LogsDatasource {
  /// {@macro logs_datasource}
  const LogsDatasourceImpl(this.dataSource);

  /// [SqlDatabaseSource] for working with logs in local storage.
  final SqlDatabaseSource dataSource;

  @override
  Future<List<LogMessage>> getLogs() async {
    final logs = await dataSource.dao<LogsDao>().getAllLogs();
    return logs.map<LogMessage>(_toLogMessage).toList(growable: false);
  }

  @override
  Future<void> insertLogs(List<LogMessage> logs) =>
      dataSource.dao<LogsDao>().insertAllLogs(logs.map<LogModel>(_toLogModel).toList(growable: false));

  @override
  Future<void> deleteAllLogs() => dataSource.dao<LogsDao>().deleteAllLogs();

  @override
  Future<void> deleteOldLogs() => dataSource.dao<LogsDao>().deleteOldLogs();

  static LogMessage _toLogMessage(LogModel log) => log.stackTrace != null
      ? LogMessageError(
          timestamp: log.timestamp,
          level: LogLevel.fromValue(log.level),
          message: log.message,
          stackTrace: StackTrace.fromString(log.stackTrace!),
        )
      : LogMessageVerbose(
          timestamp: log.timestamp,
          level: LogLevel.fromValue(log.level),
          message: log.message,
        );

  static LogModel _toLogModel(LogMessage log) => LogModel.create(
    level: log.level.level,
    message: log.message.toString(),
    timestamp: log.timestamp,
    stackTrace: switch (log) {
      final LogMessageError error => error.stackTrace.toString(),
      _ => null,
    },
  );
}
