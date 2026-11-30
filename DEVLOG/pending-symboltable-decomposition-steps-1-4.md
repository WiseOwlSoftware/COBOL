## The SymbolTable decomposition, train A (steps 1 to 4): the name store is a namespace, identification is typed, the method tier has one owner

DESIGN-architecture-review §8.3 (10), decided in kb/Work PB6476, decomposes `SymbolTable` (R0-0003, about 5,900 lines) into
types of one namespace in thirteen steps, run as three trains (the owner judged one wave per step inefficient; kb/Work
PB6476/2026-11-29-three-trains.md). This is train A, steps 1 to 4, one commit per step with the oracle after each.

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

**Step 3, kb/Work PB6274.** `IdentifiedName.Symbol` was `object`, and every caller restated its class's answer type with `is` or
`as`. A class now asks with a token, `NameClassOf<T>` (23 of them in `NameClasses`, each holding its `NameClass`, how its name is
read and its typed resolver), and `Identify<T>` answers `IdentifiedName<T>`. The three `object` switches (`SymbolNamed`,
`ConfigurationNamed`, `ReportSymbolNamed`) and the two class lists are gone. Each arm is the same lookup behind its token. The
configuration tables no longer carry their `UserWordKind`: the token carries it. The procedure-name, the one answer that is a sum,
is `IdentifyProcedure`'s closed `ProcedureIdentification`, which `ProcedureTableBuilder` switches over with no default arm. The 60
call sites ask tokens, and 49 type tests and casts became reads. None tested a type its class never answers, so no defect lead
came of it. The new `IdentificationAnswerDriftTests` holds every `NameClass` member to exactly one token or a named typed funnel,
and holds the store to answering no `object`, with two named exceptions owed to step 5: the entry store's `Entry.Symbol` and
`LinkedSince`. Both rules are planted. The made-only-by-the-store check now sees a generic answer's construction and a closed answer's
case, and reads the created type rather than the converted one. The ratchet's static members went from 30 to 28.

**Step 4, kb/Work PB6275.** The GR5 hide crosses classes, so it has one owner. `MethodTier` (the nested `MethodNames`) holds one
method's tables of every class, including its constant tier (`ConstantTier`, the nested `ConstantNames`). `MethodTiers` holds an
element's tiers and answers `Declares`, which replaces `SymbolTable.MethodDeclaresWord` and is what
`OoDataBinder.ActiveMethodDeclares` asks. `TieredNames<T>` is the one precedence (the method's table, then the hide, then the
element's lookup) that the data-name, condition-name, type-name, index-name, CAPACITY-register and constant-name lookups each
build; `TryNearestTable` is gone. `GlobalNameClassDriftTests` reads the tier by reflection, and `NameTableCompositionDriftTests` pins
`MethodTiers.Declares` as the only answer to whether a method declares a word, with only `TieredNames`'s file asking it. The design's
wider pin (no type but `TieredNames` reads or writes a method tier's table) is narrowed in the design to the hide, because the
declaring members and the sweeps still read and write the tables, and the class extractions of steps 10 to 12 move them. The ratchet's
nested types went from 20 to 18.

**What did not change.** No expression that reaches a bound node or a diagnostic: the oracle after each step is the proof.

**Verdicts.** Step 1: `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline e30717f935f7, new 4c7f2eed0af7) ===`; Unit filter
1161/1161 passed, RepoDrift filter 48/48. Step 2: the Unit filter over the binder, listing and OO drift tests 6452/6452,
RepoDrift 48/48, `audit_witness_loss`: 0 unexcused, 39 retired, 155 re-spelled, GREEN;
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline e30717f935f7, new 1255d8859f58) ===`. Step 3 (on main 4636626489 merged):
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 4636626489a0, new 7f70ad175c4c) ===`; Unit filter 7264 + the four reds it
found fixed and re-run 17/17, RepoDrift 264/264. Step 4: Unit filter 7636/7636, RepoDrift 264/264;
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 4636626489a0, new c47b0b2ce601) ===`.
