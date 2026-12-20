## Mark a breaking change in the commit footer

**Tooling:** Add a `BREAKING CHANGE:` footer whenever existing consumers must change (published package API, stored data shape, renamed or removed file or heading others cite, command arguments or output format); compatible additions retain their ordinary version bump.

**When:** Any commit that requires existing consumers to change.

Bad: `refactor(api): rename the orders endpoint` with no footer, or adding `BREAKING CHANGE:` to a backwards-compatible new optional field.
Good: `refactor(api): rename the orders endpoint` with `BREAKING CHANGE: /orders is now /api/orders; update client base paths`, and a plain `feat(api): add optional priority field` with no breaking footer.
