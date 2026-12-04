## PB6749: one work bound for a wide-form intrinsic call, read by the renderer and by the bind-time prediction

`FUNCTION REM (FUNCTION INTEGER (A * B * C), 1000)` with A PIC S9(31), B PIC S9(30)V9 VALUE 123456.7 and C PIC 9(15) VALUE 1 displayed `+000000000`, while the same program with a 14-digit C displayed the exact `+000000543`. The answer depended on a picture width.

**Re-probe.** On main at 60e99a1fc6 the program still showed `+000000000` (run directory `flr-001` of the group's scratch). `IntrinsicRenderer.RenderWide` computed each call's work in digits and declined the call when it passed `RuntimeApi.WideMaxDigits` (77); the call then took its SDIDI body, which rounds to 34 digits. The bind-time prediction (`NodeLane.Intake`) read the same call as exact, so the caller one level up read an SDIDI value as exact and nothing checked the disagreement.

**Two causes, one mechanism.** The bound was written in the renderer alone. (1) It charged INTEGER's floor one digit unconditionally, but a floor adds a digit only to a value with fraction digits, and the digits left of the point plus one never pass the argument's own digit bound, so a 77-digit argument at scale 1 needs 77 digits. (2) The decline had no counterpart in the prediction.

**Fix.** `IntrinsicCarrierRules.WideWork` with `WideWorkRules` (one rule per function with a wide row: widest, integral, floor, difference, halved, sum) is the one bound. `RenderWide` takes the call on it; `FunctionValueLane.DeclinesWide` reads the same number off the arguments' lanes (a fractional argument at a type-6 position enters at scale 0, as `RawWideArg` takes it) and `FunctionValueLane.Of` predicts the SDIDI carrier for a declined call. The renderer asserts the two agree where it declines (an internal compiler error otherwise), as `NumericRenderer.AssertLane` does for a node. A value that truly needs more than 77 digits (RANGE of two 77-digit products, 78 of work) still takes the SDIDI image, the determination of DOC-A.1-123.

**Sibling sweep.** Probed at the boundary: INTEGER (positive, negated; 76 and 77 digits), RANGE (76 digits exact, 77 declined), MEDIAN, MIDRANGE, SUM, MAX: no disagreement and no internal compiler error.

**Goldens.** `15.44-INTEGER/pb6749_wide_floor_work_bound` (2002, 2014, 2023; expected values derived: ...876543 gives REM 543, the negated product floors to ...876544 giving -544, RANGE at 76 digits 998, MEDIAN 3) and `pb6749_wide_floor_below_2002` (refused at 85 with COBOL0802). Drift tests: `WideWorkRules_AreTheTablesWideRows`, `WideWork_StatesWhatTheFunctionAdds`.

**Tests.** Unit filter (FunctionValueLane, ExactWideSettlement, IntrinsicCarrier, NumericLane, WholeRangeBodies, IntrinsicArgumentIntake, IntrinsicRealArg): Passed 126 of 126. Conformance filter `DisplayName~pb6749`: Passed 4 of 4; the wider pb3953/pb3268/pb4750/pb4568/pb1900/pb4575 set: Passed 63 of 63.
