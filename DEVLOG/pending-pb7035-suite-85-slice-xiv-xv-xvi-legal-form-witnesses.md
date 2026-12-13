## PB7035: suite 85 slice XIV, XV, XVI and the 1989 amendment: 17 legal-form witnesses, 10 portable; 31 of 57 rows cleared and 612 of 614 NIST units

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
