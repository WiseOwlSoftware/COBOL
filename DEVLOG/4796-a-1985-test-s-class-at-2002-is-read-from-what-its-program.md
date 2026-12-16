## Entry 4796 — 2026-12-15 07:53 PST — A 1985 test's class at 2002 is read from what its program writes, not from the rules it names

`placement.standing` classed a test by the 1985 rules it cites. Three branches found the class wrong: a `relaxes` item classed a test a
flagged twin though its source writes the form legal at both editions, and tests that used a removed clause or a word 2002 reserves stood
`unchanged`. The register now says what reaches each variant in a program (`tests/version-matrix/variants/85-2002-reach.json`, read by
`conformance-suite/harness/reach.py`): the format points a test credits, patterns over its words (`Case.stream`, COPY text expanded), the
words 2002 reserves, or a question judged per test. `named` narrows a judged item to tests that also cite its rules.

Policies (kb/Work PB7215 decision note): a relaxation reaches only a test 1985 refuses (class `relaxation`, none found); an optional phrase 2002
adds is `relaxes` (10 items re-verdicted); an effect 1985 leaves undefined is not `alters` (F.1-8 now implementor-defined), and one 1985 defines
and 2002 leaves undefined is `removed` (two items); a rule that lost a removed member is reached through the member (seven `removed` items now
`restricts`; one rule that places no text is `same-rule`).

404 (test, item) pairs no pattern could decide were judged by six adjudicators reading each program; one refuter attacked all of them
(387 upheld, 1 amended, 16 overturned, applied). `audit_variants.py` holds every non-relaxation variant to an entry, every point to the catalog
and every judgment to one refuter record. Tests accepted at 85 (2962 before, 2970 with the 8 flagged at 85): not-placed 11 to 3, flagged-twin 765
to 604, per-edition-out 170 to 38, unresolved 0, unchanged 2016 to 2325. `variant-baseline.json` fell from 129 to 11 tests. Self-tests: placement,
audit_variants.
