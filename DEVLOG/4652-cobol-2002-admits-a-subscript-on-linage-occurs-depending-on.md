## Entry 4652 — 2026-12-10 21:31 PST — COBOL-2002 admits a subscript on LINAGE, OCCURS DEPENDING ON, PADDING CHARACTER and SAME AS operands; PB6894: the zero-length-item route and the Tier-C island of a MOVE as emit-tree nodes

### COBOL-2002 admits a subscript on LINAGE, OCCURS DEPENDING ON, PADDING CHARACTER and SAME AS operands

kb/Work PB5658, under the PB6984 determination (D-CLAUSE-SUBSCRIPT): at COBOL-2002 a data-name-n is "User-defined word, including
qualification and subscription if needed" (§2002:5.1.3), and four clauses print no rule refusing one, saying only that their
data-names "may be qualified".

**Re-probe (base 170bd5413b, `--std 2002`).** `LINAGE IS LN (2)`, `PADDING CHARACTER IS PC (2)`, `OCCURS 1 TO 5 DEPENDING ON CNT (2)` and
the report group's `OCCURS ... DEPENDING ON CNT (2)` were refused with COBOL2024; `SAME AS TA (2)` was a parse error (COBOL0001); the
table SORT's `KEY TK (1)` was refused with a 2023 citation at 2002.

**Fix.** Four rows of `SubscriptedClauseOperand` (`Linage`, `OccursDependingOn`, `PaddingCharacter`, `SameAs`), each admitted at 2002
and refused at 2014 and 2023 by its own rule. Each caller captures through `DataBinder.ClauseDataNameSubscripted` and screens the
occurrence with `DataBinder.ScreenClauseOperandOccurrence` (moved from `FileControlBinder` so the data division, the report section
and the type expansion ask the same screen). The subscripts travel to the one place that reads the operand: `PlaceTable.OccurrenceOf`
for LINAGE and the report count; `PlaceBuilder.ResolveDepending`, now the one place of a data-division OCCURS DEPENDING ON object, for
the occurrence counts, the record wrap, the READ length, the frozen sending extent and the strong group comparison; the
external-file identity for LINAGE and PADDING; and the repository record (`OccursRecord.DependingSubscripts`, the
`OccursDependingSubscripts` attribute field). `DependingAdmission` judges a subscripted object by the subscripts it is written with
(`UnselectedTableElement`), and SR18's range check reads the selected occurrence's offset. A record published with a subscripted
object takes the whole-area form. The SAME AS grammar takes the shared `dataReference`; `TypeExpansion.ExpandSameAsEntry` screens the
occurrence and asks SR1's OCCURS-subject refusal only where the row refuses. The table SORT's key data-name stays refused at 2002 as
a WiseOwl COBOL reading of §2002:14.8.36.3 GR18 (recorded in D-CLAUSE-SUBSCRIPT; it departs from PB6984's table, so it waits on a
decision), and its message now cites each edition's own rule.

**Goldens.** `pb5658_linage_subscripted`, `pb5658_padding_subscripted`, `pb5658_odo_subscripted`, `pb5658_report_odo_subscripted` and
`pb5658_same_as_subscripted` (accepted at 2002, outputs from the cited rules); refusals at 85, 2014 and 2023 for each arm; 2002
refusals for an out-of-range literal (COBOL7355), a data-name subscript (COBOL7354), an unsubscripted SAME AS table element (COBOL2270)
and the SORT table key (COBOL2024). The first runs found two expectations of mine wrong: STEP 2 prints `* * *`, and PADDING
CHARACTER changes no input-output here (docs/FILES_DESIGN.md), so that golden proves translation only.

**Rows.** FMT-13.18.49.2 and 2002-FMT-13.16.47.1 keep CONFORMS with their code-location moved from `SameAsTargetName` to
`SameAsTarget` and `SubscriptedClauseOperand.SameAs` (record_verdicts batches, the old symbol retired; GAP 0 → 0 and 2553 → 2553).
The preflight's first run was RED on three drift classes this change owed: the binder member readers list (the moved screen and its
new readers), the grammar name-slot label (`refDataReference1`) and those two code-locations. PB5658 stays open for the SORT table key decision and the SEND / RECEIVE and record-key-name operands
(addendum `kb/Work/PB5658/2026-12-10-2002-operands-landed.md`).

### PB6894: the zero-length-item route and the Tier-C island of a MOVE as emit-tree nodes

Wave 20262455 B took two more shapes of kb/Work PB6894's list off `MoveEmitter`'s text.

**The zero-length-item route.** §2023:14.9.25.4 GR1 makes a zero-length sending item move "as if literal-1 were specified as a zero-length literal", and whether an item is
zero-length is a run-time state (§2023:8.5.4), so `MoveEmitter.EmitReceiver` writes `if (<length> == 0) { <SPACE or ZERO's store> } else { <the statement's store> }`. The
re-probe on main 52c06c5c1a (`zlg.cob`, an occurs-depending group of zero occurrences into `PIC X(4)`; `zld.cob`, a DYNAMIC LENGTH item into it) showed the route as text
and printed `[    ]` then `[XY  ]`, the spec's answer. The new `Verbs/ZeroLengthItemMove.cs` builds it as one `If` node of family Move when the length (a group's
`PlaceTree.SendingGroupValue`, an elementary item's read, each a `string`'s `Length`) and both arms build; each arm is `MoveEmitter.TryNode`'s node for its own kind, under
the plain store's conditions. A READ INTO current record, a numeric receiver (whose zero arm is the figurative-to-numeric fill) and an arm with no node keep the text whole.
For the else arm of a dynamic-length sender, `AlphanumericMove.IsSender` now admits a dynamic-length alphanumeric or national item: §2023:8.5.1.10.4 treats a sending one as a
fixed-length item of its current length, which its string field holds.

**The Tier-C island.** A group MOVE into a receiver with no character image is the loud statement. It now has one node form, `EmitText.LoudStmt(EmitBuilder, string)`, beside
its text twin, and `GroupMove` builds both island arms (into a group, into an elementary operand) with it; the reason text is stated once (`GroupMove.IslandReason`,
`ElementaryIslandReason`) for both forms. No legal source reached either arm in the probes: COBOL1724 and COBOL1931 refuse the shapes first.

**Left on text, and why**: the overlap stores (their storage images are text), the debugging re-identification (the statement's text locals), and GR9's element moves, whose
`for` declares two locals; the `For` node takes one `LocalDecl`, and hoisting the bound would reorder the IL.

**Proof.** `python scripts/arch/compare_oracle.py --conversion --families Move` printed `=== ARCH-ORACLE: CONVERSION — 413 of 24533 cases moved their tree and/or C# text
and nothing else: the Roslyn IL and the diagnostics are identical (baseline 52c06c5c1ae4, new 80dd0a684a6c-dirty) ===`. The targeted unit run (GroupMoveTests,
AlphanumericMoveTests, EmitFamiliesDriftTests, ZeroLengthSubstitutionDriftTests, MoveOverlapDriftTests, Gr4GroupDecisionDriftTests, UnconvertedCSharpRatchetDriftTests,
PlaceTreeDriftTests, ThrowArmRatchetDriftTests, RuntimeRefsDriftTests, ReceivingStoreDriftTests, ExtractBoundaryDriftTests) printed `Passed! - Failed: 0, Passed: 76`.
The two new tests, `GroupMoveTests.TheZeroLengthItemRoute_IsOneIfNodeOfTheMoveFamily` and `TheLoudStatementNode_PrintsAsItsText`, printed `Passed: 2`. No conformance row
moves: the conversion is behaviour-neutral (the note's `closes_rows_reason`).

**Re-recorded** (`WISEOWL_COBOL_UPDATE_SNAPSHOTS`, DESIGN-test-build-ci.md §3.3; the change intends the text change and the oracle proved the IL identical):
`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_intrinsics.85.g.cs.txt` and `char_string_ops.85.g.cs.txt`, where UNSTRING's implied MOVE from its dynamic-length
temporary now prints the route as the `If` node's lines (`if (… .Length == 0)`, then `{`, the store, `}`, `else`).

**Self-review.** Architecture: one node form of the loud statement beside its text, one reason per island arm, the route's arms built by the existing per-kind packages and
not by a second dispatch. Code: the node path asks the same `ReferenceEquals(identified, target)` and no-overlap conditions as the plain store, and the length reader is
the twin of the text's two arms. Performance: the text `len` is now computed only when the node path refuses. Duplication: the island reasons were two copies of a
`TierCIsland.Reason` call in each form, now one.

