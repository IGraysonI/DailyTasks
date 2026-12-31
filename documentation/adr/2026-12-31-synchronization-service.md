# ADR: Synchronization Service

**Status:** Accepted
**Date:** 2026-12-31

## Context

The application runs on Android and Windows, and every device has its own tasks, rewards and completions. The same user expects them to be the same everywhere.

The first user is the author alone, and the service must be free for that. Later the application is meant for everyone, with paid features. Signing in with an email address is enough.

Compared services (limits as of December 2026, they change):

- **Supabase:** hosted PostgreSQL with sign-in. The free plan has 500 MB and 50,000 active users a month, pauses a project after a week with little activity and makes no automatic backups. The Pro plan costs $25 a month, does not pause and keeps daily backups for 7 days.
- **Firebase:** its documentation marks some Windows support as beta, and there are reports of sign-in errors on Windows.
- **Cloudflare (D1 and Workers):** a larger free plan, but sign-in and access rules would have to be written and secured by us.
- **PocketBase:** a free program that needs an own server, which has to be paid, updated and backed up.

## Decision

- **Supabase**, on the free plan while the author is the only user.
- **Synchronization is optional.** Without signing in the application uses only the local database, nothing is sent anywhere, and no feature is missing except synchronization.
- **The local database stays the source of truth of the application,** also for signed-in users. Everything works offline; signing in adds an exchange of changes in the background.
- **Sign-in** with a one-time code sent by email.
- **Every row belongs to a user** from the first version on, and access rules in the database (row level security) keep users away from the rows of others.
- **Conflicts:** the later change of a record wins.
- **Only the synchronization code knows Supabase.** Task features, controllers and widgets do not depend on it.
- The region of the project is chosen deliberately when it is created, because it decides where the data of future users is stored.

## Consequences

- When the free project is paused, the application keeps working on each device; synchronization continues after the project is restored by hand.
- The email service of Supabase sends only to members of the project, at most two emails an hour. Other users need an own email service.
- Before the first paying user: the Pro plan, an own email service, a privacy policy, deletion of accounts, and a check of paid features on the server, because a check in the application can be bypassed.
- The owner of the project can technically read the data of all users. The privacy policy has to say so.
- PostgreSQL is offered by other providers too, so the data can move. Sign-in would be harder to move.
- The local database needs globally unique ids, deletions that are marked instead of erased, and completions stored with their day or week. These changes do not depend on the service and come first.
