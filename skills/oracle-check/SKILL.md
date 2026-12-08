---
name: oracle-check
description: Use when the user runs /oracle-check or asks to audit locked oracle cases for assertion fidelity and Meridian / UI-skill alignment. Read-only two-pass review across all oracle cases in the repo, producing verified findings and grouped fix batches under .plans/post-oracle-findings/.
---

# Oracle Check

A read-only, two-pass post-oracle audit run after oracle cases are locked and green. It answers two distinct questions:

1. **Pass 1 — Do the tests actually prove what the oracle locks?** (Catches vacuous checks, dropped clauses, and test theatre.)
2. **Pass 2 — Is what the oracle locked actually what we want?** (Challenges "today's app" expectations against Meridian Laws and the repo's UI skill.)

`/oracle-check` never edits product code, oracle YAML, or tests. It writes reports only under `<main checkout>/.plans/post-oracle-findings/` (git-ignored).

## Steps

1. **Discover oracle cases and repo rules.**
   - Read the repo's `AGENTS.md` to note the UI skill (if any) and oracle test command/paths.
   - Find all `oracle.conf.json` files in the repository (e.g. `**/__oracle__/oracle.conf.json`), note each case's `kind` (`browser`, `api-contract`, or `cli`), and list its `*.oracle.yaml` slices and corresponding test files.
   - Load Meridian rules (`meridian` skill, especially frontend/backend Laws) and the repo's UI skill (when any `browser` case exists) so subagent briefs cite the exact rule paths.

2. **Optional ledger sanity check.**
   - If the user asks to reverify ledgers first (or results look stale), run the repo's oracle test command and the sibling `oracle` skill's `scripts/ledger.mjs` (`node <oracle-skill>/scripts/ledger.mjs results` / `verify` / `open`, following `/oracle`'s `SKILL.md` for arguments) across cases before auditing. Otherwise proceed directly to Pass 1.

3. **Pass 1 — Semantic assertion audit (parallel read-only subagents, one per case).**
   - Spawn one read-only `reviewer` subagent per oracle case (using the role's configured model/effort) and give each an explicit report path `<main checkout>/.plans/post-oracle-findings/pass1-<case>.md` to save via shell heredoc (`cat > <path> <<'EOF'` … `EOF`) and reply with only that path.
   - Brief each subagent to compare every `active` and `shortfall` row in its case's `*.oracle.yaml` files against the actual test assertions:
     - Flag **real assertion gaps**: vacuous checks (asserting a string that cannot fail), omitted `expect.ui` / `expect.api` clauses (for `browser` cases) or omitted `expect` clauses (HTTP status, error code, exit code, stdout/stderr, or durable state assertions for `api-contract` and `cli` cases), missing negative assertions, or missing role/branch checks required by the row.
     - Separate **minor multi-variant omissions** (optional `when` alternatives not all exercised) into a lower-priority section.
     - Report facts only: row ID, YAML `file:line`, test `file:line`, and the exact gap.

4. **Pass 2 — Meridian & UI-skill alignment audit (parallel read-only subagents, one per case).**
   - Spawn one read-only `reviewer` subagent per oracle case (using the role's configured model/effort) and give each an explicit report path `<main checkout>/.plans/post-oracle-findings/pass2-<case>.md` to save via shell heredoc (`cat > <path> <<'EOF'` … `EOF`) and reply with only that path.
   - Brief each subagent to step back from "today's app" and challenge every locked row (`active`, `shortfall`, `cant-happen`, `other-level`) against Meridian Laws (and the repo's UI skill for `browser` cases):
     - **For `browser` cases:**
       - **Swallowed errors & copy:** error-handling helpers or hardcoded fallbacks hiding declared 4xx/5xx messages; backend jargon or raw IDs; misleading recovery advice.
       - **Accessibility:** missing `role="alert"` on error banners/alerts (e.g. `<UAlert>` renders a plain `<div>`), missing `role="status"` / focus restoration after form submit/close, missing client error summaries, unexplained disabled buttons.
       - **Stale / dead-end states:** 404/409 handlers leaving modals, editors, or contradictory badges open instead of refreshing or offering a recovery link; lost user input on failure or tab switch; destructive or data-losing actions without warning or recovery (e.g. download a copy).
       - **Client rule & limit re-derivation:** UI computing permissions, visibility, or action eligibility instead of reading server DTO flags (`frontend/read-the-servers-answer-never-re-derive-its-rule.md`), or hand-copied `maxlength`/bounds without DTO limits or parity tests (`frontend/take-validation-limits-from-the-dto.md`).
     - **For `api-contract` and `cli` cases:**
       - **Contract & failure honesty:** declared failures returned as values with stable error codes rather than swallowed or turned into 5xx (`backend/return-declared-failures-and-throw-undeclared-ones.md`), authorisation and tenant/ownership filters enforced on the server (`backend/apply-the-authorization-policy-at-the-endpoint.md`, `backend/apply-tenant-and-ownership-filters-on-the-server.md`), and durable state invariants upheld on both success and rejection.
       - **CLI behaviour & input handling:** valid inputs accepted rather than refused (`coding/make-valid-input-work-never-refuse-it.md`), invalid inputs failing with clear stderr messages and non-zero exit codes, and concrete expected outputs rather than weakened or circular checks (`tests/write-every-check-so-it-can-fail.md`).
   - Report facts only: row ID, YAML `file:line`, app `file:line`, rule clashed with, what it currently expects, and what it should expect instead. Also list clean rows briefly.

5. **Spot-verify headline findings in source code.**
   - Subagent reports are claims, not facts. Directly read the cited app/test lines for the highest-impact findings (data loss, broken permissions, vacuous checks, systemic patterns) before presenting them as verified. Mark any unverified items explicitly as reported by the reviewer.

6. **Save reports and grouped fix batches.**
   - Ensure `.plans/` is ignored in `<main checkout>`.
   - Write `<main checkout>/.plans/post-oracle-findings/` using shell heredocs (`cat > ... <<'EOF'`):
     - `pass1-semantic-audit.md`: consolidated Pass-1 assertion gaps across cases (synthesised from `pass1-<case>.md`).
     - `README.md`: cross-cutting systemic patterns, counts, and recommended execution order.
     - Cohesive, area-aligned batch briefs (`01-<area>.md`, `02-<area>.md`, …) combining Pass-2 alignment findings, existing shortfalls, and Pass-1 assertion gaps for each area — sized for one `/spec` → `/go` → `/cycle` run per batch (not too granular).

7. **Report to the user.**
   - Lead with a plain-English TLDR and the numbered picture-changing findings (verified in code).
   - Summarise the cross-cutting systemic patterns and link to the saved `.plans/post-oracle-findings/` files.
   - Ask which batch to `/spec` first (do not edit code or start `/spec` unprompted).
