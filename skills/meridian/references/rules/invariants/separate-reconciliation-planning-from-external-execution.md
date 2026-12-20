## Separate reconciliation planning from external execution

**Default:** For externally represented state that reflects current intent, separate the pure desired-vs-observed reconciliation planner from the external executor that performs HTTP calls and settles state.

**When:** Converging an external resource (such as a synced calendar event or remote record) on current desired state, excluding one-shot obligations (such as emails or payments) that need their own delivery identity. Keep planning pure when the next action is a real decision (treating unknown-after-timeout as distinct from absent), let the remote provider's conditional write arbitrate when available, and otherwise follow `invariants/assign-one-serial-writer-per-external-subject.md` and `invariants/never-stretch-a-transaction-across-an-http-call.md`; no mandatory planner type name is required.

Bad: One executor method interleaving HTTP calls, lock checks, and `if/else` branching to decide whether to create, update, delete, or recover an unknown remote event.
Good: A pure planner comparing desired and observed state to return the next action (including uncertain-outcome recovery), paired with an executor that runs the external call using remote conditional writes or one serial writer per subject.
