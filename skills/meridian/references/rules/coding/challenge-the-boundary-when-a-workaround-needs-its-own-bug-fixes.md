## Challenge the boundary when a workaround needs its own bug fixes

**Default:** When a change fixes an edge case inside a workaround, shim, or post-hoc filter — especially in a file that has grown across recent commits — stop and check whether moving the rule to the owning boundary eliminates the workaround instead of hardening it.

**When:** Writing or reviewing a fix in any codebase, including test harnesses.

Bad: Patching a third consecutive edge case inside an error-suppression helper because each local fix is clean and passes its unit tests.
Good: Replacing the error-suppression helper with a configuration or input change at the owning boundary and deleting the helper.
