# ADR: Testing Strategy

**Status:** Accepted
**Date:** 2026-12-09

## Context

`conventions.md` and `workflow.md` define what to test (Control, Repository, DataSource, critical UI) but not how to substitute dependencies, where integration tests live, or how CI runs them. The `app` package has no tests. Package tests exist but are placeholders: `database_test.dart` prints to the console and asserts `schemaVersion == 1` while the schema is at version 14.

Two constraints from the code affect the choice:

1. `SqlDatabase` has only the `defaults()` constructor, which opens a file-backed database.
2. `SqlDatabaseSource` is a singleton (`_instance ??=`), so a second instance with a fresh database cannot be created within one isolate.

## Decision

Each layer is tested against the layer directly below it, consistent with the call chain `Widget → Control → Repository → DataSource → DAO → Drift`.

| Layer under test | Substitute for the lower layer | Test type |
|---|---|---|
| Control | `mocktail` mock of the Repository interface | unit |
| Repository (only with logic beyond delegation) | `mocktail` mock of the DataSource interface | unit |
| DataSource | real `SqlDatabaseSource` over in-memory Drift; `SharedPreferences.setMockInitialValues` | unit |
| DAO (`packages/database`) | in-memory Drift (`NativeDatabase.memory()`) | unit |
| Widget | mocked Control | widget |
| Critical user flows | real dependencies over in-memory Drift | integration |

Mocks are used only where an interface exists (`abstract interface class`). Storage is not mocked: DataSource and DAO tests run real SQL against an in-memory database, so queries, constraints and migrations are actually exercised.

Required changes to `packages/database`:

```dart
// sql_database.dart
@visibleForTesting
SqlDatabase.forTesting(QueryExecutor executor) : super(executor);
```

```dart
// sql_database_source.dart
@visibleForTesting
SqlDatabaseSource.forTesting(SqlDatabase database) : this._(database, callTracing: false);
```

The singleton factory remains for production; `forTesting` bypasses `_instance`, so each test creates its own database and closes it in `tearDown`.

Usage in a DataSource test:

```dart
late SqlDatabase database;
late DailyTasksDatasource datasource;

setUp(() async {
  SharedPreferences.setMockInitialValues({});
  database = SqlDatabase.forTesting(NativeDatabase.memory());
  datasource = DailyTasksDatasourceImpl(
    SqlDatabaseSource.forTesting(database),
    await SharedPreferences.getInstance(),
  );
});

tearDown(() => database.close());
```

Usage in a Control test:

```dart
class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}
```

Layout: unit and widget tests in `app/test/` mirroring `app/lib/src/`; integration tests in `app/integration_test/`; package tests in `packages/<name>/test/`.

Dependencies: `mocktail` as a dev dependency of `app`, and `drift` (for `NativeDatabase`) as a dev dependency of `app`.

Test code uses `expect` for verification and never `print`.

## Consequences

DataSource and DAO tests need a native SQLite library on the host that runs them. Under `flutter test` on Windows it is provided by the existing dependencies; on Linux CI, `libsqlite3-dev` may have to be installed.

Two test-only constructors are added to `packages/database`. They are marked `@visibleForTesting`, and production code continues to use the singleton.

DAOs are resolved through the global `DaoRegister`, where the most recently created `SqlDatabaseSource` wins. Tests within one file therefore must not use two databases at the same time; sequential tests with a fresh database in `setUp` are safe, and separate test files run in separate isolates.

The generated placeholder tests in `packages/*/test/` (database, client, localization, ui) are removed; new package tests follow this standard.

CI (`.github/workflows/ci.yml`) runs analysis and `scripts/test.bash` on pushes to main and on pull requests. The script runs `flutter test` inside each package: run from the repository root over several packages at once, `flutter test` does not build the sqlite3 native asset and the database tests fail.

Integration tests start the real app through `runDailyTasks(openDatabase: ..., windowsAppId: ...)` (`app/lib/main.dart`) with an in-memory database, `SharedPreferences.setMockInitialValues` and their own notification app id on Windows, so they never touch the user's data or notification schedule. On Android the installed application restores its schedule on its next start. They need a device and run locally: `flutter test integration_test -d windows` from `app/`. CI does not run them: the app has no Linux target for the Ubuntu runner.
