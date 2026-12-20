## Show the interleaving before adding coordination

**Law:** Never add a lock, queue, or coordination mechanism because a failure feels possible; demonstrate a concrete read/write interleaving that breaks the stated invariant for race prevention, or the concrete crash-loss or replay scenario for durability.

**When:** Before adding any concurrency, locking, outbox, or durable messaging mechanism, including library ones.

Bad: Putting a distributed lock around "update profile" because two requests might overlap, or adding a queue "for reliability" without naming what a crash loses.
Good: Writing out the two-request sequence, seeing last-writer-wins is harmless, and adding no lock; or showing that a crash between commit and webhook call loses the notification, justifying an outbox.
