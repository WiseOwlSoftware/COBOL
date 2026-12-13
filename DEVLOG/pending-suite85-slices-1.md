## COBOL-85 suite slices land together: VI.2 to VI.5, VI.6, sequential, relative and indexed I-O, X to XII, XIII and XIV to XVI, and III and IV (PB7028 to PB7035, with PB7027)

These slices of the 85 suite land in one branch. Their derived records (the GnuCOBOL baseline and measurements, the points inputs, the status reads) conflicted only because every new test sorts beside every other; each is a per-test map, so the branch takes the union of main's entries and each slice's. On this tree `suite_status.py --edition 85` reads rows 148, points 522, NIST 1562 (main before: rows 666, points 1006, NIST 3927).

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

### The 1985 suite content for Inter-Program Communication, Sort-Merge and the Source Text Manipulation tests (PB7033)
PB7033 is the X, XI and XII slice of the COBOL-85 conformance suite's content. It started at rows 74, coverage points 174 and NIST units 74 (+1 unenumerated site). This branch adds 23 spec-derived tests, all in the slice's case folders (`conformance-suite/cases/X.*@1985-*`, `XI.*@1985-*`, `XII.*@1985-*`), changes no compiler, runtime or harness code, and leaves the slice at rows 3, points 75, NIST 0 + 1 site. `suite_status.py --edition 85` on the whole suite moved from rows 682 / points 1006 / NIST 3935 to rows 611 / points 862 / NIST 3868.

**Method.** Each test derives its expected output from `specs/ANSI_COBOL_1985.md` before it was run, and each section citation went through `cite.py --check`. A test is one program with its output, written for the edition it is introduced at (`accept: [85]`). Two validation batches, as PB7085 amends design section 8 Stage 3: batch 1 (16 tests), committed and validated, then batch 2 (7 tests) validated once, then one read-only `cobol-refuter` over all 23.

**The tests.**
- Scope and structure: `pb7033_scope_of_names_85` (section, paragraph, data-name, global and condition-name scope across a containing and a contained program), `pb7033_end_program_nesting_85`, `pb7033_program_id_forms_85` (COMMON and INITIAL, with and without IS), `pb7033_cd_names_local_85` (the Communication Section's names, a contained program that declares the same words).
- Inter-program data and statements: `pb7033_external_record_rules_85`, `pb7033_global_data_rules_85`, `pb7033_linage_counter_scope_85`, `pb7033_global_report_scope_85`, `pb7033_call_forms_85` (eight CALL forms: BY and USING words, OVERFLOW and EXCEPTION phrases, with and without ON), `pb7033_cancel_forms_85`, `pb7033_exit_program_forms_85`, `pb7033_global_use_declaratives_85`, `pb7033_linkage_index_names_85`.
- Sort-merge: `pb7033_sort_sd_forms_85` (THROUGH, THRU, IS, ON, KEY, two ON phrases, two USING and GIVING files, the SAME SORT AREA clause), `pb7033_merge_forms_85`, `pb7033_release_return_paths_85` (RELEASE FROM a function, RETURN INTO, the empty-sort AT END, the empty USING path), `pb7033_sd_record_forms_85` (twelve SD RECORD and DATA RECORDS forms, each sorted).
- Data entries by format: `pb7033_fd_forms_85` (21 FD forms, BLOCK, RECORD, LABEL, VALUE OF, DATA, LINAGE and CODE-SET words written and omitted), `pb7033_fd_value_of_pairs_85` (the repeated VALUE OF group), `pb7033_dd_forms_85` (the clauses of the data description entry in the printed order), `pb7033_rd_forms_85` (fifteen RD forms, the report-file FD forms and two reports sharing one file).
- Source text: `pb7033_copy_position_85` (with two copy files), `pb7033_replace_result_85`.

**Re-probe results and the compiler's behaviour.** Every test runs on WiseOwl with the expected output the spec gives: 23 PASS, 0 FAIL (`run.py --compiler wiseowl`, and the Conformance in-process run, quoted in the report). No compiler defect turned up, so no `kb/Work` defect note was filed and no diagnostic code was used. Writing the programs showed the harness's portability lints at work and each program was written to pass them: DISPLAY of a numeric-class item is refused (the numeric moves to an alphanumeric item first), a nonnumeric SORT or MERGE key needs a program collating sequence (`PROGRAM COLLATING SEQUENCE IS ISO-SEQ` with `ALPHABET ISO-SEQ IS STANDARD-1`), and a program may not continue after a critical I-O status (an AT END read replaces a status-35 open).

**GnuCOBOL 3.2 differential** (`run.py --compiler gnucobol --editions 85`, WSL): 15 PASS, 8 FAIL, all 8 classified `gnucobol-nonconformance` with the rule cited in `conformance-suite/measurements/gnucobol.json`: `call_forms` (NOT ON EXCEPTION not taken after a normal return, §1985:X.5.2.4 GR2), `global_data_rules` (bad C emitted for GLOBAL REDEFINES, §1985:X.4.6.4 GR3), `global_report_scope` and `global_use_declaratives` (GLOBAL refused on an RD, §1985:X.4.4.1 p1), `linage_counter_scope` (LINAGE-COUNTER is not shared for an EXTERNAL file and is 10 digits wide, §1985:X.4.2.4 GR1), `fd_value_of_pairs` (a second VALUE OF pair refused, §1985:X.4.2.2), `rd_forms` (PAGE IS and PAGE ARE refused without LIMIT and LIMITS, §1985:X.4.4.2) and `cd_names_local` (COMMUNICATION SECTION is not implemented, §1985:X.1.3.8 p4). Re-recorded: `conformance-suite/measurements/gnucobol.json`, `conformance-suite/baselines/gnucobol.json`.

**The refuter** (one read-only `cobol-refuter` over all 23 tests, given the tests and the spec, not our conclusions; cost recorded: 57 tool calls, 253k subagent tokens, about 11k tokens and 2.5 tool calls per test, about 16 minutes): 18 UPHELD, 5 refuted. No refutation changed an expected output; each was a comment or a `rules:` header. Fixed in this change: `scope_of_names` (the header named L5.1 while the program declared only Configuration-Section condition-names; it now lists L4.3 and also declares ordinary condition-names FLG-ON in both programs, so L5.1 is exercised), `program_id_forms` ("three" contained programs, two), `linkage_index_names` (the quotation read "indexes", the text says "indices"; the comment named a line the program does not print), `dd_forms` (the blank-when-zero item was tested through an initial value §1985:VI.5.15.4 GR1c leaves untouched: the program now sets it to zero), `cd_names_local` (the rules are limits on other programs' references; a contained program now declares the same words, and the comment no longer places TL and DC in CDREC). Smaller flaws in `release_return_paths` and `sort_sd_forms` (a missing rule number, "the second" for the SORT of S2) were fixed too. The refuter's portability caveat stands: computer-name WISEOWL-PORTABLE, the implementor switch SWITCH-1 and the VALUE OF names are implementor-defined words WiseOwl documents.

**What is left, and why the note stays open** (`kb/Work/PB7033/2026-12-12-what-remains.md`): the library-name and text-name rows (`SR-X.1.3.8-L2.1`, `-L2.2`, `-p3`, tree-only: where a library lives is the implementor's choice, so no portable test exists; they need a ruling); NIST site OBIC3A:333, a CCVS print subprogram's table-driven PAR-NAME move for which `crosswalk.py` has no disposition (NC107A, NC210A and DB105A carry the same kind of site); and 75 coverage points whose formats the catalog's trees mis-nest (`DEPENDING ON` as a sibling of VARYING in the RECORD clause, two OCCURS forms in one sequence), so no legal source credits them.

**Targeted checks** (verdict lines in the report): `generate.py --check` GREEN, `coverage.py --edition 85 --check` CURRENT, `crosswalk.py --check` GREEN, `work.py check`, the Conformance in-process run over the 23 tests, `preflight.py`, `gate.py --audits-only`. Re-recorded derived files: `conformance-suite/wiseowl/status-reads/85.json`, `conformance-suite/wiseowl/points-inputs.json`, `conformance-suite/wiseowl/points/*.json` (the record for the 23 tests), `conformance-suite/measurements/gnucobol.json`, `conformance-suite/baselines/gnucobol.json`.

### COBOL-85 suite content: Relative I-O and Indexed I-O (PB7032)
One content slice of the COBOL-85 conformance suite (kb/Work PB7032, sections VIII and IX): 18 new spec-derived tests under
`conformance-suite/cases/VIII.*@1985-*` and `cases/IX.*@1985-*`, no change to the compiler.

**Method.** Each expected output was derived from `specs/ANSI_COBOL_1985.md` before any compiler ran; the I-O status values
come from the I-O Status paragraphs (VIII.1.3.4, IX.1.3.4). Every test passed WiseOwl at the first or second probe: no
WiseOwl defect found. The one real correction went the other way: an indexed REWRITE without INVALID KEY was refused with
COBOL6826 and the compiler was right (§1985:IX.4.6.3 SR3), so the test was fixed.

**Batch 1 (11 tests):** access modes and clause forms (RESERVE with AREA, AREAS and bare; `RELATIVE IS`, `STATUS IS`),
invalid-key and USE for a relative and an indexed file (status 22, 23, 21, 46 and a USE procedure that ends the run),
sequential statements (EXTEND, REWRITE, DELETE, READ INTO, WRITE FROM a function, an OPTIONAL file that is absent: 05, 10,
23), FD record forms, I-O-CONTROL (RERUN with each form, SAME AREA), and duplicate alternate keys (release order kept by
REWRITE of an unchanged key, a changed key placed last among its duplicates). **Batch 2 (7 tests):** an indexed external
file shared by a container and its contained program (§1985:IX.2.4.4 GR5, IX.2.5.4 GR5, IX.2.7.4 GR4), a SORT whose USING
file is a relative or an indexed file read by sequential access with its flagged twin whose file is ACCESS MODE RANDOM
(§1985:VIII.2.4.3 SR4, §1985:IX.2.4.3 SR1; WiseOwl refuses it with COBOL1757), and RERUN-only I-O-CONTROL paragraphs.

**Portability measures that shaped the sources.** The lint reads a status or relative key declared as `STATUS IS` or
`RELATIVE IS` as an item read and never written, so those items carry a VALUE; a START by an ordering relation on a
nonnumeric key needs values that sort alike in ASCII and EBCDIC, so the key is one elementary X(2) with a one-character
REDEFINES and the alternate-key values are digits; a SORT key is numeric.

**Second compiler (GnuCOBOL 3.2 in WSL), 7 failures adjudicated.** `pb7032_relative_invalid_key_and_use_85`: DELETE and REWRITE
of an absent relative record report success (§1985:VIII.4.3.4 GR3). Two FD tests: READ INTO a RECORD VARYING file moves the
whole area, not the DEPENDING length (§1985:VII.3.8.4 GR12). `pb7032_indexed_external_file_85`: the WRITE that creates a
duplicate alternate key ends 00, not 02 (§1985:IX.1.3.4 GRL2.1b). Two RERUN forms tests: GnuCOBOL refuses CLOCK-UNITS and a
condition-name; §1985:VII.2.12.4 GR2 lets an implementor provide only one RERUN form, so these are classed
`non-portable-test`, not a GnuCOBOL defect. Two flagged SORT tests: GnuCOBOL does not diagnose the RANDOM file (outside the
measured population). The two RERUN-only tests keep to the RECORDS form and pass on both.

**Refuters** (read-only `cobol-refuter`, one per batch): batch 1 upheld all 11 lines of output; batch 2 refuted two RERUN
clauses by reading EVERY and OF as required words; they are optional words in the printed format (underlined RERUN, ON,
RECORDS and CLOCK-UNITS only), which the 1985 points catalog also carries. Header fixes taken from both: citation forms
(`GR3`, not `(3)b`; the status list's sub-items are `GRL2.1b`), a stale sentence in two SORT headers, the GR9 argument in the
OPTIONAL-file test.

**Derived records re-recorded:** `wiseowl/status-reads/85.json` (a header edit changes a test's hash, so it is recorded
once, last), `wiseowl/points-inputs.json`, `measurements/gnucobol.json` and the GnuCOBOL baseline.

**What stays owed and why (16 coverage points, no test can earn them).** `omit:AREA` and `omit:AREAS` of `RESERVE n`: the
matcher credits only `omit:AREA+AREAS` (neither) and the two `written:` points. The RELATIVE KEY phrase of VIII.2.4.2 (10
points): the grammar parses `RELATIVE KEY IS data-name` as its own clause, so the `accessModeClause` node the format's
frame reads never holds it. `omit:SAME+RECORD+AREA#2` of the I-O-CONTROL formats: the second `opt` sits inside the `rep` of the
first; no I-O-CONTROL paragraph omits it. These are `coverage.py` and points-catalog defects, reported in the PB7032 report,
not worked around in a test.

### Sequential I-O: eighteen spec-derived 1985 tests, both compilers measured
PB7031 is the VII slice (Sequential I-O) of the 1985 suite's content. This branch writes eighteen tests in
`conformance-suite/cases/VII.*@1985-*`, each accepted at 85 alone, each with its expected output derived from
`specs/ANSI_COBOL_1985.md` before any run, each citation checked with `cite.py --check`.

**What the tests cover.** The RERUN clause (the RECORDS and END OF forms apart from CLOCK-UNITS, then CLOCK-UNITS alone),
VALUE OF with a literal and a qualified data-name, LINAGE through data-names (the page values of the next page, the footing
line, the counter reset by ADVANCING PAGE), LINAGE margins read off the medium, LINAGE-COUNTER's size, the SAME clause
forms, RECORD IS VARYING in its several spellings and the record-size sum of GR15, the I-O status after OPEN and WRITE
(including the optional file's 05), WRITE ADVANCING forms (zero, PAGE, BEFORE, a mnemonic-name), READ INTO, USE without AT
END, REWRITE FROM and WRITE FROM, CODE-SET with DATA RECORDS, PADDING CHARACTER with a data-name, the external file connector
shared by a contained program, OPEN EXTEND outside a multiple file reel, and three tests that write every optional word of
the FD, SELECT, I-O-CONTROL, OPEN, CLOSE, READ, USE and WRITE formats as omitted.

**The measure.** `suite_status.py --edition 85`: rows 682 to 634, points 1006 to 906, NIST 3935 to 3862. This slice's own
share by `partition.py`: rows 51 to 5, points 55 to 10, NIST 430 units to 327. WiseOwl passes all eighteen. GnuCOBOL 3.2.0
passes fourteen; the four failures are classified: LINAGE-COUNTER is 0 after OPEN OUTPUT (§1985:VII.3.7.4 GR9d wants 1), the
first AFTER ADVANCING write is not advanced (§1985:VII.4.7.4 GR16f), `RERUN ... EVERY REEL` with no END OF is refused (the
format makes END OF optional), and CLOCK-UNITS is not supported (the standard lets an implementor omit forms, GR2, so that
test is `non-portable-test`).

**The method.** The first thirteen tests were validated as one batch, the next six as a second; a read-only refuter
re-derived each expected output from the 1985 text before looking at the `.out`. The first refuter (13 tests, 114k tokens, 273 s) found three
problems: the STANDARD-1 delimiter on a disk file breaks §1985:VII.2.8.3 SR2 (the test was rewritten
around PADDING CHARACTER alone); the RERUN test depended on every form being provided, which GR2 does not require (CLOCK-UNITS
moved to a test of its own); an incidental RERUN in the SAME test was removed. The second refuter (9 tests, 120k tokens,
341 s) found three more, all fixed: BLOCK CONTAINS n RECORDS with a PADDING CHARACTER clause breaks §1985:VII.3.3.3 GR2b (the
block clause left the padding test); a bare `BLOCK 4` smaller than the logical record is legal only on mass storage
(now `BLOCK 24`); CLOSE REEL REMOVAL has a medium-dependent effect (dropped, which leaves one point, `omit:FOR`, uncovered).
That is about 5k refuter tokens per test. Writing and validating cost about 4 minutes
of `status_reads.py` per cycle; the cycle runs on a content hash, so any edit to any test, comment included, voids the record
and costs a re-record. The count of cycles was five; the next slice should finish its comments before the first record.

**What the slice found and could not close.** Rows `GR-VII.4.7.4-14`, `GR-VII.4.3.4-8`, `SR-VII.2.8.3-1`, `SR-VII.2.8.3-2`
and `GR-VII.2.8.4-6` have no portable witness (the boundary, the attribute conflict and the tape medium are the implementor's).
Nine points are not creditable by `coverage.py` and one (`omit:FOR`) has no portable form: the RECORD DELIMITER format's tree holds literal parentheses, and the four
`omit:` points of an `[A] [B]` alternative are unreachable by `_mark`. 327 NIST units wait on those rows and on PB7024's
(REVERSED, CLOSE categories, the 9x status). Each is in `kb/Work/PB7031/2026-12-12-slice-progress.md`.

### PB7035: suite 85 slice XIV, XV, XVI and the 1989 amendment: 17 legal-form witnesses, 10 portable; 31 of 57 rows cleared and 612 of 614 NIST units
The slice's measure at main 04286c739e was 57 rows (51 refusal-only, 3 shared-test, 2 no-test, 1 wiseowl-tree-only), 142
points and 614 NIST units. Every refusal-only row had only a violation test; the work was to write the legal form of each
rule as an accepted 85-only test that runs, shows its expected output derived from the 1985 text first, and names the
rows in its `rules` header. No compiler code changed: each program, run on the build as it stood, printed the output
the text gives, so no row turned up a WiseOwl defect.

**What was written** (all `accept: [85]`, one folder per clause; the three Debug tests and the four Communication tests that
write the MCS definitions are `portable: unverified`, below, the other ten portable):

- Segmentation: `w85_pb7035_merge_output_procedure_segments` and `w85_pb7035_sort_procedure_segments` put the output
  (and input) procedures of a MERGE and a SORT in each of the four legal places of §1985:XVI.3.3.3 and XVI.3.3.4
  (statement in a fixed segment with the procedures in fixed segments, or in one independent segment; statement in an
  independent segment with the procedures in fixed segments, or in its own segment), eight rows;
  `w85_pb7035_alter_within_independent_segment` (§1985:XVI.3.3.1, an ALTER from the section's own and from another
  section of the same independent segment), `w85_pb7035_segment_number_range_and_declaratives` (segment numbers 0, 49 as a
  declarative, 50 and 99), and `w85_pb7035_segment_limit_1` and `_49` (the ends of §1985:XVI.2.3.3's range).
- Debug: three programs for the eleven syntax rules of §1985:XV.3.2.3 that were refusal-only: procedure-name, identifier
  (an OCCURS item named unsubscripted) and file-name phrases with the `DEBUG-ITEM` read only in debugging sections and a
  PERFORM of another section's USE procedure; `ALL PROCEDURES` once beside `ALL REFERENCES OF`; and a Report Section sum
  counter. Each output follows §1985:XV.3.2.4 GR2, GR3a, GR4, GR5d, GR6c, GR13 and GR14.
- Communication (the MCS definitions the program writes first, the file mcs.json): `w85_pb7035_cd_entry_legal_forms` (five
  CD entries: INITIAL once, the series of data-names with FILLER, a bare CD followed by its 01, an output CD with a
  second redefinition holding no VALUE, a DESTINATION TABLE CD), `w85_pb7035_enable_each_cd_kind` and
  `w85_pb7035_disable_each_cd_kind` (INPUT, INPUT TERMINAL, I-O TERMINAL and OUTPUT, WITH KEY by identifier and by literal,
  status 00 on each), `w85_pb7035_send_formats_both_output_cd_kinds` (every alternative of the SEND format on an output
  and an input-output CD) and `w85_pb7035_receive_each_form`. The ACCEPT MESSAGE COUNT and PURGE rows are already shown
  by two accepted tests (`1985-GR-XIV_3_1_4-1`, `1985-GR-XIV_3_4_4-1`); their headers now name the format and syntax rows.
- 1989 amendment: `w85_pb7035_numval_decimal_point_comma` (A.2.29.3 AR3), `w85_pb7035_random_both_forms_first_reference`
  (A.2.35.2, AR3, RV1 and RV2), `w85_pb7035_when_compiled_contained_program` (A.2.46.3 RV2).

**Re-probe.** Each program was written from the spec text, its `.out` derived by hand first, then run through
`run_probe.py`. Two expectations were corrected by the run, both mistakes of the test and not of the compiler: a CD's
terminal name is fixed after its first statement, so ENABLE I-O TERMINAL with a key needed a second CD (§1985:XIV.2.2.4
GR30 as the runtime reads it); and the symbolic queue and source areas are twelve characters wide, so the test shows
their first positions. The portability lint refused numeric DISPLAYs and a relation on alphanumeric items; those became
edited items and numeric compares. Attempts to credit optional words by omitting them (`PROGRAM`, `COLLATING`, `WITH DATA`'s
`WITH`) were refused by the lint's own reading and removed: no test was bent to the matcher.

**Second compiler.** GnuCOBOL 3.2 passes the nine segmentation, MERGE, SORT, NUMVAL, RANDOM and WHEN-COMPILED tests
(an independent agreement with the derived output) and fails the seven Communication and Debug tests: the Communication
Section is not implemented (compile) and USE FOR DEBUGGING does not run without its debug switch (output). Each is
recorded `non-portable-test`, the cause of the 105 Communication and 36 Debug failures already in the file: Communication
and Debug are optional modules (§1985:I.1.5.2, "may include none, all, or any combination of the levels of the optional
modules"), and a Debug run with the object time switch off conforms (§1985:XV.1.3.4). The branch review (round 1, R1-1)
found the Debug tests had been marked portable although every line past the main path is printed by a debugging
section, whose running the object time switch decides outside the program: they carry `portable: unverified` with a
`kb/Work PB6842: NOT PORTABLE.` line, as `pb5296-debug-implicit-reference-and-skipped-store` does. The four
Communication tests that write WiseOwl's own `mcs.json` do too (R1-2: the queues they name "must have been previously
defined to the message control system (MCS)", §1985:XIV.2.2.4 GR4, by the implementor's means).
`w85_pb7035_when_compiled_contained_program` no longer compares WHEN-COMPILED with CURRENT-DATE (R1-3): no rule orders
the two local-time readings, and a clock set back between the compile and the run reversed them.

**Console runner (kb/Work PB5970).** The review finisher's gate was red on one case only, the console-listing "text" case,
whose pseudoconsole child timed out at 120 s (the class passed 10/10 alone at the same build). `WindowsPseudoConsole.Run`
now records the stacks of the child's whole tree before the kill (`HungChildStacks.Capture`, as `ProcessObserver` does) and
ends the whole tree, where it ended only `cmd.exe` and left the script's programs holding the case directory; the replay test
`WindowsPseudoConsoleTests` fails on the old kill and passes on the new one. The next gate's stacks named the
cause: with the host 100 % busy one case was mid-compile in Roslyn and the other mid-`WriteConsole`, steps that load
stretched, because the script runs four processes in a row (chcp, the probe, the command, the probe) and had one process's
budget. `RunOnConsole` now gives it the harness rule's budget for four serial children (`ObservationBudget.ForChildren`)
(`kb/Work/PB5970/2026-12-12-console-listing-text-train-20261213t014516z-stacks-and-tree-kill.md`).

**Records re-recorded** (derived; each by its tool): `wiseowl/status-reads/85.json`, `wiseowl/points/*` and
`wiseowl/points-inputs.json` (`coverage.py --record`), `measurements/gnucobol.json` and `baselines/gnucobol.json`
(`measurements.py record`).

**Measured result.** Rows 57 to 3 owed in stage 3, and 23 rows (FMT and SR rows of XIV.3.2, XIV.3.3, XIV.3.5, XIV.3.6 and
XV.3.2.3) witnessed only by the seven non-portable tests, counted with PB7024's accepted-uncleared residue; points 142 to 137; NIST 614 to 2. Left, each named in the note's addendum
`kb/Work/PB7035/2026-12-12-slice-progress.md`: `1985-FMT-XIV.2.2.2` (118 points: `coverage.py` has no frame that credits
the communication description entry's format), `1985-GR-XIV.2.2.4-25` and `-30` (they need a run the MCS schedules, an
environment the suite cannot set), `1989-RV-A.2.46.3-3` (a compile listing no portable test reads), and DB105A's two
unenumerated sites (the crosswalk has no way to retire one).

**Cost.** 17 tests written and run in this one session. The Communication programs each needed an MCS definitions file and
the debug programs a probe per rule, so the per-test cost ran above the pilot's 2.4 tool calls; no count was kept. The
read-only refuter of design section 6.1 was not run; each expected output was derived from the text before its first run and
matched on it.

**Self-review.** Architecture: no code changed, one rule per test group, each header cites only text the `cite.py --check`
accepted. Duplication: the MCS seed is repeated in four Communication tests by design (a test is one program). Looked for:
tests reading an implementor value (none: only status 00, edited numbers, fixed text), unique PROGRAM-IDs (all `W85P7035*`),
fixed-form margin (all lines 72 or shorter; one comment line of the RECEIVE test was not, and is rewrapped).

### 1985 suite slice III and IV: twenty-seven new 85-only tests
kb/Work PB7028 (the glossary's rules and the overall language concepts). After merging the combined branch the slice's share was 64 rows
(plus 26 residue rows of PB7024), 17 points and 828 NIST units; this change adds twenty-seven accepted, portable, 85-only tests (the earlier seven were
already on main) in the slice's case folders, each with its expected output derived from `specs/ANSI_COBOL_1985.md` before any run and each citation checked with
`cite.py`: glossary words (data-name, implementor-name, key word, merge file, printable item, segment-number, top margin by LINAGE), the words of a
general format, the quotation mark as a separator, the user-defined word sets and the system-name sets, literals and figurative constants, level-numbers, storage
boundaries, subscripting, reference modification, function-identifiers, identifiers, uniqueness of reference, the external switch, statements and sentences, the
conditional phrases of CALL and RECEIVE, the Identification paragraphs, execution order with declaratives, the level indicators in area A and the reserved
words in their formats.

Validation ran in two batches (12 and 15 tests). WiseOwl passed every test; GnuCOBOL 3.2.0 under WSL
passed 24 of 27 and failed three, each recorded as `gnucobol-nonconformance` with its citation: `pb7028_call_conditional_phrases_85` (cobc runs
NOT ON EXCEPTION after ON EXCEPTION, §1985:X.5.2.4 GR3a), `pb7028_reference_modifier_forms_85` (cobc refuses a reference modifier on FUNCTION MAX of
alphanumeric arguments, §1985:IV.4.3.8.3.3 SR2), `pb7028_subscript_forms_85` (cobc has no ALL subscript at -std=cobol85, §1985:IV.4.3.8.2.3 SR7). The status
readings of the four tests that do file input-output were recorded for the new tests only, merged into `wiseowl/status-reads/85.json`.

`suite_status.py --edition 85`: rows 186 to 125 (this slice 80 to 3), NIST 2120 to 1509, points 522 unchanged, second compiler 0.

What stays owed and why is in `kb/Work/PB7028/2026-12-12-slice-result.md`: the three library-name rows (the generator refuses a library folder in `cases/`;
a test of them was written, passed on WiseOwl and was withdrawn), the 17 points (`coverage.py` credits no IV.4.3.8.2.2 point for a one-subscript reference and
no function-with-reference-modifier point), and the behaviour read of the NIST units.

### PB7027: the 59 awaiting NIST units fall to 1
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
