## Let the write decide, never a check before it

**Law:** Never rely on check-then-write to hold an invariant: the write's constraint, conditional write, concurrency token, or transaction decides, and any prior check only improves the error.

**When:** Any state-dependent write — existence checks before inserts, decider refusals before writes, bare `UPDATE ... WHERE id = @id` on monotonic or terminal states, and edits where a stale snapshot can clobber a protected state (use last-writer-wins only when clobbering is harmless).

Bad: `if (!await repo.ExistsAsync(name)) await repo.AddAsync(item)`, or a bare `UPDATE ... WHERE id = @id` that lets a delayed worker rewind a terminal status or a stale tab overwrite `locked = true`.
Good: `INSERT ... ON CONFLICT DO NOTHING` against a unique index, `UPDATE ... WHERE id = @id AND status NOT IN ('succeeded', 'cancelled')`, or fencing the update with a concurrency token (`xmin` / `RowVersion`) and returning the conflict as an outcome.
