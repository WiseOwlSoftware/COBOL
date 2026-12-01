## Entry 4215 — 2026-11-30 23:58 PST — The grammar-fact closure stops at a rule's end, and RuleSpells ignores NOT sets; Suite 85 Stage 2 residue, group B: the lint classifies what it could not, the rewrite reads the lint's data descriptions, 274 more 1985 tests clear; The portability lint refuses a character the program collating sequence chooses (CHAR, MAX and MIN) unless the sequence is STANDARD-1

### The grammar-fact closure stops at a rule's end, and RuleSpells ignores NOT sets

PB6539, PB6540. Re-probe: no program reaches either defect; both are latent. `ParserGrammarFacts.FirstTokenEdges` asked `Closure` to expand rule stop states (`ClosureEdges.RuleEnds`), so a walk from a nullable rule's start returned token edges of every caller's follow; `HeaderWords` and the WHEN OTHER sets read it. `Closure` now never expands a stop state and `RuleEnds`, with no other user, is deleted. `ReservationGateRewriter.RuleSpells` read raw labels, so the `~DOT+` of `commentEntry` counted as spelling DOT; it reads `ParserGrammarFacts.TokenEdges`, which excludes `NotSetTransition`. Two drift tests in `ParserGrammarFactsDriftTests` pin them (the stop-state test fails with the expansion restored). Targeted: 260 passed; whole Tests.Unit 43622 passed, 0 failed.

### Suite 85 Stage 2 residue, group B: the lint classifies what it could not, the rewrite reads the lint's data descriptions, 274 more 1985 tests clear

Notes PB6574, PB6571, PB6576, PB6572, PB6573 (cluster PB6561). Process-only: no compiled program changes, no diagnostic
code used (COBOL8608-COBOL8610 returned). The five notes were one root, the portability lint (`cobol_source.py`) and its
rewrite (`rewrite.py`) knowing less than the standard says about a DISPLAY operand.

**Re-probe.** On the build at d6fd139405, `clear.py` over the 293 1985 folders left 316 tests marked; `suite_status.py
--edition 85`: rows with no cleared test 1,321, 1,639 tests in the suites. The notes' own reasons held.

**PB6571, the lint's class reader.** A name the data division does not declare was "unclassifiable". It now has the class
the standard gives it: DEBUG-NAME and DEBUG-CONTENTS alphanumeric (§1985:XV.3.2.4 GR10), DEBUG-SUB-n numeric, DEBUG-LINE
the implementor's (GR12; the run showed `pb5633` differs between the probe and the suite runner by one line, so the
lint now refuses it), LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER unsigned integers (§1985:VII.1.3.7, XIII.1.2.2); the
items a CD entry's clauses define have the pictures of §1985:XIV.2.2.4 GR 2, 16 and 24 (both options, the clauses and the
series of names); a 66-level entry takes its target's class, or holds what its THRU range holds (§1985:VI.5.11.4 GR1-2);
a sum counter is signed (§1985:XIII.3.19.4 GR1); a symbolic-character is the implementor's (§1985:VI.4.5.4 GR8). Two
reader defects surfaced and were fixed at their root: `PIC ,999` and `PIC 999,.` lost their comma (a comma is a separator
only when a space follows, §1985:IV.4.2.1 SR2), and a REPLACING operand that is the word BY, an identifier or a
function-identifier broke the pairs (`_replacing_operand`); a period before the closing `==` is a period.

**PB6573.** The 19 function-result tests needed no rewrite of the function: UPPER-CASE, LOWER-CASE, REVERSE, MAX and MIN
of alphanumeric arguments and CHAR, CURRENT-DATE, WHEN-COMPILED return alphanumeric items (§2023:15.97.1, 15.15.1,
15.21.1, 15.59.1), whose DISPLAY form is fixed; the lint accepts them and still refuses a numeric result. DESIGN
conformance-suite §3.3 states it.

**PB6572.** `rewrite.py` reads the declarations through `cobol_source.editable_items`: each unit of a multi-unit program,
qualified names, CD items, LINAGE-COUNTER, DEBUG-SUB-n, separate signs (`+9999`), decimals (`ZZ9.99`), BLANK WHEN ZERO,
GLOBAL groups used in a contained program, a missing WORKING-STORAGE, a DISPLAY line broken before column 72, tests that
declare an output-file. Each rewrite is proven by a run (output equal under zero suppression). Results of the proofs
that refused: the debugging sections of two tests observe the added MOVE; a negative zero shows `+` in an edited item; a
WiseOwl BLANK WHEN ZERO decimal item prints without its point while its edited twin prints one.

**PB6576.** The rewrite was wrong: the test stores `AB` into a numeric item, which then holds no number, so moving it
shows `  34`. It now shows the item through `K-NUM-X REDEFINES K-NUM PIC X(4)`; the `.out` is unchanged.

**PB6574.** `pb5313` cleared by the lint's period fix; the two `repeated-destination` tests re-wrapped by hand; the six
`UPON`, four reference-format, national and signed-group tests stay, each with its reason in the addenda.

**Result.** 274 tests joined the suites (69 by the lint alone, 205 by changed text): 1,913 in the suites (from 1,639),
rows with no cleared test 1,036 (from 1,321), accepted-uncleared 338 (from 623); GnuCOBOL 3.2.0 re-run over the 273
changed tests and recorded (PASS 1,281, FAIL 466, 0 without verdict, 9 failures without cause as before; the four
`g85_bf35_*` hangs keep their cause). 42 tests stay marked; the reason for each is in `kb/Work/PB6572/2026-11-30-landing.md`.
`pb5573` was put back: its rewritten text makes GnuCOBOL reject it. Points re-recorded (`coverage.py --edition 85
--record`).

**Self-review.** Architecture: one reader of the data descriptions (the lint's), used by the rewrite, no second copy of
the picture rules. Duplication: `edited_picture` is the one place a numeric item's edited form is decided. The sibling
sweep found the PIC-separator, REPLACING and pseudo-text period defects by running the lint over every 1985 test; a grep
of `tokenize` shows no other punctuation reader. Hot-path cost: none (harness scripts).

**Tests.** `ConformanceSuiteTests_P*`: Passed 20299, Failed 0 (`Conformance.trx`; the first run failed `pb5633`, the
DEBUG-LINE test, which went back to unverified). `g85_bf35_01` and `pb5489_receive_into_numeric_characters_85` among
them: outcome Passed. Self-tests `cobol_source` (12 cases), `rewrite` (18), `clear`, `generate.py --self-test`: GREEN.
`python scripts/semgrep/verify.py`: PASS (no count rose).

### The portability lint refuses a character the program collating sequence chooses (CHAR, MAX and MIN) unless the sequence is STANDARD-1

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

