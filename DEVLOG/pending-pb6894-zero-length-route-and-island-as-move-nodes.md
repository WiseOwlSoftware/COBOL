## PB6894: the zero-length-item route and the Tier-C island of a MOVE as emit-tree nodes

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
