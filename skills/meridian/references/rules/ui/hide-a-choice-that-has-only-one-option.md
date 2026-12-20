## Hide a choice that has only one option

**Default:** Hide a dropdown whose only option is its current default (using `v-show` in Vue to preserve state and stating the default as text if not obvious), keep target pickers and lone stale "(unavailable)" saved values visible, and pre-select a single candidate only when a required choice is empty and safe.

**When:** Controls and target pickers (stage, list, column, library) with one option or one candidate. Never silently overwrite a saved destination that has become unavailable; keep it visible until the user explicitly replaces it.

Bad: Showing a "Date format" dropdown with only "Day, month, year", hiding a single-column target picker, leaving a safe empty required "Library" dropdown blank, or silently replacing a stale saved destination with the sole remaining library.
Good: Plain text "Dates are shown as day, month, year" (`v-show` until a second format exists), keeping the single-column target picker visible, pre-selecting the sole library when empty and safe, and showing a stale saved destination as "(unavailable)" until replaced.
