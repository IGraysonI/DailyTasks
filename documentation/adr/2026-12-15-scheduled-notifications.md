# ADR: Scheduled Notifications

**Status:** Accepted
**Date:** 2026-12-15

## Context

The application notifies the user when a new day and a new week start. `DailyTasksResetService` and `WeeklyTasksResetService` use in-process `Timer`s, which fire only while the application runs; on Android the operating system stops the application in the background, so a timer-based notification would rarely be shown.

The current platforms are Android and Windows. `flutter_local_notifications` schedules notifications in the operating system with `zonedSchedule`, with two platform differences:

1. Android repeats a schedule itself (`matchDateTimeComponents`). Exact alarms need `SCHEDULE_EXACT_ALARM` or `USE_EXACT_ALARM`; Google Play allows `USE_EXACT_ALARM` only for alarm and calendar applications.
2. Windows ignores `matchDateTimeComponents`: a scheduled toast is shown once.

## Decision

Start of day and start of week notifications are scheduled in the operating system, not with in-process timers. They belong to the notification feature and do not depend on the reset services.

- `NotificationSettingsController` decides what is scheduled: each enabled notification is scheduled, each disabled one is cancelled. It synchronises the schedules on every application start and after every settings change. Scheduling does not depend on the permission.
- The controller passes plain values (hour, minute, weekday); `NotificationPlatformDatasource` converts them to `TZDateTime` in the local time zone and hides the platform differences.
- `ScheduledNotification` gives each scheduled notification a stable id and its channel.
- Android: one repeating schedule with `AndroidScheduleMode.inexactAllowWhileIdle`; the exception is a delayed start, see ADR `2026-12-17-task-reminders`. A delay of a few minutes is acceptable for these notifications; `USE_EXACT_ALARM` is removed from the manifest.
- Windows: the next 30 daily or 5 weekly occurrences are scheduled one by one, with ids that follow from the notification, the exact time and the texts. Every plugin call on Windows blocks the UI, so an occurrence whose id is already queued is left alone: an application start only adds the new days. New occurrences are added before outdated ones are cancelled. Android keeps ids that follow from the notification and the day, and schedules again on every start, because the system drops the alarms of a force-stopped application.
- Android: scheduling again does not cancel an id that is replaced, because cancelling also dismisses the shown notification. A completed or turned off cycle dismisses its reminder on purpose.
- Windows: the first start shows one notification directly. Until an application id has shown a toast, Windows accepts scheduled toasts of an application that is not MSIX-packaged and then drops them ("Element not found" in the PushNotification-Platform event log). Changing `appUserModelId` requires showing it again.
- A tap opens the application: Android starts it itself. On Windows the release build writes its path to `HKCU\Software\Classes\CLSID\{windowsGuid}\LocalServer32` on every start (`registerNotificationLaunch`), because the plugin registers only the GUID; the plugin keeps the tap until `getLaunchTarget` asks for it. A tap while the application runs also brings its window to the front.
- The time is 09:00 local time by default and configurable per notification (`NotificationTime` in `NotificationSettings`, stored as minutes since midnight). The weekday of the weekly notification is fixed: Monday, the start of the weekly cycle. On Monday both notifications are shown, on different channels.
- The local time zone comes from `flutter_timezone`; when it cannot be resolved, UTC is used and a warning is logged.

## Consequences

- Notifications arrive when the application is not running, and Android schedules survive a reboot through the plugin's boot receiver.
- On Windows the notifications stop if the application is not started for a month. Running in the tray (roadmap) removes this limit.
- Windows delivers scheduled toasts while the application is closed and not MSIX-packaged (verified with a release build on 2026-12-24).
- Windows drops a scheduled toast when the computer is off or asleep at its time and stays so for more than 5 minutes ([documented](https://learn.microsoft.com/en-us/windows/apps/develop/notifications/app-notifications/scheduled-toast); observed with the start of week notification on 2026-12-28). This is accepted: the times are configurable, and running in the tray would not wake the computer either.
- On Windows the closed application opens from a notification only after it was started once from its current folder. The registry entry stays when the application is deleted; a tap then does nothing.
- iOS, macOS and Linux schedule nothing until they are supported (roadmap: Cross-platform).
