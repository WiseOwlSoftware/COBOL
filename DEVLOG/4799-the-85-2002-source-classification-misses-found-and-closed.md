## Entry 4799 — 2026-12-15 10:28 PST — The 85|2002 source classification: misses found and closed

PB7215's refuter named 25 missed reach patterns and register gaps. This landing fixes the classification at its mechanism and judges every candidate the triggers find.

Mechanisms. `reach.py` closes a literal stand-in so a token ending inside it matches; reads the program as written for tokens that name REPLACE or directives (`written`, directive stand-in `<D:name>`); and drops `named`, so every entry with a mechanical trigger finds all its candidates. `audit_variants.py` refuses a reach token that matches no program of the suite. `generate.py` refuses a test classed `unchanged` whose same-program twin is flagged at 2002 or expects another output there, or whose own 2002 output differs from its 85 output. Two bugs in that guard showed on first use and are fixed: an unmarked `.out` shadowed an edition's own file, and a twin written as another program proved nothing.

Register. `R:1985-FMT-VII.3.8.2` overturned (2002 refuses equal Format 3 bounds, §2002:13.16.41.2 SR8); added the GLOBAL report FD item, RELEASE's counterpart to WRITE and REWRITE, and three items the unchanged-sample pass found (ASSIGN literal, a reference modifier after an ALL subscript, the class of a sliced PIC A item); the seven latent optional-word spellings fixed.

Judging. The triggers found 2940 candidate pairs over 1404 tests (404 before); 14 adjudicators judged them and an independent refuter attacked every judgment (2888 upheld, 12 amended, 40 overturned), a second refuter every class change and 263 sampled unchanged tests across all 28 families (5 overturned, 2 of them the new items above). Counts over 2970 tests accepted at 85: unchanged 2325 to 2265, flagged-twin 604 to 627, per-edition-out 38 to 73, not-placed 3 to 5. `variant-baseline.json` rewritten (26 tests accepted on both sides of a variant).

`pb7005_all_literal_opposite_literal_85` wrote relations of two literals, which §1985:VI.6.3.1.1 refuses; the four relations are removed, the test is re-recorded (WiseOwl run and GnuCOBOL 3.2.0 print the expected output), the 85 status line is unchanged.

Verdicts: `generate.py --check` GREEN, `coverage.py --edition 85|2002 --check` CURRENT, `audit_variants.py --check` GREEN, `crosswalk.py --check` GREEN, self-tests placement and audit_variants GREEN.
