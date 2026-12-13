## PB7027: the 59 awaiting NIST units fall to 1

`suite_status.py --edition 85` read `awaiting 59`: units whose only unmet rows were `1985-GR-VII.4.4.4-9` (57) and `1989-RV-A.2.11.3-1` (2).

**Re-probe.** All 17 programs are green in the NIST corpus and every golden reads NO TEST(S) FAILED, so the units pass on WiseOwl. The
map, not the compiler, put them on non-support rows: every READ unit had been given all of READ's rows, GR9 included, though GR9's
antecedent (the end of a reel/unit during a READ) cannot arise where every file is one host path. Refuter probe on this build: an
ASSIGN naming two files is refused COBOL2256; CLOSE REEL and CLOSE UNIT FOR REMOVAL answer 07; READ has one end, status 10.

**Fix.** GR9 leaves all 268 units that listed it (the sweep of the blanket mapping, not only the 57), IF107A F-WHENCOMP-02 leaves
`1989-RV-A.2.11.3-1` (it compares two CURRENT-DATE values and reads no offset digit); each adjudicated basis records why. Both rows keep
their DOCUMENTED-NON-SUPPORT verdicts (PB5164, PB5304); no derivation, which would need an independent refuter record. IF107A
F-WHENCOMP-01 stays awaiting: its CON-OFFSET test reads the range PB191's determination departs from at +/-14:00. It is the owner
question in kb/Work PB7027. DESIGN-conformance-suite.md section 6.3 states the rule.

**Tests.** `crosswalk.py --check`: GREEN, 0 problems over 459 programs. `suite_status.py --edition 85`: awaiting 1.
