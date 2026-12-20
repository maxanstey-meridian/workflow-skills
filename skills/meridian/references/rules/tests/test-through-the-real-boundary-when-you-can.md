## Test through the real boundary when you can

**Default:** Test cross-boundary behaviour through the real wiring and flow rather than an isolated unit with mocked wiring, and establish cross-module prerequisites through the owning module's real flow rather than seeding internal tables that bypass its invariants.

**When:** Behaviour spanning a use case and its adapters, a page and its composables, or one module depending on another module's accepted state. An application entry point or owner-supplied flow helper is fine when HTTP is incidental; for recovery or race tests, create the reachable baseline normally and inject only the exceptional state unreachable through the API.

Bad: A controller test mocking the use case, or an integration test inserting a raw published-definition row into another module's table to skip its publish validator.
Good: One test driving setup through the owning module's publish flow (or host API), exercising the real boundary, and reading the durable outcome back.
