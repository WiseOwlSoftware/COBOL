## Entry 4606 — 2026-12-09 23:09 PST — PB2406 and PB2407 land: the census measures their six tolerated edge rows at zero

The moves PB2406 (the cursor records and external conditions into Compiler/Binding/Model, the compile clock read through
Frontend/Common) and PB2407 (CompilationInputs to Frontend/Common) were already in the code, but their six census-only
tolerated rows in `docs/rearchitecture/architecture-edges.json` stayed, because only a census can show a census-only row
gone. A census at main be04adfc40 (`python scripts/arch/census.py`) and the ratchet
(`WISEOWL_COBOL_ARCH_EDGES_RATCHET=1`, ArchitectureEdgesDriftTests.EveryProductDependency: passed) keyed the file to the
new record and deleted all six rows at zero uses: Lowering → Compiler.Binding.Procedure.Verbs and Lowering.Roslyn →
Compiler.Binding.Procedure (PB2406); Lowering, Backend.CSharp, Frontend.Preprocessor and Compiler.Backend →
Frontend.Pipeline (PB2407). Both notes flip from half to landed, each with an addendum carrying the evidence.
`work.py check`: 5981 items well-formed.

The same census measured four other tolerated rows above their recorded `uses` (Binding.Bound → Procedure.Verbs 31/28,
Lowering.Emit → Binding 26/25, Lowering.Roslyn → Binding 10/9, Lowering.Verbs → Binding 48/46). An instrumented
measure at both census commits found every new pair already listed with its remover (the class splits of PR #2617 and
PB6902's ObjectComputerEmit → AlphabetDef), so only the census counts lagged; this change sets them to the measure and
files kb/Work PB6991 for the hole: nothing re-measures a row's `uses` when a landing admits a pair into it.


The review lane's tick returned silently when all its agent slots were busy, so a branch WAITING FOR REVIEW looked
stalled to anyone reading a lanes log (account 1 read c5e-10 that way: 3 of 3 slots held by account 2's reviews and
finishers). The tick now says so and names the branches that wait (`review_lane.py --self-test`: GREEN, the cap arm
asserts the message).

