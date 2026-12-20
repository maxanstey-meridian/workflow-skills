## Run the coverage and drift gates

**Tooling:** Run Rivet's coverage (`--check` without `--output`) and generated-output drift (`--verify`) CI gates, and prove routing, serialisation, or host exception-handling changes with real-host HTTP tests (including Azure Functions).

**When:** Repos using Rivet. Generation, static coverage, drift verification, and real HTTP behaviour are separate checks — Rivet does not verify runtime JSON shape, validation, request parsing, optional headers, auth policies, or file bytes, and native results bypass its checks.

Bad: CI that only regenerates the client, or shipping a route-prefix or host exception-handling change on a green `--check` alone.
Good: CI failing on either `--check` or `--verify`, plus real-host HTTP tests covering transport and host behaviour changes.
