## Use an aggregate only for one atomic boundary

**Law:** Use an aggregate only when several facts must change together as one atomic consistency boundary; several fields taking part in one validation do not justify one.

**When:** Modelling domain state on the backend. An aggregate is a group of objects saved and checked as one unit; ask which facts must change atomically and what precedence resolves conflicting claims before choosing a mechanism, as a database constraint, conditional write, or short transaction often suffices without an aggregate root.

Bad: An `Order` aggregate root built because `start` must be before `end`, or leaving competing capacity claims without a defined consistency boundary and winner rule.
Good: A pure validation or value object for `start < end`, and an explicit consistency boundary with defined claim precedence enforced by the smallest atomic write mechanism.
