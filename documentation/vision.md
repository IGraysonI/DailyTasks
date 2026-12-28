# Technical Vision — DailyTasks

## Architectural Principles

### Layered Architecture

The application follows a strict layered call chain:

```
Widget (UI) → Control (Business logic) → Repository → DataSource → DAO → Drift (Database)
```

- **Widget** — UI components, interface state
- **Control** — business logic, feature state management
- **Repository** — data access facade
- **DataSource** — data sources (local DB, API, cache)
- **DAO** — data access objects
- **Drift** — ORM for SQLite

Layers are never skipped. Direct calls across layers are forbidden.

### DDD — Domain Driven Design

The application is organized around bounded contexts:

- **daily_tasks** — daily task management
- **weekly_tasks** — weekly task management
- **custom_tasks** — one-off tasks and their categories
- **daily_task_rewards** — reward system for daily tasks
- **weekly_task_rewards** — reward system for weekly tasks
- **notification** — scheduled notifications, reminders and the notification permission
- **settings** — application settings
- **developer** — developer tools (debugging, logging)

High cohesion within a context, minimal coupling between contexts. Responsibilities and dependencies: `documentation/architecture/domain_structure.md`.

### Shared packages

Shared packages are used only for stable, truly application-wide contracts:

- **localization** — multi-language support (i18n)
- **ui** — shared UI components and styles
- **database** — database access layer (Drift, DAO)
- **analytics**, **client** — part of the project template, not used by the application

### UI Layer

The interface follows the mission screens of Arknights. Its widgets (`Ark*`) live in the **ui** package and know neither the features nor the translations. `ApplicationTheme` builds the light and dark `ThemeData` from two fixed color schemes, and every widget takes its colors from `Theme.of(context).colorScheme`. The task pages adapt to the available space: rewards beside the tasks in landscape, above them in portrait. Decision: `documentation/adr/2026-12-24-arknights-theme.md`.

## Technology Stack

| Layer | Technology |
|------|-----------|
| **Framework** | Flutter 3.29.3+ |
| **Language** | Dart 3.8.1+ |
| **Database** | SQLite (Drift ORM) |
| **State Management** | Control + ChangeNotifier |
| **UI** | `material_ui`, Ark widgets of the `ui` package |
| **Routing** | Octopus |
| **Notifications** | `flutter_local_notifications`, scheduled in the operating system |
| **Localization** | flutter_localizations + Flutter gen-l10n (ARB files, Russian template) |
| **Logging** | l + Custom ErrorUtil |

## Platforms

The current focus is Android and Windows. iOS, macOS and Linux are on the roadmap (Cross-platform); web support is planned.

## Initialization

The application is initialized through the `initialization` feature, which:
1. Loads dependencies
2. Configures services
3. Injects them through the DI container
4. Handles initialization errors

## Error Handling

Global error handling via `AppZone` and `ErrorUtil`. Errors are logged and shown to the user in case of critical failures.

## Application State

Feature state lives in the controllers. User settings (theme, language, task resets, notifications) are stored in the shared preferences; tasks, rewards and logs in the local database. `ApplicationSettingsScope` provides the application settings to the widget tree.
