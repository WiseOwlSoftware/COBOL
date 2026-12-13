## The 1985 suite's VI.6 slice: 29 accepted 85-only tests, 80 rows and 87 points cleared

PB7030 owed 90 rows, 132 coverage points and 939 NIST units for the Nucleus's Procedure Division statements. The slice wrote
29 tests in the VI.6 case folders (arithmetic order and pairs, relation/class/condition-name/switch conditions, the table-1
combinations, abbreviated relations, 18-digit composites, ACCEPT, ADD/SUBTRACT/MULTIPLY/DIVIDE/COMPUTE operand kinds and
size-error spellings, ALTER, EVALUATE THROUGH, GO TO, IF with NEXT SENTENCE, EXIT, INITIALIZE, MOVE CORRESPONDING, INSPECT,
PERFORM THROUGH/TEST forms, SEARCH, SET, STOP RUN, STRING and UNSTRING). Every expected output was derived by hand from
the 1985 text before any compiler ran. WiseOwl and GnuCOBOL 3.2.0 (`-std=cobol85`, WSL) both pass all 29.

After the slice `partition.py` reads rows 10, points 45, NIST 26 units and 3 unenumerated sites for it. What remains cannot
be written as an accepted portable test: DISPLAY UPON and numeric DISPLAY (refused by the portability lint), ENTER (documented
non-support, COBOL7240), and the STOP literal and MCS rules (implementor-defined; the test written for the literal was
refuted on that ground and removed). The points and sites no test can credit are the measuring tool's: PB7092.

Two refuter passes (`cobol-refuter`, read-only) checked the tests against the spec without running anything. Batch 1 (12
tests): every `.out` upheld; 5 tests had wrong comments or coverage claims, all fixed. Batch 2 (18 tests, 648 s, about 172k
tokens, about 9.5k tokens per test): 16 upheld, `stop_literal` refuted (its output is not spec-fixed) and removed, and
`if_next_sentence_forms` L4 corrected so the conditional branch of SR1 is real; six comment errors were fixed. The refuter's
remaining point, that tests listing a "must not" SR rule show only its compliant side, is kept: the refusal side lives in the
shared refusal tests, and each such test says so.

The slice found no WiseOwl defect: every test a derived output was written for passed first time except one derivation of mine
(PERFORM TEST AFTER with VARYING executes the set once more than I first counted; GR10d.2 decided it and the test was
corrected from the spec, not the compiler).

Re-recorded derived files: `conformance-suite/measurements/gnucobol.json`, `baselines/gnucobol.json`,
`wiseowl/points-inputs.json` and each new test's `wiseowl/points/<id>.json`.
