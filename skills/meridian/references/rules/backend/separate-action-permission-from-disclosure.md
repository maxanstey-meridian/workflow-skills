## Separate action permission from disclosure

**Default:** Model what an actor may do separately from what cross-resource existence, identifiers, or failure details they may learn, keeping collection visibility consistent before paging.

**When:** Any use case or read model that returns linked resources, delivery logs, audit trails, or failure summaries alongside `backend/apply-the-authorization-policy-at-the-endpoint.md` and `backend/apply-tenant-and-ownership-filters-on-the-server.md`. Have the use case apply the linked resource owner's disclosure rule rather than leaking internal reasons, and filter visible rows before paging; separate decisions may still share an implementation.

Bad: Returning a linked record's title and failure message in a delivery log to a reader who lacks permission to view that record, or filtering forbidden log rows out after fetching a page.
Good: Keeping an allowed delivery log row's outcome while withholding the linked record's title and failure detail when the reader cannot view it, and filtering forbidden log rows before paging.
