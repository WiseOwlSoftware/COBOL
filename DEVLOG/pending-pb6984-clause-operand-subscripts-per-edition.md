## PB6984 decided, PB6993 fixed: a clause operand's subscript is a fact of its clause in each edition

**The determination (kb/Work PB6984).** The adjudication of 2026-12-09 and its refuter read the 2002, 2014 and 2023 texts: each
edition defines data-name-n as a user-defined word "including qualification and subscripting if needed" (§2023:5.2.4; §2002:5.1.3),
§2014:E.2 item 25 states the default outright, and each clause's own rule decides. The refuter's four amendments bind: CURSOR and
CRT STATUS are refused in a program that holds nested programs (SR4's GLOBAL), the 2002 SORT table key admits a subscript, and the
REDEFINES refusal is the clause's own sentence. Recorded in `kb/Work/PB6984/2026-12-10-determination.md` (76 citations re-run,
all OK) and in `docs/conformance/3/D-CLAUSE-SUBSCRIPT.md`, which now names its scope per edition. PB6984 flipped to landed;
PB5658 and PB6038 lost their `blocked_by`, each with an addendum saying what the determination settles for it.

**The defect (kb/Work PB6993).** Re-probe on this branch: `ASSIGN USING F-NAME (2)` and `RECORD IS VARYING ... DEPENDING ON R-LEN (2)`
were COBOL2024 at 2002, 2014 and 2023, the 2023 message calling data-name-n "a qualified-data-name ... and carries no subscript", the
reading PB6984 overturned. The cause was `EditionInfo.SubscriptedClauseOperands => Year == 2002`, a per-clause fact written as a
per-edition one. A sibling: `ASSIGN USING F-NAME` naming a table element compiled clean (SR5 lists no ASSIGN exception).

**The fix.** `SubscriptedClauseOperand` holds one row per clause operand the binder admits a subscript on in some edition, one cell
per edition with its rule's designator; the predicate and its `EditionContext` forwarder are deleted and every caller names its row
(FILE STATUS, RECORD KEY and ALTERNATE RECORD KEY with their SOURCE operands, RELATIVE KEY, key-level COLLATING SEQUENCE, CONTROL and its
report twins, the READ/START KEY phrase, ASSIGN USING, RECORD DEPENDING ON). ASSIGN USING and RECORD DEPENDING ON carry their
integer-literal subscripts to the place the runtime reads (`FileModel.AssignUsingSubscripts`, `VaryingRecordInfo.DependingSubscripts`,
`PlaceTable.OccurrenceOf`), screened by the one occurrence screen, which now cites each edition's own subscript rules. The literal-only
form is D-CLAUSE-SUBSCRIPT's, extended to the two clauses. The 2023 refusal sentence quotes §2023:5.2.4; the three pb4118 refusal
expectations that pinned the old sentence were updated.

**Goldens.** `pb6993_assign_using_subscripted` and `pb6993_record_depending_subscripted` (accepted at 2002, 2014, 2023, expected output
derived from §2023:12.4.5.3 GR3b and §2023:13.18.43.4 GR13a/GR15); refusals `pb6993_assign_using_subscript_not_literal` (COBOL7354),
`pb6993_assign_using_table_unsubscripted` (COBOL2270) and `pb6993_record_depending_subscripted_85` (COBOL2024 at 85).

**Self-review.** Architecture: one table, one screen, the rows beside the binder that reads them; no edition comparison added
(the `InlineEditionComparisonDriftTests` ratchet for EditionInfo.cs lowered 20 to 19). Full code: every arm of the screen and of the
occurrence screen cites the edition in force. Performance: the rows are static, read once per operand. Duplication: the four
DEPENDING-place sites read the same `DependingSubscripts`. Not changed: the 1985 code-read records under
`tests/version-matrix/code-reads-1985/` that name the deleted predicate as the reader saw it (their 1985 behaviour is unchanged).

**Tests.** Conformance (pb6993, pb5602, pb6860, pb4118, the two clause folders, FileControlKeyRuleSpecTests,
ClauseOperandQualificationSpecTests): Passed 192/192, the 13 pb6993 tests among them. Unit: Passed 46170/46170. RepoDrift:
331/332 first (CiteRuleArgumentDriftTests: an empty 1985 arm, fixed), then the three affected classes 45/45.
