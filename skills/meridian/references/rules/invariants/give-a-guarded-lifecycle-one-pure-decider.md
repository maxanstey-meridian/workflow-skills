## Give a guarded lifecycle one pure decider

**Default:** Give an entity one pure decider taking plain state and time (no I/O) that answers `Refusal` and derives `Available` actions from it when all four fit criteria hold (small closed state set, multiple state-dependent user actions, needed by several use cases and the page, and I/O facts loaded first); when any criterion fails, use a smaller tool.

**When:** Server domain code. Fit is structural: a live bug or page/server drift shows where a decider would have helped, not that one fits. Smaller tools when a criterion fails: an inline guard (+ read-model flag if needed) for one action in one place; a read-model flag for a single yes/no; a plain pure function for 1–2 callers with no action list; conditional writes/constraints for system-driven transitions; a closed type mirroring external states; or the DB alone when it expresses the whole rule.

Bad: Four use cases and a page duplicating `if (record.Status ...)` guards, `Refusal(recordId, action)` reading the DB and `DateTime.UtcNow`, or a `DeliveryLifecycle` decider for scheduler-driven retries.
Good: A conditional `UPDATE ... WHERE status = 'pending'` for scheduler retries, and one pure `RecordLifecycle` with `Refusal(RecordState record, RecordAction action, DateOnly today)` and `Available` derived from it:
```csharp
public enum RecordAction { Amend, Extend, Suspend, Reinstate, Revoke, Surrender }
public enum RecordRefusal { Anonymised, Lapsed, Ended, AlreadyThere }

public static class RecordLifecycle
{
    public static RecordRefusal? Refusal(RecordState record, RecordAction action, DateOnly today);

    public static IReadOnlyList<RecordAction> Available(RecordState record, DateOnly today) =>
        Enum.GetValues<RecordAction>().Where(a => Refusal(record, a, today) is null).ToList();
}
```
