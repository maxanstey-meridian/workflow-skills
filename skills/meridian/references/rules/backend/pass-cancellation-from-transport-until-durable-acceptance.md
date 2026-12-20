## Pass cancellation from transport until durable acceptance

**Default:** Propagate request cancellation from the transport layer through Application to every adapter call up to durable acceptance, and give post-acceptance owed work and settlement a bounded lifetime independent of the caller.

**When:** .NET and TypeScript backends.

Bad: `await http.GetAsync(url)` ignoring the request token before acceptance, or passing the caller's request token into a post-commit settlement or outbox flush so a client disconnect aborts owed work.
Good: `await http.GetAsync(url, cancellationToken)` on request-scoped work up to durable acceptance, and a separate bounded timeout token (linked to host shutdown, not the HTTP request) for post-acceptance settlement.
