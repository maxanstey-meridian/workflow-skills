## Run one behaviour suite against fake and real adapter

**Default:** Where a fake could drift from the real adapter, run one shared behaviour suite against the fake and every real adapter; for third-party APIs that cannot run live in normal CI, pair shared caller-visible expectations with sanitised, representative wire fixtures exercised through the real adapter's protocol boundary and opt-in sandbox checks where feasible.

**When:** Any port with both a hand-written fake and a real adapter whose behaviour matters to callers. State honestly what was exercised — a missing sandbox never turns a port fake into provider evidence.

Bad: Testing `InMemoryFormRepository` on its own, or claiming an external storage fake proves real provider throttling without exercising the real adapter on representative wire responses.
Good: Running `FormRepositoryBehaviourTests` against both `InMemoryFormRepository` and `EfFormRepository`, and proving the same storage-throttling outcome against both the fake and the real adapter fed a sanitised 429 response alongside an opt-in sandbox smoke check.
