## Write every check so it can fail

**Law:** Assert against an independent expectation or a relationship a plausible defect can violate; a check that cannot fail is a defect.

**When:** Every assertion, in any test or CI check. Comparing a stored value with itself (`const out = format(x); expect(out).toBe(out)`) can never fail; algebraic properties such as idempotence (`normalise(normalise(x)) === normalise(x)`) are valid because a second pass altering the result breaks them.

Bad: `const out = format(x); expect(out).toBe(out)`
Good: `expect(format(new Date("2026-01-05"))).toBe("5 January 2026")`, or an idempotence check `expect(normalise(normalise(x))).toEqual(normalise(x))`
