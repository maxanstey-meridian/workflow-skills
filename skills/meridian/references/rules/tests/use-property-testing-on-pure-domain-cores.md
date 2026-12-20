## Use property testing on pure domain cores

**Default:** For pure rules over large input spaces, test generated inputs or action sequences against an independent property or a simple reference model in bounded, deterministic runs.

**When:** Examples alone leave important combinations untested. Check what the input requires so a plausible but wrong result can fail. Prefer a simpler model to duplicating the implementation. Exhaust small tables directly, pin seeds and case counts in CI, keep examples that explain policy, and test runtime guarantees through real adapters.

Bad: Checking only that a sort produces ordered output. Returning an empty list always passes.
Good: For each generated list, check ordering and verify that every input value occurs exactly as often in the output, with no extra values.
