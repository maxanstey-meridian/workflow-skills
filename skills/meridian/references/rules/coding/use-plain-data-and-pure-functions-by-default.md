## Use plain data and pure functions by default

**Default:** Prefer immutable domain models and composition over inheritance, put pure operations intrinsic to a value or entity on that immutable type where the language supports it (keeping plain types with colocated pure functions in TypeScript), and use pure functions for decisions spanning several concepts.

**When:** Any stack (`sealed record` in C#, plain `type` with colocated functions in TypeScript). Keep domain models free of mutation, inheritance hierarchies for behaviour, I/O, dependency injection, and persistence entity coupling.

Bad: An `abstract class BaseBooking` with mutable subclasses, or a use case manually assembling cancellation fields and retention timestamps that belong to `Booking`.
Good: An immutable `Booking` record with `booking.Cancel(cancellation, calendar, now)` (or `cancelBooking(booking, cancellation, calendar, now)` in TypeScript).
