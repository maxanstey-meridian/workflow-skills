## Dispatch domain events in process without a queue

**Default:** A domain event is an in-memory fact produced by a domain decision; collect and dispatch it explicitly in process, and add durable messaging only for obligations that must survive a process crash or cross a process boundary.

**When:** .NET and TypeScript backends.

Bad: `FormPublished` sent through a message broker to an in-process projection handler, or a crash-sensitive post-commit notification dispatched only in memory.
Good: The use case collecting `FormPublished` and calling the in-process handler directly, while writing durable cross-process or crash-surviving obligations via an outbox and queue.
