# PB6275, 2026-11-29: this note is step 4 of the SymbolTable decomposition

The design is DESIGN-architecture-review §8.3 (10) (decision record kb/Work PB6476). This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**Runs after step 3 (PB6274)**, which the note's `blocked_by` names.

- **The hide crosses classes, so it has an owner of its own.** A method's declaration of a word in ANY class hides the object's
  name of it in EVERY class (§2023:11.7.4 GR5). Today the answer is `SymbolTable.MethodDeclaresWord`, which reads two places: the
  method's tables (`SymbolTable.MethodNames`, whose `Declares` asks each) and the constant table's per-method tier
  (`SymbolTable._methodConstants`: its declared names and its other words). `OoDataBinder.ActiveMethodDeclares` asks it from
  outside the store.
- **Sites, beyond the note's own:**
  - `src/WiseOwl.Cobol.Compiler/Binding/SymbolTable/SymbolTable.MethodNames.cs:16-52` (`SymbolTable.MethodNames`, `SymbolTable._methodNames`, `SymbolTable.MethodNamesOf`)
  - `src/WiseOwl.Cobol.Compiler/Binding/SymbolTable/SymbolTable.Constants.cs:54-89` (`SymbolTable._methodConstants`, `SymbolTable.MethodConstantsOf`, `SymbolTable.MethodDeclaresWord`)
  - `src/WiseOwl.Cobol.Compiler/Binding/SymbolTable/SymbolTable.cs:69-90` (`SymbolTable.TryNearestTable`)
  - `src/WiseOwl.Cobol.Compiler/Binding/OoDataBinder.cs:148` (`OoDataBinder.ActiveMethodDeclares`)
  - `tests/WiseOwl.Cobol.Tests.Unit/GlobalNameClassDriftTests.cs` (whole: its reflection read of the method's tables moves to `MethodTier`)
- **Target, with the design's names:** three top-level types of `WiseOwl.Cobol.Compiler.Binding.NameTables`. `MethodTier` is one
  method's own tables of every class (today's `MethodNames`), with the method's constant tier moved into it, and the one
  `Declares(CobolName)` that asks each. `MethodTiers` holds an element's tiers by method scope and answers
  `Declares(method, word)`, which replaces `SymbolTable.MethodDeclaresWord` and is what `OoDataBinder.ActiveMethodDeclares` asks.
  `TieredNames<T>` is the one lookup the note's Target asks for: a class's table in the method's `MethodTier` first, then
  `MethodTiers.Declares` (the hide), then the element's table. The data-name, condition-name, type-name, index-name,
  CAPACITY-register and constant lookups are each a `TieredNames<T>` over the shared `MethodTiers`; the class-specific parts stay
  with their class, as the note's Target says.
- **Why here:** the class tables of steps 10 to 12 are extracted once, on the one tier lookup, instead of each carrying its copy.
- **Pinning test:** `GlobalNameClassDriftTests`, whose reflection read moves to `MethodTier`: `Declares` asks every table the tier
  holds, the constant tier among them. And `NameTableCompositionDriftTests` gains two assertions, each planted:
  `MethodTiers.Declares` is the only member of the namespace that answers whether a method declares a word, and no type of the
  namespace but `TieredNames<T>` reads or writes a table of a `MethodTier`. The pin does not say the hide has one CALLER: every
  tiered lookup and `OoDataBinder.ActiveMethodDeclares` call it.

**The order:** 1 PB6258 · 2 PB6291 · 3 PB6274 · 4 PB6275 · 5 PB6477 · 6 PB6478 · 7 PB6479 · 8 PB6480 · 9 PB6481 · 10 PB6482 · 11 PB6483 · 12 PB6484 · 13 PB6485. Each step is one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base.
