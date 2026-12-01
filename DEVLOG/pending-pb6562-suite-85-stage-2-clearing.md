## Suite 85 Stage 2: clear.py and rewrite.py land as harness tools, and 1,401 accepted-uncleared 1985 tests clear

kb/Work PB6562 (cluster PB6561, PB6046 Stage 2). The pilot (PB3178) had cleared 77 % of its accepted tests with two scratch
scripts. They are now `conformance-suite/harness/clear.py` and `rewrite.py`, one mechanism each, with self-tests in
`harness/selftests/clear/` and `harness/selftests/rewrite/` (no hard-coded scratch path; the program runner and the
generator check are injected so the cases plant them).

**Re-probe.** On the base `suite_status.py --edition 85` read 2,190 accepted-uncleared rows and 238 tests in the suites;
1,717 tests carry `portable: unverified` and are accepted at 85. `clear.py` over the 293 `cases/*@1985-*` folders (24 s)
cleared 1,023 as they were and the lint refused 694: 538 on a numeric DISPLAY.

**rewrite.py, and the two cases the pilot's residue named.** Table item: a subscripted reference (`CNT (1)`) is moved to
its own edited item (`CNT-E1`, `CNT-E2`; the plain item is `CNT-E`); a name inside any parentheses (a subscript or a
reference modification of another operand) is never replaced, which the first run showed: `WS-LINE (1:WS-I)` had been
edited and the program no longer compiled. Multi-line DISPLAY: a statement ends at a period or where the next line
begins a verb or area A, so a continuation line that starts with a literal belongs to it. Three more findings of the
runs: the edited items go at the end of WORKING-STORAGE and not before the PROCEDURE DIVISION (a REPORT SECTION lay
between and took `LC-E` as an RD entry); a DISPLAY that follows another statement on its line (`COMPUTE K = 5. DISPLAY
K.`) is moved to a line of its own so the MOVE follows the COMPUTE (`split_displays`); a one-digit item cannot be edited
and stay a digit, so it goes through `PIC X` (an integer item moved to an alphanumeric one gives its digit,
§1985:VI.6.19.4 GR3c: the output is the old one exactly). A test that declares stdin, an output file, servers or a build
is skipped (the probe run supplies none of them) and a declared library text goes in with `--with`. Each rewrite is run
at 85 and written only when the output equals the old `.out` under zero suppression: after the fixes 1 test differed
(`pb5489`, a RECEIVE) and only that one was left unwritten.

**Result.** Both tools over the 85 folders: 1,639 tests in the suites (238 before), WiseOwl 1,519 of 1,519 PASS at 85
(`run.py --compiler wiseowl`). 316 tests stay marked, each with the lint's own reason: 153 numeric DISPLAY the rewrite does
not reach (56 programs of more than one unit, 29 with a signed or decimal item, 18 qualified names, 14 lines that would pass
column 72, 7 with no WORKING-STORAGE), 124 unclassifiable names, 19 function results, 6 implementor-defined devices, 14 other.
Tests the rewrite changed but the lint still refused (a second, unreached numeric operand) are put back as they were.

**GnuCOBOL and the harness.** `run.py --compiler gnucobol` at `-std=cobol85` (WSL, chunks of 100) and `measurements.py record`:
1,766 of the 1,767 tests of the population have a verdict (PASS 1,277, FAIL 469, NOT APPLICABLE 7, NO VERDICT 13); the status
line's second-compiler term went from 2 to 10 (1 test with no verdict, 9 failures with no cause: eight Report Writer tests that
run away under GnuCOBOL and one output difference). A defect found on the way: `run.py` kept a process's whole output in
memory, and those runaway programs printed without end until the host killed the harness; `execute` now keeps at most 64 MiB
per stream and ends the process (NO VERDICT, bucket `runaway`; `run.py --self-test` arm `run-floods`, a `test_measurements.py`
expectation). `pb6150_key_alphanumeric_85` was adjudicated `non-portable-test` (its bucket's 104 other tests are).

**Self-review.** Architecture: `clear.py` reads no header itself (the generator's check is the one lint, §10); `rewrite.py`
asks the compiler through `run_probe.py`, never a second parser. Full code: the zero-suppression comparison is the pilot's,
unchanged, plus the identity case. Duplication: the continuation and column-72 limits are `cobol_source.py`'s margin R, the
rewrite reads columns 8 to 72 the same way. Performance: 538 programs rewrite and run in 77 s with 6 jobs.
