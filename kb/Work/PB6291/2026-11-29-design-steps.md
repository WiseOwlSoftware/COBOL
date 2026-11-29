# PB6291, 2026-11-29: this note is step 2 of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file was written beside the note, which was not edited (CLAUDE.md rule 8).

**Runs after step 1 (PB6258).** The note's `blocked_by` reads `[]` because the note was not edited; the dispatch that
takes it sets `blocked_by: ["PB6258"]`. Step 1 does the first sentence of this note's Target (the namespace as the ownership unit
and the folder's namespace); this note's wave is the rest, with the design's names:

- **Namespace:** `WiseOwl.Cobol.Compiler.Binding.NameTables` (not `...Binding.SymbolTable`, which CS0118 forbids: kb/Work PB6368).
- **Target:** `SymbolTable.ClassNames` becomes the top-level `ObjectClassNames` (the design's name, in place of this note's
  `ClassNameTable`: the tables of the namespace are `…Names`, and the SPECIAL-NAMES class-names are another class);
  `SymbolTable.RepositoryScope` becomes the top-level `RepositoryScope`; `SymbolTable.Key`, `SymbolTable.WordOf` and the two
  `SymbolTable.PositionOf` become the static `NameKeys`.
- **Seam:** `NameKeys.Key`, the one maker of a `CobolName` from text.
- **Pinning test:** `NameTableOwnershipDriftTests` rule (2) gains an arm (outside the namespace, no `CobolName` construction and no
  call that takes a `string` and gives a `CobolName`), planted; and this step creates `NameTableCompositionDriftTests`, a ratchet
  over `SymbolTable`'s nested types, name-keyed fields and static members, recorded at this step's tree, which every later step
  lowers and none may raise. `OoNameResolutionDriftTests` moves to the new types.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
