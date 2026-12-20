## Rule out an invalid value with the smallest tool

**Default:** Rule out invalid values with the smallest tool that suffices: a precise static type or discriminated union, runtime schema validation or a parser at untrusted boundaries, and a small immutable value object when it prevents invalid construction or updates or removes repeated enforcement across recurring constrained values or coupled pairs.

**When:** Any value whose shape, range, or pairing can be invalid, on any stack. Keep a parser or narrower static type when that settles validity; give coupled pairs (such as intervals, money, or rule paths) a value object whose factory or constructor cannot be bypassed by an unguarded public constructor or unrestricted `with`-expression, and do not wrap a primitive merely because its name recurs.

Bad: Wrapping every integer in a `Quantity` class, or scattering `start < end` checks across five helpers because an interval is passed as two raw timestamps.
Good: `quantity: number` validated once by the request schema, and an immutable `TimeInterval` whose `Create(start, end)` enforces `start < end` once for every caller.
