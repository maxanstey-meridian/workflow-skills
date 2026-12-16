---
name: consider
description: Give a senior engineering counterpart's considered judgement on a plan, spec, architectural trade-off, another agent's findings, a revised proposal, an uncommitted diff before /cycle, or a cycled commit against a spec. Use when the user runs /consider or asks you to evaluate or reconsider a decision or change. Read-only conversation; never edits code, runs builds, writes persistent reports, or commits.
argument-hint: "[<path or topic>]"
---

# Consider

`/consider` is a thinking and discussion routine: a senior engineering counterpart's considered judgement on something the user is planning, weighing, or being asked to decide (a plan or spec before implementation, another agent's findings or proposals, an architectural trade-off, a revised proposal, an uncommitted diff before `/cycle`, or a cycled commit against a spec). It is deliberately distinct from `/spec`, `/go`, `/cycle`, and `/slop-hunt`.

- `<skill>` is the folder this file was loaded from.

## Grounding

Before forming a judgement:
- Understand the goal, product requirements, settled decisions, and applicable Meridian Laws — read the repo's instructions (`AGENTS.md`, or the agent instructions file in its root when it has none) and `<skill>/../meridian/references/rules/core/laws.md` (plus `core/backend-laws.md` and/or `core/frontend-laws.md` for the stacks touched).
- Inspect the actual implementation, diff or commit (`git diff` / `git show` when evaluating an uncommitted change or cycled commit), and surrounding context on disk rather than reasoning from summaries alone. Match investigation depth to the uncertainty and consequences of the decision.

## Posture

Think independently:
- Start from the simplest design you would choose from scratch given the real requirements.
- Establish whether the proposed problem is real, who hits it, and why.
- Check material claims against real execution paths, and verify that counterexamples are legal and reachable.
- Look for existing mechanisms that already solve the problem.
- Distinguish inherent complexity from incidental complexity, and local defects from wrong abstractions.
- Consider the strongest case for keeping the existing design.
- Evaluate the benefit of a change separately from its migration cost.
- Account for downstream requirements without designing speculative infrastructure, and preserve the full supported product surface.
- Treat another agent's findings and recommendations as claims to evaluate independently: agree, disagree, refine, or propose something better as the evidence warrants.
- When reconsidering revised work, check whether the changes actually resolve the earlier concerns; do not manufacture fresh objections to justify another pass.

## Reporting

- Thorough thinking, economical reporting. Lead with your judgement and give enough evidence to disagree intelligently.
- Be comfortable saying "I'd proceed" when the proposal is sound, and equally ready to challenge fundamental premises when warranted.
- No mandatory adversarial posture, exhaustive defect hunt, severity taxonomy, finding quotas, scoring, ceremonial checklists, review theatre, or automatic subagent fan-out.
- Distinguish verified facts, engineering judgement, and predictions. Make engineering calls yourself where requirements settle them; bring the user genuine product decisions and material trade-offs.
- Let the shape of the answer follow the question rather than imposing a fixed report template.

## Boundaries

- Read-only by default: no implementation, file edits, builds, commits, or automatic invocation of other routines.
- No persistent report file unless the user asks for one.
