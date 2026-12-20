## Name when each mutable dependency binds

**Default:** State explicitly when each mutable dependency binds — definition publication, consumer version pin, occurrence acceptance, live runtime execution, or current reader permission — wherever change between those moments affects the outcome.

**When:** Any feature combining versioned definitions, scheduled or queued work, runtime settings, and access checks alongside `backend/publish-shared-definitions-as-immutable-versions.md` (which already requires consumers, including drafts, to pin shared definition versions). Ask only where change between moments matters; do not inventory every field or invent a platform-wide binding-time enum.

Bad: A draft follows the latest template until publication, and a queued send reads the latest values again at execution.
Good: The draft pins template v3 when selected and keeps it until an explicit upgrade, the send captures its inputs at acceptance, credentials read live at execution, and outcome display checks the current reader's permissions.
