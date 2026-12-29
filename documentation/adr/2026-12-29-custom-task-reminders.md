# ADR: Times and Reminders of Custom Tasks

**Status:** Accepted
**Date:** 2026-12-29

## Context

A custom task is done once, often at a certain time, and a category can have an end date (ADR `2026-12-28-custom-tasks`). The user wants a notification at both. Daily and weekly reminders (ADR `2026-12-17-task-reminders`) have a fixed number of notifications with static texts; reminders about custom tasks have any number and the texts of the user.

## Decision

- **Time of a task:** optional, a day and a time together (`CustomTasks.dueAt`, schema version 16). It is a wall clock time stored as UTC, so 15:00 stays 15:00 in every time zone. Unfinished tasks with a time come first, the closest on top; a passed time is red.
- **Notifications:** one at the time of a task, one on the end date of a category at the time of the start of day notification. Completed tasks, completed categories and their tasks have none. One setting turns all of them off.
- **Responsibilities:** `connectReminders` (initialization) turns the loaded custom tasks into `TaskReminder`s; `NotificationSettingsController.updateTaskReminders` adds the texts and the start of day time; `NotificationPlatformDatasource.scheduleTaskNotifications` replaces the queue. The custom tasks do not know about notifications. A failed load is not reported, because it would cancel the reminders.
- **Ids** follow from the time and the texts, in a range after every `ScheduledNotification`, so unchanged notifications are recognised and skipped, also after a start.
- Only the 50 closest notifications are queued; the others follow on later starts and changes.
- **A tap** opens a `NotificationTarget`: daily, weekly or custom tasks.
- **Quiet hours are not built:** the user sets the time of every notification, so they would only silence something set on purpose. The systems have their own "Do not disturb".

## Consequences

- Android uses inexact scheduling, so a reminder may be late when the device was idle. Exact times need the permission `SCHEDULE_EXACT_ALARM`; it is added only if the delay is a problem.
- Windows drops a notification when the PC is asleep or off for more than 5 minutes past its time; the task is still shown in red.
- Two tasks with the same title, description and time share one notification.
