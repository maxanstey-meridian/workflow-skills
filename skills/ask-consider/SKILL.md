---
name: ask-consider
description: Ask a peer agent running in a Herdr terminal to /consider the active brief, spec, diff, or decision, then independently fact-check and earned-cost-filter its reply before presenting batched recommendations to the user. Requires the hc CLI and a Herdr recipient terminal (works from inside or outside Herdr). Never auto-edits code, ping-pongs with the peer, or commits.
argument-hint: "<tab id or label> [what to consider]"
---

# Ask Consider

`/ask-consider` asks a peer agent running in a Herdr terminal to run `/consider` on the current work, then acts as an independent filter on the peer's reply so technically real but unearned ceremony, synthetic edge-case chases, hot-path lock contention, and scope creep are pushed back on rather than rubber-stamped.

- `<skill>` is the folder this file was loaded from.

## Precondition

Check that the `hc` CLI is available (`command -v hc`). If `hc` is not installed or no Herdr core/terminals are reachable, say so and stop. The **recipient** must be a Herdr terminal; the caller does not need to be inside Herdr.

## 1. Resolve target, dispatch, and collect reply

1. Run `hc --skill` first (per Herdr usage rules), then resolve `<tab id or label>` to a concrete Herdr terminal ID (`hc ls`). If the target is missing or ambiguous, list the active terminals and stop.
2. Identify what the peer should consider: the explicit `[what to consider]` argument, or the active brief, spec, uncommitted diff, commit, or decision in this conversation.
3. Prepare file-based handoff paths in `<main checkout>/.plans/scratch/` (where `<main checkout>` is `dirname "$(git rev-parse --path-format=absolute --git-common-dir)"`):
   - Ensure `git check-ignore -q .plans/` passes in `<main checkout>` before writing (if not, add `.plans/` to `<main checkout>/.git/info/exclude`).
   - Pick a short descriptive `<slug>` for this review and define two absolute paths:
     - `Request:` `<main checkout>/.plans/scratch/ask-consider-<slug>-request.md`
     - `Report:` `<main checkout>/.plans/scratch/ask-consider-<slug>-reply.md`
   - Remove any stale file at the `Report:` path (do not pre-create an empty reply file).
   - Write a concise, **neutral** request brief to the `Request:` path naming only what is under review, exact absolute file paths or commit SHAs, the slice goal, explicit scope boundaries, and any specific open questions (noting that the peer should review the full scope, not just the open questions). Omit prior review history, design justifications, and commentary that could anchor or steer an independent read — let the artefacts on disk speak for themselves.
4. Dispatch according to whether this session is inside Herdr:
   - **Inside Herdr (`$HC_TERMINAL_ID` is set):** send a short `hc send <target>` message asking the peer to run `/consider` using `Request: <request path>` and `Report: <report path>`, ending with `Report back via hc send <this terminal's resolved $HC_TERMINAL_ID>` (substitute this terminal's concrete `$HC_TERMINAL_ID` value into the message; never send the unexpanded `$HC_TERMINAL_ID` variable name, or the peer will expand it to its own ID and reply to itself). End your turn immediately without blocking on `hc wait` so the peer's reply wakes this session up.
   - **Outside Herdr (`$HC_TERMINAL_ID` is unset, e.g., Antigravity Desktop or an IDE agent):** send the same short `hc send <target>` message naming `Request: <request path>` and `Report: <report path>` (without a `Report back via hc send` address). Do not start the message with a leading `/` (outside-Herdr `hc send` is not `<hc from="...">`-wrapped, so Codex/Claude TUIs intercept a leading `/consider` as a built-in slash command); phrase it as `Use the consider skill (/consider) with Request: <request path> and Report: <report path>`. Wait for the peer's turn to finish with `hc wait --timeout 120 <target>` (repeating in <=120-second waits if it is still working).
5. Collect the peer's review directly from disk: verify that the `Report:` file exists and is non-empty, then read it in full instead of scraping terminal scrollback with `hc read`. If the peer failed to write the `Report:` file, check its short reply or report the missing file to the user cleanly.

## 2. Filter the reply independently

When the peer replies, **change nothing yet** and **do not reply back to the peer** (no autonomous ping-pong). Be **explicitly adversarial toward the peer's findings**: treat `[Take]` as having to *earn* its way past both gates, not as the default whenever a claim is factually true on disk.

Read `<skill>/../meridian/references/rules/core/laws.md` (plus `core/backend-laws.md` and/or `core/frontend-laws.md` for touched stacks) and evaluate every point the peer raised through two separate gates:

1. **Fact gate — is it actually true and reachable?**
   - Verify every cited file, symbol, execution path, and counterexample against the actual code on disk.
   - If factually wrong, already prevented by an existing boundary or constraint, or unreachable in real execution, mark it **Drop (false premise)** with the code evidence.
2. **Earned-cost gate — even if real in code, is fixing it worth the cost?**
   - Every candidate `[Take]` or `[Defer]` must pass three explicit pushback checks:
     1. **Causation & scope:** Did this change introduce it, or does it block this slice's stated goal? If not, **Defer** (only if it also passes real-world reachability below — otherwise **Drop**) — pre-existing gaps outside this slice's goal belong in separate work, not widened into this change.
     2. **Real-world reachability:** Before recommending **Take** or **Defer**, ask: *"Would a user or ordinary caller on the supported surface (including any supported host for a public library) realistically hit this in real use — under normal production load, retries, and restarts?"* If the answer is no — it requires a contrived timing coincidence, a vanishingly narrow concurrency window, or a synthetic/adversarial input combination — **Drop** it outright (do not **Defer** it into future work), even when a 1-line reproducer crashes on disk.
     3. **Machinery-to-value ratio:** Does fixing it add non-trivial machinery, parallel code paths, hot-path lock contention, cross-module plumbing, or heavy abstraction that will invite another round of edge-case fixes? If yes, **Simplify** to a smaller local fix at the owning boundary (never by refusing valid ordinary input — `make-valid-input-work-never-refuse-it.md`), or **Defer**/**Drop** if the scenario is synthetic, vanishingly rare, or out of scope.
   - **Law floor:** A genuine Meridian Law violation, silent data corruption, or bug **introduced by this change** or **hit by ordinary real-world inputs of this slice's goal** is never dropped as unearned. Contrived or synthetic input combinatorics (even with a real crashing reproducer), pre-existing gaps outside this slice's goal, speculative hardening, vanishingly rare races, and cross-module ceremony are first-class **Defer** / **Drop** outcomes.

## 3. Report recommendations to the user

Present every item from the peer as a numbered, self-contained decision in the house `1A, 2B` format so the user can reply compactly without re-reading the peer's report. Tag each item up front with one verdict:

- **Take** — factually real, within causation/scope, reachable on ordinary inputs, and earned (recommending the simplest fix, not blindly copying the peer's mechanism).
- **Simplify** — real problem, peer's fix is over-engineered (recommending the smaller local fix at the owning boundary).
- **Defer** — real and realistically reachable by users, but pre-existing or belongs in another slice or module.
- **Drop** — false premise, unreachable, synthetic/adversarial combinatorics, vanishingly rare timing/concurrency coincidence users won't realistically hit in real use, or **real in code but unearned** (explicitly naming the cost: machinery, lock contention, ceremony, or cross-module coupling).

Recommending `A (Rec): Drop as unearned because …` or `A (Rec): Defer (out of scope) because …` is a first-class, expected outcome whenever a fix does not earn its cost.

```markdown
**TLDR:** <1–2 plain-English sentences: how many peer items hold up, how many to simplify/defer/drop>
**From peer (<target>):** <one-line summary of what the peer reviewed>
**Needs from you:**

1. **[Take | Simplify | Defer | Drop] <Plain-English title>**
   - **What it is:** <peer's claim + what the code on disk actually shows + causation, real-world reachability, and machinery-to-value assessment>
   - **Options:**
     - **A (Rec):** <concrete outcome — including "Drop as unearned because …" or "Defer because …" when warranted>
     - **B:** <concrete alternative outcome>
```

If the peer raised zero items (e.g., "I'd proceed"), state that in one line and stop.

## Boundaries

- Strictly read-only on repo code and specs until the user replies with their decisions (`1A, 2B`, etc.): no edits to briefs, specs, or code, no builds, and no commits (writing the `.plans/scratch/` request file is the only write permitted during dispatch).
- Never debate or ping-pong with the peer autonomously; come straight back to the user after one round.
