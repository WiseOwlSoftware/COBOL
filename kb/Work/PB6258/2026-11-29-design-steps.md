# PB6258, 2026-11-29: this note is step 1 of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file was written beside the note, which was not edited (CLAUDE.md rule 8).

**This note's wave is step 1 only, and the design narrows its Target to that step.** The note's Target sentence lists the whole
decomposition (the ownership unit, every sibling table, the REPOSITORY pass); the later parts are the later steps' notes, and
this note claims only:

- **Wave kind:** move and rename.
- **Sites:**
  - `src/WiseOwl.Cobol.Compiler/Binding/SymbolTable/` (whole: every file's `namespace` line and its folder)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/NameTableOwnership.cs` (`NameTableShape.Product`, `NameTableShape.MadeOnlyByTable`, `NameTableOwnership.Context`)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/NameTableOwnershipDriftTests.cs` (`NameTableOwnershipDriftTests.TheRules_ReportEachPlantedViolation_AndNothingInsideTheTable`)
  - `docs/rearchitecture/architecture-edges.json` (the `compiler.binding` layer's namespaces)
  - every file that names a type of the folder (a `using`), and every drift test that reads a file of the folder by path
- **Target:** the folder becomes `Binding/NameTables/` and every file of it declares
  `namespace WiseOwl.Cobol.Compiler.Binding.NameTables`. The type keeps the name `SymbolTable` and its partial files keep theirs.
  `NameTableShape` names the namespace as the store, and "inside" is read from a symbol's containing namespace instead of its
  containing-type chain, for rules (1), (2) and (5) and for the types only the store makes. No type is lifted, split or renamed
  in this step. This closes kb/Work PB6368 (the naming decision, taken in PB6476) and the folder-namespace disagreement the R2
  pin's census reports for the folder.
- **Seam:** none new: the namespace is the boundary, and step 2 (PB6291) is the first to put a sibling type inside it.
- **Pinning test:** `NameTableOwnershipDriftTests`, whose planted compilation gains a sibling type of the store's namespace
  holding a name table (admitted) and the same table in another namespace (refused); `ArchitectureEdgesDriftTests` for the new
  namespace's layer; the census's folder-namespace finding for the folder is gone from the next record.
- **Behaviour-neutral how:** only namespace declarations, `using` directives, file paths and the test's shape change.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
