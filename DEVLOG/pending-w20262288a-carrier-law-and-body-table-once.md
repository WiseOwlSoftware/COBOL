## The exact-lane digit law and the carrier-body table are each written once (kb/Work PB6307, PB6267)

### PB6307: the exact-lane digit law, in the bound layer

**What was wrong.** Which exact carrier a sum, product, nested quotient or literal power takes (the Int128 lane, the 256-bit wide
form or the run-time-scaled exact form), with the scale, digit bound and precision of its value, was written twice: in the bound lane
walk (`NumericLanes.Additive`, `Product`, `Quotient`, `PowerLane`) and in the renderer (`NumericRenderer.CombineAdditive`, `Multiply`,
`Divide`, `Power`), line for line, under two names for each limit (`PicInfo.ScaledCarrierDigits` / `ReceiverContext.IntermediateDigits`,
`CobolWide.MaxDigits` / `RuntimeApi.WideMaxDigits`). Only `NumericRenderer.AssertLane`'s internal compiler error held the copies equal.
The unknown-bound alignment rule had a third spelling (`IntrinsicCarrierRules.AlignmentShiftsUnboundedOperand`) and the power lane a
second (`PowerLane` restated `NumericLanes.Power`, whose `literalOne` parameter no caller set).

**Re-probe.** Read on this tree (aade19d7fa): the four renderer arms and the four bound functions computed the same `s`, `precision`,
`digits`, `wideDigits`, `alignedBound` and `knownSumLeavesLane` values. `CombineAdditive`'s `!_rcv.Real` guard was unreachable: under
a floating-point receiver `NumericLanes.Combine` answers binary64, so the combine never reaches `CombineNative`.

**Fix.** `NumericLanes` (`Binding/Bound/NumericLanes.cs`) holds the law over a new `ExactFacts` record: `Additive`, `Product`,
`NestedQuotient`, `LiteralPower`, `AlignmentLeavesLane`, `DigitBound` and `QuotientDigitBound`. `LaneOf`'s `Binary` and `PowerLane`
read it over bound nodes; the renderer reads it over the operands it rendered (`NumericRenderer.Facts`) and only spells the C#;
`IntrinsicRenderer.RenderWide` and `ArithmeticEmitter`'s subsidiary quotient read its digit bound. The duplicate limit names, the
renderer's `DigitBound`, `QuotientDigitBound` and `Carried`, and `AlignmentShiftsUnboundedOperand` are deleted; `PowerLane` asks
`NumericLanes.Power`. `AssertLane` stays: it now checks only what is still derived twice (the lanes of leaves, function values and
powers), which kb/Work PB6308 and PB6257 own.

**Neutrality.** `python scripts/arch/compare_oracle.py --no-build`: `=== ARCH-ORACLE: IDENTICAL — 24095 cases (baseline aade19d7fa56,
new aade19d7fa56-dirty) ===`, and again after the cherry-pick onto 6481128f6b: `=== ARCH-ORACLE: IDENTICAL — 24095 cases (baseline
6481128f6bfb, new 4fef463268b7-dirty) ===`.

**Tests.** `NumericLaneDriftTests.TheRenderersExactArms_ReadTheOneDigitLaw` holds the four renderer arms to asking the law and
computing no bound of their own; `TheDigitLaw_GivesItsDocumentedAnswers` pins the law's documented cases (PB4729's 49-digit
alignment, PB1900's 42-digit product, the literal power's wide form). Targeted run: `Passed! - Failed: 0, Passed: 3301` (the unit
tests over Lane, Carrier, Wide, Quotient, Power, RuntimeApi, DocCommentShape and ThrowArmRatchet).

### PB6267: which runtime body serves a function on each carrier is one table

**What was wrong.** A function's exact-carrier bodies were spelled once per carrier, each in a switch keyed on the function:
`RenderDec`'s 38 arms (the SDIDI body, with `when num.StandardDecimal` / `when !num.StandardDecimal` guards for the per-mode bodies),
`RenderExactUnary`, `RenderWide` and `RenderWholeAligned`. The bound layer's `IntrinsicCarrierRules.NativeSdidiBodies` and its two
result sets restated `RenderDec`'s arms, and `FunctionValueLaneDriftTests` regex-parsed `RenderDec`'s text (arm heads, guards and
whether a body started `Dec(`, `Exact(` or `new NumX(`) to hold them equal; five other drift tests parsed the same switch text.

**Re-probe.** Read on this tree: the switch text, its guards and the six text-parsing tests as the note and the predecessor's report
(w20262284d) describe. The predecessor's unapplied draft (`edit5.py`) was checked arm by arm against the switch before use.

**Fix.** `CodeGen/Emit/IntrinsicCarrierBodies.cs` holds a row per catalog function and a column per exact carrier: `Sdidi` (every
mode) with `NativeSdidi` / `StandardSdidi` overrides read through `Row.SdidiFor(standard)`, `Exact`, `Wide` and `WholeAligned`. Each body
names its runtime member through its `RuntimeApi.IntrinsicBody` constant and carries its intake (`SdidiIntake`, 16 cases) and its result
(`SdidiResult`) or shape (`ExactShape`, `WideShape`). The renderer keeps one arm per intake or shape: `RenderDec` returns
`Sdidi(ic, body)`, and `RenderExactUnary`, `RenderWide` and `RenderWholeAligned` read the row. The drift tests read the rows; the two that
pair a body with its argument intake (`IntrinsicCarrierAgreementDriftTests`, `IntrinsicModeFlagCoverageDriftTests`) pair each SDIDI body
with the renderer's arm for its intake. The binary64 column (`Binary64Bodies` and its refinements) and the scaled Int128 switch stay as
they were, recorded on the note; the routing sets are kb/Work PB6257's. `ThrowArmRatchetDriftTests` pins IntrinsicRenderer.cs at 4: the
four enum switches over the table's intakes and shapes end in an `UnreachableException` arm (CS8524).

**Neutrality.** `=== ARCH-ORACLE: IDENTICAL — 24095 cases (baseline 6481128f6bfb, new 4fef463268b7-dirty) ===`.

**Tests.** Unit filter over Carrier, Exact, Float, FunctionDevice, FunctionValueLane, Intrinsic, OperandStringChannel, ReceiverShape,
RuntimeApi, ThrowArmRatchet, WholeRange, Wide, Lane, DocCommentShape, Quotient, Power, DecimalPointMode:
`Passed! - Failed: 0, Passed: 26718, Skipped: 0, Total: 26718`.

