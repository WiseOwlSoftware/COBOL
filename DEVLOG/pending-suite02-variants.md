## The 85|2002 content variants: a register, a refuter and a placement that refuses across them

A band says a rule exists; it does not say the rule means the same on both sides of an edition edge. Before a 1985 test is placed at
2002 the suite needs to know which 1985 rules 2002 changed. This entry records the register that says so, for the 85|2002 edge, and the
placement that reads it. No test's placement changed.

**The register.** `tests/version-matrix/variants/85-2002.json` judges every entry of the lists the held 2002 text prints and of
`docs/VERSION_CHANGE_REFERENCE.md` Table 7: Annex F.1 (40 items), Annex F.2 (149 items), the FLAG-85 directive's options
(§2002:7.2.11.3 GR4: ten and ALL) and Table 7's rows 7.1 to 7.145. 167 items: 142 variants carrying 371 distinct 1985 rule ids, 25 not-variants
each with its class (new-facility, undefined-in-85, implementor-defined, same-rule, flag-only, facility-window, later-edge,
not-an-edition-delta). A variant names its 1985 rows, its 2002 rows where it has them, and a quotation of each edition; every quotation
passes `cite.py --check` and carries at least three real words, except a printed format (no sentence to quote), cited with a null quotation
and the format row it names. Of the variants, by the change their text makes: 65 rules `alters` (the same legal source has another effect), 212
`restricts` (1985 made legal what 2002 refuses or leaves undefined: the 18 removed elements, segmentation, the debug module), 107 `relaxes` (a 1985
restriction 2002 lifts). `restricts` makes a test of the 1985 form a flagged twin (accepted at 85, flagged at 2002); `alters` asks a
per-edition expected output; `relaxes` only adds legality, so a test accepted at 85 stands at 2002 unchanged and the twin it asks is a
test of the newly legal form, accepted at 2002 and flagged at 85 (`newer-form-twin`).
`variants` is not an inventory row field (a row field is one string, held by the newest edition's row), so the vocabulary is the
`variants` block of `inventory-schema.json` and the reader `scripts/spec/variants.py` and its audit `scripts/spec/audit_variants.py`, whose `--check` is the gate audit `VARIANTS 85-2002`
(CI group `tree`): every F.1 and F.2 number the text prints and every Table 7 row is judged by exactly one item, every id exists in its
catalog, every FLAG-85 option resolves, and each item has exactly one refutation record.

**The refuter.** One `cobol-refuter` read the whole register (not an item at a time) against the 1985 and 2002 texts. 137 items were UPHELD, 9 AMENDED
and 4 OVERTURNED; the amendments and overturns are applied and its 167 verdicts (one per item, the 17 items it split out included) are
`85-2002-refutations.jsonl`. What it found: F.1 items 18, 19 and 39 were filed as undefined in 1985 and are restrictions (1985 made USE on a sort
file, a FROM operand a MOVE would refuse, and a random-access SORT USING file legal); 15 of the F.2 items filed as a new facility lift a stated 1985
restriction (CALL BY CONTENT descriptions, the INVALID KEY phrase, SIGN in a report entry, and so on); VCR-7.65 was a 2023 edge, not an 85|2002 one;
VCR-7.63 alters the effect rather than refusing the source (2002 reports status 44 where 1985 writes); rows missing from the debug module, NUMVAL-C,
SORT USING and the READ item.

**Placement.** `placement.standing` classes a test by its rules: each 1985 rule stands for itself, a 2023 rule for the 1985 rules that carry into it
(`next.to`). `flagged-twin` (a restricts variant), `per-edition-out` (alters), `unresolved` (a rule whose change record is CHANGED or REMOVED
with no variant, or with no 1985 source: nothing shows it unchanged), `unchanged` (every source KEPT or relaxed, none a restricts or alters variant).
Of the 2962 tests accepted at 85: 260 flagged-twin, 201 per-edition-out, 1322 unresolved, 1179 unchanged (the counts by clause family are `placement.py --report`; the unresolved are
for the 2002 writing wave to adjudicate, not to place). `generate.py` refuses a test accepted at both 85 and 2002 across a variant that is not a flagged
twin or holds no `<id>.2002.out`. 75 tests already stood across a variant; they are `conformance-suite/harness/variant-baseline.json`, a ratchet
the wave empties (a test off the list is refused; one on it that no longer stands across a variant is refused until it leaves).

Validation: `audit_variants.py --check` GREEN, `generate.py --check` GREEN (12285 tests), the self-tests `scripts/selftests/spec/audit_variants` and
`conformance-suite/harness/selftests/placement`, `coverage.py --edition 85 --check`, the inventory drift tests that read `inventory-schema.json`,
`work.py check`, `preflight.py` and `gate.py --audits-only`.
