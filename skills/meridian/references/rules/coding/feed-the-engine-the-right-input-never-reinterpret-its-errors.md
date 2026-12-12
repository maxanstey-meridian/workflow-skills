## Feed the engine the right input, never reinterpret its errors

**Law:** When an engine (compiler, validator, query planner, linter, or diff tool) flags something because of a known rule difference, express that rule in the input or the engine's configuration rather than writing post-hoc code that re-implements the engine's semantics to filter its output.

**When:** Product or test code wrapping any authoritative engine whose output is being filtered, suppressed, or re-classified by inspecting the original input.

Bad: Letting a validator or linter fail on a known convention, then writing a tree walker to inspect the original input and discard "expected" errors from its output.
Good: Configuring the engine — or applying a small, local transform to the input before running it — so the engine evaluates the exact rule natively.
