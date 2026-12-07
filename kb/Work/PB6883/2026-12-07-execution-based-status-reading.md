# PB6883 addendum 2026-12-07: the execution-based reading of a critical status, the withdrawn and the restored tests

## 1. The rule and the mechanism

"Certain classes of I-O status values indicate critical error conditions ... the implementor determines what action is taken after the
execution of any applicable USE AFTER STANDARD EXCEPTION procedure" (§1985:IX.1.3.4, `cite.py --check` OK; Annex C item 43,
§1985:C.2). The later editions: "The implementor may either continue or terminate the execution of the run unit" (§2002:9.1.12,
§2014:9.1.12, §2023:9.1.13.1, each `cite.py --check` OK; the 2002 and 2014 lists are 3, 4 and an implementor-defined 9, the 2023 list
adds 7). So what the run unit does after such a status is not enumerated, and a test that pins it is not portable (design 3.3).

One mechanism replaces PB6880's matching of printed statuses against expected output (that sweep was a scratch script; nothing of it
was in the tree, and design 3.3 no longer describes it):

- the runtime's I-O STATUS TRACE, `WISEOWL_COBOL_IO_TRACE=<file>` (`IoStatusTrace.cs`, registered in `RuntimeConfig`; the runtime had
  no status trace): the `FileConnector.Status` setter (the one assignment path), `LeaveDeclarative`, `ResumeSignal`, `StopRun` and
  `RunUnit.Terminate` each append a line; the EC-free `__RunUse` now opens the declarative activation record the EC model opened, so
  the USE-procedure depth exists at every edition (DispatchEmitter; an EC-free program names it `global::...Exceptions.ExceptionState`
  and imports no namespace, so the zero-scaffolding test, which has no declarative, is unchanged);
- `conformance-suite/harness/critical_status.py`: `classify` reads a run's lines, `check_tree` is the rule `generate.py --check` runs;
  `status_reads.py` runs the tests: `--record` writes `wiseowl/status-reads/<edition>.json`, `--survey` reads every test an edition
  accepts and records nothing.

## 2. The probe, on this tree (build 0/0)

`1985-GR-VIII_4_5_4-12` (`--std 85`), trace: `status 46 critical depth 0`, `leave 0` (EXIT PROGRAM out of the subprogram's USE
procedure), the run goes on (`M0 BACK FROM CALL`), later `stop 1` and `leave 0`, `end 0`: the first critical status is followed by a
`leave` that ends the last USE procedure, so `continues`, the item 2 shape.
`1985-GR-VII_1_2-p1`: `46`, the USE procedure counts it and returns, `end 0`: `continues`, the item 1 shape. A planted program with a USE
procedure ending in STOP RUN, at 85, 2002 and 2023: `status 35`, `stop 1`: `use-ends-run` at each.

## 3. The surveys (`status_reads.py --edition E --survey`, every test the edition accepts that declares a file)

| edition | tests read | none | use-ends-run | resume | continues | in the portable suite: continues |
|---|---|---|---|---|---|---|
| 85 | 1147 | 974 | 28 | 0 | 145 | 9 |
| 2002 | 727 | 610 | 0 | 11 | 106 | 1 (pb1139, also withdrawn at 85) |
| 2014 | 244 | 202 | 0 | 1 | 41 | 0 |
| 2023 | 478 | 364 | 0 | 15 | 99 | 0 |

Every run reached the run unit's end (no `unrun`).

## 4. Withdrawn: 9 tests, `portable: unverified` (a header edit; their gnucobol baseline entries went with them)

At 85: `1985-GR-III_2-p122` (47, USE returns), `1985-GR-VIII_4_5_4-12` (46, EXIT PROGRAM out of the USE: item 2),
`1985-GR-VII_1_2-p1` (46 counted, USE returns: item 1), `1985-SR-XVI_3_3_2-p1` and `-p2` (35, USE returns), `1985-SR-X_5_5_3-1` (35, USE
returns), `pb1139_same_clauses_legal` (35, the run unit ends outside any USE procedure; also continues at 2002),
`pb5572_release_in_declarative_of_input_procedure_85` (35, USE returns), `pb5815_print_file_open_no_use_no_status_85` (37, no USE and no
status item: the runtime ends the run, which is its determination). At 2002: `pb1139_same_clauses_legal` (the one test above). At 2014 and
2023: none. Every one of the 9 is accepted at 85, so the 2014 and 2023 portable suites hold no test that goes on past a critical status
(49 and 59 tests that declare a file, each read).

## 5. Restored: none

PB6880's 129 tests restored to `portable: unverified`: 128 are `continues` at 85, so the old sweep and the run agree on them;
`pb5811_read_odo_past_maximum_by_edition` is `none` at 85, 2002 and 2014 and `continues` at 2023 (34, then the permanent error replays on
the next READ), so it stays unverified. Of the 26 tests PB6880 kept as USE-then-STOP-RUN, 25 are `use-ends-run`; the 26th, `-12`, is withdrawn
above (the one the sweep got wrong); three more tests are `use-ends-run` and stay portable (`1985-GR-IX_1_3_4-4`, `-5`,
`1985-GR-VII_1_3_5-4`): the matching sweep had not named them. At 2002 to 2023 the portable tests are `none` (113, 49, 59 recorded).

## 6. The record and `suite_status --edition 85`

`wiseowl/status-reads/85.json` 960 tests (none 932, use-ends-run 28), 2002 113, 2014 49, 2023 59, all `none`. `coverage.py --edition 85
--record`: 2481 tests measured, `POINTS 85: CURRENT` (it was STALE for the 9 headers). `suite_status` reads only 85 (2002 has no points
record, 2014 is not a held inventory edition, 2023 is the newest): before (PB6880's after-figures, the base) `rows 928 · points 1006 ·
NIST 6651 · second compiler 0 · transcription 0`; after `rows 936 · points 1006 · NIST 6651 · second compiler 0 · transcription 0`
(the 8 rows whose only cleared witness pinned the action), tests in the suites over all editions 2272 -> 2263.

## 7. Items 5 and 6

Item 5: `ParseArm.VisitRaisingPhrase` gated each phrase of GOBACK's `(raisingPhrase | statusPhrase)*` tail, so a RAISING phrase written
twice drew COBOL0879 twice. The gate is asked of the STATEMENT now (`VisitGobackStatement`, `VisitExitStatement`), as the status
phrase's and OPEN ... SHARING's are, and the phrase visitor is gone. The sweep (`sweep_repeat.py`, 176 gating visitors against the
grammar's repeatable uses): the other repeatable uses are each a distinct construct per occurrence (CLASS-ID, a declarative section, an
OPEN file spec's REVERSED, an OPTIONAL parameter, an INITIALIZE REPLACING item), no phrase written twice that the gate reports per
occurrence. `ChoiceIndicatorsEditionGateTests` pins one gate error per probed construct at the edition below it and the GOBACK and EXIT
PROGRAM RAISING text at 85: `the GOBACK / EXIT ... RAISING phrase requires COBOL-2002 (targeting COBOL-85)`.
Item 6: `cobol_source.USAGE_FORMATS` names `§2002:13.16.58.1` (`cite.py --check` OK on the figure's own text), and so do its self-tests and
design 3.3.

## 8. Owner test requirement (I11)

The change reaches no SORT, MERGE or file-I/O behaviour: the trace only observes the status the runtime assigned and the USE procedure
activation record, and the 9 withdrawn tests are unchanged. Its tests are the self-test of the reading (`critical_status`: the must-withdraw
and must-keep shapes, the record's refusals) and the run of all 1147 + 727 + 244 + 478 tests under the trace.
