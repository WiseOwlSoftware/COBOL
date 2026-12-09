# PB6368, 2026-11-29: the naming decision is taken; step 1 of the SymbolTable decomposition closes this note

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**Decided (kb/Work PB6476, decision 2):** the folder becomes `Binding/NameTables/` and its namespace
`WiseOwl.Cobol.Compiler.Binding.NameTables`; the type keeps the name `SymbolTable`. `Symbols`, this note's example, is not used:
`WiseOwl.Cobol.Compiler.Symbols` is the snapshot's layer, and a `Binding.Symbols` segment would hide it from partially qualified
names in `Binding`. The change is step 1's wave (kb/Work PB6258), which flips this note to landed and names it in its landing
text.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
