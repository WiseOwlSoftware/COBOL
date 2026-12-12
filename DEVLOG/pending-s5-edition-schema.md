## S5: the edition schema (a band is a start and an end, `{from: <edition>}`, qualified ids, `clause-at`)

Slice S5 of the conformance-suite design (section 3.5 and 13; kb/Work PB4683) is built. The slice changes how an edition set is
spelled and checked, in four parts that share one resolver and one validator.

**Band.** `inventory-schema.json` `editions` now says `run` and `qualifier` where it said `run-through-last`. A band is still the
one comma list S0b made, but its END is no longer fixed at the last edition: `Schema.editions_error(value, rule_id)` accepts a run
with no gap whose end is the newest HELD edition or later for an unqualified id, and exactly the edition a qualified id
(`GR-A.2.5.3-4@2002`) names for that one. An id qualified by the newest held edition or by an edition the schema lacks is refused.
The C# twin (`SpecTraceabilityInventoryDriftTests.EditionsError`) takes the rule-id the same way and reads the same two keys; the
schema's `of` gives it the newest held edition. The drift test's fabricated rows gained the qualified arms (a band ending at the
qualifier, past it, before it, a gap, the newest held edition, an unknown edition). A history reader that loads an earlier
commit's schema (WITNESS LOSS, CODE READ LANDING) has neither key and reads them as absent: it never validates a band. The first
audit run caught that (`lacks the key 'run'`), so the two keys are read with a default.

**Clause locator.** The optional row field `clause-at` (`2002=14.8.5,85=VI.6.4`) joins the schema's `row-fields` with `optional:
true`: `row_field_errors` accepts its absence, checks its shape, and `clause_at_errors` checks it against the row's band and
`section` (each edition once, in order, in the band, below the newest held one, never the row's own number). `Schema.clause_at` is
its one reader. The C# `TraceabilityInventory.Row` carries it (its `Field` throws on an adjudicated name the row lacks). No row
holds one yet: the locator is the evidence S11 and S13 record where a number differs.

**`@<edition>` ids and folders.** `Inputs.year_of` reads the qualifier, so a test of a qualified rule must be filed in
`cases/<clause>@<year>-<Name>/` and a rule of the newest text is refused there; both arms are in the generator's self-test, with
a qualified planted row (the completeness arms counted it: 2002 has 15 rows, 2014 has 14).

**`{from: <edition>}`.** `accept`, a flag's `at` and the WiseOwl layer's `refuse-at` / `warn-at` take it. The one resolver is
`Schema.resolve_editions`; `Schema.edition_set_error` is the one spelling check (a list that runs through the last edition is
refused in a header: write `{from: X}`, so a list never stops inheriting by accident), `Schema.spell_edition_set` the one writer.
The generator resolves the layer's maps once at load (`resolve_edition_sets`), so the obligations, completeness and lineage
readers still see lists. The readers and writers that spelled a header by regex follow: `clear.py`'s `ACCEPT_85`, `rewrite.py`'s
`expected_outputs`, `reformat.py` (through the schema's resolver) and `lineage_reads.widen_case` / `widen_refusal`, which widen a
`{from}` set in its own spelling.

**The respell.** 1,607 headers (897 `[2023]`, 389 `[2002, 2014, 2023]`, 140 `[85, 2002, 2014, 2023]`, 103 `[2014, 2023]` and the one
flag's `at`) were rewritten from the generator's own refusals, line by line, by a scratch script that decided nothing itself. The
design's count of 1,231 was of lists naming 2023 at an older measure. The WiseOwl layer's lists stay lists for S7, which respells the
3,370 diagnoses once.

**Records re-recorded.** The 4 `status-reads/<edition>.json` and `points-inputs.json` hold a digest of each test's text, which
the header respell changed (not the program): `status_reads.py --record` for 85, 2002, 2014 and 2023 (only the digest lines moved,
196 of 196) and `coverage.py --edition 85 --record`.

Verification (this branch): `inventory_schema.py --self-test`, `generate.py --self-test` and `--check` GREEN; the lineage-reads
self-test gained the `{from}` widening arms.
