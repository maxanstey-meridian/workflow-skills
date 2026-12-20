## Use a durable queue for delivery, buffering, or ordering

**Default:** Use an established durable queue when work needs durable delivery guarantees, load buffering, or partitioned serial ownership across process boundaries — not as a substitute for database concurrency control — and let independent jobs run concurrently.

**When:** Backend code considering a queue or durable messaging. A queue provides durable handoff, buffering, or per-key ordering; database invariants still belong to the database.

Bad: Putting a queue in front of "update stock" to prevent a lost update, or serialising unrelated tenant jobs through one global queue.
Good: A conditional `UPDATE ... WHERE quantity >= @n` for stock, and a durable queue for crash-surviving email delivery or per-subject ordered sync where independent keys run concurrently.
