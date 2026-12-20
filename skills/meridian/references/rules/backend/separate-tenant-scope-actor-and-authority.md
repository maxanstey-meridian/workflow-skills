## Separate tenant scope, actor, and authority

**Law:** Establish who is acting, the applicable tenant or resource scope, and the authority granted for the operation separately; selecting a tenant never grants human permissions, and background or system work must never be stamped with a human role (such as `Owner`) to establish scope.

**When:** Any authenticated request, delegated command, scheduled job, or cross-tenant system worker. Keep the Law semantic rather than mandating a fixed three-type wrapper: give system work explicit authority for the specific accepted operation (or scheduled task) it executes, preserve any human initiator for audit without fabricating one for autonomous jobs, and decide explicitly whether accepted work survives a later role change.

Bad: A background worker assuming an `Owner` role just to select a tenant so repository filters and use-case checks pass.
Good: A worker operating within the target tenant with authority granted solely for the accepted delivery job, with no human role attached.
