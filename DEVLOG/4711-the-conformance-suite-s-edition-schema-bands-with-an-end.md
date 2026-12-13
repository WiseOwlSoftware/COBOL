## Entry 4711 — 2026-12-12 11:15 PST — The conformance suite's edition schema: bands with an end, qualified ids, per-edition clauses and `{from: <edition>}` (kb/Work PB4683, slice S5)

**What it is.** Slice S5 of `docs/rearchitecture/DESIGN-conformance-suite.md` section 3.5, built from the design. Four mechanisms, each with one definition.

**The band.** `inventory-schema.json`'s `editions.run-through-last` is gone; `editions.band` says a band is a run with no gap
(`contiguous`) that ends at the newest edition or, for a rule the newest text lacks, at the edition its id is qualified with
(`ends-at-qualifier`). `Schema.editions_error(value, rule_id)` is the one validator and `EditionsError` in
`SpecTraceabilityInventoryDriftTests` its C# twin, both reading the schema entry; the two callers that validated a field without its
rule (`record_verdicts.py`, `grammar_findings_to_batch.py`) pass the id. No row uses a qualified id yet (S13 catalogues them), so the
inventory is unchanged and the drift test's planted rows are the witness.

**The qualified id.** `editions.qualifier` names the separator `@` and the editions that may qualify, 2002 and 2014: the held older
texts that print a rule 2023 lacks. `Schema.rule_id_error` refuses `@2023` (the unqualified id spelled twice), `@85` (a 1985 rule is the
1985 catalog's own `1985-` id) and a doubled qualifier. `generate.py` asks it of every id a test names, and `Inputs.folder_year` makes a
qualified rule's folder `<clause>@<edition>-<Name>` as a 1985 rule's already was.

**The per-edition clause.** The optional row field `clause-at` (`<edition>=<clause>;...`) in the schema's `row-fields` and the 2023
`adjudicated` list, read as `Row.ClauseAt` by the C# twin of the view and judged by `Schema.clause_at_error` (editions ascending, each
once, inside the band, none the newest, each clause a clause number and different from the row's `section`). The view passes the
rule's `section` to `row_field_errors`, which gained the `optional` arm.

**`{from: <edition>}`.** `Schema.expand_editions` is the one reader (list or `{from: E}`), `inventory_schema.from_form` and
`spell_placement` the one writer. A header's `accept`, a flagged line's `at` and a diagnosis's `refuse-at` and `warn-at` take it;
`generate.py` reads the diagnoses once at load (`expand_diagnostic_editions`), so no later reader meets a map. The generator now
refuses an `accept` or flag `at` list that is a run through the newest edition ("write {from: 2014}"), so an edition added later
inherits the test. The respell was one pass over the headers: 1,609 `accept` lists (1,531 in `cases/`, 78 in `wiseowl/cases/`)
and the one flagged `at`, bytes otherwise kept. The design's earlier count of 1,231 was of lists that name 2023; the refusal's
count is every run through the newest edition. The diagnoses stay lists until S7 respells them once.

**Readers and writers that read a header by text** were found by grep (`accept:` and `refuse-at`) and fixed to the one reader:
`PlaceTreeDriftTests` (the one C# reader of a header's text: its witness cases bound 370 of 947 until it read `{from: <edition>}`; `Passed 3 of 3` after), `clear.py` (`ACCEPT_85`), `rewrite.py` (`expected_outputs`), `reformat.py` (`_editions_written_for`, which would have unpacked the
map's key), and `lineage_reads.py` (`widen_case` and `widen_refusal` write through `spell_placement`).

**Re-probe.** The note was never started (11 attempts examined, each riding a PB4696 group). Both blockers have landed. The
generated manifests of the respelled tree and of main's are byte-identical (`generate.py --out` on both, `diff -rq` printed nothing),
so no test changed its editions. The status readings' input digests cover the test source, header included, so
`status_reads.py --record` re-recorded the four editions: 196 `inputs` lines changed and no `verdict` did; the 85 points record
(`wiseowl/points-inputs.json`) likewise re-recorded 140 input digests, and no point moved. The history readers (CODE READ LANDING,
WITNESS LOSS) load the schema of an older commit, which has no `band`, so `Schema` reads the band and qualifier entries when asked.

**Goldens.** A process slice with no program-visible rule, so its witnesses are the self-tests: `inventory_schema.py --self-test`
(legal and refused bands under qualified and unqualified ids, `@2023`, `@85`, a doubled qualifier, ten `clause-at` shapes),
`generate.py --self-test` (an `accept` list through the newest edition, `{from: 1974}`, a map with another key, a flag `at` list
through the newest edition, a qualified id accepted in its qualified folder inside its band and refused past it, in an unqualified
folder and as `@2023`; `expand_diagnostic_editions`), `test_reads.py` (widening a `{from: 2014}` placement and a gap), `test_clear.py`,
`test_rewrite.py`, and `SpecTraceabilityInventoryDriftTests.TheseChecks_ActuallyFail_OnAFabricatedInventory` over qualified ids. The 1,610 respelled headers are
the form's live use at every edition.

**PB4689 (S10)** was not started: it is a data campaign over 1,873 rows before it is a mechanism; the finding and its two-step retry
are `kb/Work/PB4689/2026-12-12-s10-sizing-after-s5.md`.

**Verdicts.** `python scripts/self_tests.py --only` over the seven touched self-tests GREEN; `dotnet test tests/WiseOwl.Cobol.Tests.RepoDrift
--filter SpecTraceabilityInventoryDriftTests` Passed 22 of 22; `generate.py --check` GREEN over 11,988 tests, 2,430 in the suites.

