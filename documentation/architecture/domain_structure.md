# Domain Structure — DailyTasks

The application is divided into bounded contexts, one feature folder each in `app/lib/src/feature`. This document describes their responsibilities and dependencies. Method lists are not repeated here: the repository interfaces in the code are the reference.

## Layout of a Context

```
{feature_name}/
├── controller/   # StateController and its state
├── data/         # Repository and DataSource, interface and implementation in one file
├── enum/         # Enums owned by the feature
├── model/        # Models owned by the feature
├── service/      # Work without a screen: timers, log collection
└── widget/       # Screens, dialogs, panels and the InheritedWidget scope
```

A context has only the folders it needs. Models of stored tasks, rewards and logs live in `packages/database`, next to their tables and DAOs.

## Bounded Contexts

### Daily Tasks, Weekly Tasks

**Paths:** `daily_tasks`, `weekly_tasks`

Two separate contexts with the same structure and different cycles: a day, and a week starting on Monday.

- Create, edit, delete and complete tasks (`DailyTasksController`, `WeeklyTasksController`).
- Reset completion at the start of a new cycle (`DailyTasksResetService`, `WeeklyTasksResetService`). The services check on start, when the application resumes and with a timer, and report a reset through their `resets` stream.
- Calculate the total and completed weight and the status of a reward from them (`rewardStatus` of the state).

**Models:** `DailyTaskModel`, `WeeklyTaskModel` — id, title, description, weight, isCompleted, createdAt, updatedAt.

### Daily Task Rewards, Weekly Task Rewards

**Paths:** `daily_task_rewards`, `weekly_task_rewards`

- Create, edit and delete rewards, each with the weight of completed tasks it requires.
- Show the progress and the status of every reward: active, completed or unreachable (`RewardStatus`). The status is not stored; it follows from the tasks of the same cycle.

**Models:** `DailyTaskRewardModel`, `WeeklyTaskRewardModel` — id, title, description, goalWeight, createdAt, updatedAt.

### Custom Tasks

**Path:** `custom_tasks`

- Create, edit, complete and delete one-off tasks. They have no cycle, weight or rewards.
- Group tasks in categories, which can have an end date (`EndDateStatus`). From that day on the user is asked to complete the category, change the date or delete it.

Tasks and categories are one context with one `CustomTasksController`: they are created, moved and deleted together. Decision: ADR `2026-12-28-custom-tasks`.

**Models:** `CustomTaskModel` — id, title, description, isCompleted, categoryId, createdAt, updatedAt; `CustomTaskCategoryModel` — id, title, endDate, isCompleted, createdAt, updatedAt.

### Notification

**Path:** `notification`

- Schedule the start of day, start of week and reminder notifications in the operating system, with the times from the notification settings and in the language of the application.
- Move or cancel a reminder according to the completion state of its cycle.
- Check and request the notification permission, and open the tab of a tapped notification.

The context does not know tasks: initialization reports the completion state of each cycle to `NotificationSettingsController.updateCycleProgress`. Platform differences between Android and Windows stay in `NotificationPlatformDatasource`. Decisions: ADR `2026-12-15-scheduled-notifications`, ADR `2026-12-17-task-reminders`.

**Models:** `NotificationSettings`, `NotificationTime`.

### Settings

**Path:** `settings`

- Theme mode, language and the automatic reset of tasks.
- The settings screen, which also shows the notification settings.

`ApplicationSettingsScope` provides the settings to the widget tree. Without a chosen language the application follows the device language.

**Models:** `ApplicationSettings`, `ApplicationTheme` (theme mode and the color schemes, see UI Layer).

### Developer

**Path:** `developer`

- Collect logs into the database (`LogsCollector`) and show them.
- Database inspection, application metadata, test notification.

The screen is in English only; its button is shown only in debug builds.

### Home and Initialization

`home` and `initialization` are not domains. `home` composes the tabs of the task contexts. `initialization` creates every dependency and is the only place where contexts are connected to each other.

## Dependencies Between Contexts

| Context | Depends on | For |
|---|---|---|
| Daily Task Rewards | Daily Tasks | weights and reward status, through `DailyTasksScope` |
| Weekly Task Rewards | Weekly Tasks | weights and reward status, through `WeeklyTasksScope` |
| Settings | Daily Tasks, Weekly Tasks | turning the reset services on and off |
| Settings | Notification | the notification rows of the settings screen |
| Developer | Notification | the test notification and the permission status |

Rules:

1. Dependencies have one direction: tasks know neither rewards nor notifications nor settings.
2. A context reads another one through its controller, scope or service, never through its DataSource or DAO.
3. When a context has to react to another one without depending on it, initialization connects them: resets reload the tasks, and task progress moves the reminders.
4. Circular dependencies are forbidden.

## UI Layer

Widgets of a feature hold its texts, controllers and navigation. Their appearance comes from `packages/ui`, which knows neither the features nor the translations: texts, statuses and callbacks are parameters.

- **Ark widgets** (`packages/ui/lib/src/widget/ark`): `ArkMissionsLayout`, `ArkPanel`, `ArkTaskCard`, `ArkRewardCard`, `ArkToolbar`, `ArkActionButton`, `ArkNavBlock`, `ArkTabBar`, `ArkEmptyState`, `ArkDialog`, `ArkConfirmDialog`, `ArkSegmentedField`.
- **Missions page:** the daily and the weekly tab use `ArkMissionsLayout`. In landscape the rewards panel is on the left and the tasks are on the right; in portrait the rewards are a horizontal strip above the tasks. The available space decides, not the platform.
- **Forms:** `TaskForm` and `RewardForm` in `common/widget` are shared by the daily and weekly dialogs. They validate and return values and know no controller; each feature saves the values with its own.
- **Theme:** `ApplicationTheme.buildThemeData` in the settings context builds the light and dark `ThemeData`. Widgets take colors from `Theme.of(context).colorScheme` and do not define their own palette. Exceptions: shadows, and the log levels on the developer screen.
- **Domain to UI mapping:** a feature maps its status to the one of the widget, for example `RewardStatus` to `ArkRewardStatus` in `common/extensions/reward_status_extension.dart`.

The decision is recorded in ADR `2026-12-24-arknights-theme`.

## Shared Packages

- **database** (`packages/database`): Drift database `SqlDatabase`, tables, DAOs and the models of stored data. Features reach the DAOs through `SqlDatabaseSource`.
- **ui** (`packages/ui`): Ark widgets, basic widgets, assets and `Config` (see `HOWTO.md`).
- **localization** (`packages/localization`): ARB files and the generated class `Localization`. Decision: ADR `2026-12-22-localization-gen-l10n`.
- **analytics**, **client** (`packages/analytics`, `packages/client`): from the project template; the application does not use them.

## Adding a Context

1. Create `app/lib/src/feature/{context_name}` with the folders above.
2. Define the repository interface; the controller depends only on it.
3. Create the dependencies in `initialize_dependencies.dart` and connect the context to others there.
4. Describe the context and its dependencies in this document.
5. Move code to `packages/` only when it is a stable, application-wide contract.
