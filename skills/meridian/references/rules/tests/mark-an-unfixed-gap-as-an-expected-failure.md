## Mark an unfixed gap as an expected failure

**Default:** When a test hits a reported unfixed gap, allow only the identified tracked failure to count as expected (never skip it) so unrelated failures and unexpected passes still fail the suite; leave the test red if the framework cannot distinguish them.

**When:** Tests asserting intended behaviour not yet met. Blanket marks such as Playwright's `test.fail()` swallow an unrelated setup failure (e.g. a broken login) as a passing expected failure.

Bad: `test.skip("rounds half up", ...)` or a blanket `test.fail(...)` that passes when setup throws before the rounding assertion.
Good: A scoped expected-failure mark that matches only the tracked failure (e.g. `@pytest.mark.xfail(reason="issue 412", raises=RoundingMismatchError, strict=True)` when only the tracked mismatch raises `RoundingMismatchError`), or leaving the test red when the runner cannot isolate the tracked failure.
