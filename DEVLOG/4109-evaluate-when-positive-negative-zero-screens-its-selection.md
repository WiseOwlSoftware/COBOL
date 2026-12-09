## Entry 4109 — 2026-11-28 13:58 PST — EVALUATE WHEN POSITIVE/NEGATIVE/ZERO screens its selection subject through the written sign condition's operand rule

**PB6329.** `EVALUATE NUM(1:2) WHEN POSITIVE` (NUM PIC 9(4)) compiled clean, while the written `IF NUM(1:2) IS POSITIVE`
is refused with COBOL0844, and `EVALUATE IDX WHEN POSITIVE` with IDX an index data item compiled clean too. A
partial-expression selection object is the condition that results from preceding it by the selection subject
(§2023:14.9.13.3 SR8; §2002:14.8.12.2 SR8; §2014:14.9.12.2 SR8), whose sign operand is an arithmetic expression
(§2002:8.8.1; §2014:8.8.4.1.6.2 SR1 and §2023:8.8.4.7.3 SR1 "any single numeric data item ... or any form of arithmetic
expression"). The partial arm read the subject place's declared category (`SignOperandOf`), where the written arm runs
the §2023:8.8.1.1 class screen; the slice is class and category alphanumeric (§2023:8.4.3.3.4 GR6) and an index data item
has no arithmetic-expression context (§2023:13.18.60.3 SR10), so the category test was a second, weaker copy of the rule.

**Re-probe (own build, before the change).** p1 (refmod subject) and p3 (index data item subject) compiled with exit 0 at
2002, 2014 and 2023; the written spellings refused with COBOL0844. At 1985 both give COBOL0900 (a partial expression as an
EVALUATE selection object is a 2002 construct), so the rule holds from 2002.

**Fix.** `ExpressionBinder.ScreenPlaceOperand` exposes the post-resolution body `RefExpr` already ran (`OperandRef`, whose
unused `dref` parameter went), and `ConditionBinder.SignOperandOf` asks it for a data-item subject over the operand as
written (the recorded intermediate, PB1468, is looked through), so the category test is gone. A computed or boolean
subject's intermediate keeps its own path. Composes with PB6232's `EvaluateSubjectBinder` change: the single-use in-place
value and the intermediate both reach the same screen.

**Goldens.** `14.9.13-EVALUATE/pb6329-evaluate-sign-refmod-subject` and `pb6329-evaluate-sign-index-data-item-subject`
(refused at 2002, 2014, 2023 with COBOL0844); `pb6329_evaluate_sign_numeric_subjects` (accepted 2002, 2014, 2023: one use,
three uses, arithmetic subject, NOT ZERO). Sibling sweep: every other `new BoundNumRef(` site outside ExpressionBinder
either builds a compiler temporary or already asks `IsArithmeticOperandClass` (ReportWriterBinder).

**Rows.** None: the note claimed no inventory row.

**Review R1-1 (index-name subject).** The branch review found `EVALUATE IX WHEN POSITIVE` (IX an INDEXED BY index-name)
still compiled: `EvaluateSubjectBinder` binds an index-name as `BoundComputedOperand(BoundIndexRef)`, and
`SignOperandOfComputed` returned it unscreened, while the written `IF IX IS POSITIVE` is refused with COBOL1637
(§2023:13.18.38.3 SR7: index-name-1 may be specified only as a subscript, in PERFORM/SEARCH VARYING, in SET, or in a
relation condition). Fix: new `ExpressionBinder.ScreenIndexNameSignOperand` runs the private `IndexNameExpr` under the arithmetic context;
`ConditionBinder.SignOperandOf` sends an index-name subject through it (the same strict-refuse / `--permissive`-warn
verdict as the written form). Golden: `14.9.13-EVALUATE/pb6329-evaluate-sign-index-name-subject` refused at 2002, 2014, 2023
with COBOL1637.

Review round 1 (R1-1 still open for the multi-use shape): when two or more sign arms (or a later arm) make the subject a
§2023:14.9.13.4 GR3 intermediate, `SignOperandOf` now reads the operand the intermediate stands for (`Written`) before the
index-name test, so the screen runs on that path too and the splice returns the intermediate numeric reference. Golden:
`14.9.13-EVALUATE/pb6329-evaluate-sign-index-name-multi-use-subject` (WHEN POSITIVE + WHEN NEGATIVE), refused at 2002, 2014, 2023 with COBOL1637.

