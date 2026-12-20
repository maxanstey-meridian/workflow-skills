## Assign one serial writer per external subject

**Default:** Prefer remote arbitration (ETag, conditional write, or versioned upsert) when updating an external system; when the remote API cannot arbitrate, serialise work by the narrowest subject (never a whole tenant) and still reconcile uncertain or late effects because an expired lease cannot stop an in-flight request.

**When:** Background workers that create, update, or delete state in a third-party API outside a database transaction (`invariants/never-stretch-a-transaction-across-an-http-call.md`).

Bad: Two workers racing over HTTP against an unversioned external API, or assuming a lease prevents a stalled worker's late HTTP request from landing after expiry.
Good: Using the remote API's ETag/versioned upsert where supported; otherwise keying a partitioned queue, broker session, or lease by the narrowest subject, keeping idempotency keys for retries of one write, and re-reading remote state to converge it onto current intent when an uncertain or late write lands.
