## Run Plumb only where the repo uses it

**Tooling:** Run Plumb only when the repo's instructions name it or define a Plumb task/script (skip it silently otherwise); run it after completing edits (never in a loop on unchanged code), report if it fails to start, read each finding's `docRef` rule before fixing, fix every in-scope `error` unprompted, report unrelated pre-existing errors and their effect on the gate, fix or justify each in-scope `warn`, and never treat a clean run as a review.

**When:** Any repo, after completing changes or reviewing. Prefer the repo's task (e.g., `task plumb`) so its baseline applies; otherwise follow repo instructions or run `<plumb-checkout>/plumb . --json`. A finding's `docRef` is `rules/<folder>/<file>.md` under the meridian skill's `references/`.

Bad: Skipping a broken `task plumb` silently, guessing a fix without reading its `docRef`, dismissing diff-introduced errors as "pre-existing", re-running Plumb on unchanged code, or reporting "Review: Plumb passes, no findings".
Good: Running `task plumb` once after edits (reporting startup failures), reading each `docRef` rule, fixing every in-scope error and answering each in-scope warning with its exception, reporting unrelated pre-existing errors and their gate impact, and still reviewing the diff independently.

Links: [Plumb](https://github.com/maxanstey-meridian/plumb)
