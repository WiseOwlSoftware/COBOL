## Entry 4709 — 2026-12-12 11:06 PST — PB6874: SET CONTENT's numeric extremes, SET TO ENTRY and SET TO ADDRESS OF FUNCTION as emit-tree nodes

Wave 20262471 group A, a staged step of the SET family's conversion (kb/Work PB6874; the note stays open until the family flips).

**Re-probe.** On main 82c1fa3d3b every suite case naming SET CONTENT, ENTRY, ADDRESS OF FUNCTION or an object-reference SET was compiled with `--emit-tree`
and its raw statements traced back to their source lines. `SET CONTENT OF n TO FARTHEST-FROM-ZERO` (and NEAREST-TO-ZERO) into a fixed-point item was text
although the same value written as `MOVE 9999.99 TO n` was a Move node, and every `SET … TO ENTRY` and `SET … TO ADDRESS OF FUNCTION` was text.

**The mechanisms.**
- Format 15's numeric arm: `SetContentBinder` binds the extreme (§2023:14.9.39.4 GR32, GR36) as the sender of a `BoundMove`, a `BoundComputedOperand` over a
  `BoundNumLiteral`. The numeric MOVE's nodes took only a `BoundNumericLiteral`, so the store fell to the text. `NumericMove.LiteralText` is now the one test of a
  literal sender, the source's or the binder's (no float carrier: that literal renders on the binary64 lane), asked by `Sent`, `FixedPointSender` and `FloatOf`.
- ENTRY and ADDRESS OF FUNCTION: `SetNodes.TryEntry` and `TryFunctionAddress` locate the unit once (`ProgramRegistry.EntryOf`, `FunctionAddressOf`) by the literal or
  by the identifier's characters in the edition's spelling (`SetNodes.UnitName`; §2023:8.4.3.13.4 GR1, §2023:8.4.3.12.4 GR1), store the pointer into each
  receiver in order (§2023:14.9.39.4 GR16, GR14) and screen a function of a compile-time signature first. With the not-found condition (or, under a screen,
  EC-FUNCTION-PTR-INVALID) checked, the raise is `EcEmitter`'s text and the statement keeps its text. `AlphanumericMove.HoldsItsCharacters` is now the one test of an
  item whose read is its characters, shared by the alphanumeric MOVE's sender and `UnitName`.

**Kept as text, with owners** (DESIGN-emit-tree.md): Format 5 (the OO units have no `EmitContext.Tree`), the checked raises, a float or past-`Int128` extreme, and
the shapes the note already lists.

**Proof.** `compare_oracle.py --conversion --families Move,Set,PointersAndAllocation --base 82c1fa3d3b`: `=== ARCH-ORACLE: CONVERSION — 70 of 24752 cases moved
their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 82c1fa3d3bec, new 9211e2a9d6b4-dirty) ===`. The text's discard
`_ = __ppNfN;` of the unread flag has no node and no Release IL. No golden: the conversion changes no behaviour, so no conformance row moves.

**Tests.** `SetNodesTests.ANumericContentExtreme_IsTheNumericMovesStoreAsNodes` and `AUnitLocatedByName_IsPointerStatementNodes` (new); targeted Unit
`Passed! - Failed: 0, Passed: 514`; RepoDrift `Passed! - Failed: 0, Passed: 28`.

**Self-review.** One literal rule (`LiteralText`) instead of a second literal arm; one characters rule (`HoldsItsCharacters`) instead of a copy of the alphanumeric
sender's predicate; the EC flags are read once per statement in `PtrEmitter` and handed to the nodes; nothing allocates on a hot path beyond the nodes themselves.

