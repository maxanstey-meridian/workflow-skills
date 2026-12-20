## Keep the state change out of the decider

**Default:** Keep state construction out of the shared eligibility decider (`Refusal` and `Available`); when a transition has rule-governed state changes or owed external obligations, put eligibility (calling `Refusal` once if a decider exists) and transition planning (resulting domain state plus distinct owed obligations) in an immutable domain transition, leaving ordinary non-rule updates in the use case.

**When:** Writing a lifecycle decider or domain transition alongside `invariants/give-a-guarded-lifecycle-one-pure-decider.md`. Even a single changed field belongs in the domain transition when setting it carries a business rule (such as starting retention); keep persistence shapes out of Domain and omit obligation lists for ordinary assignments.

Bad: `BookingLifecycle.Apply(booking, action)` mixing state construction into the eligibility decider, or two cancellation use cases each checking `Refusal` and manually setting `Status`, `CancelledAt`, and `RetentionStartedAt`.
Good: The read model listing `Available` actions, while `booking.Cancel(…)` calls `BookingLifecycle.Refusal(…)` once for cancellation and returns either a refusal or the updated `Booking` (with retention started) plus any distinct owed obligations for Application to persist and execute.
