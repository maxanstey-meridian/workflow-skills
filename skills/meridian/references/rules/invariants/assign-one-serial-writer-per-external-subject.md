## Assign one serial writer per external subject

**Default:** When reconciling one subject against an external system that cannot arbitrate concurrent writes (no ETag, conditional write, or versioned upsert), assign a single serial writer keyed by the narrowest subject (partitioned queue, broker session, workflow instance, or non-transactional lease — never a whole tenant) rather than letting workers race over HTTP and merging conflicting remote side effects locally.

**When:** Background workers that create, update, or delete state in a third-party API outside a database transaction (`invariants/never-stretch-a-transaction-across-an-http-call.md`). When the external API supports conditional writes or idempotent versioned upserts, let the remote write arbitrate instead.

Bad: Two workers concurrently creating and updating the same external resource over HTTP, with a local CAS merge loop trying to reconcile conflicting remote IDs and states afterwards.
Good: Keying a partitioned queue, broker session, or non-transactional lease by the narrowest subject so one worker reconciles at a time, while keeping idempotency keys for retries.
