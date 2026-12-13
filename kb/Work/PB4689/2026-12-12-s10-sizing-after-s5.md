## 2026-12-12 - S10 is unblocked by S5 and PB4696, and is a data campaign before it is a mechanism (wave 20262473, group A)

**Finding.** PB4683 (S5) landed in this wave's branch, and PB4696 (S17) landed on 2026-12-11, so S10's `blocked_by` edges are
met. S10 was not started in the same group, for a reason of size, not of order: its mechanism is small (`facility.py` resolving
`construct:<id>`, `function:<NAME>` and `word:<WORD>` through `tests/version-matrix/constructs/`, `intrinsic-introductions.json`
and `reserved-words.json`; a `facility` row field beside S5's `clause-at`; the `band ⊆ window` drift test; `constructs` derived
through a test's rules in `placement.py`), but the field it adds is owed by 1,873 rows (design section 3.5), each decided by
reading the rule against a construct, function or word of the registry. Only the 381 clause-15 rows follow mechanically (the
function of a section, which `SpecTraceabilityInventoryDriftTests` already derives from the standard's headings as its `functionOfSection` map);
the other 1,492 are an adjudication with a refuter, in the shape PB6925 used for the row fields. Writing the mechanism without
the population leaves a required field empty on 1,873 rows, and writing it as optional makes the drift test vacuous.

**The retry.** Two steps, one group each. First `facility.py`, the `facility` row field (optional until populated, so the view's
refusal turns on only when the population is complete) and the 381 clause-15 rows through the section-to-function derivation,
with the drift test over those. Then the 1,492 other rows by fleet adjudication from the construct registry's `citation` fields and
the rules' clauses, each decision with its refuter (`row_fields.py`'s DECISIONS file is the shape), after which the field becomes
required and `placement.py` derives `constructs`. S5's `Schema.row_field_errors` already carries the `optional` arm the first step needs (`clause-at` uses it); S11 to S13 (PB4690 to PB4692) follow the second.
