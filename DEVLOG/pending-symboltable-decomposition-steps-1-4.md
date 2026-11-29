## The SymbolTable decomposition, steps 1 and 2: the name store is a namespace, and its keys and group tier are its types

DESIGN-architecture-review §8.3 (10), decided in kb/Work PB6476, decomposes `SymbolTable` (R0-0003, about 5,900 lines) into
types of one namespace in thirteen steps. This branch carries steps 1 and 2 (steps 3 and 4 follow on it).

**Step 1, kb/Work PB6258 (and PB6368, the naming decision).** The folder `Binding/SymbolTable/` became `Binding/NameTables/`
and every file of it declares `WiseOwl.Cobol.Compiler.Binding.NameTables`; the type keeps its name (a namespace named
`SymbolTable` would hide it, CS0118). Every file naming a type of the folder gained the one `using`, found by the build
(no alias, no global using). `NameTableOwnershipDriftTests` now reads "inside the store" as the symbol's containing
NAMESPACE (`NameTableShape.Store`), not its containing-type chain, for rules (1), (2) and (5) and the made-only-by-the-store
check. Rule (2)'s lookup half gained its call-site arm (`NameTableOwnership.LookupCalls`): outside the namespace, every
invocation, indexer access or method-group conversion of a member that takes a `CobolName` and gives a binder type is red
wherever the member is declared. Without it, a lifted table's `internal` lookup could be called past the recording funnel
with a key from `WordOf`, and the cross-reference listing would lose the reference with nothing red. `UnresolvedNames` names
every shape name that resolves to nothing, because the made-only-by-the-store check dropped such a name silently (review
finding 6 of PB6476); the product's shape resolves in full. The planted compilation plants a sibling type of the store's
namespace (a table, an internal lookup, an indexer: admitted), the same table in another namespace (rule 1), the three uses
from outside (rule 2), and an unresolved store and type. The classifications followed: 8 keys of
`string-parameter-members.json` re-spelled; the two `DeclarationFact.DeclaredAs` comparisons of `name-comparisons.json` are
inside the store now and left (86 to 84). `binder-member-readers.json`, `architecture-edges.json` (the namespace joins
`compiler.binding`), the drift tests that read a moved file by path, `cite-resolve-baseline.json` and the open notes' site
paths followed. 141 inventory rows re-spelled 194 code-locations to the moved files (git's rename record excuses them).

**Step 2, kb/Work PB6291.** `SymbolTable.Key`, `WordOf` and the two `PositionOf` became the static `NameKeys`, the one maker
of a `CobolName` from text (284 call sites in the folder; `VersionConformancePass` calls `NameKeys.WordOf`).
`SymbolTable.ClassNames` became the top-level `ObjectClassNames` (the SPECIAL-NAMES class-names are another class) and
`SymbolTable.RepositoryScope` the top-level `RepositoryScope`, each in its own file; `SymbolTable.ClassNames.cs` is gone.
Rule (2)'s key half gained its call arm: a use outside the namespace of a member that takes a `string` and gives a
`CobolName` is a KEY finding (planted: `NameKeys.Key` called and converted to a delegate). The new
`NameTableCompositionDriftTests` is the ratchet every later step lowers: 20 nested types, 36 name-keyed fields and 30 static
members of `SymbolTable` by reflection, red above and below its record (shown red with the nested-type constant at 19).
The split moved every line of `SymbolTable.ClassNames.cs`, so git records no rename and the witness audit cannot re-spell
its rows: the 39 witnesses that cited it were retired with their reason and re-sited to `ObjectClassNames.cs` and
`RepositoryScope.cs` by `record_verdicts` batches (23 rows of 2023, 8 of 2002), and one row's notes prose followed.

**What did not change.** No expression that reaches a bound node or a diagnostic. `ConstantEntryBinder.cs` changes by its
one `using` line. The oracle after each step is the proof.

**Verdicts.** Step 1: `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline e30717f935f7, new 4c7f2eed0af7) ===`; Unit filter
1161/1161 passed, RepoDrift filter 48/48. Step 2: the Unit filter over the binder, listing and OO drift tests 6452/6452,
RepoDrift 48/48, `audit_witness_loss`: 0 unexcused, 39 retired, 155 re-spelled, GREEN.
