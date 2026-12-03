## Entry 4318 — 2026-12-03 06:22 PST — Native arithmetic under ARITHMETIC IS STANDARD, checking-gated EC-OO-NULL / EC-OO-METHOD, a NaN function argument kept, and a STANDARD-COMPARE message

Wave 20262278, fix-lane group B (PB6042, PB6353, PB6512, PB5648, PB6511, PB5900).

**PB5648 (landed).** §2002:8.8.1.2 and 8.8.1.3 keep native arithmetic in force under ARITHMETIC IS STANDARD for an
operation that has a binary-char..float-extended operand. Re-probe: `FUNCTION SQRT` of a FLOAT-LONG 2 and of a BINARY-LONG 2
under STANDARD took §2002:15.68.3 RV2's 32-digit truncated root (…724210), not RV3's binary64 approximation. Fix: the operation
census moved from `FlagConformancePass.Flag85.cs` into one home, `Binding/NativeArithmeticOperations.cs`, which the 1985 flag pass
and the binder now share. `StatementBinder.BindStatement` asks `BinderContext.NativeArithmeticOperation` (which asks `StatementUsesNativeArithmetic`) once per statement (nested
statements and conditional phrases are skipped) and pushes `ProcedureBindState.NativeArithmeticOperation`. `OptionsModel.InForce`
turns STANDARD into NATIVE for that statement, the bound statement carries the answer, and `StatementEmitter.EmitStatement`
pushes it into `EmitContext`, so the binder and emitter read one value. The granularity is per OPERATION, as the rule
speaks (branch review R1-1 of train 20261203T120035Z: per statement, `IF FL > 1 AND D / 3 * 3 = 20` evaluated the all-fixed-point
relation natively and printed NE where alone it prints EQ): each arithmetic expression or numeric or integer function that is an
operation of its own binds under `BinderContext.OperationArithmetic` and carries `BoundExpr.NativeArithmeticOperation` to the
numeric and intrinsic renderers, and a statement is native as a whole only when every operation of its own is
(docs/NUMERIC_DESIGN.md; golden `pb5648-operation-granularity`). The report SUM clause is analysis PB6730. Goldens: `wiseowl/cases/15.68@2002-SQRT-FUNCTION/pb5648-native-operand-under-standard` (2002) and the
refused-at-85 `pb5648-native-operand-before-2002` (COBOL0804). Inventory: batch `batch-pb5648.json` closed
2002-RV-15.68.3-3 (2002 GAP 1025→1024). 2002-DOC-B.1-96 stays open because the §7 register has no 2002 home.

**PB6353 (landed).** EC-OO-NULL (§2023:14.9.23.4 GR5) and EC-OO-METHOD (GR7b) threw a named CobolFatalException even with
checking off, so an enclosing or activating guard selected a condition that was never raised (the PB6298 root). They are now
`FatalAmbientGates` rows with flags (`OoNullChecking`, `OoMethodChecking`). `CobolObject.RequireNonNull`, the `__CobolInvoke`
default arm and `ActivationStack.RequireForMethod` call `OoNullViolation` / `OoMethodViolation`: checked, the condition is raised;
unchecked, `UncheckedAbort` ends the run unit with no condition raised (§2023:14.6.13.1.1). The sweep found a fourth site,
the emitted SET typed TO EXCEPTION-OBJECT, which threw EC-OO-UNIVERSAL unconditionally. It now narrows through the gated
`CobolObject.NarrowUniversal`, which carries its rule as a parameter. `grep -rn 'new CobolFatalException("EC-' src/WiseOwl.Cobol.Runtime`
now finds only gated sites. A fifth site, `RunUnit.InitializationFailure` (the class-initialization resource of DOC-A.1-102), built
its EC-OO-METHOD with a target-typed `new("EC-OO-METHOD", …)` that the PB6298 census regex could not see. It is now gated, the runtime
census also counts that form, and DOC-A.1-102 was re-recorded with the renamed witnesses (batch w20262278b-pb6353, GAP 0→0). Goldens: `14.9.23-INVOKE/pb6353_unchecked_oo_null_raises_no_condition` and
`pb6353_unchecked_oo_method_raises_no_condition`, which print only "BEFORE CALL". `ActivationStackTests` now pins both arms.
The design docs (OO_DESIGN, CONDITIONS_EXCEPTIONS_DESIGN, DESIGN-ec-oo-superbatch) were corrected.

**PB6512 (landed).** The STANDARD-COMPARE undefined-level message now names its ordering table once.

**PB6511 (discharged).** Re-probe: 2002 refuses a 4-digit exponent and more than 31 digits in a floating-point edited PICTURE,
and 2014 allows them. PB5712 (7c7b1d79ca, `DialectBehavior.FloatEditedPictureWideBounds`) already bounds it per edition.

**PB6042 (not landed).** Re-probe at 2023: with EC-DATA-NOT-FINITE checking on, a NaN argument of MAX / MIN / ABS now raises at its
reference. With checking off, MAX(X Y) and ABS(X) store 0, because `RealResult` takes the propagated NaN for an out-of-domain
result. `X + 1` stores NaN, which is what DOC-A.1-70 says a NaN value does. Fixing this means moving the §15.3 default out of
`RealResult` (DomainViolation returns NaN so that RealResult produces the default), so it is reported as a lead.

**PB5900** was not worked: the 2014 owner hold.

Tests: Unit filtered 198/198, 3627/3627 and 38/38 passed, StandardCompareTests 36/36 passed. Conformance filtered 322/322
(PB5648) and 424/424 (OO, PB6353 goldens Passed) and, after the RunUnit sweep, 429/429 passed; Unit 21/21 (ActivationStack, UncheckedAbort, FactoryInitializationFailure, ExceptionRaiseHelperDrift). `generate.py --check` GREEN.

**Train 20261203T031552Z red, fixed (wave 20262286 group A).** The train's preflight stopped on
`ArchitectureEdgesDriftTests.EveryProductDependency_IsAllowedOrATolerated_ListedPair`: the PB5648 decision, written inline in
`StatementBinder.BindStatement` (namespace `Binding.Bound`), added the pairs `StatementBinder -> ConfigurationSlice` and
`StatementBinder -> NativeArithmeticOperations` to the tolerated `Binding.Bound -> Binding` row, which may only shrink (41 walk uses
measured 43). The decision moved, unchanged, to `BinderContext.NativeArithmeticOperation` (namespace `Binding.Procedure`, the same
layer as `Binding`), and the funnel calls it. The branch was replayed onto 3c0ce93063 (the PublicAPI baseline re-ordered with
`public_api_baselines.py --write`, the cite-resolve baseline rewritten with `audit_code_citations.py --write-baseline`, 1837 entries).
PB6042 re-probed again on the replayed build (`nanoff`: MAX 0, MIN 1, ABS 0, ADD NaN) and stays open (addendum 2026-12-03).
Tests: RepoDrift 273/273, Unit 44114/44114, Conformance filtered 274/274 (the four PB5648 / PB6353 goldens Passed).

**The second train red (train 20261203T085605Z, wave 20262289 A).** The whole-population gate failed two Conformance tests, both
older tests that assumed the behaviour these fixes correct. `arith_standard` (2002) expected `COMPUTE W5 = FL * 3` with FL a COMP-2 to
run in the standard-decimal intermediate (0.300000000000000016). COMP-2 is this implementation's float-long, so §2002:8.8.1.3 makes
that operation native: the re-probe printed 0.300000000000000044, the golden now expects it, and D-FLOAT-TO-SDIDI stops citing the
test as a float-to-SDIDI witness. `OoSpineTests.SetTypedFromExceptionObject_WrongClass_EcOoUniversal` expected EC-OO-UNIVERSAL with
checking off, which §2023:14.6.13.1.1 forbids. Rewriting it as a checked test exposed a gap in PB6353's sweep: the SET had no
`EcBinder.NodeKindRaises` row, so no guard set `OoUniversalChecking` and the enabled check raised nothing. The row is added, and the
test now has an unchecked twin. Branch replayed onto 887b6b4ceb with no conflicts.

**PB6042 (landed, wave 20262295 A).** The branch was replayed a third time, onto c665d941ff (12 commits, no conflicts; build 0/0;
the replayed tests 209/209). PB6042 re-probed on it (`w20262295a/runs/nan1-001`, `nan2-001`): with EC-DATA-NOT-FINITE checking off,
`COMPUTE S = FUNCTION MAX (X Y)`, `ABS (X)` and `SIN (X)` (X a NaN FLOAT-BINARY-64) each stored 0, or raised EC-ARGUMENT-FUNCTION when
that was enabled, and `IF FUNCTION ABS (X) = 0` was TRUE. The cause was the intrinsic result boundary: `CobolIntrinsics.RealResult` and
`FromDouble` read EVERY NaN result as an argument-domain breach. The predecessors judged the fix a redesign (producing the default at the
violation). It was not needed: only a row with a §15.x.3 value domain (`IntrinsicSig.Domain`) answers NaN for a rejected argument, and
the renderer knows that statically. `IntrinsicRenderer.DomainScreenedResult` now wraps `RealResult` around a domain row's call and no other,
before every arm, and `FromDouble` lost its own NaN screen (a NaN lands as `CobolFloat.ToScaled*` lands any non-finite value: zero,
DOC-A.1-70). A NaN argument of a domain row is still a breach, because it satisfies no bound the rule states (§2023:15.3 AR14). After the fix:
`MAX NaN`, `ABS NaN`, `SIN NaN`, the relation false, no EC-ARGUMENT-FUNCTION; `ACOS (2)` and `SQRT (X)` still raise it. The sibling sweep
(`nan3`: SUM, MEDIAN, MIDRANGE, RANGE, VARIANCE, FRACTION-PART, INTEGER-PART, REM, ATAN, EXP, a nested `MAX (X Y) + 1`) gives NaN for each,
and LOG (a domain row) raises. Under ARITHMETIC IS STANDARD-DECIMAL a NaN float argument still ends the run unit with EC-DATA-INCOMPATIBLE at
its lift into the intermediate, exactly as `X + 1` does there. Golden `14.6.13.2-Incompatible-data/pb6042_nan_argument_is_not_a_domain_breach`
(2014, 2023) and its refusal below 2014. Tests: Conformance filtered 1027/1027 (both pb6042 tests Passed in the trx), the 14 NaN- and
infinity-bearing goldens 18/18, Unit filtered (Intrinsic, Float, CarrierLandingForm, EcRaiseSite) 24062/24062.

