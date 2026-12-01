# PB6258, 2026-11-29: this note is step 1 of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**This note's wave is step 1 only, and the design narrows its Target to that step.** The note's Target sentence lists the whole
decomposition (the ownership unit, every sibling table, the REPOSITORY pass); the later parts are the later steps' notes, and
this note claims only:

- **Wave kind:** move and rename.
- **Sites:**
  - `src/WiseOwl.Cobol.Compiler/Binding/SymbolTable/` (whole: every file's `namespace` line and its folder)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/NameTableOwnership.cs` (`NameTableShape.Product`, `NameTableShape.MadeOnlyByTable`, `NameTableOwnership.Context`)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/NameTableOwnershipDriftTests.cs` (`NameTableOwnershipDriftTests.TheRules_ReportEachPlantedViolation_AndNothingInsideTheTable`)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/NameTableOwnership.cs` (`NameTableOwnership.Lookups`, `NameTableOwnership.CobolNameCreations`)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/string-parameter-members.json` (whole: its 17 keys that name `WiseOwl.Cobol.Compiler.Binding.SymbolTable` follow the namespace)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/name-comparisons.json` (whole: its 3 keys that name a file of the folder follow it)
  - `docs/rearchitecture/architecture-edges.json` (the `compiler.binding` layer's namespaces)
  - every file that names a type of the folder (a `using`), and every drift test that reads a file of the folder by path
- **Target:** the folder becomes `Binding/NameTables/` and every file of it declares
  `namespace WiseOwl.Cobol.Compiler.Binding.NameTables`. The type keeps the name `SymbolTable` and its partial files keep theirs.
  `NameTableShape` names the namespace as the store, and "inside" is read from a symbol's containing namespace instead of its
  containing-type chain, for rules (1), (2) and (5) and for the types only the store makes. Rule (2)'s lookup half
  (`NameTableOwnership.Lookups`) becomes a CALL-SITE rule: outside the namespace, every invocation, indexer access or
  method-group conversion of a member that takes a `CobolName` and gives a binder type (returned or `out`) is a finding,
  wherever the member is declared; a declaration of such a member is admitted inside the namespace and refused outside it. It
  must change here, before any table is lifted: the declaration rule skips only effectively-private members, so the first
  `internal` top-level table would turn it red, and exempting the namespace's declarations alone would let outside code that
  holds a `CobolName` (`SymbolTable.WordOf` gives `VersionConformancePass` one) call a table's lookup past the recording funnel,
  which loses the reference from the cross-reference listing with nothing failing. No type is lifted, split or renamed
  in this step. This closes kb/Work PB6368 (the naming decision, taken in PB6476) and the folder-namespace disagreement the R2
  pin's census reports for the folder.
- **Seam:** none new: the namespace is the boundary, and step 2 (PB6291) is the first to put a sibling type inside it.
- **Pinning test:** `NameTableOwnershipDriftTests`. Its planted compilation gains a sibling type of the store's namespace
  holding a name table and an `internal` lookup by `CobolName` (both admitted), the same table in another namespace (refused,
  rule (1)), and a call to the sibling's lookup from another namespace with a key from `WordOf` (refused, rule (2)). It also
  gains an assertion that EVERY type name of `NameTableShape` resolves in the compilation (the store's namespace, `CobolName`,
  `DeclarationFact`, `CobolNames`, each `Opaque` name and each `MadeOnlyByTable` name): `CobolNameCreations` resolves
  `MadeOnlyByTable` with `GetTypeByMetadataName` and `OfType<INamedTypeSymbol>()`, which drops a name that no longer resolves, so
  moving `IdentifiedName` without its string would lose that check with the test still green. `ArchitectureEdgesDriftTests` for
  the new namespace's layer; the census's folder-namespace finding for the folder is gone from the next record.
- **Behaviour-neutral how:** only namespace declarations, `using` directives, file paths and the test's shape change.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
