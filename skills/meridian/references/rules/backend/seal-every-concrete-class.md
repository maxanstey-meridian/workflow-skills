## Seal every concrete class

**Preference:** Mark every concrete C# class `sealed` unless it is explicitly designed for inheritance.

**When:** C# code (excluding structs, records that cannot or should not be sealed differently, interfaces, and abstract base classes).

Bad: `public class CreateFormUseCase`
Good: `public sealed class CreateFormUseCase`
