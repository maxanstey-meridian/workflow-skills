## Use property testing on pure domain cores

**Default:** When a pure domain rule, interval calculation, compatibility checker, or reconciliation planner must hold across a large input space, test it with generated properties or stateful sequences against a simple independent expectation in bounded, deterministic CI runs.

**When:** Pure algorithmic cores, calendar or interval math, directional compatibility, and pure planners after `tests/test-pure-code-directly.md`. Exhaust small finite tables directly rather than generating them, pin seeds and case counts for repeatable CI runs, keep concrete examples that communicate policy, and keep real adapter tests for database locks, isolation, and transport guarantees.

Bad: Testing an interval peak-occupancy sweep with three hand-picked examples while missing touching boundaries, nested intervals, and simultaneous arrivals and departures.
Good: Comparing the sweep against a simple tick-by-tick reference expectation over bounded generated intervals with a pinned CI seed, alongside a few named policy examples.
