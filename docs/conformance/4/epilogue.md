⚠ **A warning nothing asserts is a warning that can silently stop firing.** The negative corpus matches ERROR codes only and the
`.out` goldens capture stdout, while a warning rides the non-failing compile channel, so the accept-inert elements of §2
(COBOL1778, COBOL2424) are pinned by `DocumentedNonSupportWitnessTests` on the same sources the positive corpus runs. Item 4 is
not exposed to this: a refusal fails the compile, so its 41 witnesses are ordinary negative-corpus entries (`a42-*` in
`conformance-suite/wiseowl/cases/`), each refusal's expected text naming the construct as well as the code.

⚠ **A.4.10's declined optional items have no item here**, and neither have two modules that are provided: A.4.8 (FORMAT / SELECT WHEN,
Partial) and A.4.13 (REWRITE FILE / WRITE FILE, Claimed). For those the §5 Annex A.4 row IS the whole of
the §2023:4.2.7 user documentation, and it says so in the row.
