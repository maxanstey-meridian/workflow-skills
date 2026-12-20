## Give every different outcome a test

**Default:** Prove every materially different outcome once at the cheapest honest level — extending an existing test before adding a new one, avoiding duplicate assertions across layers, and deleting tests your change makes redundant only after confirming no unique regression case is lost.

**When:** Any change adding, moving, or replacing tested behaviour. Multiple branches yielding one outcome do not each need a separate test, and wiring tests do not cover the use case behind them.

Bad: A new endpoint with only a happy-path test, a browser test repeating a use-case test's assertions, a new file copying 40 lines of setup for one extra field, or leaving behind a unit test for an inlined helper.
Good: Extending the existing suite to cover 404, 422, and success at the cheapest honest level, and deleting truly redundant tests in the same change once unique regression coverage is verified elsewhere.
