# PB6278, 2026-11-29: landed, and not a step of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

This note landed in wave 20262194 (its own text: `SymbolTable.NearestInNameSet` is the one enumeration and the one tie
rule, and `GlobalNameClassDriftTests` pins the one list). The design therefore does not schedule it. Its result is the seam step
13 (kb/Work PB6485) keeps: the arms of `NearestInNameSet` become `NameSet`'s one ordered list of rows, a `NameSetClass` flag
and the class table that answers `DeclarationFact?` for it in both views, in the order this note landed (condition-name after
cd-name) and with its tie rule. `Declarations` selects from that list.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
