## Mutate the named source files from the test project

**Tooling:** Run Stryker.NET via one repo command from the test project's folder, mutating only named unit-testable source files (`-m <file>`); never run from the solution folder or select mutants with `--since`.

**When:** Any .NET repo's mutation command. From a solution folder, Stryker treats every changed file as a test file, so `--since` retests all mutants on a README/JSON edit. Avoid `!` patterns in `since.ignore-changes-in` (Stryker 5.1 can ignore C# files and pass vacuously). When the Stryker config filters to unit tests, skip integration-only and wiring files in the wrapper (such as migrations, EF repositories and configurations, controllers, DI modules, and contracts), because `tests/run-adapter-tests-on-the-production-database-engine.md` and `tests/fake-the-port-never-the-database.md` forbid unit-testing DB adapters against fake databases — mutating them against a unit-only filter floods the report with `NoCoverage` and buries real survivors.

Bad: `dotnet stryker --since:<commit>` from repo root retesting all 877 mutants after a README edit, or passing `*Controller.cs` and `Ef*Repository.cs` into a unit-test-only Stryker run.
Good: `tools/mutate.sh` skipping migrations, controllers, EF persistence, modules, and contracts, changing into the test project folder, and running `dotnet stryker -f stryker-config.json -m <file>` on each unit-testable file.

Links: [stryker-net issue 3331](https://github.com/stryker-mutator/stryker-net/issues/3331)
