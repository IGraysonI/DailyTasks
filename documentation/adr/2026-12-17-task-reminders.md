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

One reminder per cycle (option 2):

- Daily cycle: every day at 20:00 while daily tasks are incomplete.
- Weekly cycle: Sunday at 18:00 while weekly tasks are incomplete.
- The text is static ("You have unfinished daily tasks"): a scheduled notification cannot count tasks.

Rescheduling rule, decided by `NotificationSettingsController`:

| Completion state of the cycle | Reminder |
|---|---|
| some tasks are incomplete | scheduled from the current cycle |
| all tasks are completed | scheduled from the next cycle |
| no tasks | cancelled |
| reminder turned off in the settings | cancelled |

A completed cycle moves the reminder to the next cycle instead of cancelling it, so the reminder fires on a day the application is not opened, and stays correct after a reset the task controllers did not see.

Responsibilities:

- `NotificationSettingsController.updateCycleProgress(TaskCycle, total:, completed:)` receives the completion state of a cycle, keeps the last state per cycle in memory and reschedules only when it changes. Until a cycle is reported, its tasks count as incomplete.
- `NotificationPlatformDatasource.scheduleDaily` and `scheduleWeekly` accept `notBefore`: the first occurrence is the first one after it.
- `ScheduledNotification` gains `dailyReminder` and `weeklyReminder`; `TaskCycle` names the cycle.
- `NotificationSettings` gains `enableDailyReminder` and `enableWeeklyReminder` (default on), with their own switches: start notifications and reminders serve different purposes.
- The task features do not know about notifications. `initialize_dependencies.dart` listens to `DailyTasksController` and `WeeklyTasksController` and reports the counts of every idle state to `NotificationSettingsController`.

## Consequences

- No change to the task tables or the task features.
- Reminders are as accurate as the last reported state: a task completed on another device or by a reset is reflected the next time the task list is loaded.
- The reminder times are fixed; the configurable notification time (roadmap) covers them.
- Opening the relevant screen on a notification tap stays a separate roadmap item.
