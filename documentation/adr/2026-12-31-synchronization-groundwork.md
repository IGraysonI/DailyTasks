# ADR: Local Data Ready for Synchronization

**Status:** Accepted
**Date:** 2026-12-31

## Context

Synchronization (ADR `2026-12-31-synchronization-service`) has to recognise the same record on two devices, learn about deletions and tell which change is later. The local database could do none of that: every device numbers its rows from 1, a deleted row was gone, and editing a daily or weekly task or a reward did not change `updatedAt`.

## Decision

- Tasks, rewards and categories extend `SyncedSchema`. Its `syncId` (UUID version 4) is the id of the record on every device. The numeric `id` stays the id inside the application, so models, controllers and widgets do not change. Logs are not synchronized.
- Their DAOs extend `SyncedDao`:
  - a deletion sets `isDeleted`, and marked rows are never returned;
  - every change sets `updatedAt`, so no controller has to;
  - replacing a whole row and erasing a row are refused, because they would lose the `syncId` or the deletion.
- The completion of a daily or weekly task is stored with its cycle: `completedOn` holds the day, or the Monday of the week, as midnight UTC. A task counts as completed only if that is the current day or week, which the controller decides. A new day therefore changes no data, and a device that was off at midnight cannot bring an old completion back.
- `NewDayService` replaces the two reset services. It only reports that a new day began, and the lists are loaded again.
- The settings that turned the resets off are removed: two devices with different settings would show different results, and a task that never resets is a custom task.
- Schema version 17 gives every existing row a `syncId`. Version 18 replaces `isCompleted` of daily and weekly tasks with `completedOn`, taken from the last change of a completed task.
- This applies to every user, also without signing in, so someone who signs in later already has data that can be synchronized.

## Consequences

- Deleted rows stay in the database. They can be erased once every device knows about the deletion; this is decided together with the exchange of changes.
- An older version of the application cannot write to an upgraded database.
- `updatedAt` is stored in seconds and comes from the clock of the device, so a wrong clock can make the wrong change win.
- Only the last completed day or week of a task is stored; there is no history of completions.
- A record is synchronized as a whole: when a task is completed on one device and edited later on another one while both are offline, the edit wins and the completion is lost.
