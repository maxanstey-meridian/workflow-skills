## Run scheduled work off-peak

**Default:** Schedule batch work outside working hours and user-facing deliveries (such as digests) before users' day starts, spread per-tenant or per-subject jobs by a stable hash across a window, and declare each job's time as a named constant in the users' local time zone with a comment stating why.

**When:** Any scheduled job, especially recurring per-tenant or per-subject jobs.

Bad: Inline `"0 2 * * *"` firing every tenant's sync at `02:00:00`, or a daily digest scheduled for `09:00`.
Good: `DigestTime = 06:30 Europe/London // before staff sign in`, and each tenant's off-peak sync at `02:00` plus `hash(tenantId) % 3600` seconds.
