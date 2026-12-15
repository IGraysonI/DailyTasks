import 'package:daily_tasks/src/feature/developer/data/logs_repository.dart';
import 'package:daily_tasks/src/feature/developer/service/logs_collector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l/l.dart';
import 'package:mocktail/mocktail.dart';

class _MockLogsRepository extends Mock implements LogsRepository {}

// LogsCollector writes the global `l` stream in 1-second batches; waiting longer than that lets one batch through.
const _batchWait = Duration(milliseconds: 1500);

void main() {
  late _MockLogsRepository repository;
  late LogsCollector collector;

  setUpAll(() => registerFallbackValue(<LogMessage>[]));

  setUp(() {
    repository = _MockLogsRepository();
    when(() => repository.deleteOldLogs()).thenAnswer((_) async {});
    when(() => repository.insertLogs(any())).thenAnswer((_) async {});
    collector = LogsCollector(logsRepository: repository);
  });

  tearDown(() => collector.stop());

  List<String> writtenMessages() => verify(
    () => repository.insertLogs(captureAny()),
  ).captured.expand((batch) => batch as List<LogMessage>).map((log) => log.message.toString()).toList();

  group('LogsCollector', () {
    test('deletes old logs on start', () async {
      await collector.start();

      verify(() => repository.deleteOldLogs()).called(1);
    });

    test('writes logged messages in one batch', () async {
      await collector.start();

      l
        ..i('first')
        ..i('second');
      await Future<void>.delayed(_batchWait);

      final batches = verify(() => repository.insertLogs(captureAny())).captured;
      expect(batches, hasLength(1));
      expect((batches.single as List<LogMessage>).map((log) => log.message), ['first', 'second']);
    });

    test('does not write empty batches', () async {
      await collector.start();

      await Future<void>.delayed(_batchWait);

      verifyNever(() => repository.insertLogs(any()));
    });

    test('keeps collecting after a failed write', () async {
      when(() => repository.insertLogs(any())).thenThrow(Exception('database is closed'));
      await collector.start();
      l.i('lost');
      await Future<void>.delayed(_batchWait);

      when(() => repository.insertLogs(any())).thenAnswer((_) async {});
      clearInteractions(repository);
      l.i('kept');
      await Future<void>.delayed(_batchWait);

      expect(writtenMessages(), ['kept']);
    });

    test('a second start does not subscribe twice', () async {
      await collector.start();
      await collector.start();

      l.i('once');
      await Future<void>.delayed(_batchWait);

      verify(() => repository.deleteOldLogs()).called(1);
      expect(writtenMessages(), ['once']);
    });

    test('stops writing after stop', () async {
      await collector.start();
      await collector.stop();

      l.i('after stop');
      await Future<void>.delayed(_batchWait);

      verifyNever(() => repository.insertLogs(any()));
    });
  });
}
