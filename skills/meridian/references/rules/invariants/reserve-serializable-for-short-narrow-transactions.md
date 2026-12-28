## Reserve Serializable for short, narrow transactions

**Default:** Reserve `Serializable` for short, narrow transactions with no clean lock key (retrying `40001` with jittered backoff); for wide or high-concurrency multi-table write paths with a natural parent row or real domain identity, use `ReadCommitted` with explicit `SELECT ... FOR UPDATE` or `pg_advisory_xact_lock` instead.

**When:** Choosing transaction isolation for a demonstrated race in PostgreSQL alongside `invariants/fix-a-shown-race-with-the-smallest-mechanism.md`. PostgreSQL's `Serializable` (SSI) tracks reads at coarse page or table predicate granularity, so wide multi-table write transactions (especially scans or `DELETE`s on small tables or hot tail pages) trigger false-positive `40001` rw-antidependency storms even across unrelated entities and tenants.

Bad: Wrapping a 20-query multi-table submission write in `IsolationLevel.Serializable`, causing unrelated tenants to collide on `40001` predicate conflicts and exhaust retries.
Good: Running the multi-table write under `ReadCommitted` after locking the parent row (`SELECT ... FOR UPDATE`) or domain identity (`pg_advisory_xact_lock` on `(orgId, visitorIP)`), and reserving `Serializable` with jittered `40001` retries for a short, narrow cross-row invariant with no clean lock key.
