## Reconsider the design after implementation

**Default:** Before declaring an implementation complete, reconsider its design using what building it has revealed — identifying concepts left implicit, responsibilities spread across multiple places, decisions made more than once, and complexity a better representation would eliminate — and apply earned simplifications while preserving required behaviour.

**When:** Completing or reviewing an implementation on any stack, including work built from a detailed spec.

Bad: Retaining the first working design because it satisfies the spec and passes its checks, despite discovering that several parts of the implementation must change together to express one rule.
Good: Revisiting the implementation as a whole, bringing related behaviour and data together under their natural owner, removing unnecessary machinery, and retaining straightforward procedural code where further abstraction earns nothing.
