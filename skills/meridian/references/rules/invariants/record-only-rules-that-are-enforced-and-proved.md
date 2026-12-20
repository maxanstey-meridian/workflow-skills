## Record only rules that are enforced and proved

**Default:** Add an `invariants.yaml` entry only when the rule is both enforced and proved, listing bare authoritative `owner` symbols and the narrowest `proof` checks after confirming each proof fails if its owner stops enforcing the rule, and never loosen the schema for unproved rules.

**When:** Writing or editing an `invariants.yaml` entry. `owner` lists only authoritative enforcing boundaries (`Type`, `Type.Member`, SQL trigger/index/constraint name, analyzer ID, or config path — using the EF configuration type for unnamed indexes, the options type for config keys, and the contract, controller, or use case for HTTP routes, omitting downstream UI and read-model helpers). `proof` lists the narrowest failing test or build check (`TestClass.TestMethod`, `TestClass`, `File.feature`, `*.spec.ts`, `*.nuxt.spec.ts`, or build/analyzer config path), never prose; open both and verify losing enforcement breaks the check, because an unbacked claim is worse than no entry.

Bad: Adding an entry with `proof: []`, listing a UI helper in `owner`, or citing `PublishFormTests` from memory when those tests never try to edit a published form.
Good: Writing the guard and failing test first, confirming `EditFormTests.EditPublishedFormIsRejected` fails when the guard in `EditFormUseCase` is removed, and listing both bare symbols.
