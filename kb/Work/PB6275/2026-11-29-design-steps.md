# PB6275, 2026-11-29: this note is step 4 of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file was written beside the note, which was not edited (CLAUDE.md rule 8).

**Runs after step 3 (PB6274).** The note's `blocked_by` reads `[]` because the note was not edited; the dispatch that
takes it sets `blocked_by: ["PB6274"]`.

- **Target, with the design's name:** `TieredNames<T>`, one keyed table with a method tier over an element tier and the one
  hide of §2023:11.7.4 GR5, a top-level type of `WiseOwl.Cobol.Compiler.Binding.NameTables`. The data-name, condition-name,
  type-name, index-name, CAPACITY-register and constant lookups are built from it; the class-specific parts stay with their class,
  as the note's Target says.
- **Why here:** the class tables of steps 10 to 12 are extracted once, on the one tier lookup, instead of each carrying its copy.
- **Pinning test:** `NameTableCompositionDriftTests` gains the assertion that no type of the namespace but `TieredNames<T>` reads
  a method tier or asks the GR5 hide, planted.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
