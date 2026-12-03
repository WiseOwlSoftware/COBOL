## The exact-lane digit law is written once, in the bound layer (kb/Work PB6307)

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
new aade19d7fa56-dirty) ===`.

**Tests.** `NumericLaneDriftTests.TheRenderersExactArms_ReadTheOneDigitLaw` holds the four renderer arms to asking the law and
computing no bound of their own; `TheDigitLaw_GivesItsDocumentedAnswers` pins the law's documented cases (PB4729's 49-digit
alignment, PB1900's 42-digit product, the literal power's wide form). Targeted run: `Passed! - Failed: 0, Passed: 3301` (the unit
tests over Lane, Carrier, Wide, Quotient, Power, RuntimeApi, DocCommentShape and ThrowArmRatchet).
