# Changelog

DailyTasks changelog. It follows a format inspired by [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Types of changes: Added, Fixed, Changed, Removed and Security.

Version format: `MAJOR.MINOR.PATCH` (semantic versioning, see `documentation/workflow.md`).

## [Unreleased]
### Changed
- Tasks, rewards and categories are ready for synchronization (ADR `2026-12-31-synchronization-groundwork`, schema version 17): every record has a `syncId`, a deleted record is only marked (`SyncedDao`), and every change sets `updatedAt`, which editing a daily or weekly task or a reward did not do.
- The completion of a daily or weekly task is stored with its day or week (`completedOn` instead of `isCompleted`, schema version 18) and counts only in it. The reset at midnight and on Monday no longer changes data; `NewDayService` replaces `DailyTasksResetService` and `WeeklyTasksResetService` and reloads the lists when a new day begins.

### Removed
- The settings that turned the automatic reset of daily and weekly tasks off. A task that never resets is a custom task.

## [0.1.0] - 2026-12-30
### Added
- The reward dialogs show the total weight of the tasks of their cycle under the goal and say when the goal is above it; such a goal can still be saved (`RewardForm.totalWeight`).
- Windows: a tap on a notification opens the closed application on the tab of its tasks (`registerNotificationLaunch`, release builds only), and brings the window of a running one to the front.
- Times and reminders of custom tasks (ADR `2026-12-29-custom-task-reminders`): a task can have a day and time, is sorted by it and turns red when it has passed. A notification comes at that time, and on the end date of a category; a tap opens the custom tab. Setting `enableCustomTaskReminders`. Schema version 16 adds `CustomTasks.dueAt` and keeps all data.
- Custom tasks (ADR `2026-12-28-custom-tasks`): a third home tab with one-off tasks and categories (`custom_tasks`, tables `CustomTasks` and `CustomTaskCategories`). Landscape shows a grid of categories with their tasks, portrait a strip of categories that filters a grouped list. A category can be created together with a task, and can have an end date; from that day on it asks to be completed, moved to another date or deleted, with or without its tasks.
- Package tests for `database`: an upgrade from schema version 14 keeps every row.
- Several reminders per cycle: up to 3 times for the daily and for the weekly reminder, added, changed and removed as chips in the settings (`ReminderTimesTile`, `NotificationSettingsController.updateReminderTimes`). `NotificationSettings.dailyReminderTimes` and `weeklyReminderTimes` replace the single times; a time stored by an earlier version is carried over. Every further time has its own `ScheduledNotification` (`dailyReminder2`, `dailyReminder3`, `weeklyReminder2`, `weeklyReminder3`).
- Arknights-style dialogs: `ArkDialog` (header, scrolling content, actions) and `ArkSegmentedField` for the task weight, used by the task, reward, confirmation and notification permission dialogs. Field names stay visible while a value is entered.
- Bundled font Oswald (SIL Open Font License) for headings, tabs, buttons, stamps and numbers (`arkFontFamily`); descriptions and entered text use the system font. Its license is on the license page, which the settings now open in every build ("Licenses" in the group "About").
- ADR `2026-12-24-arknights-theme` and a "Create config.dart" section in `HOWTO.md`.
- Language selector entries: "Device language" (`ApplicationSettingsController.followDeviceLanguage`, `ApplicationSettingsRepository.removeLocale`) and every supported language named in itself (ARB key `languageName`) instead of its code. A stored language without a translation shows as the device language.
- Configurable times of the start of day, start of week and reminder notifications: a tap on a notification row in the settings opens a time picker. `NotificationTime` and the fields `dayStartTime`, `weekStartTime`, `dailyReminderTimes` and `weeklyReminderTimes` of `NotificationSettings`, stored as minutes since midnight; a missing or invalid value falls back to the default (09:00, 09:00, 20:00, 18:00).
- A tap on a scheduled notification opens the home screen on the tab of its cycle (daily or weekly), also when the tap launched the application: `NotificationPlatformDatasource.taps` and `getLaunchNotification`, `NotificationSettingsController.listenToTaps` with the one-shot state field `openCycle`, and the `tab` router argument (`HomeTab`) that `HomeScreen` follows and writes back on manual tab changes.
- Reminders about incomplete tasks (ADR `2026-12-17-task-reminders`): daily at 20:00 and weekly on Sunday at 18:00, with their own settings switches (`enableDailyReminder`, `enableWeeklyReminder`). `NotificationSettingsController.updateCycleProgress` receives the completion state of each cycle from the task controllers (wired in initialization) and moves the reminder to the next cycle when all tasks are completed, or cancels it when the cycle has no tasks.
- `notBefore` for `scheduleDaily` and `scheduleWeekly`: the first occurrence is not earlier than it.
- `TaskCycle` and `ReminderStart` enums.
- Start of day (daily, 09:00) and start of week (Monday, 09:00) notifications, scheduled in the operating system by `NotificationSettingsController` according to the notification settings (ADR `2026-12-15-scheduled-notifications`). Android repeats the schedule itself with inexact scheduling; Windows schedules the next 30 daily and 5 weekly occurrences and renews them on every start.
- `ScheduledNotification` enum with stable ids for scheduled notifications.
- `flutter_timezone` and `timezone` dependencies; the local time zone is set during initialization (UTC with a logged warning when it cannot be resolved).
- `NotificationChannel` enum with daily tasks, weekly tasks and general channels; Android channels are registered during initialization.
- Convention: enums live in the `enum/` folder of the owning feature.
- ADR `2026-12-09-testing-strategy`: testing strategy (`mocktail` for Control and Repository, in-memory Drift for DataSource and DAO); `conventions.md` and `workflow.md` updated accordingly.
- Testing rules in `workflow.md`: a feature is complete only with Control and DataSource tests; bug fixes start with a reproducing test; behaviour changes update tests in the same commit; delegating Repositories are not tested.
- `SqlDatabase.forTesting` and `SqlDatabaseSource.forTesting` constructors for in-memory test databases.
- Unit tests for `DailyTasksState` and `WeeklyTasksState` weights and reward statuses and for the daily and weekly task and reward controllers (`mocktail`-mocked repositories).
- Unit tests for `ApplicationSettingsController` and `ApplicationSettingsDatasource`.
- `DailyTasksResetService` and `WeeklyTasksResetService` accept a `now` function (defaults to `DateTime.now`) and are covered by unit tests.
- Unit tests for `NotificationSettingsController` and `NotificationSettingsDatasource`.
- Unit tests for `LogsController`, `LogsDatasource` (in-memory database) and `LogsCollector`.
- Integration test `app/integration_test/daily_rewards_flow_test.dart`: adding a reward and a task and completing the task moves the reward from unreachable to active to completed.
- `runDailyTasks` in `main.dart` and `$initializeApp` accept `openDatabase` (defaults to `SqlDatabase.defaults`), so integration tests run the app over an in-memory database.
- DataSource tests over an in-memory database for daily and weekly tasks and rewards.
- CI workflow (`.github/workflows/ci.yml`): code generation, `flutter analyze` and tests on pushes to main and on pull requests.

### Changed
- The database viewer of the developer screen follows the light and dark theme of the application (`DatabaseViewer`) instead of always using the light default colors of Flutter.
- Daily and weekly tasks can have a weight from 1 to 5 instead of 1 to 3 (`TaskForm.weights`). The documentation no longer describes a weight limit per day or week, which was never built.
- Failed changes of tasks and rewards show a message in the language of the user instead of an English text: the state holds a `ChangeKind` (`load`, `save`, `delete`) and `StateListenerUtil.defaultStateListener` translates it. The exception is only in the log, now with the name of the action.
- The custom, daily and weekly task and reward controllers extend `ReloadingController` (`common/controller`), whose `change` runs a change, loads the data again and reports errors. A missing task or reward is reported like any other failure, and "delete all" reloads the list from the database.
- `Container` and `AnimatedContainer` are replaced by the specific widgets (`SizedBox`, `Padding`, `ColoredBox`, `DecoratedBox`, ...) without a visible change; the rule is in `conventions.md`, and the lints `use_colored_box` and `use_decorated_box` are enabled.
- The home tabs have shorter Russian names, and tabs hide their icons on narrow screens, so three of them fit on a phone.
- The daily and weekly dialogs share `TaskForm` and `RewardForm` (`common/widget`), which validate and return the values; saving stays in the feature. The snack bar "Please fill in all fields" is removed: every field shows its own error. A title of spaces only is rejected.
- `copyWith` of the task and reward models takes `description` as a function, so a cleared description is stored as `null` instead of an empty text.
- `domain_structure.md` is rewritten from the code: it described repositories, models and folders that did not exist. `vision.md` describes the notification context, the UI layer, the platform focus and where settings are stored.
- The integration test uses its own notification app id on Windows (`runDailyTasks(windowsAppId: ...)`) and removes its notifications, so it no longer replaces the schedule of the installed application.
- Scheduled notifications use the language of the application: `NotificationsScope` reports `Localizations.localeOf` to `NotificationSettingsController.updateLocale` before the stored settings are loaded and on every language change, which schedules the notifications again with the new texts. Russian is used until a language is reported. A device language change while the application is closed reaches the scheduled notifications at the next start.
- The application follows the device language until the user chooses one: the default settings store no locale (was `en_US`), and languages without a translation fall back to Russian. Installs that already stored `en_US` keep English until another language is chosen.
- UI strings of the task and reward screens and dialogs, the home tabs, the settings screen, the notification permission dialog and the application title come from the ARB files in Russian and English; the daily task heading formats the date for the language. `ArkRewardCard` takes `completedLabel`, `unreachableLabel` and `weightUnitLabel`. The integration test finds widgets by the translations of the language in use. The "Locale test" row of the settings screen and its `yes` key are removed; the error screen shown when initialization fails stays in English, because it runs without translations.
- Localization uses Flutter gen-l10n instead of `sheety_localization` (ADR `2026-12-22-localization-gen-l10n`): ARB files in `packages/localization/lib/src/l10n` with Russian as the template and fallback language, the generated class `Localization` (was `Sheet1Localization`), and a CI step that fails when the generated files are out of date or a translation is missing. The application title is "Daily Tasks" (was "NovaForge Starter").
- The application starts when the notification plugin cannot be set up: initialization logs the error, `NotificationPlatformDatasource.isAvailable` (passed on by `NotificationRepository`) stays `false`, no platform operation is attempted, and `NotificationSettingsController` neither asks for the permission nor schedules. Before, any notification error stopped the start with an error screen.
- Android build on Java 25 (the JDK of Android Studio): Gradle 9.5.0 (was 8.13), Android Gradle plugin 9.3.1 (was 8.11.1), Kotlin 2.4.20 (was 2.2.10), as in the Flutter templates; `kotlinOptions` replaced by `kotlin.compilerOptions`, the `kotlin-android` plugin is no longer applied by the app module. `shared_preferences_android` 2.4.28 and `url_launcher_android` 6.3.35, which no longer apply the Kotlin Gradle plugin themselves.
- Application identity: Android `applicationId` and `namespace` `com.grayson.dailytasks` (was `com.example.daily_tasks`), Windows notification app id `com.grayson.dailytasks` (was `Com.DailyTasks.App`), and "Daily Tasks" as the Android label, the Windows window title and product name. An installed Android build with the old id stays a separate application; Windows notification preferences are reset.
- Android release builds are signed with the key from `app/android/key.properties` when it exists, otherwise with the debug key; see "Build release versions" in `HOWTO.md`.
- `DailyTasksResetService` and `WeeklyTasksResetService` use the task repositories instead of the DataSources; the repositories gain `getLastResetDate` and `setLastResetDate`. Convention: no class outside the data layer uses a DataSource.
- The initialization step "Connect task progress to reminders" is renamed "Connect task lists to resets and reminders".
- Notification plugin setup (initialization, Android channels) moved from `initialize_dependencies.dart` into `NotificationPlatformDatasourceImpl.initialize`; the two notification initialization steps are merged into "Prepare notifications", and `Dependencies.flutterLocalNotificationsPlugin` is removed.
- The test notification uses the fixed id 0 instead of a random one, so it cannot replace a scheduled notification.
- Showing notifications moved from `NotificationsScope` to `NotificationSettingsController.showNotification`, which accepts a `NotificationChannel` (defaults to `general`); the scope no longer exposes the notification plugin.
- Removed `NotificationsScope.requestNotificationPermissions`; the permission dialog now calls `NotificationSettingsController.requestNotificationPermissions`.
- `Routes` enum moved to `common/router/enum/routes.dart`.
- Reward status (completed / unreachable / active) moved from the reward panels to `DailyTasksState.rewardStatus` and `WeeklyTasksState.rewardStatus`, returning the domain `RewardStatus` enum; the panels map it to `ArkRewardStatus`.
- Unused `VACUUM` stubs removed from initialization.
- `scripts/test.bash` runs `flutter test` inside each package, so the sqlite3 native asset is built for database tests; reports go to `reports/tests_<package>.json`.
- Log collection moved to the `developer` feature: `LogsCollector` persists the `l` stream in 1-second batches and starts right after the database connection; `LogsDialog` reads and deletes logs through `LogsController`.
- Migrated to Flutter 3.50.1: replaced deprecated `package:flutter/material.dart` with `package:material_ui/material_ui.dart` in `app`, `ui` and `analytics`; localization delegates now come from `material_ui` and `cupertino_ui`; generated localization code is excluded from analysis.
- Notification feature follows the layered chain (see `documentation/refactoring/notification_layers.md`): `NotificationSettingsController` depends on the new `NotificationRepository` instead of `FlutterLocalNotificationsPlugin` and the DataSource; the plugin is wrapped by `NotificationPlatformDatasource`; the permission rule moved from `NotificationSettingsDatasource.shouldRequestNotificationPermissions` (removed) to the controller without behaviour changes.
- `NotificationSettings` holds only stored values; the permission status (`isPermissionGranted`) and the dialog signal (`shouldRequestPermission`) moved to `NotificationSettingsState`.
- Turning daily or weekly notifications on checks the permission again and shows the permission dialog when it is not granted.
- On Windows the notification permission counts as granted: the platform has no permission API, so the first-launch dialog is no longer shown there.
- The notification permission status is read again when the application returns to the foreground (`NotificationSettingsController.refreshPermissionStatus`), so a change made in the system settings is reflected.
- All controllers run operations sequentially (`SequentialControllerHandler`) instead of dropping those that arrive while another is running.
- `ApplicationSettingsController.updateApplicationSettings` takes only the changed values and merges them into the current settings when the operation runs, as `NotificationSettingsController.updateNotificationSettings` does.
- `conventions.md`: controllers use `SequentialControllerHandler`, and update methods take only the changed values.
- `NotificationSettingsController.updateNotificationSettings` takes only the changed values (`enableDailyTasksNotifications`, `enableWeeklyTasksNotifications`) and merges them into the current settings when the operation runs, so quick consecutive updates do not overwrite each other.
- Notification test tools (test notification, permission status, permission dialog) moved from the settings screen to the developer screen; the permission status is shown on every platform there.

### Fixed
- A failed load of the daily or weekly tasks no longer counts as "no tasks", which cancelled their reminders.
- A new version of the database schema deleted all tasks, rewards and logs. Upgrades from version 14 on now have migration steps and keep the data.
- An application start on Windows replaced every scheduled notification. The id of an occurrence now tells its time and texts (`windowsOccurrenceId`), and unchanged ones stay in the queue.
- Completing or uncompleting the last task lagged on Windows: moving a reminder replaced its whole schedule. Occurrence ids now follow from the day, and only the days that differ are changed.
- Opening the application dismissed every notification in the Android notification shade. Now only the reminder of a completed or turned off cycle is dismissed.
- The Android status bar showed a grey square instead of the application icon: the new icon `ic_notification` is a transparent silhouette, as Android requires.
- White flash on Android when leaving the settings in the dark theme: router pages are built with `material_ui` (`buildRouterPage`), so transitions use the theme of the application.
- `ArkTabBar` marks the new tab as soon as a swipe passes the middle, not after the swipe has settled.
- Descriptions in the settings are no longer cut off on narrow screens.
- The home tabs are named "Daily" and "Weekly" instead of "Missions".
- Rescheduling notifications froze the UI on Windows, where the plugin works synchronously: only queued notifications are cancelled now, and the UI runs between the calls.
- Windows never showed scheduled notifications under the application id `com.grayson.dailytasks`: Windows drops scheduled toasts of an application that is not MSIX-packaged until it has shown one directly. The first start on Windows now shows one notification (`NotificationPlatformDatasource.requiresFirstNotification`, stored as `NotificationSettings.isFirstNotificationShown`).
- Android release builds failed to start ("Prepare notifications": `invalid_icon`): resource shrinking removed the notification icon `app_icon`, which only Dart references by name. `res/raw/keep.xml` keeps it.
- Task lists stayed those of the previous cycle when the application was open or in the background at midnight: the reset services changed the tasks without the task controllers. `DailyTasksResetService.resets` and `WeeklyTasksResetService.resets` report every reset, and initialization loads the list again. A reset that a sleeping device delayed happens when the application returns to the foreground (`resume`).
- After an application start the weekly reminder ignored completed weekly tasks, and a week without tasks, until the weekly tab was opened: only the open tab loaded its tasks. Initialization now loads the daily and weekly tasks itself, after waiting for the daily and weekly resets (`ApplicationSettingsController.fetchServiceStatuses` returns a `Future`). Progress reported before the notification settings are loaded is only remembered.
- Tasks could be read at startup before the reset of a new day or week had finished.
- On Android the reminder of a completed cycle was still shown in that cycle: the plugin ignores the date of a repeating schedule. A schedule with `notBefore` is now scheduled as single occurrences (30 daily or 5 weekly), as on Windows.
- The notification permission dialog reopened after "Request Permission", after "Not Now" and on every settings change: `shouldRequestPermission` is now set only by the state that decided to ask.
- `NotificationSettingsState.copyWith` called itself recursively.
- An operation requested while another one of the same controller was running was silently dropped: a notification shown or a settings change made during another notification operation, a task completed or a reward deleted right after another, deleting logs while they load.
- `ApplicationSettings` and `NotificationSettings` failed a debug assertion when described (`toString`, test failure messages): `FlagProperty` was created without `ifTrue`/`ifFalse`.
- The same recursion in `copyWith` of `DailyTasksState`, `WeeklyTasksState`, `DailyTaskRewardsState`, `WeeklyTaskRewardsState` and `ApplicationSettingsState`; covered by state tests.
- Dialogs opened through `Octopus.showDialog` (adding and editing tasks and rewards, the notification permission request) and `OctopusTools` in debug builds failed with "No MaterialLocalizations found" since the `material_ui` migration: octopus still uses `package:flutter/material`. `Application` registers `flutter_localizations`' `GlobalMaterialLocalizations.delegate` next to the `material_ui` one until octopus migrates.
- The notification permission is requested on the first launch: the first launch flag was never stored on a fresh install, so it read as `null` and the request only happened after the user changed a notification setting. A missing flag now counts as the first launch.
- Notification settings are loaded at startup: `checkNotificationPermissions` put the stored settings only into the permission decision, so the settings screen showed the defaults after every restart. Stored values now replace the defaults in the controller state, including the cleared first launch flag.
- Weekly tasks were reset on almost every day the app was opened and not at the start of the next week: `WeeklyTasksResetService` compared year, month and weekday instead of the week start. It now resets when the Monday of the last reset differs from the current one.
- `WeeklyTasksResetService` timer fired immediately when started on a Monday. Both reset timers now target the next Monday/midnight and reschedule after each run instead of repeating every 7 days / 24 hours, so they no longer drift across daylight saving changes.
- `DaoRegister.getDao` returned the first registered DAO of a type while lookups by row and companion type returned the last; a DAO registered again now replaces the previous one in all lookups.
- Task and reward controllers no longer clear `error` right after reporting it: the `done` callbacks that reset the state to idle without an error are removed.
- `NotificationsScope` no longer disposes the application-wide `NotificationSettingsController`.
- `NotificationsScope.settingsOf` with `listen: true` now rebuilds dependents when notification settings change.
- Logs written during initialization after the database connection are now persisted.
- `NoDataWidget` sizes its picture from the available space instead of the screen size, so it no longer overflows on desktop, in landscape or inside dialogs.

### Removed
- Unused `DateTimeExtension.dateOnly`; the daily task heading formats the date with the translations.
- `sheety_localization` dependency and the `Locales` class it generated.
- Unused `forceResetTasks` of both reset services; a manual reset goes through the task controllers.
- `LogBuffer`: it had no readers.
- `USE_EXACT_ALARM` permission from the Android manifest: scheduled notifications use inexact scheduling.
- Outdated generated tests in `packages/database`, `packages/client`, `packages/localization` and `packages/ui`.

# Example use
## [Unreleased]

### Added
- v1.1 Brazilian Portuguese translation.
- v1.1 German Translation
- v1.1 Spanish translation.
- v1.1 Italian translation.
- v1.1 Polish translation.
- v1.1 Ukrainian translation.

### Changed
- Use frontmatter title & description in each language version template
- Replace broken OpenGraph image with an appropriately-sized Keep a Changelog 
  image that will render properly (although in English for all languages)
- Fix OpenGraph title & description for all languages so the title and 
description when links are shared are language-appropriate

### Removed
- Trademark sign previously shown after the project description in version 
0.3.0

## [1.1.1] - 2023-03-05

### Added
- Arabic translation (#444).
- v1.1 French translation.
- v1.1 Dutch translation (#371).
- v1.1 Russian translation (#410).
- v1.1 Japanese translation (#363).
- v1.1 Norwegian Bokmål translation (#383).
- v1.1 "Inconsistent Changes" Turkish translation (#347).
- Default to most recent versions available for each languages.
- Display count of available translations (26 to date!).
- Centralize all links into `/data/links.json` so they can be updated easily.

### Fixed
- Improve French translation (#377).
- Improve id-ID translation (#416).
- Improve Persian translation (#457).
- Improve Russian translation (#408).
- Improve Swedish title (#419).
- Improve zh-CN translation (#359).
- Improve French translation (#357).
- Improve zh-TW translation (#360, #355).
- Improve Spanish (es-ES) transltion (#362).
- Foldout menu in Dutch translation (#371).
- Missing periods at the end of each change (#451).
- Fix missing logo in 1.1 pages.
- Display notice when translation isn't for most recent version.
- Various broken links, page versions, and indentations.

### Changed
- Upgrade dependencies: Ruby 3.2.1, Middleman, etc.

### Removed
- Unused normalize.css file.
- Identical links assigned in each translation file.
- Duplicate index file for the english version.