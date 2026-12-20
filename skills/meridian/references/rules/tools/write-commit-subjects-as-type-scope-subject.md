## Write commit subjects as type, scope, subject

**Tooling:** Write every commit subject in Conventional Commits 1.0 form (`type(scope): subject`, or `type: subject` when repo-wide): imperative, lowercase, no full stop, under 72 characters, naming the change rather than files or activity, using a fixed type (`feat`, `fix`, `docs`, `refactor`, `test`, `build`, `chore`) and the changed folder/module as scope, regardless of the recent git log's style.

**When:** Every commit message. `feat` = new behaviour or capability, `fix` = correction to behaviour, `build` = build, dependencies, or generated output; the scope has no fixed list and is omitted for repo-wide changes; the recent log is output, never a style source.

Bad: `Update orders.ts` (copied from recent log) or `update(orders): updated order refund logic.`
Good: `fix(orders): refund the shipping fee on a cancelled order` (or `build: update workspace dependencies` when repo-wide)
