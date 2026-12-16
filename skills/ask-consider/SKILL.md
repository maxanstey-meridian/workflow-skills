---
name: ask-consider
description: Ask a peer agent running in a Herdr terminal to /consider the active brief, spec, diff, or decision, then independently fact-check and earned-cost-filter its reply before presenting batched recommendations to the user. Requires the hc CLI and a Herdr recipient terminal (works from inside or outside Herdr). Never auto-edits code, ping-pongs with the peer, or commits.
argument-hint: "<tab id or label> [what to consider]"
---

# Ask Consider

`/ask-consider` asks a peer agent running in a Herdr terminal to run `/consider` on the current work, then acts as an independent filter on the peer's reply so technically real but unearned ceremony, hot-path lock contention, and scope creep are pushed back on rather than rubber-stamped.

- `<skill>` is the folder this file was loaded from.

## Precondition

Check that the `hc` CLI is available (`command -v hc`). If `hc` is not installed or no Herdr core/terminals are reachable, say so and stop. The **recipient** must be a Herdr terminal; the caller does not need to be inside Herdr.

## 1. Resolve target, dispatch, and collect reply

1. Run `hc --skill` first (per Herdr usage rules), then resolve `<tab id or label>` to a concrete Herdr terminal ID (`hc ls`). If the target is missing or ambiguous, list the active terminals and stop.
2. Identify what the peer should consider: the explicit `[what to consider]` argument, or the active brief, spec, uncommitted diff, commit, or decision in this conversation.
3. Dispatch according to whether this session is inside Herdr:
   - **Inside Herdr (`$HC_TERMINAL_ID` is set):** send one self-contained message via `hc send <target>` asking the peer to run `/consider` on the named artefact or change (passing absolute file paths, spec paths, or commit SHAs so the peer does not guess), ending with `Report back via hc send <this terminal's resolved $HC_TERMINAL_ID>` (substitute this terminal's concrete `$HC_TERMINAL_ID` value into the message; never send the unexpanded `$HC_TERMINAL_ID` variable name, or the peer will expand it to its own ID and reply to itself). End your turn immediately without blocking on `hc wait` so the peer's reply wakes this session up.
   - **Outside Herdr (`$HC_TERMINAL_ID` is unset, e.g., Antigravity Desktop or an IDE agent):** send the same self-contained `/consider` message via `hc send <target>` (without a `Report back via hc send` address). Do not start the message with a leading `/` (outside-Herdr `hc send` is not `<hc from="...">`-wrapped, so Codex/Claude TUIs intercept a leading `/consider` as a built-in slash command); phrase it as `Use the consider skill (/consider) to review …`. Wait for the peer's turn to finish with `hc wait --timeout 120 <target>` (repeating in <=120-second waits if it is still working), and pull the peer's full response with `hc read --lines 100 <target>` (increasing `--lines` if truncated).

## 2. Filter the reply independently

When the peer replies, **change nothing yet** and **do not reply back to the peer** (no autonomous ping-pong). Read `<skill>/../meridian/references/rules/core/laws.md` (plus `core/backend-laws.md` and/or `core/frontend-laws.md` for touched stacks) and evaluate every point the peer raised through two separate gates:

1. **Fact gate — is it actually true and reachable?**
   - Verify every cited file, symbol, execution path, and counterexample against the actual code on disk.
   - If factually wrong, already prevented by an existing boundary or constraint, or unreachable in real execution, mark it **Drop (false premise)** with the code evidence.
2. **Earned-cost gate — even if real in code, is fixing it worth the cost?**
   - Challenge every factually real point on three axes:
     - **Real-world risk vs. machinery cost:** Does closing a theoretical or millisecond race add hot-path lock contention, cross-module plumbing, schema churn, or ceremony that outweighs the real-world harm?
     - **Scope and ownership:** Does this belong in *this* change, or is it scope creep into an adjacent module or an already-scoped slice?
     - **Proportional fix:** If the underlying gap is real, is there a much smaller local fix than the peer's proposed machinery?
   - **Law floor:** A genuine Meridian Law violation, silent data corruption, or bug introduced by this change is never dropped as unearned. Speculative hardening, vanishingly rare races, and cross-module ceremony are.

## 3. Report recommendations to the user

Present every item from the peer as a numbered, self-contained decision in the house `1A, 2B` format so the user can reply compactly without re-reading the peer's message. Tag each item up front with one verdict:

- **Take** — factually real and earned (recommending the simplest fix, not blindly copying the peer's mechanism).
- **Simplify** — real problem, peer's fix is over-engineered (recommending the smaller local fix).
- **Defer** — real, but belongs in another slice or module.
- **Drop** — false premise, unreachable, or **real in code but unearned** (explicitly naming the cost: lock contention, ceremony, cross-module coupling, or vanishingly rare race).

Recommending `A (Rec): Drop as unearned because …` is a first-class, expected outcome whenever a fix does not earn its cost.

```markdown
**TLDR:** <1–2 plain-English sentences: how many peer items hold up, how many to simplify/defer/drop>
**From peer (<target>):** <one-line summary of what the peer reviewed>
**Needs from you:**

1. **[Take | Simplify | Defer | Drop] <Plain-English title>**
   - **What it is:** <peer's claim + what the code on disk actually shows + real-world risk vs. machinery cost>
   - **Options:**
     - **A (Rec):** <concrete outcome — including "Drop as unearned because …" when warranted>
     - **B:** <concrete alternative outcome>
```

If the peer raised zero items (e.g., "I'd proceed"), state that in one line and stop.

## Boundaries

- Strictly read-only until the user replies with their decisions (`1A, 2B`, etc.): no edits to briefs, specs, or code, no builds, and no commits.
- Never debate or ping-pong with the peer autonomously; come straight back to the user after one round.
