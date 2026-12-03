**2026-12-03, wave 20262286 group A: re-probed, still reproduces with checking off; not fixed in this wave.**

Re-probe on the replayed branch (base 3c0ce93063), `run_probe.py --std 2023`, run `E:/COBOL-coord/scratch/w20262286a/runs/nanoff-001`
(source copied from `E:/COBOL-coord/scratch/w20262278b/p6042/nanoff.cob`): with EC-DATA-NOT-FINITE checking off, `MAX 0`, `MIN 1`,
`ABS 0`, `ADD NaN`. With checking on (`nanon`) each of MAX, MIN, ABS and ADD selects EC-DATA-NOT-FINITE at the reference, so the
checked half of this note holds today.

**What is left.** With checking off a NaN argument propagates into the function body, and the NaN result is turned into the
§2023:15.3 default by the NaN screens that exist for a domain violation: `CobolIntrinsics.RealResult`, `CobolIntrinsics.FromDouble`, and
`CobolIntrinsics.DomainReal`, which itself treats a NaN argument as a domain breach (EC-ARGUMENT-FUNCTION). DOC-A.1-70 says a NaN or
±Infinity value transfers unchanged, and `X + 1` already does that.

**Why it was not fixed here.** The screens cannot tell a NaN the body produced from a rejected argument (`DomainViolation` returns NaN
on purpose so that the screen produces the default) from a NaN the argument brought in. Fixing it means producing the default at
the violation and not reading a NaN result as one. That changes the `IntrinsicRenderer.FloatBody` pipeline (the screen, the body, then
`RealResult` / `FromDouble`) for every domain-screened function and every carrier. It is a redesign of the intrinsic result boundary,
more than this group's slice. The PB5648 / PB6353 replay and its train red came first.

**Sites:** `src/WiseOwl.Cobol.Runtime/Intrinsics/CobolIntrinsics.cs` (`CobolIntrinsics.RealResult`, `CobolIntrinsics.FromDouble`),
`src/WiseOwl.Cobol.Runtime/Intrinsics/CobolIntrinsics.Float.cs` (`CobolIntrinsics.DomainReal`, `CobolIntrinsics.DomainViolation`),
`src/WiseOwl.Cobol.Compiler/CodeGen/Emit/IntrinsicRenderer.cs` (`IntrinsicRenderer.FloatBody`, the `RealResult` arms).

Source: `E:/COBOL-coord/scratch/reports/w20262286a-PB5648-report.md`.
