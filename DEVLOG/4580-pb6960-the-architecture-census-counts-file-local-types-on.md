## Entry 4580 — 2026-12-09 10:54 PST — PB6960: the architecture census counts file-local types on one side only

`python scripts/arch/census.py` failed its population check on every project declaring a `[GeneratedRegex]`: the source side
(`TypeInventory`) listed the regex generator's `file`-local helper types, metadata-named `<RegexGenerator_g>F<hash>__Name`, and the
built-assembly side (`CompiledPopulation.Authored`) drops every name that starts with `<`. Re-probe on d6cfc21717: reproduced
(the note's failure; the first census run on the unfixed tree stopped at the same check).

Fix at the one place: `CompiledPopulation.IsFileLocalChain`, one rule for both sides (a file-local type, or a type nested in one, is not
a census type); `TypeInventory` applies it before it counts a type. `RuleFixtures` plants a `file` class with a nested type and a
plain class with a nested type, and the new arm judges all four; `ArchCensusDriftTests.CensusHost_DeclaresEveryRuleFixtureArm` names it.

The census, re-run at 82e9f7a6aa, printed `=== ARCH CENSUS: RECORDED docs/rearchitecture/evidence/arch-census/82e9f7a6aa052515483bc4f761ee24b2f4d0e28d.json ===`
(types 4390, authoredTypes 3353). It then showed one real edge the blocked census had hidden:
`Backend.Cil.Families.CilRefusal` takes `Editions.Diagnostics.DiagnosticSeverity`; `backend.csharp` and `lowering` are already allowed
to depend on `editions`, so `backend.cil -> editions` joins `allowed`, and `architecture-edges.json` was ratcheted
(`WISEOWL_COBOL_ARCH_EDGES_RATCHET=1`; four counts fell, `census` now names 82e9f7a6aa). Re-recorded files: the arch-census
record and findings for 82e9f7a6aa, and `architecture-edges.json`.

Sibling sweep: the other arm is the compiled side's `[CompilerGenerated]` rule, which the source side already mirrors through
generated documents; no other `<` name is declarable in source except `file` types.

