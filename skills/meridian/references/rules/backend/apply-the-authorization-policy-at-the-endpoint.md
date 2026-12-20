## Apply the authorization policy at the endpoint

**Law:** Enforce authentication and the named authorisation policy on every protected endpoint in every environment, explicitly mark public routes in both the host and transport contract, and make resource- or state-dependent decisions in the use case rather than a controller.

**When:** Every endpoint, including public routes such as sign-in and health checks. ASP.NET: `[Authorize]`, `AuthorizeFilter` in `MvcOptions.Filters`, `.RequireAuthorization()`, or a fallback policy for protected routes; `[AllowAnonymous]`/`.AllowAnonymous()` and the contract's anonymous marker (`.Anonymous()`/`[RivetAnonymous]`) for intentionally public routes. OpenAPI security declarations enforce nothing; host authorisation does.

Bad: `if (settings.AuthEnabled) group.RequireAuthorization("Editors")`, an unmarked public sign-in route, or ownership checked in the controller.
Good: `.RequireAuthorization("Editors")` unconditionally on protected routes, `.AllowAnonymous()` plus `.Anonymous()` on public sign-in, and ownership checked in the use case.
