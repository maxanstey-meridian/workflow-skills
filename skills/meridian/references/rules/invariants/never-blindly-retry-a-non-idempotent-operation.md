## Never blindly retry a non-idempotent operation

**Law:** Retry an operation only when replay is safe (idempotent) or non-execution is certain; reconcile uncertain side effects instead of re-issuing them.

**When:** Any retry, in an adapter, a client, a job, or a library's configuration.

Bad: A retry policy re-issuing `POST /payments` after a read timeout without an idempotency key, risking a double charge when a late response lands.
Good: Sending `POST /payments` with a provider-honoured idempotency key (safe replay), or querying the provider to settle a confirmed charge without resending while keeping an absent-but-in-flight charge pending; retrying blindly only on confirmed pre-execution non-execution such as a refused connection.
