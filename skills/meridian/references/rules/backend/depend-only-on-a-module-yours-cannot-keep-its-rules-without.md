## Depend only on a module yours cannot keep its rules without

**Law:** Ask both ways whether X could keep its rules if Y had never been built: when only one needs the other, depend only that way; when neither needs the other, neither names the other (use a consumer-declared port bridged by a host adapter, storing opaque IDs at most); when both need each other, merge them — unless one mixes concepts at different lifecycle points, in which case split it.

**When:** Any two collaborating modules where one considers naming the other. Dependency direction is a domain fact, not a design choice; if two modules keep accumulating host-bridged ports, the boundary may be false — merge or redraw it first.

Bad: `CaseTypes` importing `Cases` to count cases; `Records` importing `Cases`' published query; or `Invoices` and `InvoiceLines` checking totals against each other as separate modules.
Good: `Cases` depending on `CaseTypes`; `Records` declaring a `CaseSummaries` port bridged by a host adapter over `Cases` (with an optional opaque `case_id`); and `Invoices` + `InvoiceLines` merged into one `Invoices` module (or a mixed-lifecycle module split into pinned definitions and instances).
