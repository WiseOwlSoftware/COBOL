## Entry 4594 — 2026-12-09 15:17 PST — A floating-point receiver of a fixed-point MOVE, SET SIZE and DISPLAY LINAGE-COUNTER are emit-tree nodes; PB6969's design is drafted

kb/Work PB6886, PB6874, PB6895 (one shape each), PB6969 (design), wave 20262430 group A. The branch carries the PB6337 group's work
(`worktree-wf_09aad042-ae4-2`, merged unchanged, its entry is DEVLOG 4586).

- **Re-probe.** A scratch program (`grpshapes.cob`) showed `MOVE A TO F2` (COMP-2), `MOVE S TO F1` (COMP-1), `MOVE 42 TO F2`, `SET SIZE OF D TO 6`,
  `SET SIZE OF D TO N` and `DISPLAY "LC=" LINAGE-COUNTER` as text. Its output (12.34, -5, 42, 1.5, 0, `[ABC   ]`, `[ABC  ]`, `LC=01`, `LC=02`) is the same after
  the change. PB6969's refusal still holds: `TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` Passed 1/1, so COBOL8989 still fires.
- **The floating-point receiver (PB6886).** `NumericMove.FloatOf` builds `MoveEmitter.ConvertSource`'s floating-point arm for a fixed-point sender
  (§2023:14.9.25.4 GR6d, GR6d.4). The sender rule is the one the mask-edited receiver already used, renamed `FixedPointSender`: a literal, ZERO or a native item.
  A binary64 receiver gets `(double)(CobolFloat.ScaledToDouble(unscaled, scale))`, or C#'s conversion of a `long` or `ulong` integer; a binary32 receiver gets
  `StoreScaledSingleChecked(ScaledToSingle(…))`. The first oracle run found 40 IL differences. The text's own `(double)(…)` cast around a double makes C# emit
  `conv.r8`, so the tree now states that cast as an explicit identity conversion, which the IL printer also prints as `conv.r8`. An `Int128` integer and a literal
  past 18 digits stay text.
- **SET SIZE (PB6874).** `SetNodes.TrySize` sets the item to `CobolDynString.SetSize(current, unscaled, scale, limit)`, with the amount from `SetNodes.Amount`. The runtime
  enforces GR37 to GR39. An amount on the binary64, SDIDI or unsigned-wide lane stays text.
- **LINAGE-COUNTER (PB6895).** `DisplayNodes.LinageCounter` shows the register as "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1):
  `FormatUnsignedDisplay((Int128)(CobolFile.LinageCounter(name)), digits)`. LINE-COUNTER and PAGE-COUNTER (the report engine's field) stay text, and so does a file
  keyed by an instance field. Preflight's `ArchitectureEdgesDriftTests` caught a new `Lowering.Verbs -> Binding.AlgebraicRanges` pair; the digits are now read through
  `OperandText.CounterRegisterDigits`, the Lowering layer's one reader of them (kb/Work PB4766), which `AsString`'s arm uses too.
- **PB6969's design.** It is drafted in OO_DESIGN, Hard problems, and still needs its adversarial review. A copy of an imported class needs two things. Its bodies
  come from a carried definition, the skeleton's source, resolutions and `CompileState` (DESIGN-external-repository §10.5), extracted as `CarriedDefinition` and
  re-bound as a copy unit. Its conformance comes from referencing every published non-FINAL class through its class interface. That means repository schema 5.
- **Proof.** `compare_oracle.py --conversion` at the fixed head: `=== ARCH-ORACLE: CONVERSION — 110 of 24471 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 5559ef23fe5b, new fb3a0a4d8fbc) ===`.
- **Tests.** `NumericMoveTests` (three new float receivers, and the fixed-point receiver of a float sender as the text witness), `SetNodesTests.ASetSizeOnTheScaledLane_IsOneSetStatementNode`,
  `DisplayNodesTests.TheLinageCounter_IsShownAsAnUnsignedIntegerItem_InADisplayNode`: Passed 14/14.
- **Docs.** DESIGN-emit-tree (SET, the numeric MOVE, DISPLAY) and OO_DESIGN. The landings are recorded as addenda beside PB6886, PB6874, PB6895 and PB6969.

