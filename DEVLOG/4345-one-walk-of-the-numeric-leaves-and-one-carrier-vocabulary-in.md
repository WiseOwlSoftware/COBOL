## Entry 4345 — 2026-12-03 19:47 PST — One walk of the numeric leaves and one carrier vocabulary in compiler.bound (PB6308; PB5908 with it)

**Mechanism.** compiler.bound walked every numeric node twice: `NumericLanes.LaneOf` (a switch with a silent "any lane" default) stated
the lanes the code generator may hold a value on, over `NumericLane`, and `FunctionValueLane.ArgumentCarrier` (a second visitor) stated the
carrier an intrinsic function's argument intake reads it on, over its own `CarrierKind` enum, with its own literal, item and power rules and
two hand translations between the enums. The 2026-12-03 addendum on PB6308 had shown the two answer different questions in six places, so
the fold could not be a substitution.

**Re-probe.** Behaviour-neutral restructuring; the re-probe is a code reading on c22c58280c and the baseline oracle capture
(`=== ARCH-ORACLE: IDENTICAL — 24115 cases (baseline c22c58280c81, new c22c58280c81) ===`).

**Fix shape.** One walk, `NumericLanes.LaneWalk`, a visitor over the expression and operand interfaces (a new bound node is a compile error;
the default arm is gone), states for every node its lanes and its `NodeLane.Intake`: an `IntakeCarrier` over `NumericLane` (the lane,
integrality, the aligned digit bound, and the Significance and Approximation marks). The six differences are decided as neutral, not erased:
a call's intake IS the prediction (`FunctionValueLane.Of`, recorded on the call node); a power's intake is the ONE power rule
(`NumericLanes.Power`) over the intake carriers, lowered; a binary's intake is `NumericLanes.Combine` over the intake carriers, which track no
digits; a floating-point numeric-edited item's intake still reads `StoreAsImage` (the open semantics question stays open); integrality, the
aligned bound and the marks are the intake's, decided by `NumericLanes.Marked` at every arm. `FunctionValueLane` keeps only the function-level
rule; `IsBinary64`, `ReturnsBinary64`, `ReturnsApproximation` and `DeliversByNearest` read the memoized call-node answer, where each re-walked
the arguments before. `ArgumentCarrier`, `Carrier`, `CarrierKind` and both `FunctionValueLane.LaneOf` overloads are deleted. DESIGN-architecture-
review §8.5 now says the NumX re-model's closed carrier IS `NumericLane`; NUMERIC_DESIGN.md states the one walk. PB5908 (a summary on the wrong
member of the deleted walk) is fixed by the move.

**Goldens.** None: the oracle is the proof (PB2119). `FunctionValueLaneDriftTests.EveryLaneWalkArm_DecidesTheApproximationMark` replaces
the ArgumentCarrier arm test; `ThrowArmRatchetDriftTests` drops FunctionValueLane.cs's pin (its one throw arm, the enum translation, is gone).

**Rows.** None (process-only notes; `closes_rows: []` with their reasons).

**Verdicts.** `=== ARCH-ORACLE: IDENTICAL — 24115 cases (baseline c22c58280c81, new c22c58280c81-dirty) ===`; targeted unit runs
`Passed!  - Failed:     0, Passed:  1126` and `Passed!  - Failed:     0, Passed: 26159`; RepoDrift `Passed!  - Failed:     0, Passed:   273`.

**PB6257, a first step.** The renderer's two function classifications, `StandardValueFixedByRule` and `EquivalentExpressionUnaryArms`,
move from `IntrinsicRenderer` to `IntrinsicCarrierRules` (compiler.bound), so a second backend asks them; `IntrinsicCarrierRuleKeyDriftTests`
holds them to the catalog with the other bound sets. `=== ARCH-ORACLE: IDENTICAL — 24115 cases (baseline c22c58280c81, new 43e14dc8c0cd-dirty) ===`.

**Not done.** PB6257's core (one routing value in compiler.bound that RenderNum switches on) stays open. Its addendum records what the one
walk now gives it and what still blocks it, and a probe of the first blocker found a wrong answer (on this branch, in an arm the oracle shows unchanged from main): `FUNCTION REM (FUNCTION INTEGER
(A * B * C), 1000)` gives 0 for 543 when C's declared width makes the wide floor 78 digits, because `RenderWide` declines and the SDIDI body
rounds the 37-digit argument. A behaviour change, so it is a defect lead for the fix lane, not part of this unify.

**The train's red, fixed (wave 20262309 A).** Train 20261203T174236Z's bisection ended on this branch: `BackendContractDriftTests.NoTextField_OnTheBackendInput_IsUnclassified`
found the two moved sets unclassified on the backend input (compiler.bound). They hold intrinsic function names as the catalog
spells them, so `BackendContract.Table` lists them as neutral COBOL words beside their sibling sets. The branch was replayed onto
main 422bdd6795 (the citation baseline regenerated: 1809 entries). RepoDrift `Passed!  - Failed:     0, Passed:   273`.

