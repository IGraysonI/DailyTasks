import 'package:daily_tasks/src/feature/developer/data/logs_datasource.dart';
import 'package:l/l.dart';

/// {@template logs_repository}
/// [LogsRepository] for working with application logs.
/// {@endtemplate}
abstract interface class LogsRepository {
  /// Get stored logs, newest first.
  Future<List<LogMessage>> getLogs();

  /// Store [logs].
  Future<void> insertLogs(List<LogMessage> logs);

  /// Delete all stored logs.
  Future<void> deleteAllLogs();

  /// Delete logs beyond the retention limit.
  Future<void> deleteOldLogs();
}

/// {@macro logs_repository}
final class LogsRepositoryImpl implements LogsRepository {
  /// {@macro logs_repository}
  const LogsRepositoryImpl(this.logsDatasource);

  /// The instance of [LogsDatasource] used to interact with the source of truth.
  final LogsDatasource logsDatasource;

  @override
  Future<List<LogMessage>> getLogs() => logsDatasource.getLogs();

  @override
  Future<void> insertLogs(List<LogMessage> logs) => logsDatasource.insertLogs(logs);

  @override
  Future<void> deleteAllLogs() => logsDatasource.deleteAllLogs();

  @override
  Future<void> deleteOldLogs() => logsDatasource.deleteOldLogs();
}
