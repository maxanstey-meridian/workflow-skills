## Fix a gap, never document it

**Law:** Fix a gap when this work caused it or promised it, and report any other gap as new work; never ask whether to fix it, and never record it in a decision record, invariants `Accepts`, changelog "known issue", README caveat, or code comment instead.

**When:** Meeting any fixable wrong, unenforced, or unchecked behaviour judged against promised behaviour — including required rejection of hostile or malformed inputs on the intended product surface. Explicit out-of-scope capabilities are not gaps; pre-existing gaps outside what this work caused or promised are always reported as new work rather than folded into the current slice.

Bad: An endpoint outside the tenant guard, or a promised input boundary accepting hostile payloads, "fixed" by a README caveat.
Good: The tenant guard or input rejection enforced at the boundary when caused or promised by this work, and unrelated pre-existing gaps reported as new work.
