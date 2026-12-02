## Entry 4198 — 2026-11-30 15:46 PST — COMBINED-DATETIME exact lane: the Int128 product never wraps (PB6560)

`CobolDate.CombinedDatetime` computed `(Int128)integerDate * 10^(scale+5) + secUnscaled` unchecked, so
`FUNCTION COMBINED-DATETIME(150000, S)` with `S PIC V9(31)` wrapped modulo 2^128 and returned a plausible wrong value,
while a Dec or float argument-2 was right. A scale past 10^38 would have thrown the raw power-table exception.

Fix: the product and the sum go through `CobolIntrinsics.ExactMul` and `ExactAdd` (now internal), and a scale+5 past 38
(date is at least 1 after the screen) takes `SizeEscape`, so the step past the carrier is the §2023:14.7.5 size error
(EC-SIZE-OVERFLOW). Sibling sweep: `CombinedDatetime` is the only `CobolDate` body that returns an `Int128` product;
`CombinedDatetimeDec` runs on `CobolDec`.

Review finding R1-1 (train 20261130T204219Z): the note's Target also asked for the boundary drift test to cover the
`CobolDate` entries that return `Int128`, and the first landing pinned the one function in its own file instead, the
blind spot the drift test's remarks name (PB252). `ExactCarrierBoundaryDriftTests` now reflects over every public
`Int128` return of `CobolDate` as a second closed set (`EveryDateCarrierEntry_IsEitherGuardedOrExplicitlyExempt`):
`CombinedDatetime` is boundary-pinned (the last integer date, 3,067,671, at seconds scale 27 is past the carrier; scale
34 is past the power table) and one scale digit inside it answers exactly; `SecondsOfReal`, `SecondsOfDec` and
`SecondsFromFormattedTime` are exempt, each with the bound that holds it. Both sets share one completeness check
(`AssertClosed`). The per-function file `CobolDateCombinedDatetimeBoundaryTests` folded into the drift test. A mutant
that restores the raw product fails both new boundary cases (2 failed, 17 passed); on the fix, the targeted filter
(`ExactCarrierBoundaryDriftTests`, `IntrinsicCarrierAgreementDriftTests`, `CobolDate*`) passed 94 of 94.

