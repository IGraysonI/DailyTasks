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
- Schema version 17 rebuilds the tables and gives every existing row a `syncId`.
- This applies to every user, also without signing in, so someone who signs in later already has data that can be synchronized.

## Consequences

- Deleted rows stay in the database. They can be erased once every device knows about the deletion; this is decided together with the exchange of changes.
- An older version of the application cannot write to an upgraded database.
- `updatedAt` is stored in seconds and comes from the clock of the device, so a wrong clock can make the wrong change win.
- The completion of daily and weekly tasks is still stored without its day. A device that was off at midnight could bring an old completion back; this changes before the first exchange.
