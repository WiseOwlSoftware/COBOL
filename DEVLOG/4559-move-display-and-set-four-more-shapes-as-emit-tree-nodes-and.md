## Entry 4559 — 2026-12-09 01:16 PST — MOVE, DISPLAY and SET: four more shapes as emit-tree nodes, and a GLOBAL item's profile named by its container (PB6886, PB6894, PB6895, PB6874)

Wave 20262408 group B took the shapes kb/Work PB6886, PB6894, PB6895 and PB6874 leave on the text path and built the ones whose operands already have a tree.
Each is behaviour-neutral: the Roslyn IL and the diagnostics of every oracle program are unchanged.

**Re-probe.** On the base build (e6e62ffe48), probe programs under the wave's scratch directory showed every shape still written as text: `DISPLAY G` of an
alphanumeric group (`DisplayNodesTests.TheOtherDisplays_KeepTheirText` counted it), `MOVE AX TO R1` from an alphanumeric item (`NumericMoveTests` asserted
`CobolNum.FromAlphanumericSending(X)` as text), the same-usage float copy `F2 = F1`, `SET IX TO N` with a numeric item amount (`SetNodesTests.ASetWithANumericItemAmount_KeepsItsText`),
and in a contained program `DISPLAY GN` and `MOVE LN TO GN` of the container's GLOBAL item, printed as `_P_0` reached through the enclosing class.

**The mechanisms.**
- *A GLOBAL item's profile* (§2023:13.18.27.4 GR2). `PlaceTree.Profile` refused every profile the unit's own class did not declare. `TreeEmission.ProfileOwners` now maps each
  profile a unit may name to the class that declares it: the unit's own (`RecordStructEmitter.ProfiledItems`), or the nearest container whose data declares the GLOBAL item
  (`ProgramEmitter.Containers` walks the unit's containment chain). The tree names the container's field by its declaring type. This one fact converts the GLOBAL lines
  of PB6886 (a receiver), PB6894 (a sender) and PB6895 (a DISPLAY operand).
- *An alphanumeric or national sender of a numeric MOVE* (§2023:14.9.25.4 GR6d.3, checked by GR6d.1). `NumericMove.Sent` builds a literal's or an elementary item's
  characters as `CobolNum.FromAlphanumericSending` at scale 0, `NumericRenderer.AlnumNum`'s value under `SendingRef.MoveToNumeric`.
- *GR6c's same-usage copy* between two floating-point items in their native carriers (`NumericMove.SameUsageFloat`). The receiver takes the sender's read unchanged, as
  `NumericRenderer.FloatCarrierRead` reads a native item in the exempt `SameUsageMove` context.
- *A group's value* (§2023:13.18.29.4 GR1b, GR2b, GR3). `PlaceTree.SendingGroupValue` is `PlaceRenderer.SendingGroupValue`'s dispatch for the record-struct places:
  `AsImage()`, `AsBits()` or `AsNat()`. The last two are now named by `RecordStructMembers.AsBitsName`/`AsNatName`, which the bit and national codecs' declarations
  spell. `DisplayNodes.Group` reads a fixed-length group as `OperandText.AsTransferString` does (DOC-A.1-56): the one-way transfer image of a group with a pointer
  or object leaf, and the group's value otherwise.
- *A SET amount that is a fixed-point numeric item* (`SetNodes.NumericItem`, §2023:14.9.39.4 GR2a.1 and GR3): its value at its picture's scale, widened to the
  landing's `Int128`. The same amount serves SET pointer UP/DOWN BY.

**Proof.** `python scripts/arch/compare_oracle.py --conversion --families Display,Move,Set,PointersAndAllocation` (baseline e6e62ffe48a4) printed
`=== ARCH-ORACLE: CONVERSION — 574 of 24451 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline e6e62ffe48a4, new 997dd7d94a1e-dirty) ===`.
The first run named only Display, Move and Set, and reported `NOFAMILY suite/2002/pb465_set_pointer_range_ec`. That was the SET pointer UP BY amount, a node of the
pointer family, and naming that family accepted it.

**Tests.** `DisplayNodesTests` now holds seven converted DISPLAYs, including `G.AsImage()` and `NG.AsNat()`, and the `AsNat` declaration the node calls. An
occurs-depending group and a function keep their text. `NumericMoveTests` holds twelve converted MOVEs (the alphanumeric sender and `F2 = F;`) and a new
`AMoveIntoAContainersGlobalItem_IsAMoveStatementNode`. `PlaceTreeTests.AProfileIsTheFieldOfItsDeclaringClass_AndAnUndeclaredOneIsRefused` names a container's
profile by its class. `SetNodesTests.ASetWithANumericItemAmount_LandsItsValueAsNodes` replaces the text witness. No file was re-recorded.

**Self-review.** The duplication lens found four copies of one rule: a native `long`/`ulong` carrier widened to the `Int128` a runtime parameter takes, in `DisplayNodes.Number`, `DisplayNodes.FoldedFunction`, `NumericMove.Stored` and the new `SetNodes.NumericItem`. They are now one, `NumValue.Widened`, and the oracle still prints 574 CONVERTED with the IL identical. The other lenses found nothing more. Each node arm cites the text arm it twins (`AlnumNum`, `FloatCarrierRead`, `SendingGroupValue`,
`LandAmount`), and each refuses what its twin handles differently. `ProfileOwners` runs once per unit, over the unit's containers' profiled items.

**Notes.** PB6886, PB6894, PB6895 and PB6874 each gain a Landing section with these sites and stay open for their remaining shapes. The landing closes no inventory row
(`closes_rows: []`, a behaviour-neutral conversion). `editions: []` is recorded for PB6874, PB6886 and PB6895 with its reason (`work.py set-editions`).

