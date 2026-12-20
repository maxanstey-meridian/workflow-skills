## Model varying rules as an explicit domain policy

**Default:** When related business rules vary independently by configuration or tenant or must stay explainable, model them together as an explicit immutable domain policy rather than scattering branches or building a strategy interface per variation.

**When:** Backend domain code where the same operation varies by a coherent set of terms (such as notice windows, retention periods, or approval thresholds); keep a fixed single-branch rule simple. A policy owned by one versioned definition travels inside that version, a shared policy follows `backend/publish-shared-definitions-as-immutable-versions.md` (immutable pins, including in drafts), live settings stay live, and historical explainability retains effective inputs or a stable reference without mandating a policy table.

Bad: Three use cases reading scattered nullable columns on a calendar record with inline defaults, or an `ICancellationPolicyStrategy` hierarchy for two numeric thresholds.
Good: An immutable `CancellationPolicy(MinNotice, RetentionWindow)` passed into `booking.Cancel(…)`, travelling inside its owning versioned definition or pinned by version when shared.
