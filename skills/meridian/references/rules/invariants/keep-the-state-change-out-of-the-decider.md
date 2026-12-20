## Keep the state change out of the decider

**Default:** Keep the decider focused on eligibility, let a pure domain transition determine what must change, and let the use case perform the I/O.

**When:** A business rule determines the consequences of an action. Check eligibility once through the shared decider where one exists (`invariants/give-a-guarded-lifecycle-one-pure-decider.md`). Return the new immutable state on success. Include a separate obligation only if the caller would otherwise have to reconstruct a business decision. Leave routine assignments and unconditional work in the use case.

Bad: Each caller checks eligibility, calculates the new balance, and decides whether a limit crossing requires a warning.
Good: The transition checks eligibility once and returns a refusal or the new balance with any required warning. The use case saves the balance and sends the warning.
