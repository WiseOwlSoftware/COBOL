## COMBINED-DATETIME exact lane: the Int128 product never wraps (PB6560)

`CobolDate.CombinedDatetime` computed `(Int128)integerDate * 10^(scale+5) + secUnscaled` unchecked, so
`FUNCTION COMBINED-DATETIME(150000, S)` with `S PIC V9(31)` wrapped modulo 2^128 and returned a plausible wrong value,
while a Dec or float argument-2 was right. A scale past 10^38 would have thrown the raw power-table exception.

Fix: the product and the sum go through `CobolIntrinsics.ExactMul` and `ExactAdd` (now internal), and a scale+5 past 38
(date is at least 1 after the screen) takes `SizeEscape`, so the step past the carrier is the §2023:14.7.5 size error
(EC-SIZE-OVERFLOW). Sibling sweep: `CombinedDatetime` is the only `CobolDate` body that returns an `Int128` product;
`CombinedDatetimeDec` runs on `CobolDec`.

Tests: `CobolDateCombinedDatetimeBoundaryTests` (3) plus `ExactCarrierBoundaryDriftTests` and
`IntrinsicCarrierAgreementDriftTests`: 36 passed, 0 failed.
