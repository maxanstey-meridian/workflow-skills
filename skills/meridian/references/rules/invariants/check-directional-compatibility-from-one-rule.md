## Check directional compatibility from one rule

**Default:** When a configurable source supplies a destination, compare what the source guarantees against what the destination accepts in one directional compatibility check shared by UI offers and publish validation.

**When:** Configurable mappings, workflow bindings, or connector inputs where a wider source cannot guarantee a narrower destination (for example, unrestricted text feeding a postcode, or optional text feeding a required field). Distinguish guaranteed, impossible, and runtime-dependent outcomes (letting the destination decide whether runtime checks are supported), compute offers and publication validity from that single server rule, and preserve runtime validation.

Bad: An editor dropdown offering an optional text field for a required destination that has no missing-value fallback or runtime check, while publish validation runs a separate check that rejects or misses it.
Good: One server-owned compatibility function comparing source guarantees against destination requirements (returning `Compatible`, `Incompatible`, or `RequiresRuntimeCheck`), excluding that optional field from both editor offers and publication.
