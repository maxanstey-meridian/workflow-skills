## Add a type to enforce an invariant only when it earns its place

**Default:** Add a type for an invariant only when it rules out invalid states, centralises a legal transition, or owns a consistency boundary.

**When:** Modelling an invariant. If two types represent the same fact, weigh what each protects against the cost of mapping and keeping them in sync.

Bad: Adding a `PublishedFormId` wrapper that rules nothing out, or duplicating a validated range into a second unchecked type that must be kept in sync.
Good: Adding a `PublishedForm` (with no edit operation) or validated `DateRange` type that makes invalid states unrepresentable, and passing it directly.
