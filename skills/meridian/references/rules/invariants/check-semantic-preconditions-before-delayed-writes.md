## Check semantic preconditions before delayed writes

**Default:** When a delayed result depends on earlier facts still holding, enforce those facts and the precedence of intervening destination edits at the write so stale results are superseded while unrelated edits survive.

**When:** Background jobs, external lookups, or callbacks that compute a result from earlier state and write it back later. Distinguish replaying an accepted snapshot (stable retries), recomputing current intent, and applying a conditional result; only the third requires comparing the relevant original facts and deciding precedence for edited destination fields. Enforce that decision with a conditional write, constraint, or transaction covering those facts (`invariants/let-the-write-decide-never-a-check-before-it.md`) — a concurrency token loaded after the external call misses edits made during the call — and define what supersession means for dependent work.

Bad: Reloading the record after an address lookup returns, validating the schema, and overwriting the postcode using only the freshly loaded row version even though staff changed the street address during the lookup.
Good: Checking at the conditional write that the lookup's input address still matches (and honouring any manual destination-field edit), superseding the stale lookup when the address changed while letting an unrelated phone-number edit survive.
