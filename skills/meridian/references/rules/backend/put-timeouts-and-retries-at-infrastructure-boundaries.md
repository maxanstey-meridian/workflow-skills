## Put timeouts and retries at Infrastructure boundaries

**Default:** Keep timeouts, circuit breakers, and safe transport retries in the adapter at the volatile boundary, and keep business compensation (such as refunds or reversal steps) in Application.

**When:** Adapters calling volatile external systems and use cases handling failed business steps.

Bad: A `for` retry loop inside a use case around `gateway.Charge`, or raising the HTTP client's retry count to avoid writing a business refund step.
Good: Transient HTTP timeouts, circuit breakers, and safe retries configured on the gateway adapter's HTTP client, while the use case calls `gateway.Charge` once and owns any refund or compensation step.
