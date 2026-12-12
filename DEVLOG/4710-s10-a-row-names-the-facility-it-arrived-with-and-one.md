## Entry 4710 — 2026-12-12 11:13 PST — S10: a row names the facility it arrived with, and one resolver holds every window

**Mechanism.** DESIGN-conformance-suite.md §3.5 asks that a rule starting after 85 stand on the facility that arrived with it, so that
moving a window re-dates every row it bounds. Before this the windows were read three ways: `generate.py` read `constructs/` into
its own `(start, end)` pairs, `IntrinsicCatalog` windows were checked by a function-only drift test, and the SCREEN rows by a
second one that read the A.4.2 notes.

**Re-probe.** `facility.py` did not exist; no row held a `facility`. 2,301 of 4,214 rows start after 85 (the design's 1,873 was
measured earlier); a citation-prefix match of rows to constructs picked `label-records-removed-2002` for every 13.18 clause, so the
seed names a construct only by the rule's subject, and a hand decision otherwise.

**Fix shape.**
- `scripts/spec/facility.py`: `Registry.window(facility)` reads `constructs/`, `intrinsic-introductions.json`, `reserved-words.json`
  and answers the set of editions (a word reserved, released and reserved again keeps a gap); `problems` is `band <= window`.
- `scripts/spec/facility_seed.py`: the proposal (decision, clause 15 function, construct named by the subject), and `--review`.
  `tests/version-matrix/facility-decisions.json` holds 25 clause decisions and 3 `none`, each with its `why`.
- `facility` is a schema row field (every kind, `optional`), seeded by `row_fields.py`, written through `record_verdicts` (1,114 rows:
  597 construct, 517 function; 152 distinct facilities) and held by the ROW FIELDS audit. The C# twin reads it
  (`TraceabilityInventory.Row.Facility`).
- `SpecTraceabilityInventoryDriftTests.EveryFacility_ResolvesAndHoldsItsRowsBand` reads the compiler's own registers and replaced
  the function-only `EveryFunctionRule_StartsNoEarlierThanItsFunction`; every row of a clause 15 function section must name that function.
- `conformance-suite/harness/placement.py` derives a test's facilities from its rules and declared constructs and refuses an accepted
  edition outside any window; `generate.py` lost its own construct windows and reads through it.

**Goldens and tests.** `generate.py --self-test` gained a `facility` refusal arm; self-tests of facility, facility_seed, placement and
row_fields; `generate.py --check` GREEN over the 11,951 real tests (no test newly refused). No conformance-suite case: the slice adds
no program behaviour.

**Rows re-verdicted.** None (`record_verdicts` GAP 0 to 0; 1,114 store files gained `facility`).

**Findings.** 17 rows whose stored band precedes their construct and 3 `none` decisions (kb/Work/PB4689/2026-12-11-s10-landed.md);
1,362 rows name no facility yet (S11 gives them an edge, S13 adds constructs).

**Self-review.** Architecture: resolver, seed and placement are three modules, the harness imports only the resolver (the seed's
decisions file read stays out of the conformance-suite build target). Duplication: the three window readings are one. Performance:
registers are read once per process. Looked for a seed that stores a wrong facility silently: a proposal outside its window is not
stored, and the decision/function steps make that finding RED.

