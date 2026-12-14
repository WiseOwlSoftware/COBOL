## Entry 4753 — 2026-12-13 16:14 PST — The COBOL-85 suite learns the implementor-only witness kind, and its lint judges only what a run can execute

kb/Work PB7141 (decision), for kb/Work PB7024's step 2. Some 1985 rows have no portable witness at all: every effect a
program can show of them is the implementor's (the message control system's queues, §1985:XIV.2.2.4 GR4; the object-time
debugging switch; where margin R lies). `obligations.py` counted such a row owed for ever, so the suite's rows term could
never reach zero.

A new witness kind, `implementor-only`, sits after `derivation`. A row takes it when `conformance-suite/implementor-only.json`
rules it so: a citation in the row's own document, a quote the cited rule holds, the argument, and a refuter record
file under `conformance-suite/` whose record of the row attacked this question (`"ruling": "implementor-only"`) and is
UPHELD. The quote is checked by `cite.py`'s own ruling in a new arm of the DOC CITATIONS audit (PAIRS: every pair of a
paired register must hold, where prose may quote a label), so the suite generator stays free of the spec reader.
A `cases/` test accepting the edition must also name the row, to pin WiseOwl's own choice. The generator refuses an entry
missing any of these (`load_implementor_only`); `obligations.classify` refuses a ruled row with no pinning test. The row
then owes no suite test, and a NIST unit mapped to it is met (`crosswalk.MET`). The register lands empty; the PB7024
rulings fill it.

The review's round 1 found that any UPHELD record of the row was accepted, a derivation's refutation included (fixed: the
record must name the question), and that the refuter path and the quote went unchecked (fixed). The first gate found that
checking the quote inside the generator pulled `cite.py`'s whole import graph, and 25 undeclared file probes, into the
suite target; a check against the rule catalogs alone refused 13 of the 27 real rulings, whose latitude lies in clauses
the catalog does not hold (Appendix C.2, Part I's module optionality), so the check moved to the audit.

The portability lint (`cobol_source.py`) now judges only the statements a run can execute in its DISPLAY, collating and
ordering checks (`reachable_procedure`): a paragraph or section that nothing names and that control cannot fall into, after
a STOP RUN or GO TO that ends a sentence with no conditional word, is still compiled but never run. EXIT PROGRAM
does not end fall-through: in a program no CALL entered it continues with the next statement (§1985:X.5.4.4 GR1); the
review caught that, and conditional phrases written without their optional leading word (NO DATA, EOP, SIZE ERROR). So a test
can show that a legal form is accepted (what an SR row owes) by placing it there, with no output depending on it: the
PB7024 rulings need it for `DISPLAY 12` (§1985:VI.6.10.3 SR2), whose display form §1985:VI.6.10.4 GR1 leaves to the
implementor.

Measured on this branch: `obligations.py` unchanged at 148 of 2971 observable rows (implementor-only 0); `generate.py
--check` GREEN over 12182 tests. Self-tests: every `conformance-suite/harness/selftests` suite PASS (obligations case 12
new), `generate.py --self-test` ALL GREEN (the register and reachability arms new), `audit_doc_citations.py --self-test`
PASS (PAIRS new).

