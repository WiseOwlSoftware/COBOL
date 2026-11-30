## Entry 4155 — 2026-11-29 20:40 PST — Root locale with a -u- extension has the root's culture data (PB6435); The SymbolTable decomposition, train A (steps 1 to 4): the name store is a namespace, identification is typed, the method tier has one owner; PB5763: a MERGE with an OUTPUT PROCEDURE terminated by EC-SORT-MERGE-SEQUENCE closes its USING files

### Root locale with a -u- extension has the root's culture data (PB6435)

LocaleFacts.Resolve looped over the tag's base, which is empty for `und-u-co-phonebk`, so the facts came out as invariant with hasCultureData false and every LOCALE operation raised a spurious EC-LOCALE-INVALID (§2023:8.2.1). Resolve now treats an empty base exactly like the empty tag (root facts, hasCultureData true), before the invariant-mode check, the same rule as ResolvedLocaleCollation.IsRecognizedCulture. Golden-level test: CobolLocaleTests.RootWithUExtension_HasTheRootFacts_AndRaisesNoLocaleInvalid. Targeted run (CobolLocaleTests, LocaleTextNormalizationDriftTests, MonetaryFactsTests): Passed 41, Failed 0.

### The SymbolTable decomposition, train A (steps 1 to 4): the name store is a namespace, identification is typed, the method tier has one owner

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

### PB5763: a MERGE with an OUTPUT PROCEDURE terminated by EC-SORT-MERGE-SEQUENCE closes its USING files

**Re-probe.** The note's repro (`g2mrgs6-merge-sequence-closes.cob`, `--std 2002`) still reproduced on a Debug build of main a9c4195895: leg G (GIVING) gave CLOSE status 42 for M-A, M-B and G-OUT, leg O (OUTPUT PROCEDURE) gave `MAS=00` and `MBS=00`, the USING files still open.

**Cause.** `§2023:14.9.24.4 GR6` (word-identical at 2002, `§2002:14.8.23.3 GR6`) says the EC-SORT-MERGE-SEQUENCE raise leaves "all files associated with the MERGE statement ... closed". `GR7c` defers each USING file's as-if CLOSE until after the output procedure, and the emitted MERGE places those closes after the procedure. The -SEQUENCE raise unwinds out of the statement (the USE procedure runs from the statement guard's catch, after the unwind), so the deferred closes never ran. The runtime cannot repair it: `CobolSort.Merge` is never told the USING files (the file-open test that names them is emitted only when EC-SORT-MERGE-FILE-OPEN is enabled).

**Fix.** `SortEmitter.EmitMerge`: with an OUTPUT PROCEDURE, USING files, and EC-SORT-MERGE-SEQUENCE enabled at the statement, the `CobolSort.Merge` call sits in a `catch (CobolFatalException) when (EcName == "EC-SORT-MERGE-SEQUENCE")` that runs `SequentialIoEmitter.EmitImplicitClose` for each USING file (the one CLOSE sequence; only when open; no USE procedure; status stored) and rethrows. Without an output procedure the USING files are already closed and no GIVING file is open, so nothing is emitted. No runtime API changed (no ABI pin move). `CobolSort.Merge`'s summary and `docs/conformance/3/D-SMA.md` (b) now say so.

**Goldens.** New `g2mrgs6-merge-sequence-closes` (2002, `14.8.23@2002-MERGE-STATEMENT`) and its 2023 twin `g2mrgs6-merge-sequence-closes-2023` (2014 and 2023, `14.9.24-MERGE`); expected output computed from GR6 and `§2023:14.9.6.4 GR1` (CLOSE of a not-open file is '42'). `pb1036_sort_merge_statement_ec` leg G now expects `IO=EC-I-O-LOGIC-ERROR` then `G MAS=42`; its EC-I-O declarative gained RESUME AT NEXT STATEMENT, because a fatal '42' whose declarative completes normally ends the run unit. The refusal below 2002 is the existing `pb1036-sort-merge-turn-at-85` (the `>>TURN` directive).

**Rows.** `GR-14.9.24.4-6` (2023) restated through a `record_verdicts` batch: its record rested on "every USING file was closed", which is false with an output procedure. `2002-GR-14.8.23.3-6` stays open: it also waits on PB5612's normally-completing declarative.

**Verdicts.** Conformance suite cases (4 tests, 2002/2014/2023 g2mrgs6 and pb1036): Passed 4. Unit sort/merge filter: Passed 51. RepoDrift traceability and doc-shape filter: Passed 22. EmittedCSharpSnapshot: Passed 14. `semgrep/verify.py`: PASS. `work.py check`: well-formed.

The train gate (20261130T011315Z) went RED on the golden's header citations 14.5.12.1.2 / 14.5.12.1.1 (RESOLVE: designator-not-canonical; those clauses' rules are unnumbered list items). Respelled as ', item 2)' / ', item 1)'; audit_code_citations.py --check: 0 findings.

