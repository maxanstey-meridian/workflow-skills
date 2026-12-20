## Branch on the error channel, not on data

**Tooling:** Branch on `response.status` or `error` from `{ data, error, response }` — never on `data` truthiness (valid payloads include `false`, `0`, `""`, and `null`) — and reserve `try`/`catch` strictly for network or transport failures.

**When:** Calls to a generated Rivet `openapi-fetch` client.

Bad: `if (!result.data) return null` or `try { … } catch (e) { if (e.status === 404) … }`.
Good:
```ts
const result = await client.GET("/api/mappings");
if (result.response.status === 404) return null;
if (result.error !== undefined) return { ok: false as const, error: result.error };
return { ok: true as const, data: result.data }; // catch only unreachable-server errors
```
