# ADR: Task Reminders

**Status:** Accepted
**Date:** 2026-12-17

## Context

`idea.md` lists reminders about tasks; the glossary defines a Reminder as a reminder about an incomplete task. Start of day and start of week notifications are scheduled in the operating system (ADR `2026-12-15-scheduled-notifications`); a notification scheduled ahead of time cannot inspect the tasks when it fires, and the application may not run at that moment.

Two scopes were considered:

1. A reminder time per task. Each task gets a time field: a migration of both task tables, and schedule management in the daily and weekly task features on every create, edit, completion and deletion. The task contexts would depend on the notification context.
2. One reminder per cycle about incomplete tasks, owned by the notification feature.

A further constraint: `DailyTasksResetService` and `WeeklyTasksResetService` reset tasks through their DataSources, so the task controllers are not informed of a reset while the application runs.

## Decision

One reminder per cycle (option 2), at up to 3 times (extended on 2026-12-28; one time by default):

- Daily cycle: every day, at 20:00 by default, while daily tasks are incomplete.
- Weekly cycle: on Sunday, at 18:00 by default, while weekly tasks are incomplete.
- The text is static ("You have unfinished daily tasks"): a scheduled notification cannot count tasks.

Rescheduling rule, decided by `NotificationSettingsController`:

| Completion state of the cycle | Reminder |
|---|---|
| some tasks are incomplete | scheduled from the current cycle |
| all tasks are completed | scheduled from the next cycle |
| no tasks | cancelled |
| reminder turned off in the settings | cancelled |

A completed cycle moves the reminder to the next cycle instead of cancelling it, so the reminder also fires on the following days when the application is not opened, and stays correct after a reset the task controllers did not see.

Responsibilities:

- `NotificationSettingsController.updateCycleProgress(TaskCycle, total:, completed:)` receives the completion state of a cycle, keeps the last state per cycle in memory and reschedules only when it changes. Until a cycle is reported, its tasks count as incomplete.
- `NotificationPlatformDatasource.scheduleDaily` and `scheduleWeekly` accept `notBefore`: the first occurrence is not earlier than it.
- The Android plugin ignores the date of a repeating schedule and starts it at the next matching time. A schedule with `notBefore` is therefore scheduled on Android as on Windows: the next 30 daily or 5 weekly occurrences one by one, renewed on every application start.
- `ScheduledNotification` has one value for each possible reminder time (`dailyReminder`, `dailyReminder2`, `dailyReminder3`, the same for weekly), so every time has stable ids and the datasource treats it like any other notification. `ScheduledNotification.remindersOf(cycle)` lists them; their number is the limit of times. The times are kept in ascending order and assigned in that order; values without a time are cancelled. `TaskCycle` names the cycle.
- `NotificationSettings` gains `enableDailyReminder` and `enableWeeklyReminder` (default on), with their own switches: start notifications and reminders serve different purposes.
- The task features do not know about notifications. `initialize_dependencies.dart` listens to `DailyTasksController` and `WeeklyTasksController` and reports the counts of every idle state to `NotificationSettingsController`.
- Initialization loads the tasks of both cycles, because a screen loads its tasks only when its tab is opened. It first waits for the resets that are due, so completed tasks of the previous cycle are not reported. Progress reported before the notification settings are loaded is only remembered; loading them schedules the reminders.

## Consequences

- No change to the task tables or the task features.
- Reminders are as accurate as the last reported state: a task completed on another device or by a reset is reflected the next time the task list is loaded.
- The reminder times are configurable; all times of the weekly reminder are on Sunday. The weekday of the weekly reminder is fixed, because Sunday ends the weekly cycle.
- After a completed cycle the reminders stop on Android, as on Windows, when the application is not started for 30 days (daily) or 5 weeks (weekly). With incomplete tasks Android repeats them without a limit.
- A tap on a reminder opens the home screen on the tab of its cycle.
- Reminders that are not dismissed stay next to each other in the notification shade; completing the cycle dismisses all of them on Android.
