## Give each product capability its own module

**Default:** Create a module for each real product capability with its own language, workflow, or lifecycle — never for an infrastructure concern, helper, or detail of another module — and translate at module boundaries when the same term means different things.

**When:** Deciding whether code deserves a new module (`Modules/` or `src/modules/`) or whether an internal boundary is leaking overloaded vocabulary. Respect published contracts, consumer-owned ports, and shared kernels; translate only where meanings actually differ.

Bad: `Modules/Email/` called by every module with no product behaviour, or a billing module reusing an onboarding module's `Account` term where billing means a distinct payer with different rules.
Good: An email port in each sending module backed by one host adapter, and a `Billing` module defining its own `Payer` concept mapped at its boundary.
