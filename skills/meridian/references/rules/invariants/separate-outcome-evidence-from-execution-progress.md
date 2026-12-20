## Separate outcome evidence from execution progress

**Default:** Keep evidence about the external business outcome (confirmed, definitely refused, or uncertain) distinct from execution progress (waiting, running, or stopped) and staff recovery actions in storage and UI.

**When:** Any external side effect whose confirmation can be lost on a timeout or crash (such as payments, exports, or webhooks) alongside `invariants/never-blindly-retry-a-non-idempotent-operation.md`. Exhausting retries never proves definite refusal, and marking a failed job handled never proves delivery; model only the distinctions the product needs and have the server project the user-facing status without forcing three persisted enums.

Bad: Setting a delivery's status to `Failed` after a timeout exhausts retries, or flipping it to `Delivered` when an operator marks the incident handled.
Good: Recording `Outcome = Uncertain` with `Execution = Stopped` after an unconfirmed timeout, and recording staff acknowledgement separately as `Recovery = MarkedHandled` so the UI never claims proven delivery or rejection.
