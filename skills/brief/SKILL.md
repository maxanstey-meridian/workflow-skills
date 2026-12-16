---
name: brief
description: Write or update a grounded pre-spec planning and architecture brief at <main>/.plans/plan-<name>.md aligning on invariants, codebase seams, sub-slice sequencing, premise checks, and open product calls before /spec. Use when the user runs /brief or asks for a pre-spec brief or slice plan. Writes only the brief; never edits code, runs builds, or commits.
argument-hint: "[<name or path>]"
---

# Brief

`/brief` turns a messy goal, roadmap slice, or architectural discussion into a grounded, reviewable Markdown brief at `<main>/.plans/plan-<name>.md` before `/spec`. It writes only that brief (and one line in `<main>/.git/info/exclude` if `.plans/` is not yet ignored): no YAML schema, no `pieces`, no file `owns`, no `now`/`change`/`proof`, no code edits, no builds, and no commits.

- `<skill>` is the folder this file was loaded from.
- `<main>` is the main checkout: `dirname "$(git rev-parse --path-format=absolute --git-common-dir)"`.
- `<brief>` is `<main>/.plans/plan-<name>.md`. Before the first write there, run `git check-ignore -q .plans/` in `<main>`; if it fails, add `.plans/` to `<main>/.git/info/exclude`.

## 1. Gather and locate

1. Pull the goal, discussion, roadmap slice, or prior brief/spec from this conversation and any docs it names. If no goal or topic is on the table yet, ask what we are planning and stop.
2. Read the repo's instructions (`AGENTS.md`, or the agent instructions file in its root when it has none) and `<skill>/../meridian/references/rules/core/laws.md`, plus `core/backend-laws.md` and/or `core/frontend-laws.md` for the stacks the work touches.
3. Resolve `<brief>` from the argument (a path to an existing brief, a kebab-case name, or a short kebab-case name inferred from the work).
4. **Update in place:** if `<brief>` exists and is this same work, read it in full and update affected sections in place so the file reflects current truth — never append dated changelog entries or "Update YYYY-MM-DD:" layers. If `<brief>` exists for different work, ask whether to replace it or pick another name.

## 2. Inspect actual codebase seams

Inspect the code on disk before writing a single claim. Run read-only commands only (file reads, `git`, `rg`, package/dependency manifests). Never guess file paths, symbols, versions, or current behaviour.

Find out:
- the exact files and symbols this work builds on, replaces, or constrains, plus any existing defects or limits observed there;
- any narrower or parallel path already in the repo that should be widened or unified rather than duplicated (`coding/generalise-the-existing-path-instead-of-adding-a-parallel-one.md`, `coding/extract-shared-mechanics-never-copy-paste-an-engine.md`);
- any maintained library or framework capability that must be evaluated before hand-rolling machinery (`coding/use-a-maintained-library-before-building-machinery.md`);
- any premise in the ask or roadmap that conflicts with what the code does today;
- any named cross-repo caller, contract, or tool constraint that bears on the design.

## 3. Write or update the brief

Write `<brief>` as concise prose Markdown in the house shape below. Omit any section that has nothing to say — never pad empty sections.

1. **Header block:** Title, delivery split and target spec path(s) (`<main>/.plans/spec-<name>.yaml`), links to authoritative product contracts, roadmaps, or prior specs, and the current repo baseline (`<branch>` at `<short-sha>`).
2. **Goal & Governing Invariants:** Plain-English goal (what becomes true), followed by governing invariants stated **in plain words naming no mechanism first** (`invariants/state-the-invariant-before-choosing-enforcement.md`), with concrete counterexamples where they make the rule sharp.
3. **Current Codebase Seams (Read First):** Short bullet list of the real files and symbols read on disk that `/spec` must open first, noting any existing constraints or gaps observed there.
4. **Settled Architecture & Decisions:** Numbered settled decisions (`D1`, `D2`, …) stating what was decided and why (not the options beaten), package/module boundaries, and a compact ASCII flow diagram when it clarifies ownership. Edit decisions in place as they evolve.
5. **Sequencing *(omit when the work fits in one `/spec`)*:** A compact table (`Slice | Target spec | Responsibility`) splitting multi-spec work into independently reviewable sub-slices (for example, `4A / 4B / 4C` or `5A.1 / 5A.2 / 5B / 5C / 5D`), each naming its target `.plans/spec-<name>.yaml` and crisp boundary.
6. **Premise Checks, Library Evaluations & Open Calls for `/spec`:** Grouped per sub-slice (or flat when single-spec), explicitly separating:
   - **Premise checks / spikes:** empirical facts to verify before `/spec` locks them (framework behaviour, runtime probes, cross-repo contracts);
   - **Library evaluations:** maintained libraries to check against Meridian's library Law before hand-rolling;
   - **Open product/judgement calls:** genuine choices only the user can settle (never buried in settled decisions).
7. **Meridian Guardrails & Verification Bar:** Only the specific house Laws that bear on this work (never a boilerplate dump), plus key acceptance criteria, counterexamples, and non-vacuous negative controls expected at `/spec` and `/cycle`.
8. **Explicit Non-Goals:** Concrete out-of-scope boundaries preventing adjacent slices or speculative features from leaking in.

**Hard boundary with `/spec`:** Never write YAML schemas, `pieces`, file `owns` lists, `now`/`change`/`proof` blocks, or file-by-file edit recipes. The brief aligns on invariants, boundaries, sequencing, and unknowns; `/spec` owns file-level slicing and proofs.

## 4. Report

Send a concise report with these fields:

```markdown
**TLDR:** <1–2 plain-English sentences: what the brief aligns on, or what changed in an update>
**Premise catches:** <1. assumption vs. what the code shows on disk; or none>
**Brief:** <absolute path to brief> · <new | updated> · slices: <sub-slice list or single spec>
**Needs from you:** <numbered batched decisions below for open product/judgement calls; or one line: Review <brief>, then run /spec ...>
```

When open product/judgement calls wait on the user, format each under `**Needs from you:**` so the user can reply compactly (`1A, 2B`) without opening `<brief>`:

```markdown
1. **<Plain-English title> (`<id>`)**
   - **What it is:** <plain-English context with cited code or contract facts inline>
   - **Options:**
     - **A (Rec):** <concrete outcome>
     - **B:** <concrete alternative outcome>
```

When the user answers open calls or sends review feedback:
1. Fold settled answers into **Settled Architecture & Decisions** and remove them from **Open Calls**.
2. Update any affected invariants, sub-slices, or non-goals in place (no dated changelog layers).
3. Send the updated report stating what changed and what still waits.
