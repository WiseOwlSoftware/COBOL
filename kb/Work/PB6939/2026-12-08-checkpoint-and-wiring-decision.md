**Checkpoint (waves 20262396 and 20262399): the IL printer prints the pilot program end to end. Account 1's decision: wire
the back ends and promote the pilot rows in one change.**

Built on this branch:
- `Backend.Cil/Printing` (`IlPrinter`, `IlBodyPrinter`, `IlLambdaHost`, `IlReferences`), carrying the PB6867 and PB6918
  rules;
- stack-type checking in `IlBodyBuilder` (`CIL0002`);
- sentences as `StatementScope` nodes;
- the program shell's remaining text runs as nodes (the residue P2 left: program-class fields, the module header, `Call`).

The pilot program lowers to nodes only. Its families are admitted when they are Converted, and on both writers it passes
ILVerify and prints what the Roslyn build prints (`IlPrinterProgramTests`). The conversion oracle shows Roslyn's IL and
diagnostics unchanged across 24,450 cases (9,541 moved their tree or their C# only).

**What is not done.** The live CIL back ends still lower the bound tree, and every family is still Unconverted. So no
user's compile changes, and PB6939, PB6867, PB6918 and PB6877 stay open.

**The decision.** The explicit back ends' admission floor is Converted, and no family is Converted yet. Wiring `CilBackend`
to `IlPrinter` before the pilot rows are promoted would make `--backend cecil` and `--backend srm` refuse every program,
which is a regression against today's interim lowering. So the next package does three things in one change, plan r2's
end of P3 together with P4's first promotion:
1. wire `CilBackend` to `IlPrinter`;
2. promote the pilot rows that meet section 4.5;
3. delete the interim lowering (`Admit`, `ProgramLowering.Unlowered`, the refusal arms, `CilAdmissionCensusDriftTests`).

A program the promoted rows do not cover is refused under explicit cecil/srm with `CIL0001` from `Admission.Reasons`,
as plan r2 section 3 says. That package states which programs move from the interim lowering to refusal, with counts
from the census. The rule never to fall back silently stands.
