## Entry 4525 — 2026-12-08 10:39 PST — Conformance suite S9: the row fields, what a row owes and the completeness report's axes; The planner's oversize split no longer bins a free member unit beside a held one (PB6915)

### Conformance suite S9: the row fields, what a row owes and the completeness report's axes

kb/Work PB4688 (DESIGN-conformance-suite.md section 6.1, section 4.1). No COBOL semantics change: the slice is the suite's
bookkeeping, so it carries self-tests and the design's measured figures rather than a golden.

**The row fields.** `restricts`, `restricts-by`, `identified-as` and `enumerates` are four new adjudicated fields of the 2023
store. The schema's `row-fields` object is their one rule (kinds that carry them, legal values, `restricts-by` present exactly
when `restricts` is `yes`); `Schema.row_field_errors` applies it and the inventory view refuses a rule of such a kind that lacks
one, so the 1,919 SR, FMT and DOC rules were decided in one `record_verdicts` batch (a record naming only row fields keeps the
verdict, notes and witnesses: `ROW_FIELDS` are neither witness nor statement fields). The C# twin `TraceabilityInventory.Row`
carries the four fields, because the schema's adjudicated list and the row type must name the same fields.

**The seed.** `scripts/spec/row_fields.py` proposes each decision: `restricts` from the first restricting form the text carries,
`identified-as` from the heading the rule stands under, `enumerates` from `implementor-defined.json`. The review read the 246 SR
rows it called `no` and the 47 it matched by a weak pattern; nine decisions overrode it (two `no` to `yes`, seven `yes` to `no`).
Result: 1,151 of 1,375 SR rows restrict (design estimate: at least 1,010), all of them syntax rules; 65 SR rows sit outside a
Syntax rules heading and are rules of syntax when they restrict. The generator now refuses an `implementor-defined.json` entry
whose row `enumerates` something else, so the values have one home until S16 deletes the file. What was not done: an independent
refuter over the decisions, which the design asks for, and the row fields of the 1985 and 2002 catalogs.

**Obligations and the report.** `obligations.owed` derives a row's obligation from its kind and row fields (a flagged test for an
FMT row and for an SR row that restricts and is a syntax rule; a test per enumerated DOC value) and `RowFacts` carries it.
`completeness.py` is the report's one home (it was in `generate.py`) and adds the WiseOwl-only split, polarity and
newly-measured-scope axes; `conformance-suite/measured-scope.json` is the empty registry S13, S14, S19 and S20 fill. Measured on
2023: 3,429 WiseOwl-only rows; of the rows owing an accepted and a flagged test, 331 have both, 122 only the accepted, 735 only the
flagged, 185 neither.

**Tests.** `generate.py --check` GREEN; `generate.py --self-test`, `inventory_view.py --self-test`, the obligations, completeness
and row_fields self-tests PASS; RepoDrift `SpecTraceabilityInventory|InventoryEditionsSentence|DerivedVerdict`: 62 passed.

**Branch review round 1 (train-20261208T164656Z).** R1-1: the view refuses a new SR, FMT or DOC rule until its row fields are
decided, but `record_verdicts.validate` refused the cure, a record of the row fields alone on a row with no verdict (the
witness-only rule). It now takes such a record (`is_row_fields_only`), checks it by `Schema.row_field_errors`, and the row
stays a GAP; the row_fields self-test's case 05 plants the new rule. R1-2: the refuter, the 65 non-Syntax-rules SR decisions
and the AR exception-condition obligation were deferred in prose only; decision PB6924 records the deferral and open note
PB6925 carries the work.

### The planner's oversize split no longer bins a free member unit beside a held one (PB6915)

`clusters._split_by_member`, step 1 of `pack_by_cost`, filled bins first-fit with no hold check, so a free member unit could
share a group with a unit that running work holds, and the planner parked both. Step 2 already kept them apart (branch
review R1-3). Now the split takes the same hold predicate, and a held unit and a free one never share a bin. Self-test
`test_pack.py` case 036 is RED on the old code and GREEN on the fix.

Found by the 2026-12-08 wave unit, whose plans (campaign PB3160 and the fix lane, wave 20262384) both came back with
0 groups. The fix does not change that outcome. 23 of the 30 candidates are held on their own by running work, and the
other 7 are linked to held clusters through whole-file claims, so the planner correctly parks them. The printed hold
reasons named one group-level hit for every note; that is PB6916.

