## Entry 4617 — 2026-12-10 05:31 PST — Floating-point and de-editing MOVE senders, and MOVE CORRESPONDING's deferral region, as emit-tree nodes (PB6886, PB6894; PB6892 landed); PB6984 decided, PB6993 fixed: a clause operand's subscript is a fact of its clause in each edition

### Floating-point and de-editing MOVE senders, and MOVE CORRESPONDING's deferral region, as emit-tree nodes (PB6886, PB6894; PB6892 landed)

Wave 20262446 A took the DISPLAY-node group (kb/Work PB6892, PB6886, PB6894, PB6874) and converted the two shapes whose prerequisites had landed.

**PB6886, the numeric MOVE.** The re-probe on main 40861371e6 (`probes/fsend.cob`, `probes/fstd.cob`) showed seventeen MOVEs still text: every
floating-point sender into a fixed-point, edited or other-usage floating-point receiver, and every numeric-edited sender. `Verbs/NumericMove.cs` now builds
them: `FloatSent` reads a floating-point item of another usage as `double` (checked by `CobolFloat.Sending` for a standard usage, §2023:14.6.13.2 GR3), `Landed`
lands it at the receiver's `ReceiverScale` through `CobolFloat.ToScaledUnchecked` with truncation (§2023:14.6.8.2 GR4; the approximation twin for a frozen function
value), `FloatStored` stores it into a floating-point receiver (`StoreSingleChecked` for binary32, §2023:14.9.25.4 GR6d.4.a), and `DeEdited` gives a numeric-edited
sender's value as de-editing establishes it (§2023:14.9.25.4 GR6d.1; `CobolEdit.DeEdit` with its editing configuration as typed constants, or
`CobolLocaleEdit.DeEdit`). Each is the text's arm (`NumericRenderer.FieldNumCore`, `StoreArgs`, `EditedLanding`, `MoveEmitter.ConvertSource`'s float arm) as nodes.
The probe's run output is byte-identical before and after; the printed C# loses only the trailing default arguments the printer drops.

**PB6894, MOVE CORRESPONDING.** Under EC-DATA-INCOMPATIBLE checking the implied MOVEs run inside §2023:14.7.6 GR6's deferral region, which was text because the
tree had no `Try`. It has one now, and `CodeWriter.OpenStatements`/`CloseAsNodes` records the pairs as nodes, so `CorrespondingEmitter.Deferred` builds the region
as Move statement nodes (`DeferralRegion`) for every CORRESPONDING verb; a pair still on text, such as ADD and SUBTRACT CORRESPONDING's arithmetic, is the one hatch
in the `try` body. The first shape put the run in a new member, and the preflight's `UnconvertedCSharpRatchetDriftTests` refused it (a member that opens a run is a
raw-text site, and the list takes no new member): the run now opens in the listed `Deferred(Action)` and the nodes come from a static builder.

**Register.** PB6892 is `landed`: DisplayNodes landed in 64b4203335 and every shape it refused is a line of PB6895. The stale `blocked_by` of PB6886 (PB6872) and
PB6894 (PB6873) are cleared, both blockers being landed. PB6874 was re-probed (SET pointer TO ADDRESS OF and SET ADDRESS OF a based item are still text: their
cell and based-pointer members are places `PlaceTree` does not name) and carries no work this wave. No conformance row moves (`closes_rows: []`, behaviour-neutral).

**Proof.** `python scripts/arch/compare_oracle.py --conversion --families Move,Display,Set --base 40861371e6`: `=== ARCH-ORACLE: CONVERSION — 74 of 24471 cases
moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical ===`, exit 0. `NumericMoveTests` (25 Move nodes) and
`GroupMoveTests.TheDeferralRegionOfMoveCorresponding_IsMoveStatementNodes` hold the shapes; the targeted unit filter passed 94 of 94.

**Self-review.** The float sender's same-usage exclusion keeps GR6c's copy with `SameUsageFloat` (a checked same-usage read is text, never the conversion); the
de-edit arm refuses PICTURE EDITING rules as the edited receiver does; the region's local name is taken before the pairs emit, as the text took it, so every later
name is unchanged.

### PB6984 decided, PB6993 fixed: a clause operand's subscript is a fact of its clause in each edition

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

