## Entry 4487 — 2026-12-07 10:36 PST — An execution reads every portable test for a critical status it goes on past; nine tests leave the portable suites; a repeated GOBACK RAISING draws one refusal at 85 (kb/Work PB6883)

PB6880 swept the 85 suite for tests that pin the implementor's action after a critical I-O status by matching the program's printed
FILE STATUS values against the expected output (§1985:IX.1.3.4: the implementor determines the action after the USE procedure; Annex C
item 43). The round-1 review of its train found two tests the matching missed: `1985-GR-VII_1_2-p1` (a 46 only counted by a USE procedure
that returns) and `1985-GR-VIII_4_5_4-12` (a subprogram's USE procedure leaves by EXIT PROGRAM and the run goes on), and 2002 to 2023
had not been swept at all.

**The mechanism.** The runtime had no status trace, so one was added behind an implementor environment variable,
`WISEOWL_COBOL_IO_TRACE=<file>` (`IoStatusTrace`, registered in `RuntimeConfig`): a line per I-O status a connector is told (the
`Status` setter is the one assignment path), per USE procedure's end, per RESUME, per STOP RUN and for the run unit's end, each with the
USE-procedure depth. The depth needed the declarative activation record the EC model already opens (`ExceptionState.EnterDeclarative`)
in an EC-free `__RunUse` too (`DispatchEmitter.EmitRunUseBody`, two branches); the EC-free program names the record in full and still
imports no exception namespace, so the zero-scaffolding test (a program with no declarative) is unchanged. `conformance-suite/harness/
critical_status.py` reads a run in order: after a critical status the run unit may do exactly one of two things and stay portable, a USE
procedure it invoked executes STOP RUN or GOBACK (`use-ends-run`), or executes RESUME, whose control transfer the standard defines
(§2023:14.9.33.4 GR2, GR3); anything else is `continues`. Its output is a record per edition, `wiseowl/status-reads/<edition>.json`
(digest of the source, declared files and standard input, verdict), read by a new `generate.py --check` rule (`check_tree`, the shape of
the coverage record): a portable test that declares a file and has no current entry, or whose verdict is `continues`, is refused, so no
new test enters the portable suites in this shape. PB6880's output-matching sweep was a scratch script and is not in the tree; the design's
section 3.3 now describes the one reading.

**What the re-probe and the surveys showed** (85: 1147 tests that declare a file, 2002: 727, 2014: 244, 2023: 478; every run reached the
run unit's end). Both named tests are `continues`. Nine tests of the 85 portable suite go on past a critical status and are now
`portable: unverified` with their gnucobol baseline entries: the two above, `1985-GR-III_2-p122`, `1985-SR-XVI_3_3_2-p1` and `-p2`,
`1985-SR-X_5_5_3-1`, `pb1139_same_clauses_legal` (also `continues` at 2002), `pb5572_release_in_declarative_of_input_procedure_85` and
`pb5815_print_file_open_no_use_no_status_85` (the runtime ends the run: its determination, not the standard's). The 2014 and 2023 portable
suites hold none. PB6880's 129 unverified tests are confirmed (128 `continues` at 85; `pb5811_read_odo_past_maximum_by_edition` is
`none` at 85 to 2014 and `continues` at 2023, so it stays unverified), and 25 of the 26 it kept as USE-then-STOP-RUN are `use-ends-run`
(the 26th is `-12`). No test is restored. Suites over all editions: 2272 -> 2263 tests; `suite_status --edition 85` rows 928 -> 936.

**Item 5, a repeated GOBACK RAISING.** `ParseArm.VisitRaisingPhrase` gated each phrase of GOBACK's `(raisingPhrase | statusPhrase)*`
tail, so a phrase written twice drew COBOL0879 twice, against PB6881's one refusal per construct; review R1-4 found the same of a data
description clause written twice (GROUP-USAGE, ANY LENGTH). Every parse-arm gate goes through `ParseArm.Check`, which reports a construct
once among the format phrases of one statement or entry (`ParseArm.PhraseOwnerOf`: a `...Phrase`/`...Clause` node that is one of the
statement's or entry's own phrases); every other occurrence, a subscript or function call at another site, is refused where it stands
(review R2-2). 52 gated rules are covered (kb/Work/PB6883/2026-12-07-finisher-round-3.md).

**Checks.** `critical_status` self-test (must-withdraw: a status shown then the run goes on, a status only counted by a returning USE, EXIT
PROGRAM out of a USE, another statement outside a USE, STOP RUN outside a USE, a 9x; must-keep: USE then STOP RUN, chained USE ending in
STOP RUN, no critical status, RESUME; the record's refusals); `ChoiceIndicatorsEditionGateTests` (exactly one gate error per construct at
the lower edition, and the GOBACK and EXIT PROGRAM RAISING text at 85); `generate.py --check` GREEN (2263 in the suites).

**Finisher (the gate's two reds).** The trace wrote with `File.AppendAllText` (`FileShare.Read`, an `IOException` inside the `FileConnector.Status` setter that a connector reads as its own failure): it now writes through `SharedAppendLog`, the message server's multi-writer log moved to `Control/` and renamed, one sink per process, and an unwritable trace is a `CobolImplementorFatalException` (`IoStatusTraceTests`). Round 2 restored `VisitRaisingPhrase`, so row 1985-FMT-X.5.4.2 is as main has it; no code read is owed (kb/Work/PB6883/2026-12-07-finisher-trace-sink-and-raising-row.md).

**Finisher rounds 2 and 3 (review R1-1, R1-2, R1-4, R2-1, R2-2).** The reading compared a STOP's depth with 0 and let any later
declarative take a critical status. The I-O hook now invokes a selected USE procedure inside `CobolFile.UseSelected`'s scope, and the
declarative's start writes `enter <depth> <file>`, naming the file whose status selected it (a procedure the GR2 guard declines enters
nothing). A critical status at depth d is taken only when the next event is its own file's `enter` at d + 1, after which a STOP or
RESUME counts only above d. The four editions re-recorded with no verdict changed. PB6883's spec_refs cite §2002:9.1.12 p3, §2014:9.1.12,
§2023:9.1.13.1.

