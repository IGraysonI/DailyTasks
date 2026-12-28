# ADR: Custom Tasks and Database Upgrades

**Status:** Accepted
**Date:** 2026-12-28

## Context

Users also have tasks that do not repeat, such as a shopping list. Daily and weekly tasks do not fit: they are reset at the start of a cycle and have a weight for the rewards.

The new tables raise the version of the database schema. Until version 14 every upgrade dropped and recreated all tables, so it would have deleted the tasks and rewards of the user.

Three layouts were compared in a mock with example data: a category filter with one mixed list, a grid of category cards with their tasks, and a category filter with a list grouped by category.

## Decision

- One bounded context `custom_tasks` holds tasks and categories, with one controller, repository and datasource. A task belongs to one category or none. A task and its new category are stored in one transaction.
- Custom tasks have no cycle, weight or rewards. Completed tasks stay in a collapsed section until they are deleted.
- **Layout:** landscape shows the grid, because it uses the width and shows several categories at once. Portrait shows the filter with the grouped list, because the grid would become one long column. The available space decides, as in `ArkMissionsLayout`.
- **End date of a category:** optional, a calendar day stored as midnight UTC, so it does not shift with the time zone. From that day on the category comes first and shows a bar with the choices: complete, change the date, delete. There is no pop-up.
- **Completing a category** hides it with its tasks and changes no task; it can be reopened. **Deleting** asks whether its tasks are deleted too or stay without a category.
- **Database upgrades** are steps in `SqlDatabase.migration`: `if (from < 15)` creates the two tables. Only development versions before 14 are still recreated. Every new version needs a step and a test in `packages/database/test/sql_database_migration_test.dart`, which starts from the real schema of version 14.

## Consequences

- Installed applications keep their data.
- SQLite does not enforce the reference from a task to its category, because foreign keys are off; the datasource deletes or releases the tasks of a category itself.
- Times of tasks, reminders and a notification on the end date are not part of this decision (roadmap: Custom tasks).
