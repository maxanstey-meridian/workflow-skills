## Evolve schemas and contracts by expand and contract

**Default:** When old and new versions can run side by side during a deployment, change a database schema or public contract by expanding, dual-writing, retiring old-only writers, backfilling (including previously untouched rows), verifying, switching readers, and contracting last.

**When:** Database migrations and public API contracts.

Bad: One migration that renames `name` to `title` while the old build still runs, or switching readers before old-only writers are retired and untouched rows are backfilled and verified.
Good: Add `title`, dual-write `name` and `title`, retire old-only writers, backfill and verify all rows including untouched ones, switch readers to `title`, then drop `name` in a later release.
