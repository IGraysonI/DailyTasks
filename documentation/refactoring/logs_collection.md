# Refactoring: Logs Collection

## Problem

Log collection was implemented as the "Collect logs" initialization step in `initialize_dependencies.dart`.

1. The step ran second to last, so logs produced by earlier initialization steps were never persisted: `l` does not replay messages to late subscribers.
2. On every launch the whole logs table was loaded into `LogBuffer`, and the live stream was mirrored into it. `LogBuffer` had no readers.
3. `LogsDialog` accessed `LogsDao` directly from the widget layer, bypassing Control, Repository and DataSource, and duplicated the `LogModel` → `LogMessage` mapping.
4. Logs were written in 5-second batches, so a crash lost up to 5 seconds of logs, including the error that caused it.

## Solution

Logs belong to the `developer` bounded context.

```
developer/
├── controller/logs_controller.dart   # LogsController: fetch and delete logs for the UI
├── data/logs_datasource.dart         # LogsDatasource: the single LogModel ↔ LogMessage mapping
├── data/logs_repository.dart         # LogsRepository
├── service/logs_collector.dart       # LogsCollector: persists the `l` stream
└── widget/logs_dialog.dart           # uses LogsController
```

`LogsCollector` is started in the "Start logs collection" step right after "Connect to database". It deletes old logs, then writes the `l` stream in 1-second batches. It replaces the "Collect logs" and "Delete old logs" steps.

`LogsController` is registered in `Dependencies`; `LogsDialog` obtains it via `Dependencies.of(context).logsController` and calls `fetchLogs()` on open.

`LogBuffer` is removed.

## Out of scope

Logs produced before the database connection is opened are still not persisted. Capturing them would require buffering in `AppZone` from the first line and handing the buffer to `LogsCollector`.
