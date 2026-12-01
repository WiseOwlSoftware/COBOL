## Suite 85 Stage 2 residue, group B: the lint classifies what it could not, the rewrite reads the lint's data descriptions, 274 more 1985 tests clear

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
