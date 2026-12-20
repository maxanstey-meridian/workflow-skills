## Coordinate concurrency tests without sleeps

**Default:** Drive concurrency-test actors in a fixed order with barriers, hooks, or controlled transactions (never timing sleeps) against the real arbitrating boundary (DB, queue, or workflow engine), and assert durable outcomes for winners, losers, retries, and conflicts rather than mock calls.

**When:** Any interleaving or race test proving an invariant.

Bad: Two tasks started with `Task.Delay(50)` between them, or asserting `lock.Received(1).Acquire()`.
Good: Holding the first transaction at a barrier against the real DB until the second has read, then asserting one persisted row and `Conflict` for the loser (plus retry outcomes where applicable).
