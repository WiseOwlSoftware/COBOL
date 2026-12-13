## Three COBOL-85 suite slices land together: VI.2 to VI.5, VI.6 and XIII (PB7029, PB7030, PB7034)

Three slices of the 85 suite land in one branch. Their derived records (the GnuCOBOL baseline and measurements, the points inputs, the status reads) conflicted only because every new test sorts beside every other; each is a per-test map, so the branch takes the union of main's entries and each slice's. On this tree `suite_status.py --edition 85` reads rows 445, points 716, NIST 2963 (main before: rows 666, points 1006, NIST 3927).

### COBOL-85 suite content: VI.2 to VI.5, 29 accepted 85-only tests (PB7029)
PB7029's slice (the Nucleus's Identification, Environment and Data Division) owed 47 rows, 118 coverage points and 202 NIST
units at branch start. This branch adds 29 tests in the slice's case folders (no existing test touched), each derived from
`specs/ANSI_COBOL_1985.md` before it was run, each citation checked with `cite.py --check`.

Method: 26 tests in the first batch (end program header, identification paragraphs, DATE-COMPILED, SPECIAL-NAMES forms,
REDEFINES, RENAMES, SIGN, SYNCHRONIZED, USAGE, VALUE, data description entry, BLANK WHEN ZERO, level numbers, OCCURS forms,
OBJECT-COMPUTER and SOURCE-COMPUTER forms), then three more (OCCURS DEPENDING ON group operations, RENAMES ranges and
attributes, nested REDEFINES with a condition-name) from the NC247A and NC252A units that no first-batch test was as strict as.
Each passes on WiseOwl and on GnuCOBOL 3.2.0 (WSL) at edition 85; no compiler defect surfaced.

Results (`suite_status.py --edition 85`): points 999 owed to 953; the slice's rows 47 to 0 owed; the slice's NIST share was
read for the NC247A and NC252A units only (the rest of the 15 programs is not read: remainder recorded in the PB7029 addendum).

Points that no valid test can credit (matcher or catalog defects, in the PB7029 addendum): the VI.5.3.2 OCCURS and 66/88
format shape, the VI.4.5.2 leading `alt`, the VI.5.10.2 redefines node without its subject, the VI.5.5.2 omitted name and the
VI.3.4.2 comment-entry tokens.

The portability lint refuses DISPLAY UPON and ordering relations and DISPLAY of numeric items, so SR VI.4.5.3-2 is witnessed
through WRITE ADVANCING a mnemonic-name, and REDEFINES overlay of numeric items is not witnessed by value.

Refuter (cobol-refuter, read-only, one agent over the first 26 tests): no wrong expected line. Cost of the single refuter run:
188031 subagent tokens, 42 tool calls, 936 s for 26 tests (about 7200 tokens and 36 s a test). Findings fixed: the
end-program-header test cited VI.2.4.4 GR2 for a nested layout that only X.2.5.4 GR1 and GR3 and X.2.5.3 SR3 allow (citations
and rules added); the date-compiled test tagged GR VI.3.4.4-1, which no run can show (now SR VI.3.4.3-1); the OCCURS group
test read contents the rule leaves undefined after a count change (the items are now set again after each change). Six
tests depend on implementor-defined names (SWITCH-n, C01, the computer-name) and say so in their comments.

Targeted checks: `generate.py --check` GREEN over 12019 tests; `run.py --editions 85` wiseowl 29 of 29 PASS, gnucobol 29 of 29 PASS;
`coverage.py --edition 85 --record` and `measurements.py record` re-recorded.

### The 1985 suite's VI.6 slice: 29 accepted 85-only tests, 80 rows and 87 points cleared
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

### The 1985 suite's Report Writer slice: 15 tests, every row of section XIII cleared, 23 coverage points held by two matcher defects and one portability limit
kb/Work PB7034 is the XIII (Report Writer) slice of the COBOL-85 suite's content, measured at the start as 93 rows with no accepted 85-only test, 134 coverage points and 3 NIST units. It is written as 15 tests in the `conformance-suite/cases/XIII.*@1985-*` folders, in two batches of validation.

**What was written.** Fifteen `pb7034_*_85` tests, each accepted at 85 alone, each with an expected output derived from `specs/ANSI_COBOL_1985.md` before any compiler ran, and each citation checked with `cite.py --check`. Nine tests cover rows: report files with OPEN, CLOSE and three USE forms; RD and REPORT clause forms; CODE and CONTROL clauses; the page advance and fit tests; USE BEFORE REPORTING with SUPPRESS; SUM counters with roll forward and reset; the report group entry formats; LINE and NEXT GROUP forms; the group types. Four more cover points and the last rows: the format 1, 2 and 3 clause forms of 3.9.2 (two tests), the FD, SELECT, I-O-CONTROL, OPEN and CLOSE clause forms of 3.2.2, 2.3.2, 2.4.2, 4.2.2 and 4.5.2, and an OPEN whose file attributes may conflict (GR6 leaves the validation to the implementor, so the test accepts status 00 or 39). Every report test reads its report file back through a second file name on the same file (1-byte records, SYMBOLIC CHARACTERS for LF, CR and FF), so the lines checked are the printed lines, not the compiler's own counters alone.

**Results.** WiseOwl passes 15 of 15 at 85 (`run.py --compiler wiseowl`), and the 15 in-process conformance tests pass (`dotnet test --filter "DisplayName~pb7034_"`: Passed 15, Failed 0). GnuCOBOL 3.2.0 passes 4 and fails 11, each classified `gnucobol-nonconformance` with a 1985 citation in `measurements/gnucobol.json` (for example it writes no CODE prefix and no CONTROL HEADING FINAL, adds pages without a PAGE clause, drops the trailing separate sign, and refuses a report group of three levels, which §1985:XIII.3.9.3 SR4 allows). `suite_status.py --edition 85` fell from rows 682, points 1006, NIST 3935 to rows 589, points 856, NIST 3932; this slice's own line reads rows 0, points 23, NIST 0.

**What the refuter found.** The first refuter (batch 1, 11 tests) upheld every expected line and flagged one value the standard leaves to the implementor: the I-O status of CLOSE with UNIT or REEL on a file (07 on a non-reel medium, 00 on a single-reel one; which medium a disk report file is is the implementor's). Both tests that displayed that status now read its first digit (0), and three comments that cited a neighbouring rule were corrected. Cost recorded for the first slice to run the refuter, per kb/Work PB7034: batch 1 took 182,542 sub-agent tokens, 38 tool calls and 553 s for 11 tests, about 16,600 tokens and 50 s per test. Batch 2 (4 tests) took 141,742 tokens, 26 tool calls and 470 s, about 35,400 tokens and 118 s per test; it upheld every expected line, found the OPEN-status label of the attribute-conflict test misplaced (the status was displayed after the CLOSE; moved to follow the OPEN) and its comment short of the rule it strains (§1985:XIII.4.5.4 GR18, now cited) and the two names assigned to one literal reaching one file (an implementor meaning, §1985:XIII.2.3.3 SR3, now stated).

**The 23 points left.** They cannot be credited by any legal program, and the slice does not bend a test to the matcher: 10 are `omit` points of an alternative inside an omitted bracket (`opt(alt(optional ...))`: AREA, AREAS in 2.3.2, LINE, LINES, LIMIT IS, LIMITS ARE in 3.5.2 and 3.8.2; the same defect holds at six other formats outside this slice), kb/Work PB7093; 6 are the RESET phrase, which the catalog tree places in a branch of the SOURCE, VALUE and SUM choice so that a `SUM ... RESET` entry derives no path, kb/Work PB7094; and the VALUE OF clause of XIII.3.2.2 needs an implementor-name, which no portable test can write. The exit condition of the note therefore reads points 23 and not 0, and the note stays open with that addendum.

**Self-review.** Architecture: no compiler or harness code changed; the suite files, the derived records (`points`, `points-inputs.json`, `status-reads/85.json`, `baselines`, `measurements`) were re-recorded by their own tools. Full code: each expected value is derived from the cited rule (the SUM UPON counter from §1985:XIII.3.19.4 GR9c, the page counter from the fit test §1985:XIII.3.10.8 GR3c) and each citation was checked. Duplication: the read-back paragraphs are the same text in every test by design (a test is one file). Performance: nothing on a hot path.
