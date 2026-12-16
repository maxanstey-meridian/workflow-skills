---
name: ask-go
description: Delegate a concrete implementation or fix task to a peer agent running in a Herdr terminal, then independently verify its diff and reported checks against disk before reporting back to the user. Requires the hc CLI and a Herdr recipient terminal (works from inside or outside Herdr). Never auto-edits, reverts, ping-pongs with the peer, or commits.
argument-hint: "<tab id or label> [what to do]"
---

# Ask Go

`/ask-go` delegates a concrete implementation or fix task to a peer agent running in a Herdr terminal, then independently checks the resulting diff and verification claims against disk before reporting back to the user.

- `<skill>` is the folder this file was loaded from.

## Precondition

Check that the `hc` CLI is available (`command -v hc`). If `hc` is not installed or no Herdr core/terminals are reachable, say so and stop. The **recipient** must be a Herdr terminal; the caller does not need to be inside Herdr.

## 1. Resolve target, dispatch, and collect reply

1. Run `hc --skill` first (per Herdr usage rules), then resolve `<tab id or label>` to a concrete Herdr terminal ID (`hc ls`). If the target is missing or ambiguous, list the active terminals and stop.
2. Identify the concrete task: the explicit `[what to do]` argument, or the agreed implementation/fix work or spec in this conversation.
3. Compose one self-contained prompt that states:
   - exact absolute file paths, spec path, or symbol scope (never make the peer guess);
   - explicit boundaries: edit only what was asked, leave all changes **uncommitted** (unless the user explicitly authorised `/cycle` or a commit in this conversation), and run the relevant targeted checks or tests before replying.
4. Dispatch according to whether this session is inside Herdr:
   - **Inside Herdr (`$HC_TERMINAL_ID` is set):** send the prompt via `hc send <target>`, ending with `Report back via hc send <this terminal's resolved $HC_TERMINAL_ID>` (substitute this terminal's concrete `$HC_TERMINAL_ID` value into the message; never send the unexpanded `$HC_TERMINAL_ID` variable name, or the peer will expand it to its own ID and reply to itself). End your turn immediately without blocking on `hc wait` so the peer's reply wakes this session up.
   - **Outside Herdr (`$HC_TERMINAL_ID` is unset, e.g., Antigravity Desktop or an IDE agent):** send the prompt via `hc send <target>` (without a `Report back via hc send` address). Do not start the message with a leading `/` (outside-Herdr `hc send` is not `<hc from="...">`-wrapped, so Codex/Claude TUIs intercept a leading `/go` or `/...` as a built-in slash command); phrase it in plain prose (for example, `Implement …` or `Run the go skill (/go) on …`). Wait for the peer's turn to finish using `hc wait --timeout 120 <target>` (looping <=120-second waits if it is still working), and pull the peer's full response with `hc read --lines 100 <target>` (increasing `--lines` if truncated).

## 2. Verify independently

When the peer replies, treat its reply as **claims, not facts**. **Do not auto-edit, revert, or reply back to the peer** (no autonomous ping-pong).

1. Read `<skill>/../meridian/references/rules/core/laws.md` (plus `core/backend-laws.md` and/or `core/frontend-laws.md` for touched stacks).
2. Inspect `git status --short` and `git diff` (plus `git log -1` if the peer claimed to leave work uncommitted) to check:
   - every requested change actually landed on disk;
   - no out-of-scope files were edited and no unauthorised commit was created;
   - no assertions or checks were weakened to pass, and no Meridian Law was broken.
3. Verify the peer's reported checks or tests against disk (re-run targeted read-only/test checks yourself when practical; anything you did not run yourself must be reported as unverified and attributed to the peer).

## 3. Report to the user

Send a concise report separating verified facts from peer claims:

```markdown
**TLDR:** <1–2 plain-English sentences: what the peer built and whether independent verification holds>
**What changed (verified vs. unverified):**
- **Verified:** <actual files/behaviour confirmed in `git diff` and checks you ran with exit codes>
- **Unverified (peer claims):** <anything the peer reported that you did not re-run; or none>
**Discrepancies and gaps:** <1. any mismatch between peer claims and disk, out-of-scope edit, missing check, or Law breach; or none>
**Needs from you:**
1. <concise one-liner such as `Run /cycle` or `Approve commit`, or batched `1A, 2B` decisions for follow-up fixes>
```

When follow-up fixes or choices wait on the user, format each decision under `**Needs from you:**` in the house self-contained format (`What it is:` and `Options:` with `A (Rec):` / `B:`) so the user can reply compactly (`1A, 2B`).

## Boundaries

- Never auto-edit or revert the peer's files, and never ping-pong with the peer autonomously; come straight back to the user after one round.
- Never commit, push, or run `/cycle` unless explicitly authorised by the user.
