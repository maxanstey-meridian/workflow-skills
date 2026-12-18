## Fix a gap, never document it

**Law:** Fix a gap when this work caused it or promised it, and report any other gap as new work; never ask whether to fix it, and never record it in a decision record, invariants `Accepts`, changelog "known issue", README caveat, or code comment instead.

**When:** Meeting any fixable wrong, unenforced, or unchecked behaviour on the intended product surface: an unverified promise, an unguarded entry point, a false positive, or a rule holding only because no caller does X today. Synthetic or adversarial input combinations and explicit out-of-scope capabilities are not gaps; pre-existing gaps outside what this work caused or promised are always reported as new work rather than folded into the current slice.

Bad: An endpoint outside the tenant guard, "fixed" by a README line "admin routes are not tenant-scoped".
Good: The tenant guard applied to the endpoint.
