## The portability lint refuses a character the program collating sequence chooses (CHAR, MAX and MIN) unless the sequence is STANDARD-1

Note PB6574, the branch review of train-20261201T061642Z, round 1 (wave 20262239, group A). Process-only: no compiled
program changes; no diagnostic code used (COBOL8623-COBOL8625 returned).

**R1-1, the finding.** The train's lint passed `DISPLAY FUNCTION CHAR (67)` as an alphanumeric result, and cleared
`1985-GR-III_2-p7` on it with `.out` `F2 B 1 OK`. CHAR's value is "the character in the alphanumeric program collating
sequence having the ordinal position specified by argument-1" (§2023:15.15.4 RV1), and "If the current program collating
sequence was not specified by an ALPHABET clause, the implementor determines the value" (§1989:A.2.9.4 RV2): on an
EBCDIC native set ordinal 67 is not `B`. Re-probe: `display_issues` over the test returned no issue.

**The sibling arm.** MAX and MIN of alphanumeric arguments choose by "the rules for simple conditions" (§2023:15.59.4
RV1), which compare by the same sequence; the lint passed them too, and seven 1985 MAX and MIN tests had been cleared on
it. The sweep was the lint's function table itself: of the functions it typed alphanumeric (CHAR, CURRENT-DATE,
WHEN-COMPILED, UPPER-CASE, LOWER-CASE, REVERSE, MAX, MIN), only CHAR, MAX and MIN choose a character by the collating
sequence; the case folding and REVERSE do not.

**The fix.** One class, `COLLATED_CLASS`, for a result the program collating sequence chooses: CHAR's, MAX's and MIN's of
alphanumeric arguments, and a case or REVERSE function of one. `display_issues` passes it only in a unit whose PROGRAM
COLLATING SEQUENCE clause names an alphabet that is STANDARD-1 (`standard_collating`, §2023:12.3.7.4 GR7c: "as specified
in ISO/IEC 646 International Reference Version"); everywhere else the refusal names the reason. `1985-GR-III_2-p7` now
proves CHAR by `FUNCTION ORD (FUNCTION CHAR (67)) = 67` (§1989:A.2.31.4 RV1) and shows `F2 1 OK`; the seven MAX and MIN
tests name `ALPHABET ISO-SEQ IS STANDARD-1` as their program collating sequence, so the order their output holds is the
standard's. All eight run with the same output on WiseOwl (run_probe at 85, stdout equal to each `.out`) and PASS on
GnuCOBOL 3.2 under WSL (`run.py --compiler gnucobol`: PASS 8). DESIGN-conformance-suite.md §3.3 states the rule.

**The leads.** R1-2: `rewrite.fit` indented a broken line's rest by the whole line, so a numbered line's rest began in the
sequence area; the indent is now the program text's and the rest keeps a debugging `D`. R1-3: `rewrite.rewrite` gave
every later unit every earlier unit's GLOBAL items; a unit now sees only the global names of the programs that contain it
(their END PROGRAM after its PROGRAM-ID), its own declaration in any form hides one, and a global name of another form is
never rewritten (§1985:X.1.3.8.2). Found on the way: a rewrite Skip named the line of the unit, not of the test;
`split_displays` now returns each line's origin. R1-4: the sum-counter comment quotes §1985:XIII.3.19.4 GR1 exactly.

**Verdicts.** `generate.py --check`: GREEN, 11496 tests, 1913 in the suites. Self-tests of the harness: GREEN, 13 ran.
`dotnet test` over the eight tests' `ConformanceSuiteTests` rows and `ConformanceSuiteRunnerDriftTests`: Passed 28,
Failed 0. `coverage.py --edition 85 --record`: 2455 tests recorded (the eight re-measured).
