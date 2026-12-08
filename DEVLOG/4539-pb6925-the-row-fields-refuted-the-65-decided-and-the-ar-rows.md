## Entry 4539 — 2026-12-08 15:48 PST — PB6925: the row fields refuted, the 65 decided, and the AR rows owe their exception-condition test

**Mechanism.** S9 (PB4688) seeded the 2023 store's row fields by a lexical pass and left three parts of
DESIGN-conformance-suite.md section 6.1 to PB6925: an independent refuter of the decisions, a one-by-one decision of the 65 SR
rows the catalog places outside a Syntax rules heading, and the AR rows' obligation "from 2002 one observing the exception
condition where the rule sets one".

**Re-probe.** `row_fields.py --review` on main listed the 65 placed by a guess (syntax rule exactly when the seed restricts).
Comparing the store to the bare seed showed nine rows PB4688's reviewer had decided by a `--decisions` file that was never
committed, so the store could not be re-derived. `obligations.owed` gave every AR row `("accepted",)`.

**Fix shape.**
- `tests/version-matrix/row-field-decisions.json` is now the committed reviewers' word over the seed: 96 entries, each with
  its `why`. `row_fields.py` reads it (no `--decisions` flag), refuses an entry without a `why` or naming a field that is no
  row field, and refuses an SR outside a Syntax rules heading that no entry places (`identity` returns None for one).
- The refuter: a second, clause-level extraction over the 1,375 SR texts sharing no pattern with the seed (30
  disagreements), then a reading of every disagreement, every `no` row (224) and every row a weak form decided (58). 19 SR
  decisions overturned: 14 conditional or enumerated permissions ("may be omitted if", "the INTO phrase may be specified in
  a READ statement: a) If", "may be specified in a program definition ...") and one requirement ("is still required") held
  `no`; one permission held `yes` (SR-8.3.5-9: a space after an opening delimiter is part of the literal, nothing is
  refused); three `restricts-by` citing a definition, a NOTE or a permission. Of PB4688's nine uncommitted decisions, six
  upheld and three overturned.
- `sets-exception` / `sets-exception-by` on the 219 AR rows (schema `row-fields`; the C# twin `TraceabilityInventory.Row`),
  seeded by `row_fields.EXCEPTION`: a constraint a run-time value can violate sets EC-ARGUMENT-FUNCTION (§2023:15.3, from
  §2002:15.2). Every AR row read: 78 yes; nine seed decisions corrected (seven FORMATTED-/INTEGER-OF- format arguments that
  are literals, 15.12's returned-value length, TEST-NUMVAL-C's inherited argument-2 rules).
- `obligations.owed(row, edition)` owes such a row `exception` at every edition but 85 (`NO_ARGUMENT_EXCEPTION`);
  `completeness.py` counts it on a new `exception` axis by `Case.observes_at` of an accepted test: 17 of 78 observed at
  2023, 11 of 69 at 2014.
- `row_fields.py --check` (gate audit `ROW FIELDS`, a CI step in the `tree` group) holds the store to the seed with the
  decisions over it and every cited word to its rule's text.
- A latent PB4688 defect: `inventory_schema.statement_losses` walked every adjudicated field but the witnesses, so a row
  field's cited words could not go empty when a decision turned `yes` to `no` (record_verdicts refused the batch). It walks
  `STATEMENT_FIELDS` now, which excludes the row fields, as the design says.

**Rows re-verdicted.** None: 238 then 9 store rows had their row fields re-decided through `record_verdicts`
(batches `batch-pb6925.json`, `batch-pb6925b.json`), GAP 0 to 0; verdicts, notes and witnesses untouched.

**Design.** Section 6.1 "As built" rewritten with the six fields, the decisions file, the audit, the refuter's counts and the
measured figures (1,165 of 1,375 SR rows restrict; 78 AR rows owe the exception test); section 13's Landed line.

**Self-review.** Looked for: a second copy of the yes/no to cited-words pairing (one `BY` map, read from the schema's
`present-when`); a decision that could silently drift from the store (the audit); a seed pattern widened around one row
(the two new EXCEPTION forms are general forms each matching several rows; single rows are decisions); hot paths (none: tools).

**Targeted tests.** Self-tests of row_fields, obligations, completeness GREEN; `inventory_view.py --self-test` PASS and
`--check` GREEN; `row_fields.py --check` GREEN; RepoDrift SpecTraceabilityInventory/DocItemBand/DerivedVerdict filtered run
(verdict in the report).

