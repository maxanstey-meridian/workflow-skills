## Check operational completeness before buildability

**Law:** Before checking technical buildability, derive the concrete user task from `title` and `intent` alone, walk through data handovers, live-config edits, and ordinary external failure recovery assuming every piece is built as written, verify that `pieces` deliver every `journeys` entry's `outcome` and `proof`, and flag only gaps that break an existing or agreed product promise.

**When:** Reviewing a spec during cold read, before checking piece ownership, symbol claims, or proof falsifiability. Flag any `journeys` entry that could remain unfulfilled even if every piece were implemented exactly as written, any user-entered UI field with no reader or functional effect, any unspecified live-data behaviour after a config edit, and any ordinary external failure with no user-facing diagnosis or recovery path; hold the promise-versus-new-capability bar and check for an existing route, intentional boundary, or other legitimate consumer first.

Bad: Approving a spec whose `journeys` promises operators can inspect and retry a failed sync when its `pieces` only store an error badge and add an API round-trip test.
Good: Flagging the unfulfilled `journeys` entry and missing recovery step in `cold-read.yaml` before checking piece-level buildability, while leaving out unpromised feature wishes.
