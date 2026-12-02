## PB6662: a COMP-5 subscript operand is bounded by its container, not its PICTURE

`Position.Bound` (the worst-case walk behind `ExceedsLongArithmetic`) sized a `PositionItemRead` by `pic.Digits + TrailingPScaling`.
A BinaryCapacity item (COMP-5, BINARY-CHAR..-DOUBLE) owns its whole container range, so `PIC 9(5) COMP-5` holds up to
4294967295 and the walk undercounted it: `T(A * B * C + D)` with A = B = 2147483648, C = 4, D = 5 bounded at about 1e15,
stayed on the C# `long` fast path, and wrapped 2^64 + 5 to 5.

Re-probe on this build before the fix: with `T OCCURS 8` the reference addressed T(5) and raised no condition (the program
printed only `AFTER`). After the fix the subscript is materialized through the expression binder, the true value 2^64 + 5
is past 8 and EC-BOUND-SUBSCRIPT exists (`HANDLED=EC-BOUND-SUBSCRIPT`, then `AFTER`). The fix reads `PicInfo.UnscaledDigitBound`,
the one carrier-bound fact, in place of the local formula; `Math.Max(..., pic.Digits)` keeps the PICTURE as a floor and the
trailing P positions are added on top (they scale the value read). Digits-form reads (non-numeric, `--permissive`) are unchanged.

Sibling sweep: `grep -rn "pic.Digits" src/WiseOwl.Cobol.Compiler/Binding/Model/Position.cs` leaves no other PICTURE-digit bound; the
other consumers of an item bound (`ExpressionExtent`, `NumericLaneOf`, `FunctionValueLane`) already read `UnscaledDigitBound`.

Golden: `conformance-suite/cases/8.4.2.3-Subscripts/pb6662_binary_capacity_subscript_past_long` (table of 8 so the wrapped value
5 is in range and only the true value raises the condition; verified red against the PICTURE-digit bound). No refused program:
the change adds no diagnostic, it is a run-time condition. Verdicts: `generate.py --check` GREEN (11510 tests); the new case
and its neighbours Passed 3/3; Unit filter (NativeExactPowerAndPositionBound, Subscript, PositionCarrier) Passed 89/89.
