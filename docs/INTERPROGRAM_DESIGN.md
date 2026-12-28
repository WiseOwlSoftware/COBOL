# Wise Owl COBOL — Interprogram (CALL / cross-program data) (deep-dive design)

> **Status: LIVE / authoritative subsystem design** for the Wise Owl COBOL rewrite (COBOL -> idiomatic
> typed-native C# via Roslyn; no byte substrate). The condensed cross-referenced view is
> `docs/DESIGN.md` §9; THIS is the full design (decisions + rationale + C# mapping + hard
> problems + edge cases). The locked invariants and cross-cutting consistency live in the SSOT.

## Summary

Decision-complete design for cross-program data + calls in Wise Owl COBOL (COBOL→typed-native C#→Roslyn). The load-bearing problem is BY REFERENCE on typed-native fields with NO byte window. Resolution: ONE managed-reference carrier (the typed-native re-implementation of `ManagedPointer`, internally `ManagedRef<T>`) that serves BY REFERENCE args, LINKAGE items, USAGE POINTER, ADDRESS OF, BASED, ALLOCATE, and SET ADDRESS OF — honoring the owner's singular-pattern rule. Crucially the carrier does NOT box WORKING-STORAGE: an ordinary `01 WS-X PIC 9(4)` stays a native `long`; a carrier is built ONLY at a call site as `ManagedRef<long>.OverField(()=>WS_X, v=>WS_X=v)` (an accessor over the caller's native field) so DISPLAY/MOVE/arithmetic keep zero indirection. The calling convention has two layers: a uniform opaque ABI (`ICobolProgram.Call(CobolArgs)`, the typed analog of the rejected `Entry(ManagedPointer[])`) for dynamic/cross-assembly CALL, and a typed fast path (direct `R=_SUB.Run(...)`) for same-assembly, statically-resolvable, PIC-conforming calls. Each program becomes its own (instantiable, not static) C# class; a contained program is a class beside its container's; recursion/functions/methods get a per-activation instance, plain programs a cached singleton for last-used persistence. RETURNING maps to the C# method return value (idiomatic). The only sanctioned transient-byte boundary is category-mismatch BY REFERENCE (PIC X(4) arg viewed as PIC 9(4)); same-category — the common case — is always fully typed. Pointers are always-typed (never byte-gated).

## Decisions

### D1. ONE managed-reference carrier `ManagedRef<T>` (the typed-native re-implementation of `ManagedPointer`) serves BY REFERENCE args, LINKAGE items, USAGE POINTER, ADDRESS OF, BASED, ALLOCATE/FREE, SET ADDRESS OF — with two construction modes (accessor-over-native-field | standalone cell) plus a Null state.

**Rationale.** Owner singular-pattern + managed-pointer rules mandate exactly ONE carrier for 'a managed reference to a storage location'; BY REFERENCE and pointers are the same concept. Accessor-over-field means WORKING-STORAGE stays native (no boxing), so only genuine aliases (LINKAGE / ALLOCATE) carry indirection — preserving the native-field North Star.

**Rejected alternatives.** (a) `CobolRef<T>` as a NEW parallel reference type — rejected: violates singular-pattern (owner would correct it). (b) Make every aliasable item itself a `CobolRef<T>` heap cell — rejected: re-introduces a uniform indirection layer over all storage (the byte-State sin in new clothes; reads through .Value on a heap object). (c) Legacy `ManagedPointer(byte[],offset,length)` — rejected: that IS the abandoned byte substrate; a managed ref can't serialize to stable bytes anyway. (d) C# `ref` parameters everywhere — rejected: `ref` can't be stored in a field (LINKAGE item must persist for the activation), can't be re-pointed by SET ADDRESS OF, and can't cross the opaque dynamic-CALL ABI.

### D2. Two-layer calling convention: a uniform opaque ABI (`interface ICobolProgram { int Call(CobolArgs args); void Cancel(); }`, `CobolArgs` = ordered (PassMode, caller PicMeta, carrier)) for dynamic + cross-assembly CALL; a typed fast path (direct typed method `R=_SUB.Run(carrier...)`) for same-assembly, statically-resolvable, conforming calls.

**Rationale.** The tightest constraint is `CALL identifier` and CALL to a separate `<name>.dll`: the caller can't see the callee's LINKAGE, forcing a uniform entry signature + uniform carrier array (the typed analog of the rejected `Entry(ManagedPointer[])`). Designing the opaque ABI first means the typed fast path is a pure optimization, not a retrofit.

**Rejected alternatives.** Typed ref-param signatures only — rejected: dynamic CALL and cross-assembly resolution would retrofit badly (the callee signature is unknown at the call site). Trailing-scratch-buffer RETURNING (legacy `InvokeNumericFunction`) — rejected: that is the byte ABI; RETURNING → idiomatic C# method return value instead.

### D3. Each program → its own instantiable (non-static) C# class; a contained program's class stands beside its container's in the module; the run unit compiles to one assembly with the first program as entry.

**Rationale.** Recursion, functions, and methods need a per-activation instance (§2023:14.6.2.3); a static class cannot recurse. Plain non-recursive programs use a cached singleton instance to realize last-used persistence. The classes are flat, whatever the depth of the programs: the binder has resolved every name before a class is written, so the scope of COBOL names (§2023:8.4.6) needs no C# scope, and a contained program holds its container's instance in a field. Nested in one another, the class of a program d levels deep has a name of d parts, and the C# compiler looks each type name up, and asks whether it may be used, through every class round it: the time grew with about the cube of the depth. The members of a program that contains others are `internal`, since a contained program's class reads its container's GLOBAL storage (§2023:13.18.27.4 GR2) and conditions through them; those of every other program are `private`.

**Rejected alternatives.** Today's single `internal static class Program` bound to the first program unit — rejected: cannot host multiple/nested programs and cannot recurse. One assembly per program by default — deferred to an owner flag (separately-compiled `.dll` is supported via the opaque ABI but loses the typed fast path).

**The container's CONFIGURATION SECTION and OPTIONS apply to its containees (§2023:12.3.4 GR1 / §2023:11.9.4 GR1; AR-15.67.3-5).** A contained program shall not have a configuration section of its own (§2023:12.3.3 SR1 — COBOL1643), so it inherits the container's WHOLE configuration-derived state — SPECIAL-NAMES (DECIMAL-POINT IS COMMA, CURRENCY SIGN, CLASS names, ALPHABETs, switch mnemonics/conditions), the OBJECT-COMPUTER PROGRAM COLLATING SEQUENCE, SOURCE-COMPUTER DEBUGGING MODE, and the REPOSITORY specifiers — through the ONE `ConfigurationStep.Produce` (the `Contained` arm over the container's `ConfigurationSlice`), called by `UnitDataBinder.Bind` BEFORE the containee binds (its first literal and PICTURE already see the switches; units bind container-first, so one level carries the ancestry). OPTIONS inherit with clause-by-clause override: `OptionsBinder.BindParagraph(paragraph, edition, baseline, constants)`, called from `DataBinder.BindDeclarations` after the unit's constant entries are declared, starts from the container's model. Before this, only the REPOSITORY sets were inherited (after Bind), and a contained program under DECIMAL-POINT IS COMMA parsed `NUMVAL("123,45")` as 0 and `NUMVAL("123.45")` as 123.45 — the exact inversion of §2023:15.67.3 AR5, undiagnosed. Pinned by `pb60_nested_configuration_inheritance` (2023: SPECIAL-NAMES + OPTIONS inheritance and an inner OPTIONS override) and `nested_special_names_inheritance` (85: the edition-invariant SPECIAL-NAMES half); the negative `config-section-in-contained-program` carries SR1.

### D4. State→storage matrix (the §2023:13.5.4/§2023:13.6.4/§2023:14.6.2.3 storage-class × unit-kind model): plain program → WS as instance fields on a cached singleton (static data realized by instance caching — the unit can never be concurrently active, §2023:8.6.6, so one cached instance IS the one last-used copy); INITIAL → fresh instance per activation (WS is INITIAL data, §2023:13.5.4 GR2 — instance fields re-initialize by construction); RECURSIVE (and every function/method, §2023:8.6.6) → WS as fields of the unit's STATIC STORAGE OBJECT, one for each run unit ("For static items that are not object data, there is one copy in a run unit", §2023:8.6.4; §2023:13.5.4 GR1 static data, last-used across ALL concurrent/successive activations per §2023:14.6.2.3.3; INDEXED BY cells and Tier-B backings are in it through the same `StaticRootFields`/`StaticIndexCells` channel; "The static storage object" below) over a fresh instance per activation that carries everything per-activation; LOCAL-STORAGE (program/function-level, bound via the ONE `BindEntries(EntrySection.LocalStorage)` path) → instance fields = automatic data (§2023:13.6.4 GR1), in initial state EVERY activation — realized by the fresh instance for INITIAL/RECURSIVE units and by an emitted `Call`-entry re-initialization (the same composed `ValueInitializer` initializers) for cached-singleton units — whose CELL-BACKED roots (a BASED item's implicit `__addr_X` pointer → NULL, §2023:14.6.2.3.2 action 5; an ADDRESS-OF-taken record's `StorageCell` → a fresh cell at its initial image, §2023:8.6.4) and non-formal LINKAGE based entries (§2023:8.6.5: the association ends with the activation) are re-seeded by `ObjectCellEmitter.ActivationPointerSeeds`, the ONE seed the method activation uses too (`ActivationStorageReseedDriftTests`); EXTERNAL → one run-unit holder per externalized name on the `ExternalTable` (not reset by CANCEL, §2023:14.9.5.4 GR8; never a per-class static); GLOBAL → field on the outer class instance, reached by nested classes through `__outer` ref-bridges; LINKAGE → carrier-bound (never initialized); CANCEL → next CALL finds initial state (§2023:14.9.5.4 GR3): the instance drops AND — for a RECURSIVE unit — the static storage object's `__Reset` reassigns every item to its declaration initializer (also via an INITIAL container's implicit cancel cascade = the §2023:14.6.2.3.2 case-2 trigger; the case-1 trigger, the first activation in a run unit, finds the run unit's own new object).

**Rationale.** Directly implements ISO §2023:13.5.4 (WS = static/initial data), §2023:13.6.4 (LS = automatic data), §2023:14.6.2.3 (initial/last-used: automatic+initial data → initial state every activation; static data → initial only on the three §2023:14.6.2.3.2 triggers; static+external are the ONLY last-used data), §2023:8.6.6 (COMMON/INITIAL/RECURSIVE; functions always recursive), §2023:8.6.7 (EXTERNAL sharing), §2023:14.9.5 (CANCEL). A recursive unit's WS MUST NOT live on the per-activation instance — that would re-initialize it per activation, violating §2023:14.6.2.3.3.

**Rejected alternatives.** All-static fields (legacy) — rejected: cannot represent RECURSIVE per-activation LOCAL-STORAGE/formal copies or INITIAL re-init cleanly. C# statics for a RECURSIVE unit's WS — rejected: a .NET static has one copy in a process, and a process can have several run units (a host's `RunUnit.Run`), so two that are active together would count in one item and the start of one would reset the other's. Finding the run unit's copy at each access or each activation (a dictionary or an `AsyncLocal` read) — rejected: the registration already runs once for each run unit and can hand the object over. WS-on-the-fresh-instance for RECURSIVE units — rejected: miscompiles shared last-used WS into per-activation initial state (the pre-P10 defect, DEVLOG 864). A per-program ExecutionContext object threading byte StorageBlocks (legacy) — rejected: byte substrate.

**The static storage object** (`Lowering/StaticStorage.cs`; `DataBindResult.HasStaticStorage`). The class of a RECURSIVE program or a function has a nested class `__Statics` whose instance fields are the unit's static items, the registration guard of its files, the attribute settings of its screen records, the state of its reports and the state of its communication descriptions. The module's registrar, which runs once for each run unit, creates one and registers two of its methods: `__New`, the activation factory, which makes the unit's instance over the storage (the instance's field `__statics`), and `__Reset`, the initial state a CANCEL restores in place. So the object belongs to the run unit's program table and goes with it, the statements of an activation reach an item by one field read more than an item of the instance, and nothing is looked up. No generated class has a static field that holds the state of a program: the static fields that remain are readonly descriptions (profiles, masks, collations, literals).

**Static storage and contained programs:** a RECURSIVE (or inherited-recursive, §2023:11.10.4 GR4) program owns static WS and FILE SECTION storage whether or not it contains programs. A containee's GLOBAL bridge reaches a container member through ONE anchor, `BoundUnit.AnchorOf`: the `__outer` instance chain, and for a static item (`StorageTierSlice.IsStaticMember` — the union of the four static channels) the container's `__statics` at its end, and so does the bridge of every root a GLOBAL file's own clauses name (FILE STATUS, RELATIVE KEY, ASSIGN USING, RECORD VARYING DEPENDING ON, LINAGE: `FileModel.ClauseOperandItems`) and of every root a GLOBAL entry's DEFAULT and DESTINATION clauses name (the container binds those operands in its own scope, `ValidationClauseBindings`), both from `DataForests.GlobalOperandRoots`; bridged and placed, offered as no name); the bridge carries the `ContainerAnchor`, and the lowering states it as nodes (`ProgramClassEmitter.Anchored`: the `__outer` chain as field reads, then `__statics` for a static item; kb/Work PB6902). The former stage (0899 `recursive-contained-working-storage`) is gone. ~~BASED / ADDRESS-OF-taken records in a RECURSIVE unit's WS stage 0899 `recursive-working-storage-pointer-backed`~~ — **CLOSED:** a BASED root's `__addr_X` pointer is in the static storage object and `__Reset` sets it to NULL (§2023:14.6.2.3.2 action 5); an ADDRESS-OF-taken record's `StorageCell` — its one storage, which `ManagedPointer.At` aliases — is in it too (`StorageTierSlice.StaticAddressableCells`, §2023:13.5.4 GR1) and `__Reset` re-seeds it IN PLACE with the declaration's own VALUE image and clears its managed slots (`StorageCell.Reinitialize`, action 2), so a pointer taken before a CANCEL still names the unit's one copy; a level-01 REDEFINES of a BASED record rides the based root's bridge. ~~Recorded residue: per-activation file connectors~~ — **CLOSED:** a RECURSIVE unit's internal file connectors AND FD record areas are unit-scoped last-used state (§2023:8.6.4 — one copy per run unit; §2023:14.6.2.3.2 action 3 re-initializes them only on the static initial-state cases 1–3): the `__filesRegistered` guard is in the static storage object (`DataBinder.UnitStaticWs`, the one flag for WS, FD record areas and the registration guard), `__Reset` clears it on exactly those cases, FILE SECTION records route through `RouteStaticUnitStorage`'s per-root routine like WS, report-engine construction rides its own per-INSTANCE `__reportsConstructed` guard, and NOTHING per-activation is installed on the shared connector at all: the LINAGE operand values and the ASSIGN … USING association are arguments of the OPEN/WRITE statements that read them (§2023:13.18.34.4 GR6b and §2023:12.4.5.3 GR3b name the runtime element that EXECUTES the statement, and an unguarded install answers with the last activation to have run its prologue, which after an inner activation RETURNS is dead storage).

**The size of a nest.** A contained program's name set holds the global names of every container (§2023:8.4.6.2.1 GR1), so its members would grow with the square of the depth if each class carried them all. Two rules keep the class of a program in proportion to its own text. (1) A class has a bridge for the names its code uses and no other (`ProgramClassEmitter` adds the bridges once the statements are built, by the members they read). (2) The way out is short: beside `__outer`, the instance of the directly containing program, a program three or more levels deep holds in `__farther` the instance of a container farther out, so a reference across d levels reads about 2 log d fields and not d (`Lowering/Roslyn/ContainerWalk`, which states how the level alone says which container that is). A nest of two levels has `__outer` alone. Rejected: a field for each container (the square again, in fields and in constructor code), and a copy of the bridge at each level that forwards to the next (one accessor for each name at each level).

### D5. The single sanctioned transient-byte boundary is confined to category-mismatch BY REFERENCE (e.g. a PIC X(4) argument viewed by the callee as PIC 9(4)) and to a data-pointer rebasing a differently-typed BASED item; same-category aliasing is always fully typed.

**Rationale.** `ManagedRef<string>` and `ManagedRef<long>` cannot alias the same typed location, but ISO BY REFERENCE = 'same storage area reinterpreted'. The architecture already permits a transient (never-persisted) byte image at unavoidable boundaries; confining it to category mismatch keeps the overwhelmingly common same-category case fully native.

**Rejected alternatives.** A universal byte window under all BY REFERENCE (legacy) — rejected: byte substrate for the common case. Forbidding category mismatch outright — rejected: it is legal COBOL exercised by NIST.

### D6. The program-prototype registry is ONE per-unit name→`ProgramPrototype` table, built the way the user-function table is built, and it feeds ONE `CalleeSignature` shared with `AS NESTED`.

`REPOSITORY. PROGRAM program-prototype-name-1 [AS literal-3].` (§2023:12.3.8.2's program-specifier; its AS literal is screened by `RepositorySpecifierBinder.BindSpecifierExternalizedName`, the ONE screen every REPOSITORY specifier's `[ AS literal-n ]` shares — the user-defined-function specifier's twin resolution is `RepositoryPrototypeBinder.ResolveFunctions`) is the ONE surface that declares a program-prototype-name, and three constructs take that name as their subject: CALL Format 2's `AS` arm (§2023:14.9.4.3 SR16), CALL Format 2's bare operand (§2023:14.9.4.4 GR3b third bullet), and CANCEL's third brace alternative (§2023:14.9.5.3 SR3 / §2023:14.9.5.4 GR1c).

**The pipeline, in three stages, each in the place its inputs are.**

1. **Syntax → the symbol table's program-specifiers** (`BindProgramSpecifier` → `PrototypeNames.DeclareProgramSpecifier`; DESIGN-listing.md section 6.7.1, step 6b slice 6): one entry per written specifier, keyed by prototype name, carrying the externalized name (literal-3, else the name — §2023:12.3.8.4 GR10 NOTE 1). §2023:12.3.8.3 SR1 (repeated specifications shall be identical) and SR2 (literal-3's class) are checked here, where the written text is — SR1 by the ONE `SymbolTable.RepeatedRepositorySpecification`, keyed on the NAME across every specifier kind and comparing the WHOLE specification (kind, AS literal, EXPANDS phrase; an intrinsic-function-name-1 is kind `FUNCTION … INTRINSIC`). The set inherits into contained units through `SymbolTable.InheritConfigurationNames`, which `ConfigurationStep` calls beside its REPOSITORY siblings — §2023:12.3.8.4 GR10 scopes the name to "the containing environment division".
2. **Resolution → `RepositoryPrototypeBinder.ResolvePrograms(unit, repository, position, binders)`**, through the group's `RepositoryResolver` (`Binding/RepositoryResolver.cs`, over `GroupRepositoryProvider`, `Binding/GroupRepositoryProvider.cs`; DESIGN-external-repository §8.0), which `CompilationGroupBinder.BuildRepositoryResolver` builds once (`BindSession.Repository`) after every unit's DATA division has bound and before the first procedure body — a CLASS's method bodies included, whose binders get the class REPOSITORY's prototypes through the same call (`unit` null, the class's own start as the position; §2023:12.3.4 GR1). `RepositoryResolver.ResolveProgram` asks each provider in order, and `GroupRepositoryProvider.Program` is the IN-GROUP half of §2023:12.3.8.4 GR10, keyed by EXTERNALIZED name (`BoundUnit.ExternalizedName` — see D7) and run AS OF the referencing element's position (`BoundUnit.SourcePosition`): the group's outermost program definitions that START BEFORE it (GR10 a) — "specified previously") and, behind them, its program PROTOTYPE definitions — §2023:11.10.2 Format 2's `PROGRAM-ID … IS PROTOTYPE` source unit, which §2023:10.6.2 SR1 puts ahead of every other unit (GR10 b)). The two arms have one consequence ("the details are taken from" that unit), so they are ONE search (`Find`, shared with the function twin) in a)-then-b) order rather than two lookups. A specifier whose externalized name hits it resolves WITH a signature and its origin (`ProgramAnswer`: the group unit, so `ProgramPrototype.DefinitionCompiledHere` says whether a CALL through it activates a definition this group compiles); one that misses goes to GR10 c): "the details are taken from the external repository", which is **the compiled assemblies of the search space** (`Binding/Repository/RepositoryIndexCache`: the `--repository` directories, by default the output directory, then the `--reference` files; DESIGN-external-repository §8.2 step 3, §2023:8.6): the entry's decoded signature, with a `RepositoryEntryOrigin`, so the CALL is checked at compile time against it and, the program being compiled elsewhere, described for §2023:14.9.4.4 GR3d at the activation (§2023:4.2). A specifier no provider answers is REPO-1 (COBOL5962, §2023:12.3.8.3 SR14) and registers no prototype, so every `ProgramPrototype` carries its signature. A definition that FOLLOWS the caller with no prototype ahead of both is no GR10 a) (it is not "specified previously") and therefore REPO-1 unless an assembly of the repository publishes it; a program that names it writes the prototype (the corpus's `pb237_program_prototype` does). §2023:8.4.6.8's second spelling (a containing program definition's program-name, no specifier needed) registers in the same map, which is also how §2023:12.3.8.3 SR15's "this specifier is ignored" is realized — a specifier naming a containing definition is never resolved, and the definition is registered last. **"Containing" includes the element's OWN program definition** (determination): §2023:8.4.6.6 is the same sentence over functions, and its "the containing function definition" can only be the function's own, since a function definition contains no other source unit (§2023:10.2). `BoundUnit.SelfAndContainers` is the ONE set — the element's definition, then each program containing it — that this map, the function registry's self entry (`RepositoryPrototypeBinder.ResolveFunctions`) and the DATA-phase `USAGE PROGRAM-/FUNCTION-POINTER TO` scope screen (`PrototypeNames.DeclaresPrototypeName`, over the set `PrototypeNames.DeclareContainingDefinitions` records before the data binds) all read, so a self-restricted pointer type in a program or a PROTOTYPE, and `CALL <own-name>` in a RECURSIVE program, need no REPOSITORY entry (a non-recursive self-call raises EC-PROGRAM-RECURSIVE-CALL, §2023:14.9.4.4 GR3f).
3. **Reference → `CallTargetResolver`**, through the ONE `ResolvePrototype` lookup that both verbs call, and the ONE `BarePrototypeWord` shape test that decides whether an identifier-shaped operand may be read as a prototype name at all.

**Why `CalleeSignature` is not named for `AS NESTED` any more.** §2023:14.9.4.3 SR25 makes §2023:14.8.2 and §2023:14.8.3 apply to *a Format-2 CALL*, not to AS NESTED specifically. `BindCall`'s argument-count, SR19/SR21 mode-agreement, SR24 OPTIONAL-correspondence, §2023:14.8.2 description-conformance and §2023:14.8.3 returning-conformance checks all read one `callee` / `calleeFormals` pair, so wiring the prototype producer delivered the whole regime at once. The single deliberate exception is the §2023:14.8.2.3.2 restricted-data-pointer check, which stays `asNested`-only: `StrongTypeModel`'s equivalence is name-based within a source element and defers cross-program EXTERNAL equivalence, and a prototype's GR10 a) definition is a separate outermost element.

**Discrimination order, and why.** `CALL X` and `CANCEL X` are spelled identically whether X is identifier-1 or program-prototype-name-1 (the §2023:14.9.4.2 Format 2 bracket encloses the target brace *and* the word `AS`, so it may be omitted whole — PDF page 619). Both binders therefore **probe the data reference first** — `Refs.Probe`, which reports nothing on a miss — and read the word as a prototype only when it is not a data item. That ordering is what makes the feature strictly additive: no program that binds today changes meaning.

**Rejected alternatives.** A second signature record for prototypes — rejected: it would have duplicated seven §2023:14.8.2/§2023:14.8.3 checks and let the two copies drift (the two-arm-dispatch defect shape). Rejecting a prototype whose program is not in the compilation group — rejected: GR10 c) admits exactly that, and it is the ordinary separately-compiled callee.

### D7. A unit carries TWO names, not one: the DECLARED `Name` and the `ExternalizedName` the `AS` phrase gives it. A reference by a LITERAL resolves the externalized one; a reference by a user-defined WORD resolves the declared one.

ISO §2023:8.3.2.2 2) is the whole rule: *"For any externalized user-defined words for which the AS phrase is specified, the content of the literal specified in that AS phrase is a name that is externalized to the operating environment. The implementor defines the formation and mapping rules of these names."* §2023:11.10.4 GR1 keeps the pair distinct in so many words — *"Program-name-1 names the program declared by this program definition. Literal-1, if specified, is the name of the program that is externalized to the operating environment"* — and §2023:11.5.4 GR1, §2023:11.3.4 GR1, §2023:11.6.4 GR1 and §2023:11.7.4 GR1b repeat it for FUNCTION-ID, CLASS-ID, INTERFACE-ID and METHOD-ID.

**The dispatch is on the FORM of the reference, and §2023:8.3.2.2 states it NORMATIVELY** — it is not inferred from the individual verbs. *"Externalized names shall be referenced in a source element only: 1) in the AS phrase in a repository paragraph entry, 2) in the AS phrase in an EXTERNAL clause, 3) as program-name in a CALL statement, 4) as program-name in a CANCEL statement, 5) as program-name in a program-address-identifier, 6) as method-name in an INVOKE statement or inline method invocation. All other references to names for which externalization is permitted shall be specified using the user-defined words, as opposed to the externalized names."* Six sites take the externalized name and nothing else does, which is exactly the table below; each verb's own general rule (§2023:14.9.4.4 GR3b, §2023:14.9.23.4 GR2a) then routes through §2023:8.3.2.2 for the mapping:

| Reference | Rule | Resolves against |
|---|---|---|
| `CALL` / `CANCEL` literal-1 or identifier-1 | §2023:14.9.4.4 GR3b — "the program-name of the program being called, **as described in 8.3.2.2**" | `ExternalizedName` |
| the program-address-identifier operand — ISO `ADDRESS OF PROGRAM { identifier-1 \| literal-1 \| program-prototype-name-1 }` (§2023:8.4.3.13.2) and the Micro Focus / IBM `TO ENTRY` spelling alike | §2023:8.4.3.13.4 GR1/GR2 — "the outermost program identified by the **externalized** program-name" | `ExternalizedName` |
| the EXTERNAL clause's `AS literal-1` | §2023:13.18.22.4 GR5 — "Literal-1, if specified, is the name of the file connector or record that is **externalized to the operating environment**" | the run-unit `ExternalTable` cell key (`DataItem.ExternalizedAs` / `FileModel.ExternalName`) |
| §2023:12.3.8.4 GR10a search of the compilation group | "the externalized name of a program definition" | `ExternalizedName` |
| `INVOKE` literal-1 or identifier-2 | §2023:14.9.23.4 GR2a — the same formula; and §2023:14.9.23.2 gives INVOKE **no word form at all** | the method roster key = `ExternalizedName` |
| `END PROGRAM` / `END FUNCTION` / `END CLASS` / `END INTERFACE` / `END METHOD` | §2023:10.7.3 SR2 — "identical to the program-name declared in a preceding PROGRAM-ID paragraph" (SR4–SR9 the same of each other alternative; all asked once, pre-bind, by `Validation.EndMarkerPass`, which reads the markers in source order against the definitions still open, because the grammar gives a contained program that has none its container's marker) | the WORD in the ID paragraph (`Name`) |
| `CALL ... AS NESTED` literal-1 | §2023:14.9.4.3 SR15 — "the same as the **program-name** specified in a PROGRAM-ID paragraph" | `Name` (and §2023:11.10.3 SR2 forbids AS on a containee, so the two coincide there) |
| `FUNCTION user-function-name` | §2023:8.4.6.6 / §2023:8.4.6.7 scope the WORD | `Name` |
| an object-class-name / interface-name | §2023:8.4.6.4 scopes the WORD | `Name` |
| `FUNCTION MODULE-NAME` | §2023:15.65.4 RV4 is implementor-defined; CONFORMANCE.md DOC-A.1-135 chooses the program-id form | `Name` |

**AND THE SAME CLAUSE MAKES EACH OF THOSE NAMES NAME ONE THING.** §2023:8.3.2.2 does not only say
WHICH name a reference resolves; it says a name resolves to ONE definition: *“Within a run unit, all instances
of a given name that is externalized to the operating environment shall identify the same kind of entity or
item. Except for method-names and property-names, when two or more source elements identify something with the
same externalized name, they refer to the same instance.”* Two distinct definitions cannot be one instance, so a
compilation group that defines one externalized name twice is nonconforming and the compiler — which sees both
— reports it. `CompilationGroupRules.CheckDefinitionNameUniqueness` is the ONE place that rule lives, in the two scopes
the standard gives it, and `ExternalizedNamespace` is the first of them:

| scope | population | rule | code |
|---|---|---|---|
| the whole compilation group | §2023:8.3.2.2's own two-item list — OUTERMOST programs, functions, classes and interfaces (definitions, prototypes and REPOSITORY specifiers), method-names, property-names, and the data items and files described with EXTERNAL, by externalized name | §2023:8.3.2.2 — SAME-kind pairs by its “refer to the same instance” sentence, CROSS-kind pairs by its “same kind of entity or item” sentence | COBOL2213 |
| ONE outermost program | its containment subtree, by declared `Name` | §2023:8.4.6.3 — *“The names assigned to programs that are contained directly or indirectly within the same outermost program shall be unique within that outermost program”* | COBOL2214 |
| the compilation group | object-class / interface definitions, by `Name` | §2023:8.4.6.4 — its own explicit uniqueness sentences | COBOL0820 |

Two OUTERMOST programs, or two functions, of one declared word and different `AS` literals are legal: no clause asks for unique
words (§2023:8.4.6.3 speaks of contained programs, §2023:8.4.6.7 states no uniqueness). A REPOSITORY specifier that writes the word alone cannot
say which is meant, and is refused there (COBOL1508, determination D-R3).

All of these kinds are ONE namespace in the first row, not one each, because §2023:8.3.2.2's list
externalizes all of them — which is why there is no function-only duplicate check in
the function table's builder (§2023:8.4.6.6 is the scope of function-prototype-NAMES, a clause answering
a different question) — `CompilationGroupRules.CheckFunctionUnits` keeps only §2023:8.4.6.7's word clash and §2023:14.2's RETURNING screen — and why a CLASS-ID sharing a PROGRAM-ID's externalized name does not compile
clean: **every namespace policed only itself, so nothing ever compared a definition of one kind against a
definition of another.** The two rows below keep exactly what their own clauses own — §2023:8.4.6.7's WORD
ambiguity for functions, and §2023:8.4.6.4's class/interface word uniqueness, which row 1 deliberately does not
restate (a class/class or class/interface pair sharing a WORD is skipped there, so one fault draws one
diagnostic; a pair whose words differ and whose `AS` literals coincide is §2023:8.3.2.2's alone and row 1 has
it).

⚠ **DETERMINATION — the comparison is CASE-INSENSITIVE**, the ONE mapping `ExternalizedNames.Same` (DOC-A.1-68) that `ProgramTable` resolves a CALL
with. §2023:8.3.2.2 leaves the mapping to the implementor (*“The implementor defines the formation and mapping rules
of these names”*); what is not optional is that the bind-time check and the run-unit resolver agree, or source
this check passes still resolves to the wrong definition. A prototype beside its definition is one instance: §2023:10.6.2
SR2 legislates FOR the pair — *“If a compilation group contains both a program definition and a program prototype
definition with the same externalized name, the signatures of these two compilation units shall be the same”* —
and SR3 is its function twin. The complement holds as firmly as the
refusals (`DefinitionNameUniquenessTests`): two different containers may EACH contain a program of one name,
and two outermost programs may share the declared word under different `AS` literals.

⚠ **Methods and properties take part in the first sentence only.** *“Except for method-names and property-names”* opens the second
sentence, so two methods, or two properties, of one name are two instances and legal, and a method named like a program, a class or a
property is not. Such a pair is refused strictly and accepted with a warning under `--permissive`, because nothing finds a method or a
property by a name alone. Which names take part, and why the methods of BASE and of a class read from the external repository do not, is
D-EXTERNALIZED-KINDS (`docs/conformance/3/D-EXTERNALIZED-KINDS.md`).

**The EXTERNAL half of the data-name uniqueness rule** (COBOL7282) is a rule about names across source elements,
so it lives with the group's other run-unit rules and not in the per-element GLOBAL screen (`DataBinder.ScreenGlobalNameUniqueness`,
COBOL6862): `ExternalRecordNameRules.Check`, at the end of the group bind beside `ExternalFileConnectorRules.Check`, over the one
population the external rules share (`ExternalDescribers`: every program, function, and class object and factory half). §2023:8.4.2.1:
*"The same name shall not be used both as the name of an external record and as the name of any other external data item described in
the run unit."* What it refuses is an external record's name reused for an item subordinate to an external record or for another
external record (a record is a data item), in the same source element or another. Two descriptions of ONE external record share a name
(that is the EXTERNAL clause) and are legal: records of one external file connector, and working-storage records of one externalized
name. The name is the data-name, not the externalized one, so one data-name under two `AS` literals is refused. **The reach is the
edition's**: below COBOL-2002 the text is *"any program contained within or containing the program which describes that external data
record"* (§1985:IV.4.3.8.1 p2), so only a program and its containers and containees are compared; from COBOL-2002 it is the run unit,
which a compilation group stands for, so every program, and a class's object and factory halves, are compared. Separately compiled
programs are the run time's (`ExternalTable`).

**The agreement of one external record's descriptions** (COBOL7735) is the same kind of rule, asked of the same
population right after it: `ExternalRecordDescriptionRules.Check`. Every edition requires the source elements of a run unit that
describe one external data record to describe it alike: §1985:X.4.5.4 GR2 *"the records must define the same number of standard data
format characters"*; §2002:13.16.20.3 GR4 and §2014:13.18.22.3 GR4 add *"the VALUE clause specification, if any, for each record name
of the associated record description entries shall be identical"*; §2023:13.18.22.4 GR6 is the same rule. What is compared is
`ExternalRecordDescription` (size, the record name's VALUE key, the external strong type, CONSTANT RECORD), the ONE description the
run time's registration emits too (`ExternalDescriptionEmitter.ExternalDescribes` → `ExternalTable.Describe`), so compile time and run time read
one definition of "the same description"; a complete REDEFINES contributes nothing, as each text exempts it. A record that holds a dynamic-capacity table or a
dynamic-length item defines no byte count, so its size is not compared and a disagreement between two table descriptions is
EC-DATA-INCOMPATIBLE at the reference. **Where it is asked is
the edition's**: below 2023 no text states a consequence (§1985:I.1.6: undefined), so the compiler refuses a disagreement wherever it
sees both descriptions, in one compilation group, at 85, 2002 and 2014, as it refuses an external file connector's disagreeing
entries (COBOL6847); at 2023 the text specifies the outcome, EC-EXTERNAL-FORMAT-CONFLICT at the describing element's activation when
it is enabled (§2023:14.8.4.3), so the rule stays the run time's there and a program of one compilation group reaches it
(`conformance:ec_external_format_conflict`). From 2002 each record of an EXTERNAL file description is an external record
whose externalized name is its own data-name (§2002:13.16.20.3 GR2b, GR3), compared with the other elements' record of that name in the same file
(`ExternalRecordDescription.DescribedBy`) and never area with area, so an element may describe some of the file's records; the size of the whole area is the
file description entry's rule (§2002:13.3.4.3 GR2d, COBOL6847). At 85 the size of a record is the file description entry's own rule (§1985:VII.3.8.4 GR2, COBOL6847), so they are not compared twice. Separately compiled programs at 85
are compared by nothing (docs/conformance/3/D-85-EXTERNAL-FD-AGREEMENT.md).

**FORMATION is the mapping's other half, and it lives in the same place** (`WiseOwl.Cobol.Runtime.Control.ExternalizedNames`,
DOC-A.1-68): `Form` removes a name's leading and trailing SPACES, `Same` / `Comparer` ignore case.
Both sides of every lookup ask it — the bind-time AS screen (`ExternalizedName.Screen`, which warns COBOL2642
when it removes spaces and refuses an all-space literal with COBOL2643 where the clause refuses a zero-length
one), the CALL / CANCEL literal reader, the INVOKE method name, and at run time every CALL / CANCEL /
program-address target, the registered `CallName`, the EXTERNAL store's keys and pointer equality. No emitter
trims a name expression: the runtime forms it.

**Where the pair lives.** `BoundUnit.Name` / `BoundUnit.ExternalizedName` for programs and functions; `OoClassSymbol` / `OoInterfaceSymbol` / `OoMethodSymbol.ExternalizedName` for the OO trio; `DataItem.ExternalizedAs` and `FileModel.ExternalName` for §2023:8.3.2.2's site 2), the EXTERNAL clause — whose default is §2023:13.18.22.4 GR5's second sentence (the subject's own data-name or file-name) and is applied at the ONE cell-keying site, `LinkageBinder.CallMakeExternal`. Each defaults to the declared word, so a source unit with no AS phrase is bit-for-bit what it was. The run-unit registry carries both (`ProgramTable.Node.Name` for MODULE-NAME, `Node.CallName` for resolution) and `ProgramTable.Register` takes its `externalizedName` argument only when they differ, keeping every AS-less unit emitted registration line byte-identical.

**Why `ClrName` is deliberately NOT derived from the externalized name.** For a class the emitted C# type name is a wire contract with `PicInfo.Carrier`, which maps a declared object-class-name to a C# type with no access to the class table; deriving it from the AS literal would break that mapping. The method side has no such constraint, which is why the METHOD roster IS keyed on the externalized name — and that key also realizes §2023:11.7.3 SR9 (*"if method-name-1 **or literal-1** is the same as a method-name inherited or implemented"*) without a second lookup path.

**Rejected alternative: one field.** That is what the tree had, and it was wrong in both directions. `MakeUnit` overwrote `name` with the AS literal, so §2023:10.7.3 SR2 END PROGRAM match and the §2023:15.65.4 RV4 MODULE-NAME determination would both have broken the moment the phrase parsed — which it could not, because the phrase had no grammar surface at all (rejected at 2002+ with COBOL0901 because `AS` fell through the PROGRAM-ID attribute list as a user-defined word, and ACCEPTED at 85, the one edition whose PROGRAM-ID paragraph has no AS phrase).

### D8. The FUNCTION-POINTER carrier is the PROGRAM-POINTER carrier's TWIN and deliberately a SEPARATE type; the `TO {function|program}-prototype-name-1` restriction is ONE field and its same-signature rule ONE test.

**The carriers.** `WiseOwl.Cobol.Runtime.Control.FunctionPointer(string? Name)` is shape-for-shape `ProgramPointer`: a readonly record struct over the EXTERNALIZED function-name, which ISO §2023:8.4.3.12.4 GR2 makes the address of a COBOL function outright (*“For a COBOL function, the address is that of the function identified by the externalized function-name in its FUNCTION-ID paragraph”*), resolved through the ONE run-unit `ProgramTable` (`FunctionAddressOf`, the `EntryOf` twin, differing only in the `Node.IsFunction` discriminator §2023:8.4.6.3's first paragraph requires in both directions). The content of identifier-1 is a function-prototype-name (GR1: it *“shall reference a function prototype specified in the REPOSITORY paragraph”*), so the emitted site first turns it into the externalized name the REPOSITORY gives that prototype (`ExternalizedNames.OfFunctionPrototype`, over `PrototypeNames.RenamedFunctionPrototypes`); ADDRESS OF PROGRAM has no such step, because §2023:8.3.2.2 maps identifier-1 there as a program-name without an AS phrase. ⛔ **Two structs, not one.** §2023:8.4.3.10.4 gives each category its own predefined NULL and §2023:14.9.39.3 SR20/SR21 forbid mixing the two categories in one SET, so a shared struct would make a program-pointer and a function-pointer assignment-compatible in the GENERATED C# — the one place the binder's category screens cannot reach. Alignment / size / representation / allowable languages are published as `docs/CONFORMANCE.md` §7 row **DOC-A.1-210** (§2023:13.18.60.4 GR26 requires it); GR15's “effect of SET on the function” is row **DOC-A.1-174** and the determination is NONE.

**The restriction is one field.** `PicInfo.RestrictedPrototypeName` carries the `TO` operand for BOTH prototype carriers — §2023:13.18.60.4 GR25 (program) and GR26 (function) — because the two general rules are one rule twice and so are their consumers, §2023:14.9.39.3 SR20 and SR22: *“the {function|program}-prototypes associated with identifier-N and identifier-M shall have the same signature”*. The CATEGORY says which namespace resolves the name (§2023:8.4.6.6 vs §2023:8.4.6.8 — themselves the same sentence twice, and screened by one block in `DataBinder`); the RULE over it is `PrototypeSignatures.Same`, which compares the two `CalleeSignature`s position by position through `OoConformance.SignatureDifference`, the compiler's ONE pair-mode relation (`ActivationSignature.SignatureDifference` over the two items' descriptions), and — because a group's description IS its subordinate entries (§2023:13.7.3 SR2, §2023:8.13) — requires two groups to share the same §2023:8.5.3.1 elementary layout (`StrongTypeModel.SameElementaryLayout`, the structural half of type-declaration equivalence: each elementary item at the same relative position, of the same length, with the same eight clauses; names and intermediate grouping excluded). It is DISTINCT from `RestrictedTypeName` (§2023:13.18.60.4 GR23) because that one names a TYPE, not a prototype. §2023:13.18.60.3 **SR18 and SR19** — the TYPEDEF requirement — are likewise one screen; there is NO function twin of them (measured: §2023:13.18.60.3 stops at SR21 and carries no function-prototype-name sentence), so a level-1 `USAGE FUNCTION-POINTER TO fp` needs no TYPEDEF while `USAGE PROGRAM-POINTER TO pp` does.

**The CALL consumer of a restricted program-pointer.** §2023:14.9.4.3 SR14 is Format 2 only (`CALL identifier-1 AS program-prototype-name-1`): when identifier-1 is a restricted program-pointer, the signature of the prototype its TYPEDEF names shall equal the AS phrase's. `CallTargetResolver` asks it where it classifies identifier-1 as a program-pointer, through `PrototypeSignatures.Same` over `StatementBinder.ProgramSignatureOf` — the ONE name-to-signature reader the SET program-pointer pairs (SR22) and the address-identifier argument share — and refuses a mismatch as COBOL2936. A Format 1 `CALL pp USING …` has no program-prototype-name-1 for SR14 to compare, and §2023:14.9.4.4 GR7 takes the callee's characteristics only from a prototype the statement names, so no signature is imported from the pointer there (Annex D.9.3.2 is informative); the run unit's §2023:14.9.4.4 GR3d check still applies at activation.

**Optionality is measured, not assumed.** On the printed §2023:13.18.60.2 general format (folio 503) POINTER's and PROGRAM-POINTER's `TO` operands are BRACKETED and FUNCTION-POINTER's is NOT — so every function-pointer is restricted to a prototype, GR26's signature invariant always has one to name, and a bare `USAGE FUNCTION-POINTER.` is COBOL1958. The word `TO` itself is NOT underlined in any of the three, so it is an optional word (§2023:5.2.3): `USAGE FUNCTION-POINTER fp-proto` restricts exactly as `… TO fp-proto` does, and `DataBinder` reads the OPERAND's presence, never the TO token's.

**The consumer — a function-identifier through the pointer.** §2023:8.4.3.2.2 gives the function-identifier a third name form, function-pointer-name-1 (SR4: a function-pointer data item; SR2: FUNCTION may be omitted; SR5: the parentheses are required). It binds in `IntrinsicBinder` — the FUNCTION-keyword form in `BindIntrinsicCore` after the prototype arm, the keyword-omitted `fp (args)` form in `KeywordOmittedFunction` (a function-pointer is never a table, so the '(' takes nothing from the subscript path), both through ONE `FunctionPointerNamed` test; a data item after FUNCTION that is none is COBOL9510 — and lowers in `UdfBinder.UdfActivate`, the SAME prototype activation a function-prototype reference takes: §2023:8.4.3.2.4 GR1/GR4 take the result description and the activated element's characteristics from the prototype the pointer's TO phrase names, so the arguments, the §2023:14.8.2 conformance and the result temporary are the prototype path's own. The ONE difference is the target: the hoisted `BoundCallProgram` carries the pointer operand (`IsFunction` + `IsPointerTarget`) and the emitter's ONE invocation renderer (`CallSiteEmitter.Invocation`, shared by the statement and per-evaluation sites) activates `ProgramTable.CallFunctionPointer` — the function the pointer HOLDS at run time (GR6c), resolved through the same `CallProgram` lookup with GR6b's EC-FUNCTION-NOT-FOUND, and a NULL pointer raising **EC-FUNCTION-PTR-NULL** (Fatal), queried precisely for that node in `EcBinder`. `FUNCTION fp` without parentheses is COBOL2234 (SR5).

**The sender.** SET Format 8's own printed figure (folio 730) is `SET { identifier-12 } … TO identifier-13` with no choice indicators — identical to Format 9 — so the PLAIN form needs no grammar rule: `SET fp1 TO fp2` and `SET fp TO NULL` parse as `setToStatement`, the one rule every `SET … TO` shape shares, and `SetBinder` re-routes on the receiver's resolved category exactly as Format 9 does. What needs a rule is §2023:8.4.3.12's **function-address-identifier**, `ADDRESS OF FUNCTION { function-prototype-name-1 | identifier-1 }` (`setFunctionAddressStatement`; `OF` is unstressed on the printed folio 141, so it is an optional word, and there is no literal-1 arm — §2023:8.4.3.13's PROGRAM twin has one and this does not). Without it a function-pointer could never hold a non-NULL value.

**And the PROGRAM twin, which was missing for longer**. §2023:8.4.3.13's
**program-address-identifier** — `ADDRESS OF PROGRAM { identifier-1 | literal-1 | program-prototype-name-1 }`,
RENDERED from the printed figure (PDF p172 / folio 142: ADDRESS and PROGRAM underlined, `OF` not, so it is an
optional word on the same evidence its FUNCTION and data twins take theirs from) — is the ONLY syntax ISO gives
for putting a program's address into a program-pointer, and it was in the grammar at NO edition. The only route
in was `SET pp TO ENTRY {literal | identifier}`, the Micro Focus / IBM spelling whose words occur nowhere in
ISO/IEC 1989:2023 — which two comments in the tree nevertheless described AS §2023:14.9.39 Format 9 with the
§2023:8.4.3.13 sender. Both spellings now exist, `programAddressIdentifier` is its own grammar rule because
§2023:8.4.3.13 is an IDENTIFIER format rather than a statement phrase, and both bind through ONE body: the
§2023:14.9.39.3 SR21 receiver screen is shared (`BindProgramAddressTargets`) and both reach the same bound node, so
the vendor surface cannot drift away from the standard one. The three braced arms carry §2023:8.4.3.13.3 SR1 / SR2 /
SR3 on COBOL2157, the prototype arm resolves through the EXTERNALIZED program-name §2023:8.4.3.13.4 GR2 names, and
GR3's restricted-pointer characteristic meets a restricted receiver through the SAME `PrototypeSignatures.Same`
test SR22 and SR20 already share. The vendor ENTRY spelling is an UNRESTRICTED sender (it names a program by value), so a
restricted receiver is refused it by the same `RestrictedReceiverNeedsPrototype` helper the literal-1 / identifier-1 arms
use — §2023:13.18.60.4 GR25 binds the item whatever loads it (kb/Work PB935). Edition row: `set-program-pointer-2002`, beside `set-function-pointer-2014`.

**Two determinations on §2023:14.9.39.4 GR14's run-time screen.**
1. GR14 says the address shall be *“the address of a function defined with the same signature as the function referenced in the definition of identifier-13”*, which cannot be read literally when identifier-13 is a function-address-identifier of the `identifier-1` form (§2023:8.4.3.12.4 GR1a — that form names no prototype at all. The screen is therefore implemented against the RECEIVING item's declared function-prototype, which is §2023:13.18.60.4 GR26's own standing invariant and is what GR14 enforces statement by statement; wherever the sender DOES carry a prototype, SR20 has already made the two identical at bind, so no conforming program can observe the difference.
2. The run-time compare is the one SR20 asks at compile time: a registered function carries the identity of its signature (`ProgramNode`, written by `ModuleRegistrarEmitter`), the same key an argument's description carries of its prototype, and the two are equal or the signatures differ. When the receiver's prototype has no signature the screen asks for none: an ADDRESS OF FUNCTION that was located is a function. GR4's not-found screen still runs, because locating a function needs no signature.

**GR14 screens every SET whose sender is a function address, not only ADDRESS OF FUNCTION.** SR20 compares the prototypes of two definitions; the CONTENT of a function-pointer is 8 positions of storage (DOC-A.1-210) that a program can write through a based item, a redefinition or a group, so it can be the address of no function or of one of another signature. `ProgramTable.FunctionSignatureMatches` is asked by the SET statement (`PtrEmitter.ScreenedStores`, both senders), by INITIALIZE's implicit SET (§2023:14.9.20.4 GR4, `PtrEmitter.EmitFunctionPointerCopy`) and by the SET that fills a parameter's record from a BY CONTENT or BY VALUE argument (§2023:14.2.3 GR9 and GR10, `ProgramAddresses.SentFunctionPointer`). The activating element performs that SET before the activation, except for `ADDRESS OF FUNCTION identifier-1`: its function can have another signature than the formal's prototype, and §2023:14.9.4.4 GR3d compares the two before any record is filled. That address crosses with the statement's checking state (`CobolArg.LocatedFunctionChecking`) and its description, `ActivationConformance.Admit` compares it as it compares every described argument, and the formal's registered `FunctionLanding` performs the SET. An INVOKE asks the same signature as the match of §2023:9.3.6 (`ActivationMatch.RequireFunction`), so a function of another signature locates no method. The compiler's own copy of a pointer it reads twice (`SendingValueTemp`) is no SET and is not screened. A SET of a program-pointer has no such rule: §2023:14.9.39.4 GR16 stores the address and names no condition, whether or not the pointer is restricted (§2023:13.18.60.4 GR25); a CALL through an invalid program address is where §2023:14.9.4.4 speaks of it.

**The two EC raises ride opposite rules and are written that way.** §2023:8.4.3.12.4 GR4 (not locatable) DEFINES the value as NULL, so the store happens and only the EC raise is checking-gated (§2023:14.6.13.1.4). §2023:14.9.39.4 GR14 NAMES its outcome — *“no data items are changed, and the execution of the SET statement is terminated”* — so the store-skip is unconditional and only the raise is gated.

### D9. The conformance rules of §2023:14.8.2, 14.8.3 and 9.3.8.2.3 are checked at compile time unless `--conformance-checking off` selects otherwise.

§2023:4.2.2: "This warning mechanism shall provide a suboption for selection or suppression of checking for violations of the set of conformance rules specified in 14.8.2, Parameters and 14.8.3, Returning items, and in 9.3.8.2.3, Conformance between interfaces." The suboption is the compile option `--conformance-checking on|off` (`CompilerDriver.Options.ConformanceChecking`, carried to the binder as `EditionContext.ConformanceChecking`; default on), a sibling of `--suppress` and never a name of it: `--suppress` mutes a warning, and every one of these checks is an ERROR, which no suppression mutes. **The set is the rules those three clauses state**, asked at exactly these places: `ParameterConformance.CheckArgument` (§2023:14.8.2.3.2 / 14.8.2.2 / 14.8.2.3.3 — the BY REFERENCE relation, the BY CONTENT / BY VALUE relation and the address-identifier's class-pointer law), `ContentConformanceReason` (the one entry INVOKE's literal and identifier arms ask as well), `GateFigurativeEdition` (rule 2 d)'s MOVE rows), `ReturningConformanceReason` and the returning-item presence rule of §2023:14.8.3.1 (CALL, INVOKE), the count rule of §2023:14.8.2.1 (`CountViolated`, CALL / INVOKE / function-identifier), INVOKE's by-reference conformance (`InvocationArgumentVerdicts.ByReferenceArgumentVerdict`'s `Refusal`), the function-identifier's `CheckArgument`, and the override pair rules of §2023:9.3.8.2.3 (`OoConformance.ValidateOverrideSignatures`). **Off asks none of them.** The activation is bound as it is for any callee, the arguments cross by the representation conversion of the activation boundary, and the standard defines no result for the nonconforming activation (a violation is EC-PROGRAM-ARG-MISMATCH only where the run-time lane performs the check). **What stays asked whatever the suboption says**, because it is no conformance RULE: the syntax rules of the statement (BY VALUE / BY REFERENCE phrase agreement, OMITTED needing OPTIONAL, bit alignment, the storage-section screens), the activation boundary's limits (the carrier residue, which has no emission), an argument beyond the last formal parameter (it has no formal to cross into), a RETURNING item the callee does not declare (nothing to deliver from), an IMPLEMENTS pair (`OoConformance.ValidateImplements`, §2023:9.3.11: the emitted class realizes the prototype's signature as a .NET interface member, so a pair that differs has no program to compile), and the selection of an inherited prototype (`ValidateInterfaceInheritance`, §2023:11.6.3, which CHOOSES among prototypes by conformance). Nor does the suboption reach a run-time rule: a typed INVOKE still asks §2023:9.3.6's match, which locates the method (§2023:14.9.23.4 GR7b), so an invocation that does not match raises EC-OO-METHOD with the checking off as with it on, as the universal lane's does. That covers rule 1's count and RETURNING presence, rule 3 BY REFERENCE, rules 4 and 5 BY CONTENT and BY VALUE, and rules 6 and 7 for the returning item (`InvocationArgumentVerdicts.ArgumentVerdict.NoMatch`, `BoundInvoke.InvocationNoMatch`, COBOL9508). An activation the suboption let through crosses by the MOVE: docs/conformance D-NONCONFORMING-ACTIVATION. The skeleton of a parameterized class does not publish the option (`CompileState`): it decides which violations are reported, not what a conforming source means. Witnesses: `ConformanceCheckingSuboptionTests` (each arm refused on, compiled off), the suite's `pb6127_conformance_checking_off_compiles` and `pb6127_conformance_checking_on_refuses`.

## C# mapping

> Dual-backend rule (SSOT §18 #23): ALL semantics in this section live in backend-neutral bound nodes behind `CodeGenBackend` (three back ends, each its own assembly (DESIGN-backend-abstraction §3)); what follows is the RoslynBackend's C# rendering. Bound nodes carry structured forms (pass mode, carrier construction mode, caller PicMeta) — never pre-rendered C#-specific fragments; the CIL back ends print the same emit tree, lowered once from the same bound nodes, as IL.

PASSING MODES — caller side:
  BY REFERENCE: CALL "INC" USING CTR.  (01 CTR PIC 9(4))  ->  _INC.Run(ManagedRef<long>.OverField(()=>CTR, v=>CTR=v));   // callee mutation visible
  BY CONTENT:   CALL "P" USING BY CONTENT CTR.            ->  _P.Run(ManagedRef<long>.Cell(CTR));                       // copy; not visible
  BY VALUE:     CALL "P" USING BY VALUE N. (2002)         ->  new CobolArg(CobolPassMode.Value, ManagedPointer<long>.Cell(N), <N's NumProfile>);   // §2023:14.9.4.4 GR8: a lone N is identifier-4, so it crosses on ITS OWN carrier and its own description
  BY VALUE expr: CALL "P" USING BY VALUE N * 2 - 3.       ->  new CobolArg(CobolPassMode.Value, ManagedPointer<Int128>.Cell((Int128)(…)), <signed DISPLAY 38-digit profile at scale>);   // arithmetic-expression-1 — the exact lane's own carrier; a FLOAT-lane expression takes ManagedPointer<double> instead
                                                              // both are "a value copy allocated at call initiation and conformed to the formal" (§2023:14.2.3 GR10) — the conformance runs in the CALLEE, at the formal's scale
  subscripted:  CALL "P" USING TBL(I).   -> int _i=(int)I-1; _P.Run(ManagedRef<long>.OverField(()=>TBL[_i], v=>TBL[_i]=v));  // index captured once (GR3a)
  literal/expr: CALL "P" USING 5.        -> _P.Run(ManagedRef<long>.Cell(5L));                                          // inherently BY CONTENT
  OMITTED:      CALL "P" USING OMITTED.   -> _P.Run(ManagedRef<long>.Null);
CALLEE side — LINKAGE + PROCEDURE DIVISION USING:
  LINKAGE SECTION. 01 LK-CTR PIC 9(4).   PROCEDURE DIVISION USING LK-CTR RETURNING LK-R.
  ->  private ManagedRef<long> LK_CTR;
      public long Run(ManagedRef<long> p0){ LK_CTR = p0; /*proc body*/ return _ret; }   // refs to LK-CTR read/write LK_CTR.Value
  ADD 1 TO LK-CTR.  ->  LK_CTR.Value = FixedPointStore.Store(LK_CTR.Value + 1L, 0, _P_LK_CTR);   // the one unavoidable indirection
  header BY VALUE (ISO §2023:14.2.2 using-phrase; 2002): PROCEDURE DIVISION USING BY VALUE LK-V.
  ->  __lnk{Uid} = CobolArgAdapt.NumValue(__args, 0, _P_LK_V, scale);   // a DETACHED cell conformed to the formal — the §2023:14.2.3
      // GR10 "COMPUTE without ROUNDED" value copy; stores hit only the cell (NO copy-out — never the caller). Modes thread
      // per §2023:14.2.3 GR4 (transitive; BY REFERENCE assumed first); LinkageFormal.ByValue carries the resolution. §2023:14.2.2 SR2
      // restricts BY VALUE formals to class numeric/message-tag/object/pointer (COBOL1553); the carried leg is fixed-point
      // numeric AND the managed classes — GR10 names both fillings, "a COMPUTE statement without the ROUNDED phrase"
      // for a numeric formal and "a SET statement" for one of class object or pointer (CobolArgAdapt.SlotValue).
      // Every SR2 class is carried (floating-point, a METHOD's BY VALUE formal: both are detached copies the callee never writes back). A UDF activation's arguments take BY VALUE
      // whenever the formal says so (§2023:8.4.3.2.4 GR5c; argument class per §2023:8.4.3.2.3 SR10 = COBOL1554) — ONE ABI, both paths.
UNIFORM ABI (dynamic / cross-assembly):
  CALL identifier WS-PGM USING A.  ->
      var _p = Registry.Resolve(WS_PGM);
      if (_p is null) { /* ON EXCEPTION s1 | throw EC-PROGRAM-NOT-FOUND */ }
      else { int _rc = _p.Call(new CobolArgs{ Args=[ new CobolArg(PassMode.Reference, PicMeta.A, ManagedRef<...>.OverField(...)) ] }); /* RETURNING; NOT ON EXCEPTION s2 */ }
POINTERS (2002):
  01 P USAGE POINTER. 01 B PIC X(5) BASED.
  SET P TO ADDRESS OF X.       -> P = ManagedRef<string>.OverField(()=>X, v=>X=v);
  SET ADDRESS OF B TO P.       -> _B_ref = P;                          // B has no own storage; refs to B go via _B_ref.Value
  ALLOCATE B.                  -> _B_ref = ManagedRef<string>.Cell(new string(' ',5));
  ALLOCATE 5 CHARACTERS RETURNING P. -> P = ManagedRef<string>.Cell(new string(' ',5));
  FREE P.                      -> P = ManagedRef<string>.Null;         // GC reclaims
  IF P = NULL                  -> if (P.IsNull)
RETURNING / GOBACK (the result is the PROCEDURE DIVISION header RETURNING item, §2023:14.9.18.4 GR2 — in ISO it is NOT a GOBACK operand):
  PROCEDURE DIVISION … RETURNING LK-R.  GOBACK.  ->  return _ret;         // _ret tracks the header RETURNING item; called program → result to the activator, main → run unit ends
  GOBACK RETURNING WS-R.  (accepted vendor extension, gated 2002+)  ->  _ret = WS_R; return _ret;   // moves the operand into the header RETURNING item first
  GOBACK RETURNING WS-R.  (no header RETURNING item)  ->  SetExitStatus(WS_R) in a main program, nothing in a called one   // the extension's exit-status use: the binder folds the operand into the GOBACK status
EXTERNAL / GLOBAL:
  01 SHARED PIC 9(4) EXTERNAL.  ->  the record's storage is `RunUnit.Current.External.Cell("SHARED", …)`   // one copy per run unit
  01 G PIC 9 GLOBAL. (outer)    ->  field on the OUTER class; the contained programs' classes read it via their reference to the container's instance
NESTED:
  PROGRAM-ID Inner inside Outer ->  internal sealed class Inner : ICobolProgram { ... }, beside Outer  ; CALL "Inner" -> typed fast path to that class

## Hard problems

### BY REFERENCE with category mismatch (arg PIC X(4) seen as formal PIC 9(4)) — same storage reinterpreted, but ManagedRef<string> cannot alias a ManagedRef<long>.

Confine to the sanctioned transient-byte boundary: materialize the arg's value into a scratch byte image, hand the callee a ManagedRef<long> whose get/set decode/encode that buffer, write bytes back through the caller field's codec on return. Same-category (the common case) is always fully typed and never touches this path.

### BY REFERENCE of a group item — `record struct` is a value type; a closure `()=>G` copies on read, so naive aliasing loses callee mutations.

The group carrier round-trips the WHOLE struct per access: get reads a copy, set writes the entire struct back to the caller field, so subordinate-item mutations propagate as a unit at each store. A group passed BY REFERENCE is held in a `StorageCell` instead and crosses with its AREA as well (see **Area formals** below); the per-access carrier is then a window over the cell.

**ODO full-allocation rule (§2023:14.2.3 GR8):** an occurs-depending group crosses the CALL boundary at its FULL maximum allocation, never the §2023:13.18.38.4 GR8 current-extent window — §2023:14.2.3 GR8 says BY REFERENCE "operates as if the formal parameter occupies the same storage area as the argument", and the *storage* is the maximum allocation (the ODO window is a *sending-operand* rule for MOVE/compare/INSPECT, not a storage-aliasing rule). BY CONTENT groups follow the same full-allocation rule (GR9 — the copy is of the record). Mechanically: `Lowering/Verbs/BoundaryImages.BoundaryImage/BoundaryStore` are the ONE boundary read/write pair (the BY REFERENCE carrier, the BY CONTENT snapshot, the callee copy-in/copy-out, RETURNING) and bypass `OdoGroupPlace.SendingImage()`/`ReceiveInto` for the full `AsImage()`/`FromImage` forms.

**THE VARIABLE-LENGTH CROSSING — a THIRD carrier form (§2023:8.5.1.12).** §2023:14.9.4.3 SR12's flat
prohibition is FORMAT 1's; a Format-2 CALL, a CALL RETURNING and an INVOKE are governed by SR25 → §2023:14.8.2.2 and
§2023:14.8.3.2, which **admit** a variable-length group "subject to compatibility as described in 8.5.1.12". So the
boundary carries three forms, not two:

| the argument's storage | carrier | read / write |
|---|---|---|
| a native fixed-point leaf | `ManagedPointer<T>` over the field's own carrier type | `PlaceTree.Read`/`Write` |
| a native FLOATING-POINT leaf | `ManagedPointer<double>` / `<float>` — the field's own carrier | `PlaceTree.Read`/`Write` |
| any fixed-window character storage, a group included | `ManagedPointer<string>` — the record image | `BoundaryImages.BoundaryImage`/`BoundaryStore` |
| a VARIABLE-LENGTH group | `ManagedPointer<CobolVarGroup>` | `PlaceTree.VarGroupImage`/`WriteVarGroupImage` |
| a MANAGED SLOT — class pointer (data / program / function) or class object-reference | `ManagedPointer<ManagedPointer\|ProgramPointer\|FunctionPointer\|«class»?>` — the item's own `PicInfo.Carrier` | `PlaceTree.Read`/`Write` |
| a boolean-expression-1 VALUE (§2023:14.9.4.2 Format 2 BY CONTENT) | `ManagedPointer<string>` — the bit-string value, of the length §2023:8.8.2 gives the expression, a literal's positions counted (COMPUTE's §2023:14.9.8.4 GR3 states the same length, D-COMPUTE-BOOLEAN-LENGTH) | `BooleanRenderer.Node` (no place; `BoundCallArg.ContentBool`) |
| an ADDRESS-IDENTIFIER argument (§2023:8.4.3.1.2 Format 9; §2023:14.9.4.3 SR3/SR4), in EVERY mode | `ManagedPointer<ManagedPointer>` (data arm, §2023:8.4.3.11) / `ManagedPointer<ProgramPointer>` (program arm, §2023:8.4.3.13) / `ManagedPointer<FunctionPointer>` (function arm, §2023:8.4.3.12) — a detached CELL holding the pointer value, never an accessor | `PtrEmitter.AddressOf` / `ProgramAddresses.EntryOfArgument` / `ProgramAddresses.FunctionAddressOfArgument` (no place; `BoundCallArg.Address`) |

**THE ADDRESS-IDENTIFIER ARGUMENT.** §2023:14.9.4.3 SR3 admits "an address-identifier" as identifier-2
beside a data item, and SR4 makes it a SENDING operand even BY REFERENCE ("… or if identifier-2 is an
address-identifier, identifier-2 is a sending operand"), so it crosses as a detached value in all three modes —
Annex D.6.5.6.4: "it will never be updated even when passed by reference. It behaves like being passed by
content." The grammar spells the identifier through ONE `addressIdentifier` rule (`dataAddressIdentifier` |
`programAddressIdentifier` | `functionAddressIdentifier`, the third by D-FUNCTION-ADDRESS-POSITION) shared with the SET senders, so the data pass forces the named record onto cell
storage by walking those nodes, and each arm binds through the ONE operand binder its SET twin uses
(`AddressIdentifierBinder.BindDataAddress`, `AddressIdentifierBinder.BindProgramAddress`, `AddressIdentifierBinder.BindFunctionAddress`). At a Format-2 boundary the pairing is
§2023:14.8.2.3.2's class-pointer paragraph for BY REFERENCE (same category; restricted ⇔ restricted to the same type) and the SET
of §2023:14.8.2.3.3 GR2 for BY CONTENT / BY VALUE, where §2023:14.9.39.3 SR22 constrains only a restricted program-pointer RECEIVER (an
unrestricted formal takes a restricted program address) — `PtrBinder.AddressConformanceReason`, the ONE verdict the INVOKE argument reads too,
which asks `PrototypeSignatures.ProgramPointerStore` (the program-pointer relation every SET route asks) in the regime the passing mode
selects. A program arm that cannot be located is §2023:8.4.3.13.4 GR4's NULL, raised as
EC-PROGRAM-NOT-FOUND while the argument array is built when the CALL's checking enables it (§2023:14.9.4.4 GR3a — "no
program is called"), so the CALL's own GR3h arms take it; a function arm is §2023:8.4.3.12.4 GR4's EC-FUNCTION-NOT-FOUND the same way.
A function arm of function-prototype-name-1 is restricted to that prototype (§2023:8.4.3.12.4 GR3) and pairs with a formal of the same signature;
one of identifier-1 is restricted to none, so it is refused BY REFERENCE, and BY CONTENT or BY VALUE the SET into the formal screens the signature at run time
(§2023:14.9.39.4 GR14). ⚠ DETERMINATION: §2023:14.9.4.3 SR10's Format-1 ban on a
BY REFERENCE item "of class … pointer" does not reach an address-identifier — SR3–SR5 and Annex D.6.5.6.4 admit it
in the non-prototype format with every mechanism, and there is no program storage for SR10 to protect.

**THE SAME IDENTIFIER AS AN ORDINARY OPERAND — the INVOKE argument and the relation operand.**
§2023:14.9.23.3 SR9 names the address-identifier for INVOKE's identifier-3 exactly as §2023:14.9.4.3 SR3 does for CALL, and
SR19 makes it a sending operand; §2023:8.8.4.2.2 Format 3's identifier-3 / identifier-4 admit it as "a unique data item
of class pointer" (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1). Both surfaces spell the ONE `addressIdentifier` rule
(`invokeArgument` in every phrase, the §2023:8.4.3.4 inline `argument`, and `comparisonOperand`), so the storage forcing
and the 2002 introduction gate reach them with no change of their own, and both bind through the ONE
`AddressIdentifierBinder.BindAddressIdentifier` into a `BoundAddressOperand` — a `BoundOperand` of its own, because the item it
denotes has no storage and therefore no `Place`. The ONE category / class classifiers
(`OperandClass.OperandCategory`, `OperandClass.ClassOf`) answer data-pointer / program-pointer / function-pointer
and class pointer for it, so the §2023:8.8.4.2.3 SR5 band screens it like any pointer operand, and
`ConditionRenderer`'s pointer arms read it through the ONE value renderer (`PtrEmitter.AddressOperand`). An
INVOKE argument crosses the pointer carrier verbatim and never writes back. A program arm that cannot be located as
an ORDINARY operand raises EC-PROGRAM-NOT-FOUND the way every in-statement fatal condition is raised
(`ProgramAddresses.EntryOfOperand`; a function arm EC-FUNCTION-NOT-FOUND, `ProgramAddresses.FunctionAddressOfOperand`), because §2023:14.9.4.4 GR3a's pre-transfer delivery is the CALL statement's alone.

**THE MANAGED SLOT — THE FOURTH FORM, AND ONE CLASSIFICATION FOR BOTH SIDES.** A class-pointer
or class-object-reference item's value IS a managed reference, not a byte image (the same fact
`SlotWindow.CarriedBySlot` states for storage). Its carrier is therefore its own `PicInfo.Carrier`,
exactly as a numeric leaf's is, and §2023:14.8.2.3.2 removes any need to convert at the boundary: *“If either the
argument or the formal parameter is of class pointer, the corresponding formal parameter or argument shall be of
class pointer and the corresponding items shall be of the same category”*, and its object-reference rules 1–3
force the same universal/interface-name/object-class-name on both ends. For a BY REFERENCE argument `CobolArgAdapt.Slot<T>` therefore
aliases a same-`T` carrier and fails the activation with EC-PROGRAM-ARG-MISMATCH for anything else (see "A supplied argument the formal cannot read" below), and `SlotValue<T>` is
§2023:14.2.3 GR10's detached record — which GR10 fills with *“a SET statement”* for this class, i.e. the reference
copy itself.

**BY CONTENT and BY VALUE the two object references may have different descriptions.** §2023:14.8.2.3.3 p2 (§2014:14.8.1.2.2 p2,
§2002:14.7.1.2.2 p2) conforms them *“as if a SET statement were performed in the activating runtime element with the argument as the
sending operand”*, so a subclass, an implementing class or interface, or any object reference (for a universal formal) is a legal
sender. `Slot<T>` and `SlotValue<T>` then fill a record of the FORMAL's type through `ReferenceArgumentAdapter.SetReference<T>`, which decides
from the two descriptions (`ManagedPointer.ObjectReferenceType`) and never from the object, as `StoreReturn<T>` does for the
returning item. Cases: `conformance-suite/cases/14.8.2.3.3-Elementary-items-passed-by-content-or/pb7940_object_reference_content_and_value`
and the refusals beside it.

**⛔ THE CLASSIFICATION ASKS THE PLACE'S CODING, NOT ITS SHAPE.** A cell-backed area (BASED,
EXTERNAL, or one whose ADDRESS OF is taken) renders every member as a `RedefViewPlace`, and a managed member's
view carries the `SlotWindow` coding. That view IS the item's storage, not a redefinition of it.
`ActivationCrossing.Of(Place)` therefore crosses `RedefViewPlace { Coding: SlotWindow }` as the managed item it
views, as it crosses a `VarGroupWindow` view as its variable-length group. Any other redefinition or
reference-modification over a pointer stays excluded, because §2023:13.18.44.3 SR12/SR14 and §2023:8.4.3.3.3 SR1 bar both
on conforming source. `PlaceTree.Read`/`Write` build a slot window's read and store
(`CobolPtr.SlotRead`/`SlotWrite`), so the Managed arm's snapshot and accessor carriers need no second form.
Excluding every view sent `SET WP TO ADDRESS OF WP` followed by `CALL … BY CONTENT WP` to the character arm,
where the compiler threw. Golden: `conformance-suite/cases/_unassigned/pb1632_pointer_arg_cell_backed` (a self-addressed
pointer, a BASED pointer and a cell-backed program-pointer, BY CONTENT and BY REFERENCE).

**⛔ THE PREDEFINED NULL AS AN ARGUMENT IS AN IDENTIFIER OF THE FORMAL'S CLASS, NOT A FILL.**
§2023:8.4.3.1.2 lists NULL as identifier Format 8 (predefined-address) and Format 6 (predefined-object), and §2023:8.4.3.10.3
SR1 a) admits it *“as an argument in a program-prototype format CALL statement, a function-prototype format
function activation, or a method invocation”*, its category decided by *“the associated data item's class”* — the
formal's. So it crosses in its written mode (BY CONTENT, or BY VALUE: §2023:14.9.4.3 SR22 admits identifier-4 of class
pointer or object, and SR23's numeric-literal rule is not about it) as ONE storage-free carrier,
`PredefinedNullArgument.Instance`, and the formal's `Slot<T>` / `SlotValue<T>` supplies a fresh cell holding the null
of its own carrier (`ReferenceArgumentAdapter.PredefinedNull<T>`: `ManagedPointer.Null`, a default `ProgramPointer` /
`FunctionPointer`, a null reference — §2023:8.4.3.10.4 GR1–GR3, §2023:8.4.3.7.4 GR1). The carrier is the same whether or not
the activating element knows the formal, which it does not under §2023:12.3.8.4 GR10c; every non-slot adapter refuses it
as EC-PROGRAM-ARG-MISMATCH. At bind, `ParameterConformance.ContentConformanceReason` gives NULL the §2023:14.8.2.3.3 verdict
of an identifier of class pointer — the SET paragraph for a pointer / object-reference formal, and a refusal for every
other formal, whose MOVE or COMPUTE admits no pointer or object operand (§2023:14.9.25.3 SR1). The INVOKE lane is typed, so
it renders the formal's own `PicInfo.InitialState` (`BoundInvokeArg.PredefinedNull`). The CALL and
function lanes do not cross NULL as a one-character LOW-VALUE fill, which a pointer formal would refuse at run time and a PIC X
formal accept.

**⛔ A POINTER BY CONTENT INTO A NON-POINTER FORMAL IS ITS STORAGE IMAGE ** §2023:14.8.2.3.2 is
the BY REFERENCE rule; BY CONTENT, §2023:14.8.2.3.3 rule 1 asks only that *“the formal parameter shall be of the same
length as the corresponding argument”* when the program is called with no program-specifier and no NESTED phrase,
and §2023:14.2.3 GR9 moves the argument *“to this allocated record without conversion”*. So a `USAGE POINTER` (or
PROGRAM-POINTER / FUNCTION-POINTER) argument BY CONTENT into a `PIC X(8)` or 8-byte binary formal is conforming,
and the formal holds the pointer's 8 storage positions. `ReferenceArgumentAdapter.WithPointerContent` — asked first by
`Text` (non-group formal) and `Num` — replaces a class-pointer carrier of a BY CONTENT argument with a DETACHED
string cell holding `PointerImage.OfCarrier(…)` (DOC-A.1-216), after which the ordinary storage-image arms adopt
it. BY REFERENCE and BY VALUE (GR10 fills the formal's own description by COMPUTE/SET) stay EC-PROGRAM-ARG-MISMATCH,
a group formal stays refused (§2023:14.8.2.2 SR2's MOVE), and a rule-2 activation is refused at BIND —
`ActivationClauses.MoveViolation` asks §2023:14.9.25.3 SR1 of the sender before Table 16, because rule 2d is *“the
same as for a MOVE statement”* (asked through `ParameterConformance.ContentConformanceReason`).

⛔ **The ACTIVATING and the ACTIVATED sides now read ONE classification**, `CallCrossing` +
`ActivationCrossing.Of` in the binding model (one function over an item and the storage it crosses
from, for a CALL or INVOKE argument place, a carrier-resident formal's own storage and a host entry's detached image
storage, `CrossingStorage.HostImage`; it replaced three classifiers over three inputs, the CALL's, the formal's and the
host entry's). They were two formulations of one rule — a caller
chain of three place predicates and a callee `bool isNum` — and the callee's had only two arms, so a
`USAGE POINTER` formal was declared `ManagedPointer<string>` over a space image and its first reference was a
Roslyn CS1503 on conforming source. §2023:14.9.4.3 SR10 bars a FORMAT 1 CALL from passing such an item BY REFERENCE,
so the callee arm is reachable only through a Format-2 activation (`AS NESTED`, a prototype) or a separately
compiled activator — which is why the hole survived the whole pointer increment. The invariant over every
`PicCategory` makes the next class automatic: **a formal crosses as a
character image only when its own storage IS a C# string.**

**THE FLOAT LANE.** `CobolArg`'s numeric meta was then a `(Digits, Scale)` pair describing a FIXED-POINT picture, and the
four integer carriers of kb/Work R12 were the whole numeric vocabulary — a float leaf was routed onto the
character image and a computed float BY VALUE argument was narrowed to `(Int128)` **at the caller**. Both lose
the fraction: §2023:14.2.3 GR10 makes a BY VALUE crossing "a COMPUTE statement without the ROUNDED phrase" *into the
formal's description*, so the quantization belongs at the RECEIVER, at the formal's own scale — a caller-side
cast performs it at scale 0 (`01 F FLOAT-LONG VALUE 1.5` reached a `PIC S9(3)V99` formal as `001.00`). The
carrier is therefore the lane's own: `NumericCell.ReadReal`/`WriteReal` are the callee half, and
`Num`/`NumValue` quantize through `CobolFloat.ToScaledUnchecked(v, formalScale, Truncation)` — the un-ROUNDED
COMPUTE, once, where the scale is known. A float reaching a CHARACTER formal through GR9's first branch (no
program-specifier, no NESTED phrase — §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1 ask only for the same length there) sees
its STORAGE — its IEEE interchange bytes, through the carried description (below); through
rule 2's branch §2023:14.8.2.3.3's MOVE rules give a float sender no alphanumeric receiver, so that
branch excludes the pairing.

**WHICH SIDE PERFORMS THE LANDING — THE ACTIVATING ONE, WHENEVER IT CAN.** §2023:14.2.3 GR9's
second branch and GR10 both say the linkage record is *"allocated by the activating runtime element during the
process of initiating the activation"*, and both make the argument the sending operand of *"a COMPUTE statement
without the ROUNDED phrase"* into it. Every consequence of that COMPUTE is therefore the **activating** element's:

- its `>>TURN EC-SIZE CHECKING` state decides between §2023:14.7.5's no-phrase rule 4 (EC-SIZE-TRUNCATION is set to
  exist) and DOC-A.1-70's low-order digits — enablement is a property of a compilation group (§2023:14.6.13.1.1),
  never something the callee can be asked about;
- its USE declaratives are what §2023:14.6.13.1.3 selects over; and
- §2023:14.9.4.4 GR3g transfers control to the called program only *"if a fatal exception condition has not been
  raised"*, which a landing performed **after** the transfer cannot honour.

So `CallArgumentRenderer.Arg` wraps every BY CONTENT / BY VALUE argument whose corresponding formal is a numeric
item (fixed-point or floating-point — `PicInfo.IsClassNumeric`) in `CobolArgAdapt.LandForFormal<T>` — one wrapper around every carrier shape, `T` being the
formal's `PicInfo.Carrier` (**not** `DataItem.Carrier`, which answers `"string"` for an image-stored formal
and cannot satisfy the landing's `struct, INumberBase<T>` constraint). The landed `CobolArg` carries the
**formal's** whole description (`Num = formal`), because GR9's last sentence makes the allocated record *the*
argument from that point on — which is exactly what makes the callee-side landing the identity, and what makes an
image-carried formal see the record's own sign.

**THE ARGUMENT EXPRESSION IS EVALUATED FOR THE FORMAL'S DESCRIPTION.** The same COMPUTE has a
*sending operand* — the argument — and a *resultant* — the record of the formal's description — so an arithmetic-expression
argument is rendered as the final transfer into that resultant, not receiver-less. The CALL and
function lane and the INVOKE lane take the expression's `ReceiverContext` from `ParameterRecord.ComputeResultant` (`ReceiverContext.Of(formal
PICTURE, …, Truncation, …)`) — the one derivation the arithmetic statements use for their resultants — and render with
`outermost: true`: a quotient lands at the formal's fraction digits (`CALL … AS NESTED USING BY VALUE 1 / 3` into a
`PIC S9(5)V9(20)` formal is 0.33333333333333333333, not the receiver-less 6-digit working scale's 0.333333), a nested
product past the `Int128` carrier is rounded once at the formal's scale, and an expression into a
floating-point formal evaluates in binary64 as any COMPUTE into one does (D16). Where `BoundCallArg.Formal` is null
the value is evaluated for a numeric formal of any description (`ReceiverContext.Unseen`: every digit kept) and **crosses exactly, not
cut at a scale the activating element chose:** `CobolArgAdapt.ComputedValue` carries it as a `CobolExact` (`CobolArg.ComputeSent`)
beside a cell that shows its digits to a formal that is not numeric, and an item whose COMPUTE converts it (STANDARD-DECIMAL) sends the
converted value beside its own, so only the formal cuts it. The formal also chooses how the COMPUTE is formed, so an expression that depends on it crosses in
each form and the landing takes the formal's (`NumericLanding.SentTo`): in binary64 for a floating-point formal (`CobolArg.FloatSent`; docs/conformance DOC-A.1-123), and under
ARITHMETIC IS STANDARD by native arithmetic for a formal of a native usage (`CobolArg.NativeSent`; §2014:8.8.1.3). A function whose evaluation changes the next one's value
(RANDOM) is evaluated once for all of them (`NumericRenderer.EvaluateEffectsOnce`): a `CALL W USING BY CONTENT FUNCTION
MIN(F 3)` of a prototype whose program is compiled apart sends the group formal the same digits as `CALL … AS NESTED` and `MOVE` (it sent `0000100` of 0.0001, and `2000000`
of 2, from the 6-digit floor), and a formal the activation boundary lands by GR9's COMPUTE (a REPOSITORY program-specifier)
takes `0.333333333333` of 0.3333333333333333 where the floor gave `0.333333000000`.

**A COMPUTED NUMERIC VALUE HAS NO IMAGE TO MOVE "WITHOUT CONVERSION".** A numeric function's returned value
is "a returned value in a temporary elementary data item" (§2023:15.4) whose "characteristics and representation" are the
implementor's under native arithmetic (§2023:15.4.1), so GR9's first branch has no storage image of it to hand the formal's
adapter. The cell it crosses in (`Int128` at the value's scale, profile 38 digits) is a NUMBER, and a DISPLAY formal that read
its image saw the container's leading positions: `CALL "Q" AS NESTED USING BY CONTENT FUNCTION MAX(W 0)`, W 1.25, showed `+0.00` in a
PIC S9V99 formal (`0.00` in a PIC 9V99, garbage in a COMP one, `00000` in a PIC X(5)). The activating element marks such an
argument's `Sending` as `MoveSending.Computed` (`CobolArgAdapt.WithValueSending` for an evaluated cell, `ComputedValue` for an
SDIDI value) and `ActivationConformance.LandArguments` lands a BY CONTENT argument so marked through the formal's registered carrier in
BOTH branches, as it lands every BY VALUE one: the formal holds what a COMPUTE (a numeric formal) or `MOVE FUNCTION f TO formal`
(a non-numeric elementary one) would give it. A plain-group formal registers no landing and keeps reading the value's digits
(`Sending.StorageImage`, D-B4).

**When the caller cannot: the activation boundary lands, through the formal's registered carrier.** GR9's FIRST branch — a program with no program-specifier in the activating element's REPOSITORY
paragraph and no NESTED phrase — allocates a record *"of the same length as the argument"* and moves it *"without
conversion"*: no COMPUTE, and the argument passes untouched. But the COMPUTE crossings are NOT all knowable at the
call site. A CALL
by data-name or through a program-pointer that reaches a program the element has a program-specifier for, are
GR9's second branch (and every BY VALUE crossing is GR10's) with no `BoundCallArg.Formal` to land into — which
program a CALL by data-name reaches is known only at run time. So the ACTIVATED unit registers, for each
numeric formal and whatever its checking state, its profile and its CLR carrier (`BoundaryItem.Num` +
`BoundaryItem.Landing`, a stateless `CarrierLanding<T>.Instance` with `T` the formal's `PicInfo.Carrier`, chosen by
the same `ParameterRecord.FillOf` the compile-time landing asks); a site that held no signature
(`BoundCallProgram.CalleeSignatureKnown` false) and passes an argument BY CONTENT or BY VALUE, or that describes its
operands (below), states its program-specifiers (the empty array when it writes none) and its EC-SIZE-TRUNCATION state
(`siteSizeTruncationChecking:`); and `ProgramTable.CallProgram`, once the program is located and its arguments
conform and before GR3 g)'s transfer, lands each BY VALUE argument and each BY CONTENT one whose program the
element has a specifier for (`LandArguments` → `BoundaryItem.Land` → `CobolArgAdapt.LandForFormal<T>`) — the same
landing, with the same checked and unchecked dispositions, the activating element performs when it knows the
formal. `CobolArgAdapt.NumValue` / `Num` keep their landing for a non-COBOL activator, sharing `LandScalar` with
both, so no lane can answer differently.

**GR9's MOVE leg — the record of a non-numeric formal.** GR9's second regime fills the record of a
formal that is neither numeric nor *"of class index, object, or pointer"* by *"otherwise, a MOVE statement"*: a
JUSTIFIED formal right-justifies, an edited one edits (§2023:14.9.25.4 GR6), a signed numeric argument loses its
operational sign and a binary one is converted to digits (GR6 a)), a boolean formal fills with boolean zeros
(§2023:14.6.8.6), and a GROUP argument is GR4's unedited, unconverted group move. ONE test says which statement fills a formal's record
(`ParameterRecord.FillOf`; the MOVE's formals: an elementary — or bit / national group — formal of a category that is not numeric,
not slot-carried and not ANY LENGTH, whose record is the argument itself; a group formal's GR4 move is its text
adapter's character copy), and ONE receiving half fills it (`ElementaryMoveConverter.CharacterStore`, which the MOVE statement's
`Convert` also stores through, plus `ReceivingStore.GroupMoveCharacters` for GR4, the one group-move rule the MOVE statement's group-to-elementary store states):
- *The activating element knows the formal* (`BoundCallArg.Formal` — a NESTED or GR10 a) CALL, a function, the
  typed INVOKE): it performs the MOVE itself, `MovedRecordBuilder.RecordValue` over the argument operand, and the record
  crosses as a character cell with no numeric description. The CALL, function and INVOKE lanes ask ONE value,
  `ParameterRecord.Moved` (a plain group's sending image `ParameterRecord.GroupMoveSender`, a function pointer's SET
  `ParameterRecord.SetAddress`), over one description of the argument (`ArgumentSender`): the CALL lane wraps it in a `CobolArg`,
  the INVOKE lane in the cell the method's signature takes.
- *It does not* (the run-time-located lanes above, which include a program defined LATER in the same compilation
  group — §2023:12.3.8.4 GR10a takes the details only from a definition *"specified previously"*): the activating
  element states the SENDING half of the MOVE for each BY CONTENT argument (`CobolArg.Sending`, a `MoveSending`
  rendered by `MoveSendingNodes.WithMoveSending` from the argument's description — its characters as a MOVE sends them,
  the group / figurative-fill flags and the algebraic value a numeric-edited receiver edits, which a numeric-edited
  argument states as its de-edit, `MoveSending.DeEdit`, performed only where the record reads the value, because only a
  de-editing MOVE sets EC-DATA-INCOMPATIBLE (§2023:14.6.13.2 GR4); an evaluated expression
  is read back from its cell, `CobolArgAdapt.WithValueSending`; and, for a sender of usage national or bit — an
  item, a national literal, a national or boolean function — its REPRESENTATION beside its characters,
  `MoveSending.StorageImage`: an elementary formal reads the characters, but a plain-group formal's record is
  filled by GR4's move *"with no conversion"*, so `CobolArgAdapt.Text` hands such a formal the image — the one
  alphabet choice only the activated unit can make), the activated unit registers the RECEIVING half
  as a compiled record builder (`BoundaryItem.Landing` = `MoveLanding` over a static lambda whose body `MovedRecordBuilder.MovedRecord` builds
  as nodes from the formal's own description), and `ActivationConformance.LandArguments` applies it for exactly the BY CONTENT arguments
  whose program the element has a program-specifier for — GR9's FIRST regime still crosses *"without conversion"*.

**The raise needs no new machinery.** EC-SIZE-TRUNCATION is a FATAL ambient gate (`EcCheckingEmitter.Gates`)
and a CALL/INVOKE is not an `IArithmeticStatement`, so a statement compiled under EC-SIZE checking already
carries the try/catch that sets the last exception status, runs the §2023:14.9.49 F3 selection and honours RESUME.
The landing is emitted INSIDE the argument expression, so the raise happens while the `CobolArg[]` is being
built — before `ProgramTable.CallProgram` is entered, which is GR3 g)'s ordering — and it works in an
EXPRESSION-position activation (a user-defined function reference inside a per-evaluation condition window) as
well as at statement position. The kernel is chosen at COMPILE time from `EcState.SizeTruncationChecking`,
the same way the arithmetic store chooses `checkedLanding`, so a unit with checking off emits the landing it
always had. A crossing landed at the activation boundary (above) raises inside `ProgramTable.CallProgram`,
still before the transfer and still inside the CALL statement's try/catch, under the state the site stated.

**A FLOATING-POINT FORMAL IS A NUMERIC RECEIVER OF THE SAME COMPUTE.** §2023:14.8.2.3.3 2) a) and
§2023:14.2.3 GR9/GR10 say *"if the formal parameter is numeric"* and name no floating-point exemption, yet the landing
above was guarded on the fixed-point description: a `PIC 9(3)V99` 12.5 BY CONTENT to a `FLOAT-LONG` formal of a
NESTED activation crossed with no landing and the callee's `Num` then landed it through the float formal's
description — which has ZERO digit positions, so the capacity reduction stored 0. The float lane is
`NumericLanding.LandFloat`, the float twin of `LandScalar`, and it lands through **`FloatResultant`** — THE one
transfer of an arithmetic value into a float resultant identifier, not a second float store:
implied TRUNCATION (§2023:14.7.4.3 GR10 — the representable value nearer to zero, so `0.1` into a FLOAT-SHORT formal
is the binary32 just BELOW 0.1), a fixed-point or integer sender converted EXACTLY in one rounding (never through
binary64 first), and a value past the format's range is §2023:14.7.5 case 3's size error (and, at 2014, a nonzero value the
format holds as zero, for the formals `FloatUnderflow` names: §2014:14.7.4 no-phrase rules 5 and 6): raised as
EC-SIZE-TRUNCATION (`FloatResultant.From…OrRaise`, the float twin of `FixedPointStore.StoreOrRaise`) when checking is
enabled at the activating statement, the no-phrase unchecked landing (DOC-A.1-70) otherwise. One predicate,
`CallAbi.IsFloatFormal`, sends the crossing to that lane at every arm that has a fixed-point and a float landing:
`LandForFormal` (activating side), `NumValue` (BY VALUE residue), `TextValue` (an image-carried float formal) and the `Num` converting view (the callee-side GR8
view over a native cell of another description, whose write-back un-scales into the caller's own representation).
The BY VALUE float formal needed nothing more: it is non-resident (a float formal is not carrier-resident), so the
existing copy-in / no-copy-out round trip over the detached cell carries it; the header's COBOL0899 refusal of
it (a "value-copy carrier not yet implemented" that was not true of the program and function arms) is gone. The
literal and arithmetic-expression arguments into a float formal, refused COBOL1688 as "a documented
refinement", are conformant (`ArgumentConformance.CallArgumentViolation` over `ActivationDescriptions.OfValue` —
the ONE §2023:14.8.2.3.3 verdict for a storage-less sending value: a numeric literal, an arithmetic expression or a
boolean value).

**The INVOKE lane is the same rule.** `InvokeArgumentEmitter`' BY CONTENT arms land caller-side (§2023:14.8.2.3.3 rule 2 a): *"If the formal parameter is numeric, the conformance rules are the
same as for a COMPUTE statement"*), through `NumericRenderer.StoreNode(…, raiseOnSizeError:)`, whose raising kernel is
`FixedPointStore.StoreOrRaise`, the primitive `LandForFormal`'s checked lane uses. The identifier, arithmetic-expression and
numeric-LITERAL arms take that one store (`InvokeArgumentEmitter.MethodNumericContent` for a literal-2 or an expression), the
unsigned-wide lane included. Witnessed per edition by `conformance:cases/14.2-Procedure-division-structure/pb640_call_argument_landing_checked_2002 and conformance:cases/14.2-Procedure-division-structure/pb640_call_argument_landing_checked_2014 and conformance:cases/14.2-Procedure-division-structure/pb640_call_argument_landing_checked_2023` and
`conformance:cases/14.2-Procedure-division-structure/pb640_invoke_argument_landing_checked_2002 and conformance:cases/14.2-Procedure-division-structure/pb640_invoke_argument_landing_checked_2014 and conformance:cases/14.2-Procedure-division-structure/pb640_invoke_argument_landing_checked_2023`. A FLOATING-POINT method
formal takes the same landing through `FloatResultant` in `InvokeArgumentEmitter`' float arm (`IsFloatLanding`: a fixed-point
or other-usage float identifier, a literal-2 or an arithmetic expression; a same-usage float identifier's value crosses
unchanged, read as the COMPUTE's sending operand: `FloatContent`), raising under EC-SIZE checking through `NumNodes.FloatResultantStore`'s raising entry
(`FloatResultant.FromScaledOrRaise` and its siblings by the value's lane); the binder carries a fixed-point⇄float CONTENT conversion across INVOKE
(`conformance:cases/9.3.6-Method-invocation/pb1114_invoke_content_float_formal`, CALL lane
`conformance:cases/14.8.2.3.3-Elementary-items-passed-by-content-or/pb1114_call_content_float_formal`, `CallAbiFloatLandingTests`). **The third sender class**: a FLOATING-POINT sender BY CONTENT into a FIXED-POINT image-carried method formal takes the SAME §2023:14.2.3 GR9 COMPUTE as a
fixed-point sender — `InvokeArgumentEmitter.StringRead`'s landing asks `IsClassNumericFixedPoint` of the formal and `IsClassNumeric` of the
sender (a COMPUTE's sending operand may be floating-point), through `NumericRenderer.StoreNode`, which tells the lanes apart and
owes the §2023:14.7.5 r4 EC-SIZE raise
(`conformance:cases/_unassigned/pb1114_invoke_content_float_to_fixed_formal`).

**A NUMERIC ARGUMENT BY CONTENT OR BY VALUE IS A SENDING OPERAND.** The COMPUTE of §2023:14.2.3 GR9 and GR10 sends it, so §2023:14.6.13.2
applies where the activating element reads it: invalid content of an image-carried fixed-point item is GR2's EC-DATA-INCOMPATIBLE,
and a NaN or an infinity of a standard floating-point item is GR3's EC-DATA-NOT-FINITE, for an item of the formal's own usage too,
because GR3's same-usage exemption names a MOVE statement only. On CALL and a function activation
`CallArgumentRenderer.ComputeSender` builds the snapshot from that checked read, before any landing; on INVOKE the landing arms read through
`NumericRenderer`, and `FloatContent` takes the `SendingRef`. A BY REFERENCE argument sends nothing (GR8) and is not checked. Cases:
`conformance-suite/cases/14.6.13.2-Incompatible-data/pb7941_invalid_numeric_argument` and `pb7942_not_finite_argument`.

**IT TAKES THE COMPUTE'S OPERAND CONVERSION.** The argument has the value the statement `COMPUTE formal = argument` sends under the
activating element's ARITHMETIC clause: a STANDARD mode converts its operand into the intermediate data item (§2023:8.8.1.5.2 GR1), which
rounds a fixed-point value of more than 34 digits and takes a floating-point item by its exact value, where a MOVE does neither.
`NumericRenderer.ComputeSent` is that conversion, for the statement itself and for every transfer the standard states as a COMPUTE;
`ParameterRecord.ComputeSending` asks it for an argument of CALL, INVOKE and a function activation. `ParameterRecord.ComputeConverts` answers from the
item's description whether the conversion can change the value: where it cannot (native arithmetic, or a fixed-point item whose storage holds at
most 34 digits), the item's own carrier crosses. Under ARITHMETIC IS STANDARD the COMPUTE is native when the argument or the formal has a usage native
arithmetic applies to (§2014:8.8.1.3). Case:
`conformance-suite/wiseowl/cases/14.2-Procedure-division-structure/argument_past_34_digits_is_sent_as_a_compute_sends_it`.

**The runtime half of the boundary: one adapter per class of formal.** `CobolArgAdapt` holds the entries compiled code
calls, and each hands the crossing to the type that owns its class: `NumericArgumentAdapter` (a native numeric cell: `Num`,
`NumValue`), `CharacterArgumentAdapter` (a character carrier: `Text`, `TextValue`, `DynText`), `GroupArgumentAdapter` (a
variable-length group: `VarGroup`, `VarGroupValue`), `ReferenceArgumentAdapter` (class pointer or object: `Slot`,
`SlotValue`) and `AreaArgumentAdapter` (a formal laid over an area: `Area`, `Unbound`, `Selected`). `ArgumentAdoption` holds
what they answer alike (the omitted carrier, the refusal of an unreadable argument), `NumericCell` the native cells and
their images, `NumericLanding` the COMPUTE of GR9 and GR10, `ArgumentSending` the sending operand of GR9's MOVE, and
`ReturningDelivery` the RETURNING item. The compiler selects the adapter: how a formal crosses is a fact of its description
(`ActivationCrossing.Of`), so the emitted call names its entry and the runtime dispatches on nothing. The entries' names and
signatures are part of the call ABI (`RuntimeAbiPinDriftTests` hashes the emitted calls).

**THE ONE NUMERIC LANDING — `NumericLanding.Land`.** Every numeric arm of the callee-side adapter
reaches its receiving side through a single helper, because §2023:14.2.3 GR9 and GR10 describe the *same*
conversion — "if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase" into a record
of the FORMAL's description — and GR11 ("references to data-name-1 … are resolved in accordance with their
description in the linkage section") makes the GR8 aliasing view owe the identical value on every access. The
landing is the store of the COMPUTE itself (`FixedPointStore`), so an argument keeps what a receiver of the formal's description
keeps (docs/NUMERIC_DESIGN.md; docs/conformance DOC-A.1-70, DOC-A.1-208). A magnitude the formal cannot hold is §2023:14.7.5 case 3
("after radix point alignment … is further from zero than permitted for the associated resultant data item"): EC-SIZE-TRUNCATION
where the activating element checks it, and otherwise the low-order digits of a decimal formal and the low-order bits of a native
binary one. A standard-decimal value crosses at its own exponent (`ArgumentSending.ComputedValue`), so the landing at the formal alone
decides what is kept of it. The case
`conformance:cases/14.2-Procedure-division-structure/pb288_call_argument_scale_landing` prints the argument beside the equivalent inline MOVE and
COMPUTE. The write-back half of the GR8 view lands in the caller's item by the same store (`NumericLanding.LandBack`); where the argument
carries no description, its receiving *capacity* is the type of the caller's own cell (`NumericCell.WriteUnscaled`).

**THE CARRIED DESCRIPTION IS A WHOLE `NumProfile`.** `CobolArg` is `(Mode, Carrier, NumProfile?
Num)`; `Digits` and `Scale` are derived from `Num`. A native cell holds a VALUE, but the storage it stands for has
a REPRESENTATION — the operational sign and its position (§2023:13.18.52), the usage's byte form (§2023:13.18.60.4) — and a
formal that sees the argument as characters sees that representation: §2023:14.2.3 GR8 "operates as if the formal
parameter occupies the same storage area as the argument", and GR9's first branch moves the argument "without
conversion". The `(Digits, Scale)` pair it replaced could spell only a digit run, so `CobolArgAdapt.Text` and
`TextValue` each built the image from a hard-coded `Signed = false` profile: `-12.34` in a `PIC S9(4)V99`
argument reached a REDEFINED (image-carried) `PIC S9(4)V99` formal as `00123D` (+12.34) where the storage holds
`00123M`, on both arms. Now:

- the ACTIVATING side emits the argument's own `PicInfo.ProfileValues` (as `NumProfileTree.Of`) for every elementary numeric place
  (a reference-modified view and a USAGE INDEX item carry `null`), and a signed DISPLAY profile of the value's own
  digits and scale for a literal or a computed expression (signed exactly when the value can be negative);
- `Text` renders the cell through THE record-image codec under that description (`NumericImage.FormatImage` /
  `FormatImageFloat`) and writes back through its inverse, splicing only the formal's positions (GR8);
- `TextValue` is GR10's record, "a data item of the same description as the formal parameter": it lands the
  argument through the shared `LandScalar` into the FORMAL's profile (emitted beside it) and renders that;
- an image-carried numeric ARGUMENT's carrier text is decoded through ITS OWN description, not the formal's,
  before GR9/GR10's COMPUTE.

**⛔ EVERY NUMERIC STRING CARRIER IS STORAGE.** The `ManagedPointer<string>` carrier of a numeric
item holds its RECORD IMAGE under the description beside it — zoned digits, radix-2, BCD or IEEE bytes — on both
sides, in both directions, for every pass mode and for RETURNING. The activating element reads an image-carried
numeric place (an image-stored leaf or a REDEFINES view — `BoundaryFacts.IsImageCarriedNumeric`, the ONE predicate
the read and write halves share) as its window, which already holds those bytes, and stores a returned text into it
as it stands; the ABI's numeric legs over a string carrier (`LandScalar`, `LandFloat`, `Num`'s GR8 view,
`StoreReturn`) decode and encode with THE record-image codec (`NumericImage.ParseImage`/`FormatImage`, the float lane on
`ParseImageFloat`/`FormatImageFloat`), never the DISPLAY codec — whose zoned arm is the same code, so a zoned item
is unchanged. The image-carried side speaks the OPERAND text (`OperandText.FieldImage`) and the
native side's `Text` adapter speaks the same, never storage: `PIC S9(5) COMP-3` −42 passed BY REFERENCE to a
REDEFINED formal arrived as bytes `00 00 0C` and came home as `02303`. The INVOKE boundary follows the same
convention (`NumericRenderer.ImageOfCarrier`/`CarrierOfImage` — the ONE native↔storage-image pair, shared with the OO universal crossing — for the native↔image copy-out and RETURNING arms; a BY CONTENT
argument into an image-carried fixed-point formal is the §2023:14.8.2.3.3 rule-2a COMPUTE into the formal's
description, encoded under the OWNER-qualified profile).

**A supplied argument the formal cannot read.** No adapter's type switch ends in the
§2023:14.9.4.4 GR12 OMITTED carrier, whose read answers `default` — a supplied argument read as ZERO, silently, indistinguishable from an omitted one. It is not omitted:
a carrier outside the formal's crossing form is a §2023:14.8.2 conformance violation, and §2023:14.9.4.4 GR3d answers it
"the program call is not successful" with EC-PROGRAM-ARG-MISMATCH. `ArgumentAdoption.Unreadable<T>` raises exactly
that through the same `CobolCallException` the GR3d count check and `StoreReturn`'s `Undeliverable` use, marked
`RaisedAtAdoption`: adoption runs inside `ICobolProgram.Call` but before any of the element's statements, so the
activation boundary (`ProgramTable.CallProgram`) CONSUMES the mark instead of setting `ControlTransferred` — the
failure is this CALL's GR3h (its ON EXCEPTION phrase runs), and a boundary further out, for which control had
been transferred, marks it in the ordinary GR3i way. `Omitted<T>` is now reached only for a genuinely omitted
argument. Golden `conformance:cases/_unassigned/pb615_unreadable_argument_carrier`.

**⛔ A FIXED-LENGTH GROUP OPPOSITE A VARIABLE-LENGTH ONE.** §2023:8.5.1.12.1 admits the pair ("only
one of the operands may be a variable-length group") and §2023:14.8.2.2 / §2023:14.8.3.2 import it into every boundary. The
fixed group is its record image with no components, a carrier in its OWN shape (`CobolVarGroup.OfImage`), and it
converts to and from the variable-length group's carrier through the same `Reshape` / `Overlay` a MOVE uses
(`FromImage`, `ToImage`, `OverlayImage`, `OverlaidImage`, which folded the former span walk
`CorrespondingSpans` and its `*FixedImage` converters into them) — and correspondence is a fact about the PAIR
(§2023:8.5.1.12.2: "they occupy the same relative byte positions within their groups"), so it is decided by ONE walk,
`GroupCompatibility.Walk`, over the two groups' §2023:8.5.1.12 ATOMS, which carry every table's element layout: a fixed table of
fixed elements opposite a dynamic-capacity table of variable-length elements crosses element by element
(§2023:14.6.9.2). The corresponding fixed table
crosses at its fixed occurrence count (§2023:8.5.1.12.3 sentence 3); a fixed table opposite plain bytes is plain
material (the former `FlatTableSpans` lifted EVERY table and moved the wrong one); a dynamic-capacity table past the
fixed group's last character gets no component (§2023:8.5.1.12.2's last sentence — the receiver's §2023:14.6.9.4 space fill).
The two sides of a CALL are compiled apart, so each side's §2023:8.5.1.12 ATOMS TRAVEL:
`CobolArg.Atoms` carries an argument's (or the RETURNING receiver's) `GroupAtom[]` (`ArgumentFacts.BoundaryAtomsNode`,
`VariableLengthCompatibility.GroupAtoms`), emitted for a group with a table or a variable-length member; the formal's
adapter (`CobolArgAdapt.VarGroup/VarGroupValue(args, i, formalAtoms)`) and the RETURNING legs
(`StoreReturnGroup`, `StoreReturn(ret, CobolVarGroup, atoms)`) pair them; a table-less fixed group states only
its length (`GroupCompatibility.FixedRun`). The atoms are what travel because
TWO VARIABLE-LENGTH GROUPS OF DIFFERENT SHAPES are compatible too (§2023:8.5.1.12.1 constrains only where the variable-length
items lie): where the crossing is by carrier and not by area ("Which pairs share", below), the formal sees the argument's carrier rebuilt in its own shape (`VarGroupConversion.Reshape`) and a BY REFERENCE
store overlays the argument's storage (`VarGroupConversion.Overlay`, §2023:14.2.3 GR8), so the argument material the formal does not
describe survives; a RETURNING value is rebuilt in the receiver's shape. This is the conversion the INVOKE lanes
(`UniversalGroupCarrier`, `InvokeArgumentEmitter.VarGroupShapes`) already made; an incompatible pair met at run time fails the
activation with EC-PROGRAM-ARG-MISMATCH. Golden `conformance:cases/_unassigned/pb2280_call_variable_length_shapes`. The §2023:14.9.25.4 GR9 MOVE and
the typed INVOKE know both descriptions at compile time and state the two shape arrays there
(`VariableLengthCompatibility.GroupAtoms`; `InvokeArgumentEmitter.FixedArgumentShapes` / `VarPlaceShapes`). ⚠ DETERMINATION: a
callee cannot grow a fixed-length argument's table past its fixed extent — that storage has no more occurrences —
so the write-back fits each component to its table as §2023:14.6.9.2 fits a dynamic sending table into a non-dynamic
receiving one ("superfluous elements are not moved"; missing ones are space filled). Goldens
`conformance:cases/14.2-Procedure-division-structure/pb965_fixed_group_vlg_boundary`, `conformance:cases/14.2-Procedure-division-structure/pb965_fixed_group_vlg_invoke`; negative
`pb965-fixed-table-off-position`; unit `BoundaryGroupCorrespondenceTests`.

**⛔ THE REVERSE PAIR, AND THE SIZE RULE A VARIABLE-LENGTH PAIR TAKES (finisher).** A variable-length
group has no length of its own: its collapsed `ImageWidth` counts a dynamic-capacity table as one element, which
§2023:8.5.1.12.3 grants only to two MATCHING dynamic-capacity tables. So the activation relations (`ArgumentConformance`, `ReturningConformance`) — the one relation
comparator behind COBOL1688 (CALL argument), 1736 (CALL RETURNING) and 0828 (INVOKE) — decides the size question
per activation mode once either side is a variable-length group: a RETURNING pair takes compatibility alone (§2023:14.8.3.2's
length sentence applies only when "neither of them is strongly typed or a variable length group"); BY REFERENCE,
§2023:14.8.2.2 SR1 binds only an ALPHANUMERIC group item (§2023:3.11 excludes a variable-length group), so two
variable-length groups take compatibility alone and a fixed group opposite one compares in the lengths §2023:8.5.1.12.3
sentence 3 gives the PAIR ("the dynamic-capacity table is considered to be the same length as the corresponding
table") — `ArgumentConformance.ReferenceGroupViolation`, the SAME walk that decides the correspondence. Override and
prototype signature equality (§2023:9.3.8.2.3) keeps strict equality. The admitted VARIABLE-into-FIXED pairs run through
the same correspondence: every group formal states its atoms to `CobolArgAdapt.Text` / `TextValue`
(`ProgramEmitter.GroupFormalAtoms`; `System.Array.Empty<GroupAtom>()` for a table-less group, read as `FixedRun(width)`),
whose variable-carrier arm reads the argument through `ToImage`; the typed INVOKE does the same at compile time
(`InvokeArgumentEmitter.VarPlaceShapes`), including both mixed RETURNING directions. ⚠ DETERMINATION D-VGB
(docs/CONFORMANCE.md §3): a BY REFERENCE store OVERLAYS the argument's storage
(`VarGroupConversion.OverlayImage`, §2023:14.2.3 GR8): the occurrences the argument has are written, one past its capacity that
the callee STORED INTO is created (§2023:8.5.1.9.3: a receiving reference "exceeds the current capacity", so "a new element is
automatically created" and the capacity is raised to the subscript; `VarGroupConversion.OverlaidTable` / `GrownCount`
take the store from the callee's recorded receiving references, below), one past the formal's count is
untouched, and material past a prefix formal survives. Goldens
`conformance:cases/14.2-Procedure-division-structure/pb965_vlg_into_fixed_boundary`, `conformance:cases/14.2-Procedure-division-structure/pb965_vlg_into_fixed_invoke`; negative
`pb965-vlg-into-larger-fixed-formal`.

**The STORAGE carrier: what a BY REFERENCE formal's fixed table sees and creates past the capacity when the argument states no storage area.** A COBOL
activator states one for every BY REFERENCE argument, and the formal is then the area or a view of it ("Which pairs share", below); this paragraph and the next
describe the carriers a .NET host's argument crosses by, and the RETURNING deliveries.
§2023:8.5.1.9.5 initializes the occurrences a store creates in an INITIALIZED table ("as though they had been the subject of a
statement of the form INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT"), and the conversions are pure functions
of two carriers and two atom arrays, neither of which knew the table's default element (it exists only as the
`CobolDynTable`'s seed, an emitted C# expression). So the creation travels on the ARGUMENT's carrier:
`VarComponent.Created` holds, per component, the element its dynamic-capacity table creates at an occurrence number
(`CobolDynTable.CreatedAs`, the same seed `RefReceiving` grows with), in the table's element shape — a nested element's
carrier states its own inner creations. ⛔ Only a table that writes INITIALIZED states one (the emitted constructor
says whether the phrase is written, `ValueInitializer.DynTableNew`): without it §2023:8.5.1.9.5
leaves the created content "undefined", and the view keeps the space fill.
**Which occurrences the callee STORED INTO is its RECEIVING REFERENCES, recorded where they are made (last
half).** The formal's fresh area is a `StorageCell`, and every store through a view of a class located by a data-address
pointer (a LINKAGE item, a BASED item: `RedefinesClass.BasedPointerField`) is followed by `StorageCell.Received(offset,
width)` over the view's window (`PlaceTree.Received`, wrapping every Tier-B view store: `Write`'s `RedefViewPlace` arm
and the national group image store; the store and its record are ONE `Block` node, because `Write` returns one
statement that a table SORT's place-back loop embeds as its body) — a null test unless a boundary watches the cell. The boundary starts the record once
the area is filled (`ManagedPointer<T>.Watch(area)`, emitted after each area formal's copy-in, program and method), so the
filling is no reference; a view over storage a store can GROW (`ManagedPointer<T>.OverStorage`: `CobolArgAdapt.Text`'s and
`VarGroup`'s variable-argument arms, the typed INVOKE's overlaying argument store, the universal box's `WriteBackFixed` /
`WriteBackVariable`) hands the record (`ReceivingReferences`, in the positions of the formal's STORAGE: its fixed run with
each dynamic-capacity table's one-element reservation, `Geometry.StorageAt`) to `VarGroupConversion.Overlay`, and
`OverlaidTable` / `GrownCount` raise the capacity to the highest occurrence the callee referenced as a receiving item,
whatever image it stored there (§2023:8.5.1.9.3). ⛔ AN OCCURRENCE OF THE FORMAL'S OWN DYNAMIC-CAPACITY TABLE IS A SCOPE OF ITS OWN (its element cell, positions and component ordinals from zero), and a fixed table nested in it may face a dynamic-capacity table nested in the argument's element: a store there is recorded on the AREA's cell, keyed by the subscript path it took (`StorageCell.Received(path, offset, width)`, the path being each level's component ordinal and occurrence number, built by `PlaceTree.Received` from the window's cell path), never on the element cell, which the store may just have created; `ReceivingReferences.Element` reads it back per occurrence. An occurrence the argument lacked is the argument's CREATED element (its INITIALIZED default, else `VarGroupConversion.SpaceFilled`) with the formal's element stored over it, never the formal's element reshaped, so a table nested in it holds only the occurrences the callee referenced. ⛔ A BOUNDARY COPY records nothing: a formal's copy-in (program and method) and the write half of a
BY REFERENCE argument's view or universal box of a GROUP (`BoundaryImages.BoundaryCopy` → `PlaceTree.WriteGroupCopy`,
decided on the group's FULL allocation, so an occurs-depending group and a bit / national group crossing as its elementary
value are covered too; `UniversalObjectEmitter.UniversalWrite(argumentView: true)`) store the whole image whichever positions the activated
element touched, so recording them would make one store a reference to every occurrence. An ELEMENTARY or
reference-modified argument's view is written per store, so its write half is the activated element's receiving reference
and records, and a RETURNING delivery is the statement's own store and records too; a store that reaches the area only so (a further activation's non-aliased copy) is still recognised by its
effect, an occurrence whose image differs from the one the view showed. Goldens
`conformance:cases/_unassigned/pb2690_store_of_shown_image_grows_capacity_call` and `_invoke`. ⛔ ONE SIGNAL, ON THE DATA: only a BY REFERENCE crossing's builder states it
(the emitted `AsVarImage(__byReference: true)`, `StorageCell.VarGroupAt(byReference: true)`, reached through
`PlaceTree.VarGroupBoundaryImage(…, byReference: true)` from `CallArgumentRenderer.RefCarrier`, the typed INVOKE's write-back
argument and copy-out, and the universal box), and the structural rebuilds of the same storage keep it (`Slice`, `Concat`,
`SplitTail`, `JoinTail`, the nested splice's `CreatedList`); a MOVE's sender, a BY CONTENT copy (§2023:14.2.3 GR9: a record
that does "not occupy the same storage area as the argument") and every conversion's result state none, and allocate
nothing for it. A carrier that states a creation is therefore storage, and the conversions read it from the data:
`Reshape` shows a fixed table's occurrences past the dynamic table's capacity as created (the §2023:8.5.1.9.5 NOTE:
"functionally identical to one where the intermediate occurrences are physically allocated and, if specified,
initialized") where a value's are the MOVE's space fill (§2023:14.6.9.2 GR2), and `Overlay` keeps the highest occurrence that
differs from that image and builds each created one as the created element with the formal's stores over it
(`OverlaidTable` for elements of fixed length, `OverlaidOccurrences` / `GrownCount` for variable-length ones). Goldens
`conformance:cases/_unassigned/pb2690_initialized_created_occurrences_call` and `_invoke` (the typed and universal lanes, BY CONTENT, and a table
without INITIALIZED whose callee stores the element's VALUE); negative
`pb2690-initialized-created-occurrences-below-2014`; unit `BoundaryGroupCorrespondenceTests`.

**An OCCURS DEPENDING group argument's two lengths.** §2023:14.8.2.2: "For an argument or formal parameter that is
described as an occurs-depending group item passed by reference, the maximum length is used. For an occurs-depending
group item passed by content, the length of the argument is determined by the rules of the OCCURS clause for a
sending data item." BY REFERENCE reads `BoundaryImages.BoundaryImage` (the whole allocation); BY CONTENT reads
`BoundaryImages.ContentImage` — the §2023:13.18.38.4 GR8 current extent through `PlaceTree.SendingGroupImage` — at the
CALL snapshot and at the INVOKE BY CONTENT arm alike. Golden `conformance:cases/14.8.2.2-Group-items/pb965_odo_group_argument_length`. A variable-length
group that ends in such a table has the same two lengths: `PlaceTree.VarGroupBoundaryImage` by reference,
`PlaceTree.VarGroupContentImage` by content (`pb8371_variable_group_odo_argument_by_content`,
`pb8372_odo_group_invoke_argument_by_content`). The length of an image does not tell the count of occurrences that share
bytes, so a BY CONTENT argument with a packed bit table states it (`CobolArg.Occurrences`, `CobolVarGroup.WithOccurrences`;
`pb8334_packed_bit_table_argument_by_content`).

`CobolVarGroup` is `(string Fixed, VarComponent[] Components)` and is the §2023:8.5.1.12 model itself, not an encoding:
`Fixed` is the group's image with every variable-length component collapsed to nothing — the exact accounting
§2023:8.5.1.12.3 states the relation in — and `Components` carries each component in declaration order, ONE value per
component (`VarComponent(Content, Elements, Created)`: its current content, a nested table's occurrence carriers, a table of
storage's element creation), so a structural operation moves a component whole. The carrier record holds
the accessors and the structural operations (`Slice`, `Concat`, `SplitTail`, `JoinTail`); the conversion between two
shapes is `VarGroupConversion`, the §2023:8.8.4.2.17 comparison `VarGroupComparison`, the cell-window run codec
`VarGroupRunCodec`, and the geometry they read `VarGroupGeometry`.
Two compatible groups of the SAME shape lay the carrier out identically; §2023:8.5.1.12 constrains only where the
variable-length items lie, so two of DIFFERENT shapes (fixed material differing in shape or in trailing length, a
dynamic-capacity table opposite a fixed one — §2023:8.5.1.12.3 sentence 3 — or one beyond the shorter group's end) are
converted at the INVOKE boundary (universal and typed) by `VarGroupConversion.ArgumentView` (the argument's carrier in the
formal's shape, its last fixed run whole: the method that runs may be an override that describes a longer or a shorter run,
§2023:9.3.8.2.3, takes its own length of it, and stores its run back over the carrier's, `VarGroupConversion.StoreBack`) and `VarGroupConversion.Overlay` (the formal's stores back over the argument's storage, keeping what the
formal does not reach), segment by segment of the
correspondence the ONE §2023:8.5.1.12 walk reports (`GroupCompatibility.Walk`, the runtime walk the bind-time screens also
ask). A receiving dynamic-capacity table recovers its capacity by dividing its component by
its OWN element width, legitimate because §2023:8.5.1.12.3 admits corresponding tables only "when the byte length of
their elements is equal". Nested variable-length groups FLATTEN into the same carrier (`CobolVarGroup.Slice`
hands one its window back), because the relation is stated over relative byte positions and is blind to the
declaration tree — except a dynamic-capacity table whose ELEMENTS are variable-length groups, which is ONE component
whose occurrences ride in it as their own carriers (`VarComponent.Elements`), because their count is a run-time
quantity; `Reshape` / `Overlay` convert it element by element over the element atoms. The emitted pair is
`AsVarImage()`/`FromVarImage()`, gated on `DataItem.CurrentExtentImageCapable`
— **the same** capability the §2023:14.9.11.4 GR7 DISPLAY format uses, so a group that displays is a group that
crosses. The one crossing-form classifier is `ActivationCrossing.Of` (CALL/RETURNING, its `VarGroup` arm) and
`OoSignatureNodes.CrossingType` (the INVOKE signature, box lanes and marshaling); the ADMISSION is decided once, at
bind, by the §2023:8.5.1.12 walk `ActivationClauses.VariableLengthViolation` asks over the descriptions — the same relation
the argument, RETURNING and override/implements checks all read.

**Tier-C at the boundary, in BOTH halves.** A group with no boundary image at all (a pointer/object-class leaf,
or a variable-length shape outside the current-extent gate; `DataItem.BoundaryImageCapable`) stages the documented
Tier-C loud rather than crossing. (A runtime-length item inside a DYNAMIC-CAPACITY table's element crosses since kb/Work
as a nested component; a FIXED-length group opposite it at the boundary converts through the pair's two shapes
like any other, element by element; goldens `conformance:cases/14.2-Procedure-division-structure/pb2690_fixed_group_vlg_element_tables_call` and
`_invoke`.) (An OCCURS DEPENDING table BESIDE a dynamic member, and a runtime-length item inside a FIXED-OCCURS
element, cross: the former rides the carrier's fixed run, BY REFERENCE at its **maximum** — §2023:14.8.2.2, "the
maximum length is used" — through `PlaceTree.VarGroupBoundaryImage`, the latter flattens `Occurs` times in place,
`VarPartKind.NestedTable`; so does an OCCURS DEPENDING table whose ELEMENTS hold runtime-length items,
`VarPartKind.OdoTable`: all `Max` occurrences' carriers flatten in place at a boundary, and the formal's atoms unroll
the table at its maximum, as a plain OCCURS DEPENDING table's do.) ⛔ The WRITE half does not test that predicate itself: `BoundaryImages.BoundaryStore` hands **every** non-`RedefViewPlace`
group to `PlaceTree.WriteFullGroupImage`, whose arm order owns the guard, so the read/write lockstep this
paragraph asserts is a STRUCTURAL fact rather than a coincidence two guards have to maintain: an imageless group
stages the loud in both halves and never reaches a plain `PlaceTree.Write` of a string. The pair serves more than a CALL site: the
CALLEE's own LINKAGE formal copy-in (`ProgramEmitter`) and Report Writer's `CONTROL IS <group>` both call this
pair, and separate compilation means the caller-side `ArgText` screen gives the callee nothing.

**Area formals — group, REDEFINED and addressed formals share the argument's storage.** ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the activated runtime element operates as if the formal parameter occupies the same storage area as the argument." Elementary formals are CARRIER-RESIDENT (per-access aliasing through `__lnk{Uid}.Value`). An elementary formal the element passes on BY REFERENCE, whole or in part, is an area formal: the next activation may lay any description over it, and an argument that came BY CONTENT or BY VALUE has no cell of its own (`LinkageBinder.FormalIsCarrierResident`). An ANY LENGTH or DYNAMIC LENGTH formal stays carrier-resident, and its area is its argument's or, when it came BY CONTENT, that of its own record: the characters of a detached record (`ManagedPointer<string>.Cell`, `TextRecord`) move into a cell the first time a part of them is passed on (`TextViews.RecordArea`, `PlaceTree.VaryingArea`). An ANY LENGTH RETURNING item is such a record too, held in its carrier (`FormalCarrier.Own`). A part of an item of varying length that is passed on states the area `TextViews.SliceArea` or `DynamicSliceArea` derives from the area of the whole, and the content of a dynamic-length item a part of which is passed stands in a cell of its own from then on (`StorageCell.DynContentCell`). Every other formal — a group, a formal another LINKAGE entry REDEFINES, a formal whose `ADDRESS OF` is taken — is an AREA formal (`LinkageFormal.IsArea`): `PtrBindBasedAndAddressablesPass` moves its class onto a cell through the ONE forcer (`ForceStringCanonical`) and describes it exactly as a BASED item, whose implicit data-address pointer IS the formal's carrier field. At activation `CobolArgAdapt.Area` sets that pointer to the ARGUMENT'S OWN AREA — `CobolArg.Area`, the cell and the offset the argument begins at — so nothing is copied and a second formal passed the same argument, the activating element's own references while the activated one is active (a callback, a RECURSIVE re-entry), an EXTERNAL record also passed, and a contained program reaching a GLOBAL formal all see every store at once; `ADDRESS OF` the formal is the argument's address (§2023:8.4.3.11.4 GR1), and a strongly-typed group's pointer / object-reference leaves cross whole through the cell's managed slots. The ACTIVATING half: the same pass claims onto a per-instance cell (the ADDRESS OF path, `ClaimAddressableCell`) EVERY item an activation of any form passes BY REFERENCE: a CALL USING operand, an INVOKE argument, an argument of an inline method invocation, and one of a user-defined function's with or without the word FUNCTION or through a function-pointer, in the procedure division and in the data division's report and validation clauses — a group, a character item and a native numeric or pointer item alike (`StorageClaimScan.ByReferenceOperands` records an operand only when it IS one identifier by §2023:14.9.4.4 GR8's one reduction, `ActivationArguments.Reduce`, never a subscript or an expression term; a CALL operand's mode is the one rule the CALL binder binds it by, `CallArgumentModes` — GR5 in Format 1, GR9 in Format 2 — and because a Format-2 callee's formals are bound after the claim, a keyword-less identifier of a Format-2 CALL is claimed as GR9 a) 1. passes it to a BY REFERENCE formal, whatever phrase an earlier argument wrote; the scan walks the compilation's parse tree once and each element asks for the slice under its own data division, procedure division or contained program; it reads each form through the reader the form's binder uses, `CallArgumentModes`, `InvocationArg.Reduced` or `FunctionSuffixes`, and the binder passes every BY REFERENCE argument through `OperandIdentification.IdentifyShared`, which stops the compilation on one whose storage is no cell, so a form the scan does not know is an internal error and never a silent copy) — because the activating element cannot know whether the formal is an area: a native field cannot hold the characters a REDEFINED formal stores, so its `CobolArg` states its area (`ArgumentFacts.AreaNode`, also for a reference-modified or subscripted operand). A carrier-resident formal keeps the area it arrived with (`LinkageFormal.ArgumentAreaField`, `CobolArgAdapt.ArgumentArea`) and a forward of it BY REFERENCE passes that area on, so the chain A → B → C shares one storage area too. Measured cost of the claim (20,000,000 `ADD 1 TO N`, median of 3): `PIC 9(8) COMP` 1.39 s native → 5.02 s cell-backed, `PIC 9(8)` DISPLAY 1.38 s → 6.22 s — about +180 to +240 ns per store, paid only by an item the program passes BY REFERENCE. An argument that states no area — one a .NET host supplies — crosses through its carrier alone, and so does every BY CONTENT argument (GR9's record is a copy) and every argument of a BY VALUE formal (GR10): `Area` then hands the formal a FRESH cell which the activation fills from the argument's carrier and, BY REFERENCE, stores back at return (`CobolArgAdapt.Aliased` tells the two apart). A VARIABLE-LENGTH group (one with a dynamic-capacity table or dynamic-length item subordinate) is an area like any other (§2023:13.18.5.3 SR2 restricts only a written BASED clause and grants no exemption from GR8): its dynamic components are the cell's slots numbered in storage order, so its area also states the component ordinal it begins at and its §2023:8.5.1.12 atoms (`CellPointer.DynBase` / `Shape`, `ArgumentFacts.AreaNode`), every reference through an area formal numbers its components from that ordinal (`PlaceBuilder.CellOrdinalBase`) as it displaces its characters by the offset, and `CobolArgAdapt.Area` lays a formal over the area only when the formal describes that storage or a prefix of it (`GroupCompatibility.LaysOver`); a compatible pair of another shape takes a cell that is a VIEW of the area ("Which pairs share", below). A bit item states the area of its first bit (`ArgumentFacts.AreaNode`), and a contained program forwarding its container's GLOBAL formal passes the area that formal occupies. Cost: a store into a cell-backed member rebuilds the cell string, O(width) — measured; only boundary-aliased storage pays it, the same price every EXTERNAL record pays. A strongly-typed group with an object-reference or pointer leaf (`OoClassTable.LeafCarried`) has no character image, so the program ABI carries it only as a cell AREA: BY CONTENT the activating element claims the operand onto a cell (the operand scan's `SlotsOnly` arm) and states a DETACHED copy of its area — characters and references — as `CobolArg.Area` (`CobolArgAdapt.ContentRecord`, `StorageCell.CopyArea`), which IS §2023:14.2.3 GR9's record "allocated by the activating runtime element" and which `CobolArgAdapt.Area` adopts for a BY CONTENT argument as it adopts a BY REFERENCE one; a RETURNING item of that kind lives in a cell in the activated program and the CALL's receiver (or a user-defined function's result temporary) is claimed onto one and states its area, so the delivery copies the area — characters and references — into the receiver's (`CobolArgAdapt.StoreReturnArea`, `StorageCell.StoreArea`; §2023:14.2.3 GR6 NOTE 1 puts the returning item's storage in the activating element). Only storage no claim reaches (a LINKAGE item that is not a formal) is still refused at bind (COBOL1688 / COBOL1736, `ParameterConformance.SlotCarrierResidue`): a character copy would drop the references. A MOVE between two such groups of one type is their leaf vector (`PlaceTree.GroupLeaves` / `WriteGroupLeaves`), whatever their storage. The INVOKE lane is the same rule (the method arm): a method formal crosses as its argument's carrier, area and presence flag (OO_DESIGN D6), its resident formals alias per access and its area formals are laid over the argument's cell exactly as a program's are, and a formal of either kind passed on BY REFERENCE (to a CALL or an INVOKE) passes the area it occupies (`ElementEmissionScope.WholeFormalArea`). The argument's bounds are tested at the same point: a reference modifier or an occurs-depending object out of range raises its condition before the activation (`IdentifiedFragment.Bounds`; §2023:8.4.3.2.4 GR6a). The argument's storage area is identified when the CALL or INVOKE begins (§2023:14.9.4.4 GR3 a; §2023:14.9.23.4 GR7a: the binder's `BoundIdentify` (`ItemIdentification.Freeze`) holds a cell-backed operand's `StorageCell` in a statement-local, because the member that names it is RE-SEATED by an activation — a method's per-activation LOCAL-STORAGE cell and an area formal's data-address pointer are saved and re-seeded at every activation of the method (§2023:8.6.4) — and a view that rendered that member at each access followed a recursive activation into ITS storage (a method passing a LOCAL-STORAGE item to itself, or to a program that INVOKEs it again, saw the inner activation's item through the outer formal).

**Which pairs share.** A group formal and its BY REFERENCE argument are laid over one storage area (§2023:14.2.3 GR8) in every pair §2023:14.8.2.2 allows. The
decision is made in one place, `AreaArgumentAdapter.Area`, from the two sides' §2023:8.5.1.12 atoms (`CellPointer.Shape`: a group with a table or a
variable-length member states them, a group without one is a fixed run), for the program ABI, the method ABI (typed and universal INVOKE) and
user-defined functions, which cross on the program ABI.

| Argument | Formal | Crossing |
|---|---|---|
| fixed-length group, or an elementary or reference-modified item of at least the formal's length | group without a dynamic-capacity table or dynamic-length item | the area itself: every table is character positions, whatever its occurrence counts |
| OCCURS DEPENDING group | the same, or a group without a variable-length member | the area itself, at its maximum length (§2023:14.8.2.2) |
| variable-length group | the same storage: dynamic-capacity tables and dynamic-length items at the same places with elements of the same storage | the area itself |
| dynamic-capacity table in it | a table of a fixed or DEPENDING count | view: occurrence `n` is the argument's; past its capacity a store creates it and a reference reads what the table creates |
| fixed table in it | a dynamic-capacity table | view: the capacity starts at the count; the occurrences past the count are the formal's own |
| either of those, at any depth of the elements | the other one | view, applied to each element in turn |
| material past the end of the formal | (shorter formal) | the area itself or the view; not described, so not touched |
| bit or national groups, bit elements | as above | the same: a plan counts in bits |
| an incompatible pair (§2023:8.5.1.12) | | refused by the compiler where it sees both descriptions; else EC-PROGRAM-ARG-MISMATCH when the value crosses |
| BY CONTENT, and any argument of a BY VALUE formal | any | a record of its own (GR9, GR10), filled as by a MOVE |
| an argument a .NET host supplies as a value | any | copy in, copy out: the host states no storage area |

A **view** (`StorageView`) is a cell of the formal's description that holds nothing of its own. `StorageViewPlan.Of(formal, argument)` walks the two
atom arrays once per pair of descriptions and lists the runs of bits that stand in both and, for each component of the formal (a dynamic-length item or a
dynamic-capacity table), where it is in the argument. A reference to positions of the view takes them from the argument first (`Pull`), a store gives
exactly the stored positions to it (`Push`), so the cost is that of the positions referred to and not of the group. A component with a counterpart of
the same kind IS the argument's (`SlotAt`). A dynamic-capacity table of the formal opposite another kind is a `CobolDynTable` laid over a `TableStorage`:
its element cells are views of the argument's occurrences, and its capacity is the argument's. The storage of an occurrence is looked up at
each reference (`ArgumentStorage`), because the occurrence can be deleted and created anew while the formal is in use. A view passed on is an argument like any
other: a view of a view. An argument's table keeps the description its own OCCURS clause gave it, with its minimum capacity and initial values,
whatever a formal stores into it (`StorageCell.SetComponent`, §2023:14.6.9.2).

**Carrier names and GLOBAL formals.** A formal's carrier is `__lnk{Uid}`, not positional: a GLOBAL formal (§2023:13.18.27.3 SR1b admits GLOBAL in the linkage section) is referenced from every contained program by the SAME carrier (rendered `__lnk{Uid}.Value`) through a ref-bridge, and a positional name collided with the contained program's own formals. The bridges a contained program declares come from ONE list, `LinkageBinder.GlobalMembersOf` (each bridge a member name plus its `ContainerAnchor`) — per root: the field, or a Tier-B backing plus the `StorageCell` behind a cell-backed class plus a BASED class's address pointer, or a resident formal's carrier; then the omitted-presence member and the index fields. Each bridge is an emit-tree property (`ProgramClassEmitter.GlobalBridge`, kb/Work PB6902): `private ref T X => ref anchor.X;` for every member but a cell, so a store through it stores the container's storage, and `private StorageCell X => anchor.X;` for a cell (an EXTERNAL or BASED item's cell is computed per read). The container's member is a field, or a property where the backing renderers declare one (asked of the bridged root's class, which the binder hands a Cell bridge as `CallBridge.Item`: `ObjectCellEmitter.CellIsProperty`, a cell-backed class's cell unless the class is ADDRESS-OF-taken), and the bridge reads it as what it is: a field by its address, a cell property by its value. A class is bridged by its one storage member, its cell or its character area. A Tier-A (Alias) REDEFINES view owns no member, so a GLOBAL one bridges its CANONICAL's field (`BoundUnit.AnchorOf`, the rule `PlaceBuilder.PlaceForItem` applies to every reference; §2023:13.18.27.4 GR3 makes only the SUBJECT global, the shared storage is the original's), and `UnitDataBinder.Bind` collects the roots' bridges into a SET keyed on the emitted member, because two global roots can name one member (the records of a GLOBAL FD share one Tier-B backing). `GlobalBridgeResidenceDriftTests` (Unit) runs one row per residence.

**Linkage referenceability — §2023:13.7.3 SR4 and SR5 are decided once, from the header.** Once a unit's USING and RETURNING phrases are bound (by the ONE header binding every arm calls, `ProcedureHeaderBinder.Bind`, with the ONE ANY LENGTH placement sweep `ProcedureHeaderBinder.SweepAnyLength`, §2023:13.18.2.3 SR2-SR4), `LinkageBinder.SealLinkageRules` (the program/function arm in `CallBindLinkage` and the method arm in `OoDataBinder.BindMethodData` call the same one) records which linkage RECORDS the procedure division may not reference: a record is referenceable when it is a header operand (a)), is BASED (the lead-in's "a based data item may be referenced as described in 13.18.5"), or REDEFINES one of those (c)); everything under it (b), d)), its RENAMES entries and its condition-names and index-names (e)) follow the record. A reference to anything else is COBOL2746, reported once per written reference by the ONE resolver (`NameResolution.ScreenLinkageReference` for a data-name, the condition-name arm in `ConditionBinder.ConditionOf`, `NameResolution.ScreenLinkageIndex` for an index-name; one wording, `ReportUnreferenceableLinkage`); the reference still resolves, so the statement binds without a cascade. The rule reaches IMPLICIT references too: a statement references the items that contribute to its execution, written or not (§1985:IV.4.4.1; §2023:8.4.5), so the OCCURS DEPENDING ON objects an operand's extent reads (`OdoDependence.ExtentObjects` over the operand's place, asked by `NameResolution.ScreenImplicitLinkageReferences` from `ReferenceResolver.WrittenPlace`, the one place tail of `ResolveImplCore` and of `ResolveForItem`, so a condition-name's conditional variable is screened too) and the object a SEARCH ends at (`BoundSearch.DependItem`) are asked as well, with the same COBOL2746; the GR7 bound test an element reference carries only under EC-BOUND-ODO checking is not, so the verdict never depends on a compile option. The rule is per source element: a GLOBAL linkage item a contained program inherits is reached through §2023:13.18.27.4 GR2 and is not asked. SR5 ("A formal parameter of a function shall not be used as a receiving operand") is an operand-ROLE rule, so it is one arm of `ReceivingOperandBinder.ReceivingItemBar` (COBOL2747), the one answer to "may this item receive?", which also holds a CONSTANT RECORD's items (§2023:13.18.15.3 SR2, COBOL1548). `ReceivingPlaceBar` asks it of the receiver a statement writes, so every statement's receiver, and §2023:8.4.3.2.4 GR5's BY-CONTENT choice for an argument, inherit it. `ReceivingOperandBinder.ScreenImplicitStores`, called by `StatementBinder.BindStatement` for every bound statement, asks it of the operands a statement stores into without writing them ("Operands may be referenced either explicitly or implicitly by a statement", §2023:14.6.7), read off the one store classification `BoundStores`: the conditional variable of SET condition-name, the FILE STATUS, RELATIVE KEY and RECORD VARYING DEPENDING ON items of an input-output statement's file (SORT and MERGE included), the subject of a VALIDATE-STATUS clause, the control data items of a report with a control footing, the table of a table SORT. The clause that names such an item is legal by itself, and so is a statement that only reads it: a random READ or WRITE takes the record number from the RELATIVE KEY item (the rule that stores one, §2023:14.9.30.4 GR25, is Format 1's), and a WRITE takes the record's size from the DEPENDING ON item. The parameter is barred in any reference form (whole or reference-modified); an item SUBORDINATE to a group parameter is not "a formal parameter" (SR4 b) of the same clause says "subordinate to" when it means it), and the RETURNING item is no formal parameter.

**Nested-name resolution — one set, depth tiers.** A contained program's name set is §2023:8.4.6.2.1 GR1's: its own names plus EVERY global name of every container. `InheritStep.Seed` gives a unit its container's table of global names (`ContainerGlobals`) before the unit's first entry binds, so every clause of the unit's own that names one sees it: FILE STATUS, RECORD KEY, ODO, ASSIGN USING, and a SAME AS clause or a constant's LENGTH OF read while the entries bind (`ContainerGlobals.Named` — data-names, their condition-names, RENAMES, index-names and the named OCCURS DYNAMIC CAPACITY registers (§2023:13.18.38.3 SR30 places a register at the OCCURS entry's level, so under the global record), each placed by the container's nesting depth, `ForestSlice.DeclaringDepth`). A container indexes its GLOBAL names of every kind (records and their entries, constants, type declarations and their members, files and record keys, reports and their entries, screen records) by word ONCE, for all the programs it contains, over the index of the program round it, which it shares: a word's entry (`GlobalDeclarations`) leads to the next container that declares the word, so neither the number of contained programs nor the depth of the nesting multiplies what is kept. The configuration names, the REPOSITORY prototypes (§2023:12.3.4 GR1) and what a container offers to emitted code (`ContainerOffers`) are shared the same way. A name table takes the declarations of a word when it first looks the word up (`ElementNames<T>`), nearest container first, so a contained program costs what it names and not what its containers declare; the containers' bridged members (`GlobalMembers`), reserved member names (`CsNameScope.HeldOutside`), places (`PlaceTable.Holds`) and numeric profiles (`TreeEmission.ProfileOwners`) are asked of the container by name in the same way. The step never skips a root whose spelling this unit also declares: §2023:8.4.6.2.2 makes each subordinate of a global name global in its own right, so a local `01 G` hides the container's `G`, not its `G.Y`. WHICH item a reference names is decided at reference time, after qualification over the whole set, by §2023:8.4.6.2.1 GR3's nearest-declaring-element rule — `DataNames.NearestDeclaring`, asked by the table's one data-name candidate set, `SymbolTable.DataNameCandidates` (private, behind `IdentifyDataName`), after qualification, qualified or not, and by `SymbolTable.IdentifyConditionName` — so by every UNQUALIFIED lookup too, and the lookups that pick a candidate BY KIND, which filter the narrowed set and never the raw one (`NameResolution.FunctionPointerNamed` for §2023:8.4.3.2.3 SR4, `InitializeBinder`'s whole-dynamic-table arm — filtering first counted a hidden global function-pointer as a rival, and initialized a container's global table in place of a nearer local item); `IndexNames.IndexCandidates` and `ReferenceResolver.CapacityRegisterFor` weigh a nearer declaration of any class against the index-names' or the register's depth through `SymbolTable.NearerNameHides`, the one hide every class table asks at its own lookup (constant-names, symbolic-characters, file-names, report-names, type-names and record-key-names too), so nothing is dropped or marked hidden and the answer never depends on when it is asked: the words the unit's environment and data divisions declare (`DeclaredWords`, read before anything binds) count for an entry still to bind. It asks THE ONE RESOLVER of §1985:X.1.3.8.2 GR1's set, `NameSet.NearestInNameSet` (every narrowing, the data-name and condition-name tiers included, asks it, so no class pair is remembered by hand; it has an arm per `NameSetClass`, each named after the `DeclarationKind` it answers as) (a contained program's own level-88 hides a container's GLOBAL index-name or register as its own data item does), and `Declarations.OtherThanData` ranks a constant-name, an index-name, a file-name, a report-name, a cd-name and a condition-name of one spelling by the depth of the element that declares each through the same one resolver, `NameSet.NearestInNameSet` asked in the reference's scope (its referenceable view: each class read through the lookup a reference takes there), whose arms the REVERSE arm asks too: `SymbolTable.NearestDeclaringConditions` leaves a level-88 no survivor when the one resolver finds such a declaration in a nearer element, and `ConditionBinder.ConditionOf` asks the register's one lookup, `ReferenceResolver.CapacityRegisterFor`, for a nearer named CAPACITY register, so a contained program's own `INDEXED BY RELF`, `RELF CONSTANT`, `CAPACITY IN RELF` or `SELECT RELF` hides its container's GLOBAL `88 RELF` (`IF RELF`, `SET RELF TO TRUE`, SEARCH ALL's WHEN for the first three) exactly as its own `01 RELF` does, and the condition-only position names the hiding class (`NameResolution.HiddenConditionText`) — and `ConstantNames.VisibleInheritedConstant` and `ConfigurationNames.HidesSymbolic` a nearer declaration of any class against an inherited global constant's or an inherited SYMBOLIC CHARACTERS name's, through the same `SymbolTable.NearerNameHides` (the symbolic is hidden, never removed, because a contained unit inherits the whole table one level at a time). A sum counter is placed by its report (`ReportScope.Depth`: a container's GLOBAL report's counters share that index), and the same predicate makes `CounterResolver.SumCounterFamilyFor`, which resolves a counter BEFORE ordinary lookup, yield to a name declared nearer than the counter's report. A method's own names, its tables' CAPACITY registers included, are the one tier nearer still, asked at reference time by `OoDataBinder.ActiveMethodDeclares` in both literal-alias lookups (the constant arm of `SymbolTable.Identify`, and `InheritedGlobals.HidesSymbolic`, which every symbolic lookup asks, the resolving `SymbolicOf` and the `NamesSymbolic` predicates alike), and a method's register is reachable only from that method: it is held in the method's own table (`MethodTier.CapacityRegisters`, read by `CapacityRegisterNames.CapacityRegisterNamed`), never in the unit's (the symbol table's since listing step 6b, kb/Work PB5932). A FILE-NAME ranks against a data-name the same way (§1985:X.1.3.8.2 GR3a): `SymbolTable.NearestDeclaringData` leaves a container's GLOBAL data item no survivor when the one resolver finds the spelling a file-name (own SELECT, or a nearer container's GLOBAL file) of a nearer element, or a declaration of any other class there (an own `INDEXED BY XN` makes `OCCURS ... DEPENDING ON XN` COBOL0851 rather than the container's GLOBAL `XN`), so `MOVE .. TO FX` names B's file and is COBOL1639; the reverse arm is `FileNames.FileNamed`, which answers no inherited GLOBAL file that a nearer declaration hides (`SymbolTable.NearerNameHides`, placed by `InheritedGlobals.FileDepth`), so `OPEN OUTPUT GX` over an own data item GX opens nothing. A procedure-name, a type-name and the name the element's own identification division gives it are classes of the same set (§2023:8.4.6.1 p1: the reference is to the element's own item "even when it is a different type of user-defined word"): `WrittenProcedureNames` reads the paragraph and section headers before the data division binds, so a clause and a statement of the element get one answer. They hide a container's global name and are never offered to a contained element, because none of the three can be global there except a type-name whose TYPEDEF is GLOBAL. Two survivors in the one nearest element are still §2023:8.4.2.2.3 SR1 ambiguity. Because every global root is now bridged, a local root spelled like one takes a distinct C# member name (`CsNameScope.HeldOutside`, set before the unit's data division binds, over `LinkageBinder.InheritedMemberNamesOf` — every bridge member AND the root's own C# name, the STEM its derived members `_redef_` / `_scell_` / `__addr_` are spelled from, so a local REDEFINES or BASED root's backing or address pointer never re-spells a container's bridged one; a derived member is therefore spelled from the root's C# name, never its COBOL word — `NamingConvention.AddressCarrierName` takes the C# name). An `ADDRESS OF` a global name, or a BY REFERENCE operand naming one, taken in a CONTAINED program forces the cell in the CONTAINER, which owns the storage (`PtrBindBasedAndAddressables` scans the nested programs for this unit's GLOBAL names); the contained program's own scan resolves its heads through the same `PtrBindBasedAndAddressablesPass.ResolveStorageClaimHead`, which answers only an item of the head's own element (`DeclaringDepth` 0), because the inherited names are visible there before that pass runs and a second claim declared the container's `_scell_` / `_redef_` members again in the contained type (CS0102), and `DataBinder.ForceStringCanonical` refuses an inherited item outright (`ContainedGlobalStorageClaimTests`); and `ADDRESS OF` renders the cell the class names (`RedefinesClass.BackingCellCsName`), bridged or not.

### RECURSIVE programs and functions/methods need per-activation data; a `static class Program` cannot recurse or hold per-activation copies.

Make each program an instantiable class. RECURSIVE/function/method → new instance per activation; plain program → cached singleton (last-used persistence). Non-RECURSIVE re-entry while active → EC-PROGRAM-RECURSIVE-CALL. This forces instance-ization of the program-class shape now (today's static Program is replaced).

### Opaque ABI for dynamic CALL / cross-assembly: the caller cannot see the callee's LINKAGE to build typed args.

Uniform ICobolProgram.Call(CobolArgs) where CobolArgs is an ordered list of (PassMode, caller PicMeta, carrier) — the typed analog of the rejected ManagedPointer[]. Callee maps positionally onto LINKAGE items. Same-assembly + statically-resolvable + PIC-conforming calls specialize to a direct typed method (Run) as a fast path.

### GOBACK and EXIT PROGRAM terminate a unit differently by activation context — and the two statements DIVERGE in the not-under-a-caller (main) case.

Distinguish by BOTH the statement and the activation context (§2023:14.9.18.4 / §2023:14.9.14.4):
- In a CALLED program (under the control of a calling runtime element) GOBACK and EXIT PROGRAM both terminate the program and return control to the activator (§2023:14.9.18.4 GR2 / §2023:14.9.14.4 GR3); the activation result is the current value of the PROCEDURE DIVISION header RETURNING item (§2023:14.9.18.4 GR2), and a RAISING phrase stages its exception condition for the activator.
- In the MAIN program (not under the control of a caller) the two DIVERGE: GOBACK operates as a STOP statement and terminates the run unit (§2023:14.9.18.4 GR3 — a RAISING phrase is then ignored, and a WITH NORMAL/ERROR STATUS reaches the OS as the exit code); EXIT PROGRAM is treated as a CONTINUE — a no-op that falls through to the next statement, raising no exception condition even when RAISING is specified (§2023:14.9.14.4 GR2).

Mechanism (settled, SSOT §9.4 + §18 #10): GOBACK raises `ProgramReturn`; EXIT PROGRAM raises `ProgramReturn` ONLY while the unit is active as a callee (guarded on the `__asCalled` activation flag) and is inert otherwise. A `ProgramReturn` is caught at the unit's own activation/dispatch boundary: for a called unit it returns control (and the header RETURNING value) to the activator; for the main unit's GOBACK it returns to that boundary and the run unit then ends, the main-program status flushing as the process exit code. The distinct `StopRun` signal (`src/WiseOwl.Cobol.Runtime/Control/Signals/StopRun.cs`) is the run-unit-termination half (STOP RUN, and the STOP-status exit-code flush); `ProgramReturn` is the called-program-return signal, not a refinement of `StopRun`.

### CANCEL must reset a program to initial state on next CALL, close its open files, cascade to contained programs, and be a no-op for never-called/already-canceled or active programs.

Registry.Cancel(name) drops/marks the singleton for re-init (WS reset to VALUE on next CALL), runs implicit CLOSE on its open files (§2023:14.9.5.4 GR9), cascades to contained programs in reverse order (GR4), raises EC-PROGRAM-CANCEL-ACTIVE if active (GR5), no-ops if never-called/canceled (GR7); EXTERNAL data is NOT reset (GR8). GR5 is edition-dependent (`DialectBehavior.CancelRefusesEveryActiveProgram`, VCR row 7.66): the CANCEL statement passes `refusesEveryActiveProgram`, true from 2002 (any active program, the run unit's main included), false at 85, where §1985:X.5.3.4 GR5 refuses only a program called and not exited, so a CANCEL of the active main program, never called, is §1985:X.5.3.4 GR8's no action (`ProgramTable.Node.MainActive` tells the main activation from called ones; the main activation does not set the GR7 "called" mark).

### Arguments must be evaluated exactly once at CALL time (§2023:14.9.4.4 GR3a) even though carriers are lazy accessors.

Capture subscript/ref-mod bound expressions into locals BEFORE constructing carriers (e.g. `int _i=(int)I-1;` then close over `_i`), so re-evaluating the accessor inside the callee does not re-evaluate the COBOL subscript expression.

## Edge cases

- Transitive passing mode: at the CALL site the BY CONTENT and BY REFERENCE phrases are transitive across the following arguments until the next such phrase, defaulting to BY REFERENCE (§2023:14.9.4.4 GR5 — a Format-1 CALL has no BY VALUE); BY VALUE (only in the Format-2 program-prototype CALL) rides the argument-correspondence BY REFERENCE/BY VALUE transitivity (§2023:14.2.3 GR4). `CallArgumentBinder` threads all three, drop its byte emission. **The Format-1 narrowing:** §2023:14.9.4.2 Format 1 admits `identifier-2` only, so BY VALUE, OMITTED and a literal or expression argument, BY CONTENT or bare, on a CALL with no AS phrase and no program-prototype-name are COBOL9500 errors, with and without `--permissive` (D-CALLV), and at 85, which has no program-prototype CALL, the COBOL0900 of the construct the edition lacks. The narrowing is asked ONCE per argument, before any binder arm, by `CallArgumentSpellings.Format2OnlySpellingOf` (every `callArgument` alternative is named there, pinned by `CallArgumentFormatDriftTests`), and reported by ONE helper, `CallArgumentSpellings.Format1Narrowing`. The conforming spelling of an OMITTED argument to a separately compiled program is Format 2 with a REPOSITORY program-specifier, `CALL "P" AS P USING W OMITTED`.

**FORMAT 2'S ARGUMENT CLASSIFICATION — ONE reduction, then the mode (§2023:14.9.4.4 GR8 + GR9).**
GR8 — "An argument that consists merely of a single identifier or literal is regarded as an identifier or
literal rather than an arithmetic or boolean expression" — is a rule about EVERY Format-2 argument, not about
one spelling of one. A grammar fact makes it load-bearing, for CALL and INVOKE alike: `arithmeticExpression` subsumes
`dataReference` and every numeric literal. (The `{boolExprAhead()}?`-gated `booleanExpression` alternative takes only
an argument that is a boolean expression by its own tokens: the look-ahead reads one operand, §2023:8.8.2.)
`ActivationArguments.Reduce` is therefore THE reduction, shared by the BY CONTENT arm, the BY
VALUE arm, the keyword-less argument (reduced ONCE, before its shape is dispatched) and every INVOKE argument
(§2023:14.9.23.4 GR4 is the same sentence): it
recovers a sole `dataReference` from an
expression node and names a sole numeric literal. Only the residue binds as an expression. **It never unwraps a
grouping parenthesis:** GR8 asks what the argument CONSISTS of, so `(3)`, `(N)` and `((N))` are the arithmetic
expression §2023:8.8.1.1 names ("an arithmetic expression enclosed in parentheses"), bound as the computed operand it is
(`RelationConditionBinder.CompoundOperand`), and `(B"1")` is the boolean expression §2023:8.8.2 names ("a boolean
expression enclosed in parentheses"). Unwrapped, `(N)` would cross BY REFERENCE and the callee's store reach N. (A condition still unwraps them: `UnwrapBareBool` serves §2023:8.8.4.2.1, where
parentheses around a simple condition change nothing.) **The bound operand's
KIND then carries GR8's answer to every reader:** every lane — BY CONTENT, BY VALUE, keyword-less,
INVOKE, and a user-defined function's argument (§2023:8.4.3.2.4 GR5 asks the same "a literal, an arithmetic expression"
question, through `IntrinsicArgumentBinder.BindArgOperand`'s `activationArgument` leg) — binds the sole numeric literal, its
sign included (§2023:8.3.3.3.2 SR2), as a `BoundNumericLiteral`, and the residue as a `BoundComputedOperand`. No reader
recovers a literal from a bound expression: the expression binder drops grouping parentheses, so `(3)` binds to the
`BoundNumLiteral` 3 binds to, and the reduction that once did (`Gr8ArgumentLiteral`, deleted) took `(3)` for the
literal into a plain-group formal (§2023:14.8.2.2 SR2 refuses an expression there). A keyword-less
identifier or literal that reached the boolean node on a later argument's B-operator therefore takes GR9's mode
like any other; the boolean arm does not pass such an identifier BY CONTENT.

The MODE then comes from GR9, never from the copy-out: a keyword-less argument that meets §2023:14.9.4.3 SR3 is
identifier-2 and takes BY REFERENCE (9a1); one that does not — a literal, a constant-name (which §2023:13.10.4 GR1
substitutes a literal for), an object property, a function's temporary, an arithmetic expression — takes BY CONTENT
(9a2); and a BY VALUE formal makes it BY VALUE (9b) whatever the argument is (`CallBinder.Gr9NonIdentifierMode` for
every non-identifier shape; a keyword-less expression was hard-coded BY CONTENT and drew COBOL1687 against a BY VALUE
formal). §2023:14.9.4.3 SR20's carve-out is the object-property leg: "BY CONTENT may be omitted
when identifier-4 is an object property", so a bare property reference is a SENDING occurrence (SR17) and
`ObjectPropertyResolver.IsObjectPropertyReference` routes it to Content — binding it BY REFERENCE made
`BoundStores` classify the occurrence ReadWrite and invoke the §2023:8.4.3.9.4 SET accessor. SR23 ("literal-2 shall be
a numeric literal" when it OR ITS FORMAL carries BY VALUE) is `COBOL1762`, screened on both spellings and, for
a constant-name, on the literal §2023:13.10.4 GR1/GR2 substitutes.
- Bare argument resolution (§2023:14.9.4.4 GR9): a bare arg with a BY REFERENCE formal becomes BY REFERENCE if it is a valid receiving operand, else BY CONTENT (e.g. a literal/expression).
- **OMITTED / trailing-omitted argument (GR11–12), and FORWARDING one .** The
  carrier is Null; the §2023:8.8.4.8 omitted-argument condition IS `IsNull`; referencing an omitted formal outside
  the two sanctioned forms raises EC-PROGRAM-ARG-OMITTED **at the reference, in the callee** (checking off stays
  lenient with the documented benign-empty read — GR12 leaves the content undefined).
  ⛔ **THE RAISE IS THE REFERENCE'S, KEYED TO THE OWNING ELEMENT'S KIND.** §2023:14.9.4.4 GR12
  (program), §2023:8.4.3.2.4 GR8 (function) and §2023:14.9.23.4 GR10 (method) are one rule written three times, so it lives
  in one place per half. BIND: `OmittedArgumentBinder.MarkFormals` gives every formal's root `DataItem` an
  `OmittedFormalGuard` (the formal's `OmittedProbe` · `ActivatedElementKind` · name) — only when the compilation group can
  enable the kind's name at all, so a unit with no such >>TURN renders byte-identically — and every access-path
  builder roots through `PlaceBuilder.AddRoot` (the guard rides the root segment), so EVERY rendered reference (any verb, any operand,
  a subordinate, a REDEFINES view, a subscript or ref-mod position, a GLOBAL formal from a contained program) wraps
  its root in `OmittedFormal.Ref(ref …)` / `OmittedFormal.Carrier(…)`; and every statement queries >>TURN for
  `OmittedFormal.ConditionName(OmittedArgumentBinder.ElementKindOf(element))`, so the statement's §2023:7.3.25.4 scope sets the flag
  the guard tests. RUNTIME: `OmittedFormal` raises through the kind's checked helper
  (`Program`/`Function`/`OoArgOmittedError`); the omitted CALL carrier raises NOTHING. The
  name is queried at every referencing statement, never only around a CALL (as if the activator raised it); the carrier's read raises the function's own name, and a group formal's boundary copy and a method's
  copy-in local are checked. The presence member of a program/function formal is `__lnk{Uid}Omitted`
  (`OmittedProbe.Carrier.PresenceMember`, named from its Uid-keyed carrier; declared by `ProgramClassEmitter`), bridged under the same name into a contained program for a GLOBAL formal (`CallBridge`
  kind "presence"); a method's is its `__omittedN` parameter.
  GR12's exemption — *“except as an argument”* — and §2023:8.8.4.8.4 GR1c's TRANSITIVE omission are ONE emitted
  fact: `CallArgumentRenderer.WholeFormal` recognizes an argument that IS a whole formal parameter **by identity against
  the unit's own `LinkageFormal` items** (`ElementEmissionScope.Formals`) — never by a `__lnk` name match, which could
  only see a CARRIER-RESIDENT formal — and `CallArgumentRenderer.Forwarded` guards EVERY mode's carrier build with the
  incoming carrier's presence, so the forward neither reads the formal (a BY CONTENT snapshot is a read) nor
  loses its omitted state (a group formal's copy-in field always answers `IsNull` false). A SUBITEM, a
  subscripted reference and a reference-modified view are deliberately excluded: GR1c speaks of an argument
  that *is* a formal parameter, and referencing inside an omitted one is exactly the error GR12 states.
  ⛔ **A CALL's RETURNING item is a reference, raised at the CALL.** RETURNING identifier-3 is no
  argument and is identified "at the beginning of the execution of the CALL statement" (§2002:14.8.4.3 GR3a, §2023:14.9.4.4
  GR3a), but the result is stored by the ACTIVATED program's delivery, through a lazy carrier over the formal, inside an
  activation whose own checking scope the raise does not share (so the lazy guard would never fire). `CallSiteEmitter.EmitCall`
  therefore asks `PlaceFacts.RootGuard` of the RETURNING place (the same path-root guard every other reference is built
  through, so a subordinate of a group formal and a redefinition view answer as the formal does) and places
  `PlaceTree.OmittedReferenceRaise` right after the identification hoist; INVOKE's RETURNING store runs in the
  invoking statement, through the guarded path, and needs no early raise.
  ⛔ **The recognition and the presence test span EVERY activation ABI.** The presence fact is
  `Binding/Model/OmittedProbe` — `Carrier` (a program/function formal's null carrier) or `MethodFlag` (a method
  formal's `bool` presence parameter, OO_DESIGN D6) — and `ElementEmissionScope.WholeFormalProbe` recognizes a
  whole formal of EITHER kind (`Formals` for a program, `MethodFormals` inside a method body). `ArgumentFacts.Omitted`
  is the one rendering; the §2023:8.8.4.8 condition, `Forwarded` (CALL and user-defined-function arguments) and the INVOKE
  argument lowering all call it, so a CALL inside a method forwards an omitted method formal as the null carrier and
  an INVOKE inside a program forwards an omitted program formal as `true`.
- **User-defined-function arguments ride the same model (§2023:8.4.3.2.3 SR9, §2023:8.4.3.2.4 GR7).** `UdfBinder`
  binds `FUNCTION f(… OMITTED …)` to an `Omitted` `BoundCallArg` (the null carrier above) when the formal is OPTIONAL —
  `COBOL2238` otherwise — and admits fewer arguments than formals when every trailing formal is OPTIONAL
  (§2023:14.8.2.1), the callee's adapters answering a missing slot as omitted exactly as for CALL.
- **A function-identifier's arguments evaluate LEFT TO RIGHT (§2023:8.4.3.2.4 GR2).** A user-defined
  activation is a statement-scoped PRE-op, hoisted ahead of the statement that reads its result, so an earlier argument
  that merely reads state (an identifier, an arithmetic expression, an intrinsic result, a subscripted item) is not
  rendered AFTER a later argument's activation has changed it. ONE mechanism orders both function kinds:
  `OperandOrder.Window` is opened around an argument list by `IntrinsicBinder.BindIntrinsicCore` (the one point every
  intrinsic result passes) and by `UdfBinder.UdfActivate`, `IntrinsicArgumentBinder.BindArgOperand` records each operand with
  the pending pre-op range it registered, and when a LATER argument registered pre-ops every earlier argument whose
  value is read at the activation is stored into the §2023:14.9.25.4 GR1 intermediate result item
  (`SendingValueTemp.Materialize`) at the position its own argument finished binding. A literal, a compiler temporary
  and a BY REFERENCE identifier of a user function (§2023:8.4.3.2.4 GR6a: values are "made available … at the time control is
  transferred") are not frozen. A table(ALL) argument (§2023:15.3 AR14 is an argument of the list too: it is recorded where
  `IntrinsicArgumentBinder.TryBindAllArgument` builds it and held as a table of its elements (`SendingValueTemp.MaterializeTableAll`,
  `BoundHoldTableAll`; INTRINSICS_DESIGN.md). The operands of a statement are ordered by the same class (`OperandOrder.Sequence`,
  DESIGN-binder-bound-tree.md §3.10).
- Argument/parameter count mismatch → EC-PROGRAM-ARG-MISMATCH (when checking enabled) or diagnostic; a missing parameter behaves as omitted.
- **Argument DESCRIPTION conformance is ONE rule set, written once, for CALL, the function-identifier and INVOKE
  (§2023:14.9.4.3 SR25 / §2023:8.4.3.2.3 SR13 → §2023:14.8.2).** Wherever the activated
  element's PD header is known at BIND — the AS NESTED containment table, a program prototype's §2023:12.3.8.4 GR10a
  definition, or a function prototype (directly, or through a function-pointer's USAGE TO phrase) — the activating
  binder asks `ParameterConformance.CheckArgument` for every argument, and every rule it applies is the run-time
  CALL lane's own relation, `ArgumentConformance.CallArgumentViolation`, over the two descriptions
  `ActivationDescriptions` builds: §2023:14.8.2.3.2 / §2023:14.8.2.2 BY REFERENCE (rule 2's clause identity,
  rule 1's group sizes, §2023:8.5.1.12 variable-length compatibility), and §2023:14.8.2.3.3 / §2023:14.8.2.2 SR2 BY CONTENT /
  BY VALUE (2a COMPUTE for a numeric formal, 2b SET for an index item, 2c ANY LENGTH, 2d the whole §2023:14.9.25.3 MOVE
  question — SR1, SR2, SR6 / SR7 for a figurative constant, SR8, SR9, Table 16 — plus the class-pointer SET
  paragraph and §2023:14.8.2.2's strongly-typed sentence, which governs both modes). Two object references BY CONTENT
  are the one pair asked of the class table instead (`OoConformance.ObjectReferenceContentMismatch`: the SET table
  over the pair's class facts, a parameterized class's formal standing for the most favourable actual, and an
  ACTIVE-CLASS formal's conditions on the invocation). `ParameterConformance.ContentConformanceReason` describes
  the BOUND argument as the sending operand it is (`ActivationDescriptions.OfCallArgument` / `OfValue`) —
  identifier, boolean value, arithmetic expression, alphanumeric literal, numeric literal, figurative constant, and
  an intrinsic function-identifier by its RESULT category (§2023:15.4) — and an arithmetic expression into a formal that
  is not numeric is asked rule 2 d)'s MOVE question of its VALUE (a numeric sender on Table 16's noninteger row:
  edited into a numeric-edited formal, refused into an alphanumeric, national, group, pointer or object-reference
  one, verdict PB1936; `ArgText` crosses it through `Convert`, the numeric literal's twin) —
  and a constant-name needs no arm because §2023:13.10.4 GR1 has already substituted its literal. The verdict is COBOL1688 for a CALL and its twin
  COBOL2470 for a function-identifier, the same code the BY REFERENCE arm uses, because it is the same
  obligation. The same collaborator owns the bit-alignment proof (§2023:14.9.4.3 SR6/SR8 and §2023:8.4.3.2.3 SR14 —
  COBOL1683 / COBOL2471) and the BY VALUE class answer (§2023:14.9.4.3 SR22 / §2023:8.4.3.2.3 SR10 —
  `ValueArgumentClass`). ⚠ The function-identifier (`UdfBinder`) shares CALL's argument binding
  and its regime, so no non-conforming function argument aliases its formal silently. INVOKE (`InvocationArgumentBinder`) asks the
  same relation: BY REFERENCE through `InvocationArgumentVerdicts.ByReferenceArgumentVerdict` (the §2023:9.3.6 match, then §2023:14.8.2), BY CONTENT through `ParameterConformance.ContentConformanceReason` for every argument shape,
 so one argument gets one answer from all three activations and from the run-time CALL
  lane; a written nonnumeric literal is judged by its OWN category (a national literal does not move to an
  alphanumeric formal), a figurative / ALL literal under any category.
- **The activation OPERAND screens are shared by CALL and INVOKE.** §2023:14.9.4.3 and §2023:14.9.23.3 state
  two operand rules in the same words, and `ParameterConformance` checks both for either statement: the
  STORAGE-SECTION rule — a BY REFERENCE argument is "an address-identifier or … a data item defined in the file,
  working-storage, local-storage, or linkage section" (CALL SR3, INVOKE SR9) and the RETURNING item such a data
  item (CALL SR7, INVOKE SR11) — answered once from the resolved place by `Model/SectionDataItem` (a report's
  PAGE-COUNTER, a sum counter, DEBUG-ITEM, EXCEPTION-OBJECT and every compiler temporary are not; an object property
  is admitted by §2023:8.4.3.9.3 SR5/SR6) and reported by `ScreenSection` (COBOL1677 / COBOL2452). CALL's SR3 governs identifier-2
  whatever the BY phrase, so in the CALL that names no prototype a BY CONTENT operand owes it too: `CallOperandScreens.ScreenNoSection` refuses the
  operands that reach no place (a function-identifier, an inline method invocation, SELF, a counter), which the program-prototype CALL passes as
  identifier-4; and the
  BIT-ALIGNMENT proof (CALL SR6/SR8, INVOKE SR12 — COBOL1683 / COBOL2453). The keyword-less MODE TEST both
  general rules build on it — §2023:14.9.4.4 GR9a (Format-2 CALL) and §2023:14.9.23.4 GR6a (INVOKE): BY REFERENCE when
  the argument meets the section rule and is not factory/instance object data, BY CONTENT otherwise — is
  `MeetsByReferenceRules`, asked BEFORE the operand is resolved because the mode decides its role (receiving vs
  sending). A keyword-less object property therefore crosses BY CONTENT. So does LINE-COUNTER or LINAGE-COUNTER, by its value; an identifier
  that may receive (PAGE-COUNTER, a sum counter, object data) crosses so in an INVOKE, and in the program-prototype CALL has to have BY
  CONTENT written (§2023:14.9.4.3 SR20, COBOL9511). Through a UNIVERSAL
  receiver (SR6: BY REFERENCE only) the same operand is refused.
- **A function argument's passing manner is §2023:8.4.3.2.4 GR5's.** BY VALUE when the formal is BY
  VALUE; BY REFERENCE for "an identifier that is permitted as a receiving operand, other than an object property
  or object data item" — asked of `ReceivingOperandBinder.PermitsReceiving`, which consults the SAME prohibition table
  (`ReceivingFormBar` / `ReceivingPlaceBar`) the receiving chokepoint `ResolveReceiving` reports, so a CONSTANT
  RECORD item (§2023:13.18.15.3 SR2) crosses BY CONTENT and the function cannot overwrite the structured
  constant; BY CONTENT for every other shape — a literal, an arithmetic or boolean expression (the boolean rides
  CALL's `ContentBool` channel), a function-identifier (§2023:8.4.3.2.3 SR1), an object property or object data item.
  A character-valued intrinsic function-identifier crosses on the string channel (`CallArgumentRenderer.Arg`).
- **A figurative constant or ALL literal argument FILLS the formal's allocated record.**
  It is a literal (§2023:8.3.3.6.3 SR1), so it crosses BY CONTENT, and §2023:14.2.3 GR9's second branch — a NESTED or
  prototyped program, a method, a function — allocates "a data item with the same description and the same number
  of bytes as the formal parameter, where the maximum length is used if the formal parameter is described as a
  variable-occurrence data item" and MOVEs the argument into it; §2023:8.3.3.6.4 GR2 repeats the figurative to that
  record's character positions. ONE helper, `ParameterRecord.Fill`, renders the value for all three
  lanes (CALL and function through `ArgText`; INVOKE through `BoundInvokeArg.ContentFill`), at
  `FigurativeFillWidth` = the formal's text-crossing window (`BoundaryImageWidth`): an elementary non-numeric
  item's positions, an alphanumeric group's record image (an OCCURS DEPENDING group at its MAXIMUM, per GR9 — no
  run-time extent is involved), a bit / national group's as-if positions (§2023:14.8.2.1 NOTE), in the formal's own
  category for HIGH-/LOW-VALUE. Where GR9 gives no fixed record — no formal known (the FIRST branch: "of the same
  length as the argument"), a numeric formal (the COMPUTE reads the value), ANY LENGTH, DYNAMIC LENGTH — the
  figurative keeps its §2023:8.3.3.6.4 GR3 length (one character / one literal-1). A VARIABLE-LENGTH group formal
  (§2023:8.5.1.12) is not a fill case at all: §2023:8.5.1.12.1 bars a move into it from anything but a compatible group, so
  `ParameterConformance` refuses it at bind. It does not carry one occurrence into a group formal (`"*   "`).
- **A GROUP formal asks the WHOLE MOVE question.** §2023:14.8.2.2 SR2 makes a BY CONTENT argument's
  conformance that of "a MOVE statement with the argument as the sending operand and the corresponding formal
  parameter as the receiving operand", so a literal, ALL literal, figurative or numeric literal argument into a
  group formal takes `MoveTable16.Validity` — §2023:14.9.25.3 SR2 (a strongly-typed group accepts only its own type)
  and SR9 (a variable-length group only a compatible group) included — never a blanket "conformant". Its
  class-pointer / object-reference twin: such a formal takes §2023:14.8.2.3.3's SET paragraph, so a literal or any
  figurative but NULL is refused at bind (it would pass Table 16 and die at the callee's managed slot).
  ⚠ The §2023:14.8.2.3.3 rules were once PRIVATE to INVOKE, and
  the CALL lane therefore had no by-content screen at all while `CobolArgAdapt`'s converting views silently
  adapted whatever arrived; EXTRACTION, not a second copy, is what closed it. A CALL whose activated program the
  activating element holds no signature for — the DYNAMIC Format-1 lane, and a Format-2 CALL whose program-prototype
  §2023:12.3.8.4 GR10c resolves in the external repository — checks the COUNT and every argument's §2023:14.8.2 conformance at
  runtime (`BoundaryItem.ArgumentViolation`, the bullet below on the argument's description).
- **"The same PICTURE clause" is ONE identity.** Every identical-description rule — §2023:8.5.3.1,
  §2023:9.3.6 3), §2023:9.3.8.2.3 rules 3/6, §2023:14.8.2.3.2 rule 2, §2023:14.8.3.3 — carries the same two exceptions (currency
  symbols match iff their currency STRINGS do; period/comma symbols match iff DECIMAL-POINT IS COMMA is in effect
  for both source elements or neither), and both are facts of the DECLARING source element, not of the
  character-string. `PictureAnalyzer.Analyze` attaches `PicInfo.Clause` (`PictureClauseIdentity`) to every analyzed
  profile; the activation description's clause key carries it for every category (so `PIC A(5)` is not `PIC X(5)`), the §2023:8.5.3.1
  profile compare gets it through `PicInfo` record equality, and the non-PICTURE clauses ALIGNED / DYNAMIC LENGTH
  are clauses of that key and of the `DescriptionClauses` predicate the §2023:8.5.3.1 compare reads. ⛔ ALIGNED IS IN THESE LISTS FROM
  COBOL-2023 ONLY: §2002:8.5.3, §2002:9.3.7.1.2, §2002:14.7.1.2.1 and §2002:14.7.2.2, and §2014:8.5.3, §2014:9.3.6, §2014:9.3.8.1.2,
  §2014:14.8.1.2.1 and §2014:14.8.2.2, do not name it (`EditionInfo.ClauseIdentityComparesAligned`). It is therefore no text of the key but the
  description's `ActivationDescription.Aligned`, stated at every edition: ⛔ A DESCRIPTION AND A TYPE IDENTITY NEVER DEPEND ON THE EDITION OF THE UNIT THAT STATES THEM, and
  the edition of the statement that asks decides what is compared (`ConformanceClauses.ComparesStrongAndAligned`: at compile time the unit's, at run time the running
  element's). The identity of a type is a text of the facts every edition compares, and, when the type has more (STRONG, ALIGNED), a digest of the whole description
  (`TypeIdentityText`), which a 2023 statement compares and an older one leaves out. The rules
  that ask for "the same data description" (a property's pair, a prototype and its definition) compare it at every edition. The LOCALE phrase compares the external identification AS
  WRITTEN (`LocaleSymbol.SameExternalIdentificationAs` — literal values ordinal, a word case-insensitively), never
  the L1-normalized tag that selects the locale at run time.
  ⛔ The same fact governs how a picture is EDITED across the boundary (§2023:12.3.7.4 GR14b): a formal
  described by a class under DECIMAL-POINT IS COMMA is edited, de-edited and scaled with the comma as its decimal
  separator whatever the INVOKING unit says. Every such consumer reads `PicInfo.DecimalPointIsComma` (read off
  `Clause`), never `ctx.Data.DecimalPointIsComma` — `EmitCore.EditCfg(pic)`, `PicInfo.ReceiverScale()`
  (the one receiver-scale rule, which every emitter and binder site asks), `AlgebraicRanges.Of` and `ValueInitializer.EditedImageOfNumericValue` take the item, and
  the only CodeGen / procedure-binder readers of the unit's own mode are NUMVAL's
  parse mode, a date-time format literal and the literal image — each about what the unit itself wrote or runs.
- **A bit / national group is an ELEMENTARY item at the boundary** (§2023:14.8.2.1 / §2023:14.8.3.1 NOTE): it matches an
  elementary bit / usage-national item of the same position count (§2023:14.8.2.3.2 "Additionally" b)/c), §2023:14.8.3.3
  2)/3)) and never an alphanumeric group, and it CROSSES in the elementary alphabet — `BoundaryImages.BoundaryImage` /
  `BoundaryImages.BoundaryStore`'s as-if arm (AsBits/FromBits, AsNat/FromNat over the full allocation), which the program ABI,
  the method ABI (`MethodBoundary.Value` and the formal copy-in) and every INVOKE copy route through;
  `BoundaryFacts.BoundaryImageWidth` is its text width and it carries no §2023:8.5.1.12 layout.
- RETURNING a group item: an **image-form** group — every leaf `DataItem.ElementImageCapable`, i.e. character-stored OR any pinned numeric byte form (zoned DISPLAY, binary, packed, COMP-5, IEEE float, INDEX) — is carried; the caller temp deep-clones the description, data-name-1 of an OCCURS DEPENDING ON table included (`CompilerTemps.LinkDepending`), so the temp is used at its current length as a data item is, and the image crosses via AsImage/FromImage. **The length of a result is asked, never inferred.** A data-name-1 outside the RETURNING item is storage of the activated element, and the activating element sees a prototype, an interface's method or an overridden method, whose OCCURS clause the conformance rules do not compare (§2023:9.3.8.2.3), so neither side can tell where the other keeps its count or whether the other's table varies. An activation whose result temp has data-name-1 outside the group makes a `ResultLength` of its own (`ResultLengthNodes.AskLength`) and passes it: on the RETURNING item of a CALL or function (`CobolArg.Asked`), as the parameter `__resultLength` of a method (`OoSignatureNodes.TakesResultLength`, OO_DESIGN). Every activated element that ends with an occurs-depending RETURNING item answers the question it is handed with its count, its bounds and the length of one occurrence, wherever its data-name-1 is; one that ends in a dynamic-capacity table answers with the capacity (`ResultLengthNodes.AnswerLength`). The content crosses at the maximum length, the length the two sides share (§2023:14.8.3.2), and the asking side takes the part not in use, measured from the end, off its own table (`ResultLength.Occurrences`), into a count item of the temp (`CompilerTemps.ForResult`). No answer means the result has one length and is used whole. There is no state outside the activation, so a nested, recursive or abandoned activation cannot leave a count to another. An activation that need not ask passes null, which is all an elementary result or a fixed group costs (§2023:8.4.3.2.4 GR1; §2023:14.2.2 SR5 places no category restriction, and none on usage either). **A function's result temporary has NO category restriction at all:** FLOAT, BOOLEAN, INDEX, data-pointer, object-reference and every group shape (strongly typed, internal REDEFINES, variable length) are carried by the receiver's own crossing form (`ActivationCrossing.Of`), and `UdfBinder.UdfReturningResidue` with its per-shape COBOL1510 refusals is deleted. The boolean-expression channel reads a boolean-returning user function through `ConditionBinder` (a `BoundBoolRef` over the result temp) beside the intrinsic `BoundBoolCall`. What is NOT yet accepted is a function-identifier of class pointer / object / index as the SENDER of a SET statement or as a CALL USING argument (those binders classify a function-identifier as an arithmetic expression), which is a consumer routing matter of its own and not a property of the result temp.
- **A CALL's RETURNING item conforms by §2023:14.8.3.3, not §2023:9.3.8.2.3.** `ParameterConformance.ReturningConformanceReason` is the ONE returning-item half of the returning-items clause, asked by the Format-2 CALL and by INVOKE: two object references conform "as if a SET statement were performed" (§2023:14.8.3.3 rule 1) from the activated returning item into the activating one (a subclass-typed sender into a class-typed or universal receiver is legal; the superclass-into-subclass direction is refused), everything else keeps the description comparison. The run-time delivery (`CobolArgAdapt.StoreReturn<T>` over `ManagedPointer.TryAssign`) stores a subclass-typed result into a superclass-typed or universal carrier.
- **A numeric result keeps its content (§2023:14.6.5).** The receiver of CALL RETURNING and INVOKE RETURNING is stored as its image
  (`UsageCollectionPass`'s character channel). A function's result temporary has the storage form of the function's own item when the group compiles the
  function. The temporary of any other function (imported, a prototype's, a function-pointer's) is a runtime `FunctionResult`
  (`FormalCarrier.Result`) where a value does not tell the content (`ActivationCrossing.HoldsAnyCharacters`: DISPLAY, NATIONAL, PACKED-DECIMAL): it
  holds the value or the characters, as the function delivers one or the other, so a number crosses with no image made and no decode.
- **RETURNING delivery is TOTAL (§2023:14.9.4.4 GR4).** With no caller target the value is discarded —
  GR4 has no receiver. With one, `CobolArgAdapt.StoreReturn` **stores or raises**, never no-ops: legs exist for
  every `ElementType` the compiler emits (`long`/`ulong`/`Int128`/`UInt128`, `double`, `string`,
  `CobolVarGroup`, `ManagedPointer`, `ProgramPointer`, `CobolObject`), and a pair with no leg raises
  `CobolCallException("EC-PROGRAM-ARG-MISMATCH")` citing §2023:14.8.3 and §2023:14.9.4.4 GR3d. (The `double` leg exists, so a `USAGE FLOAT-LONG` returning item compiles.) A silent
  discard is the one outcome GR4's *“is placed into identifier-3”* excludes.
- **⛔ The RETURNING item crosses as a `CobolArg` — carrier AND description.**
  `ICobolProgram.Call(CobolArg[] args, CobolArg? returning)`: the activating element builds the returning item's
  `CobolArg` exactly as it builds a BY REFERENCE argument's (`CallArgumentRenderer.ReturningArg` over the one
  `PlaceDescription`), because its storage is the activating element's (§2023:14.2.3 GR6 NOTE 1) and the delivery,
  which runs in the activated element, needs the RECEIVER's shape. The activated element passes its SENDING
  item's description beside the content (`ActivatedFormalEmitter.ReturningDelivery`). **The delivery is a CONTENT
  transfer** — §2023:14.6.5: the result "is the content of the data item referenced by that RETURNING phrase" — under
  the one description a conforming pair shares (§2023:14.8.3.3 requires the same PICTURE and USAGE): a fixed-point
  item's native value lands in a native cell and, in an image-carried receiver, as its representation under the
  description (`NumericImage.FormatImage` — the value's C# text dropped the sign's over-punch); an image-carried
  item's STORAGE image lands as it stands in an image-carried receiver and decoded under the description
  (`NumericImage.ParseImage`, whose zoned arm answers for any content) in a native cell. The text leg does not re-parse
  the content as a C# number, which would ABORT the run unit whenever it was not a digit run (spaces). ⚠ A NATIVE cell
  holds a value, so content that is not a valid numeric representation reads as the value `ParseImage` gives
  it — the same residue every character view of a native numeric cell has. The character legs of a
  description-free sender (an alphanumeric item into a numeric receiver — a pair §2023:14.8.3.3 does not admit) still
  read the result's digit image, loud when there is none. An image-carried item's boundary text IS its storage,
  of every byte form, so `BoundaryImages.BoundaryStore` stores it as it stands (fitted) rather than
  decoding and re-encoding it, which lost exactly the non-digit content.
- **⛔ The RETURNING pair's CONFORMANCE on the dynamic Format-1 lane (§2023:14.9.4.4 GR3d, §2023:14.8.3.3).**
  The AS NESTED lane checks the pair at bind (COBOL1736); a CALL located by name at run time has no bind-time
  screen, so the check is a call-initiation one over facts BOTH sides state: `BoundaryItem(Num, Length, Description)` — a
  numeric item's `NumProfile`, a text-carried item's fixed character length and, where the check needs it, the item's
  whole `ActivationDescription` (below) — which the activating element sends on the
  returning `CobolArg` (`CobolArg.Length` beside `Num`/`Layout`; `BoundaryFacts.BoundaryLength` is the one measure, in
  `BoundaryImages.BoundaryImage`'s unit) and the activated unit REGISTERS beside its formal counts (`ProgramTable.Register(…,
  returning:)`, `BoundaryItemNodes.RegisteredReturning`). `ActivationConformance.Admit` first compares their PRESENCE: §2023:14.8.3.1 has a
  returning item in the activating statement "if and only if" the header has one, so a RETURNING item that states nothing (a pointer) is
  registered as an unstated one and a null registration means the header has none. It then compares them with
  `BoundaryItem.ReturningViolation` before the activation — when both sides state a description, §2023:14.8.3 whole
  (`ReturningConformance.CallReturningViolation`: the §2023:14.8.3.2 group rules, the §2023:14.8.3.3 clause identity and its ANY
  LENGTH rules 4 / 5, the one `ReturningConformance` core a universal INVOKE asks too); otherwise numeric-vs-character
  never conforms, two profiles conform when they state one PICTURE, SIGN and USAGE (`NumProfile.ConformsTo`), two
  lengths when equal, and an item that states nothing is not compared — and a violation is
  EC-PROGRAM-ARG-MISMATCH "if checking for it is enabled in both the activated program and activating runtime
  element" (`siteArgMismatchChecking && node.ArgMismatchChecking`, the same gate as the count check), with "the
  program call is not successful": the callee never runs and the receiver is untouched. **Unchecked**, the standard
  leaves the content to the implementor, and a text-carried receiver's string is its item's whole image, so every
  `StoreReturn` text leg stores into the receiver's OWN width (`FitToReceiver`: §2023:14.6.8.5's left-justified,
  space-filled, right-truncated alphanumeric alignment; a numeric receiver reads the value the sender held under its
  own description). Every unit registers its count facts, a unit with no formals included (zero formals is a count),
  and every activation arm — by name, through a program-pointer, through a function-pointer — passes the activating
  half of the gate.
- **⛔ The ARGUMENT's description at a CALL whose activated program this compilation group does not compile
  (§2023:14.9.4.4 GR3d, §2023:14.8.2; DESIGN-external-repository §4.2).** A dynamic Format-1 CALL and a
  CALL by data-name cannot ask §2023:14.8.2 at bind time;
  a program-prototype whose details GR10 b) took from a prototype definition, a GR11 b) / c) function and a pointer
  target were checked at bind time against a record of a program that is compiled elsewhere and may have been rebuilt
  with another signature since. Each of them is `BoundCallProgram.CalleeCompiledHere` false (only AS NESTED, GR10 a)'s
  definition named by the prototype, and GR11 a) / §2023:8.4.6.6's own definition are true), so the same `BoundaryItem`, one
  per FORMAL, carries the check to run time (`CallSiteEmitter.DescribesOperands`; `CalleeSignatureKnown` keeps deciding only
  whether the site landed its arguments itself, `CallSiteEmitter.LandsAtRunTime`). An activated FUNCTION is always
  §2023:14.8.2.3.2 rule 2's ("a function"), whatever program-specifiers the site states (`ProgramTable.Activate`). The DESCRIPTION is the
  `ActivationDescription` a universal INVOKE carries (OO deep-dive D10), built by the ONE builder
  (`ActivationDescriptions.OfCallArgument` / `OfPlace` / `OfValue` — a literal, a figurative constant, an expression and
  NULL are described as the sending VALUE §2023:14.8.2.3.3 rule 2 names), so no second description model exists. A unit that
  checks EC-PROGRAM-ARG-MISMATCH registers `formals:` at `ProgramTable.Register` (`BoundaryItemNodes.RegisterFormal`:
  length and description), the binder describes every operand of such a CALL (`BoundCallArg.Description`,
  `BoundCallProgram.ReturningDescription`), and a CALL site that checks it states them through ONE wrapper around every
  argument shape (`CallArgumentRenderer.Described`: `Length` and `Description`; a reference-modified argument's description takes
  the evaluated slice's positions, and a reference-modified RETURNING item's likewise, `CallArgumentRenderer.ReturningArg`), so an unchecked program's emitted text does not change. ONE length measure on both
  sides: `BoundaryFacts.ArgumentLength`, the item's BYTE-LENGTH (`DataItem.ImageWidth`). `ProgramTable.CallProgram`
  decides WHICH elementary rule applies — rule 2 for "a program for which there is a program-specifier in the
  REPOSITORY paragraph of the activating element", rule 1 otherwise — from the program it actually reached and the
  activating element's program-specifiers, which the describing site passes (`programSpecifiers:`), because a CALL by
  data-name or through a program-pointer can reach either. The same split decides §2023:14.2.3 GR9's crossing, so a site
  with no signature that passes an argument BY CONTENT or BY VALUE states them too, checking or not, and the boundary
  lands each such argument through its formal's registered carrier (see "When the caller cannot" above). It compares each pair with `BoundaryItem.ArgumentViolation`
  under the enabled-in-both gate, before the callee runs: `ArgumentConformance.CallArgumentViolation` answers every rule
  of §2023:14.8.2 — the object-reference and class-pointer paragraphs, §2023:14.8.2.2's strongly-typed, variable-length and
  alphanumeric-group sentences (the group core a universal INVOKE's bound method asks too), §2023:14.8.2.3.2 rule 2's clause
  identity BY REFERENCE and §2023:14.8.2.3.3's SET / COMPUTE / MOVE validity BY CONTENT and BY VALUE — and leaves rule 1's
  "same length" to `BoundaryItem.Length`. A GR10 c) prototype resolved through the external repository carries the
  entry's compile-time signature (DESIGN-external-repository §8.2 step 3), and the binder checks it as it checks any
  in-group prototype.
- CALL to a NULL program-pointer → EC-PROGRAM-PTR-NULL; unresolvable name → EC-PROGRAM-NOT-FOUND; both are activation failures and take the GR3h partition below.
- **The GR3h/GR3i partition of a failed activation, and the ACTIVATION BOUNDARY that makes it decidable.** §2023:14.9.4.4 GR3h routes a failure on THREE independent facts, and the emitted CALL expresses each one separately (`CallSiteEmitter.EmitCall`):
  1. **Which phrase is written.** Only ON EXCEPTION diverts — GR3h item 1 names it, and §2023:14.6.13.1.3 #1 admits only "a conditional phrase without the NOT phrase". A CALL carrying only NOT ON EXCEPTION is governed by item 2 or item 3 exactly as a phrase-free CALL is. (It formerly emitted the catch on *either* phrase and silently discarded the failure.)
  2. **Which family the condition belongs to.** Item 1 admits "any of the EC-PROGRAM or EC-EXTERNAL exception conditions"; every other condition the carrier can raise — today EC-FUNCTION-NOT-FOUND (§2023:8.4.3.2.4 GR6b) — takes item 2's second disjunct, i.e. the applicable exception processing statements, with no ON EXCEPTION escape. The partition is written once, as `CobolCallException.IsProgramOrExternal`, and the carriable name set once as `CobolCallException.CarriedNames` (kept equal to the raise sites by `CallExceptionCarrierDriftTests`).
  3. **Whether control had already been transferred.** GR3h speaks only of a program that "was not successfully called"; GR3i says that once it was, "the ON EXCEPTION phrase, if specified, is ignored". The CALL site cannot know this — the runtime does, so `ProgramTable.CallProgram` marks `CobolCallException.ControlTransferred` on anything escaping `inst.Call`, and every emitted arm filters on `!ControlTransferred`. The mark is monotone, so a failure deep in a call chain is an activation failure for exactly one CALL site and post-transfer for every site above it.
  Because the boundary is "escaped from `inst.Call`", GR3e's external-conformance check — an activation-ATTEMPT step that precedes GR3g's transfer — is hoisted OUT of the callee body onto the ABI as `ICobolProgram.DescribeExternals()`, which the boundary calls before `Call`. Every element with external items implements it, whether or not its group enables a check, since the element that checks can be another module's; under an activating element that checks nothing the boundary calls it once per run unit (`ProgramNode.ExternalsDescribed`). The main-program entry (`Activate`) calls it itself. §2023:14.8.4.1's ACTIVATING-element half is the CALL statement guard's EC-EXTERNAL checking flags (`EcCheckingEmitter.Gates`), read as `ExceptionEngine.ExternalActivatingMask` before the callee's checking scope opens and latched as `ActivatorExternalMask`; the flags are a saved-and-restored scope, so no failure path can leak them (the pending CALL-site mask register this replaced had to be zeroed by hand on every path). The INVOKE twin (§2023:14.9.23.4 GR7d) runs the same pairing in a method's prologue: `ExternalTable.DescribeAtMethodActivation` registers the containing factory's or object's external items with the METHOD's own mask (`OoMethodSymbol.ExternalCheckMaskHere`) and turns a violation into a `CobolFatalException` the INVOKE statement's guard selects on, as it does EC-OO-METHOD.
- ON EXCEPTION / ON OVERFLOW edition surface: `[NOT] ON EXCEPTION` is ANSI X3.23-1985 CALL Format 2 surface (CCVS-85 IC222A tests both phrases), valid at EVERY edition; `ON OVERFLOW` is the 74-carried synonym, valid 85–2014 and REMOVED at 2023 (`VERSION_CHANGE_REFERENCE.md` row 3 / E.2 item 1c → COBOL0882). Both spellings bind to the same phrase fields, so the GR3h partition above applies unchanged at 85. NOT ON EXCEPTION runs only on a successful, non-EC-propagating return (§2023:14.9.4.4 GR3i).
- Variable-occurrence (OCCURS DEPENDING ON) BY CONTENT arg: copy the maximum size; callee honors the DEPENDING-ON value (§2023:14.2.3 GR9).
- BASED item with no associated pointer (unallocated / after FREE): reference is undefined → IsNull guard; double FREE / use-after-free guarded.
- EXTERNAL items survive CANCEL (§2023:14.9.5.4 GR8) and are shared across all programs describing the same external name (§2023:8.6.7).
- COMMON nested program is callable by sibling contained programs (§2023:8.4.6.3); non-COMMON only by its direct container.
- Recursive COMMON program sharing state — deterministic, allowed.
- REDEFINES-a-pointer-as-bytes or writing a pointer to a file → ISO implementor-defined; reject as undefined (a managed ref cannot serialize to stable bytes).
- ADDRESS OF as a sending operand passed BY REFERENCE across a CALL (address-identifier, §2023:14.9.4.3 SR3-4) passes the carrier itself.
- **A character-carried formal has THREE length regimes, and `ActivatedFormalEmitter.FormalTextCarrier` is the one place
  they are distinguished.** ANY LENGTH (§2023:13.18.2.4 GR1) — the formal's length IS the argument's,
  fixed for the activation: the full-string view (`CobolArgAdapt.Text`, width sentinel −1). The length of an
  occurs-depending group argument is §2023:14.8.2.2's: "For an argument or formal parameter that is described as an
  occurs-depending group item passed by reference, the maximum length is used. For an occurs-depending group item passed
  by content, the length of the argument is determined by the rules of the OCCURS clause for a sending data item" — so
  BY REFERENCE the formal is the maximum length, BY CONTENT the current extent, zero making it a zero-length item
  (`BoundaryImages.ContentImage`; the INVOKE lane's BY CONTENT record is the same, `InvokeArgumentEmitter.GroupArgument`). DYNAMIC LENGTH
  (§2023:13.18.19.4 GR1/GR2) — the length VARIES during execution, minimum zero, maximum the LIMIT phrase:
  `CobolArgAdapt.DynText`, a full-string view whose store carries §2023:8.5.1.10.4's replace-and-truncate rule.
  Fixed — the declared width window (§2023:14.2.3 GR8: the callee touches only its formal's character positions).
  ⛔ **A VIEW IS NEVER BUILT OVER A VIEW.** A formal passed on BY REFERENCE is the same storage
  at every activation (§2023:14.2.3 GR8), so each of the three character views (`TextViews.Window`, `.AnyLength`,
  `.Dynamic`, the ONE builder, `Control/TextViews.cs`) records what it is (`ManagedPointer<T>.ViewTag`) and the next
  adaptation builds ITS view over the underlying carrier, composing the windows: a window of width w over a window
  (Trunc a, Width w1) is one window over the base with Trunc = min(a, w1), reading `Store(Trunc(B, ·), w)` and
  splicing `min(w, a, w1, |B|)` characters. A reference-modified part of a formal passed on is a view of the same
  cell (`TextViews.SliceCarrier`), its position taken once, when the CALL statement identifies it; a part of a formal whose argument is no cell (a
  dynamic-length item) is a view over the formal's carrier. Of every other formal the depth is one however many activations pass the formal on, so a
  deep recursion costs O(1) per access and ends in EC-PROGRAM-RESOURCES (§2023:14.9.4.4 GR3c rather than a .NET stack
  overflow. A native numeric cell's image arm is a window over the cell's image carrier, so it composes too.
  Witnessed by the golden `call_by_reference_formal_passed_on`.
  ⚠ The DYNAMIC LENGTH arm is not optional cosmetics: §2023:13.18.19.3 SR1 pins such an item's PICTURE at exactly ONE
  symbol, so falling to the fixed arm delivers a ONE-CHARACTER formal for every such crossing, in both passing
  modes. BY VALUE cannot reach the dynamic arm — §2023:14.2.2 SR2 admits only class numeric, message-tag, object or
  pointer BY VALUE.
- **An ANY LENGTH RETURNING item takes its length from the ACTIVATOR's receiver (§2023:13.18.2.3 SR3b,
  §2023:13.18.2.4 GR1b).** The RETURNING item is a plain callee field, so nothing in the argument adapters can size it;
  `ActivatedFormalEmitter.EmitCallMethod` seeds it before `__Activate()` with `CobolArgAdapt.ReturningSeed(__ret, fill, declared)`
  (n = the receiver's stated `CobolArg.Length`, else an ANY LENGTH / DYNAMIC LENGTH receiver's carrier length, else the
  declared PICTURE length for an activation with no receiver — docs/CONFORMANCE.md D-ALR1). The delivery needs no
  change: `FitToReceiver` already fits to the receiver's stated length (rule 5, "considered to match"), and an ANY LENGTH
  receiver stores at its own length. The binder side is the existing activation-mode relaxation of
  `ReturningConformance.CallReturningViolation` (rule 4 stays: an ANY LENGTH receiver needs an ANY LENGTH sender).
- SET ADDRESS OF on a LINKAGE item re-points the callee's formal mid-execution — the carrier field is reassigned; subsequent refs read the new target.

## Edition gating (G1 — four per-`--std` compilers in one executable)

Interprogram constructs vary heavily by edition. Every edition-varying construct carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they never SCOPE. At each `DialectLevel` (85/2002/2014/2023) the lacks-it diagnostic is a targeted `COBOL####` diagnostic — never a generic parse error. Every row gets (construct × edition) coverage per `docs/VERSION_TEST_MATRIX_DESIGN.md` (the (construct × edition) matrix; Phase 0 done); verify rows against `docs/VERSION_CHANGE_REFERENCE.md` (the 130-row edition-change checklist — 2002→2023 deltas ONLY; it has NO 85→2002 rows, so derive 85↔2002 gating from the 2002 standard) and the per-edition spec text.

- **All editions (85+):** CALL USING BY REFERENCE / BY CONTENT, CALL … ON OVERFLOW (removed at 2023 — below), CALL … [NOT] ON EXCEPTION (X3.23-1985 CALL Format 2 — CCVS-85 IC222A tests both phrases), CANCEL, nested/contained programs, COMMON / INITIAL, GLOBAL / EXTERNAL, EXIT PROGRAM.
- **2002+ (under `--std 85` reject with an "introduced in COBOL-2002" diagnostic):** CALL … BY VALUE AND the procedure-division-header USING BY VALUE phrase (twin registry rows `call-by-value-2002` / `pd-header-by-value-2002`); RETURNING (CALL and the PROCEDURE DIVISION header — the ISO §2023:14.9.18 GOBACK/EXIT PROGRAM carry NO RETURNING operand; a `GOBACK`/`EXIT PROGRAM` `RETURNING`/`GIVING` operand is an accepted vendor extension over that header-only mechanism, `GobackReturning2002`); OMITTED arguments + the omitted-argument condition; PROGRAM-ID … RECURSIVE (`program-id-recursive-2002`); the REPOSITORY PROGRAM entry — §2023:12.3.8.2's program-specifier (`repository-program-2002`, D6); program-prototype-names themselves (`program-prototype-name-2002`, §2023:8.4.6.8): CALL Format 2's bracket-omitted `CALL program-prototype-name-1` and CANCEL's third operand alternative. That spelling is written like identifier-1 and needs no REPOSITORY entry when it names the element's own or a containing program definition, so no recognition gate can see it: below 2002 `CallTargetResolver.ProgramPrototypeNamesExist` routes the word as identifier-1 (§2023:14.9.4.3 SR1, §2023:14.9.5.3 SR1), and a word that names no data item is the §2023:8.4.2.1 undefined reference, COBOL1639; LOCAL-STORAGE (`local-storage-section-2002`); GOBACK; USAGE POINTER / ADDRESS OF / SET ADDRESS OF; BASED / ALLOCATE / FREE; ANY LENGTH; and the whole EC-PROGRAM-* exception machinery (at `--std 85` CALL failures surface only via the ON OVERFLOW/EXCEPTION phrases / abnormal termination — no EC names, no `>>TURN`).
- **2014+:** `>>TURN` of EC-PROGRAM exceptions in a calling element is FLAG-02-flagged (`VERSION_CHANGE_REFERENCE.md` row 97).
- **2023:** CALL … ON OVERFLOW is REMOVED (row 3, E.2 item 1c) — reject at 2023, accept at 85/2002/2014; EXIT PROGRAM is archaic (rows 89/126) — flag at 2023; GOBACK gains the STOP-style status phrase (row 75) — 2023-only; EXTERNAL-item conformance exception checking is added (row 15).

## ISO citations

- ISO/IEC 1989:2023 §2023:14.9.4 CALL statement (formats 1/2, syntax rules, general rules — incl. GR3a args-evaluated-once, GR3b-h resolution + EC-PROGRAM-NOT-FOUND/PTR-NULL/RESOURCES/ARG-MISMATCH/RECURSIVE-CALL, GR3i NOT ON EXCEPTION, GR5 transitive BY CONTENT/BY REFERENCE (Format 1), GR11-12 OMITTED)
- §2023:14.2 Procedure division structure: §2023:14.2.2 SR1 (formal param = level 01/77 in LINKAGE, no BASED/REDEFINES), §2023:14.2.3 GR2 positional correspondence, GR4 transitive BY REFERENCE/VALUE, GR6-7 RETURNING (storage in caller), GR8 BY REFERENCE = same storage area, GR9 BY CONTENT = allocated copy then by-reference, GR10 BY VALUE = allocated value copy
- §2023:14.8.2 Parameters / §2023:14.8.3 Returning items / §2023:14.8.4 External items (conformance; EC-EXTERNAL-DATA-MISMATCH / FORMAT-CONFLICT / FILE-MISMATCH)
- §2023:14.6.2.3 Initial and last-used states of data (§2023:14.6.2.3.2 initial, §2023:14.6.2.3.3 last-used); §2023:14.6.2.4 initial state of object data
- §2023:8.6.4 Automatic/initial/static internal items; §2023:8.6.5 Based entries and based data items (ADDRESS OF, association lifetime); §2023:8.6.6 Common, initial, and recursive attributes; §2023:8.6.7 Sharing data items (EXTERNAL)
- §2023:14.9.5 CANCEL statement (GR3 initial state on next CALL, GR4 cascade to contained, GR5 EC-PROGRAM-CANCEL-ACTIVE, GR7 no-op never-called/canceled, GR8 EXTERNAL not reset, GR9 implicit CLOSE)
- §2023:14.9.3 ALLOCATE statement / §2023:14.9.15 FREE statement (managed dynamic storage; INITIALIZED)
- §2023:14.9.39 SET statement — pointer/address forms (SET p TO ADDRESS OF x; SET ADDRESS OF based-item TO p)
- §2023:14.9.14 EXIT statement (the EXIT PROGRAM format — archaic in 2023, Annex F.1 item 1). NOTE: ISO 1989 defines NO ENTRY statement — alternate entry points are a vendor extension outside `--std` conformance; if ever supported, gate as an extension.
- §2023:13.18.5 BASED clause; §2023:8.4.3 ADDRESS OF identifier; §2023:13.18.60.3 USAGE clause SR8–SR9 (program-pointer / data-pointer reference restrictions)
- §2023:8.4.6 / §2023:8.4.6.3 Scope of names / Scope of program-names (nested + COMMON visibility, program-name resolution)
- §2023:12.3.8 REPOSITORY paragraph — §2023:12.3.8.2's program-specifier general format, §2023:12.3.8.3 SR1/SR2/SR15 (the declaration rules), §2023:12.3.8.4 GR2 and GR10 a)/b)/c) (the externalized name and the three-arm resolution); §2023:8.4.6.8 Scope of program-prototype-names (D6)

## Open questions — ALL SETTLED (`DESIGN.md` §18 + the owner-approved cross-assembly probe)

- Program model — **SETTLED (§18 #8):** ONE `.g.cs` + ONE assembly per compilation; multiple/contained programs → one class each, side by side, with same-assembly direct CALL (the typed fast path everywhere). A per-unit/by-name separately-compiled `.dll` option is a later need and, when used, crosses the uniform opaque ABI (typed fast path unavailable across assemblies).
- Carrier name + representation — **SETTLED (§18 #12):** the carrier is the typed `ManagedRef<T>` (NOT the abandoned `byte[]`+offset+length form); the public name **`ManagedPointer`** is kept over the typed carrier (owner preference). The `feedback_one_mechanism_per_job` memory has been updated to the typed form.
- Cross-assembly dynamic CALL discovery — **SETTLED (owner-approved; `docs/rearchitecture/DESIGN-external-repository.md` §4.5, §11.2, slice 1 landed): the module record, one registration member per module, one registration set per run unit, and the sibling-assembly probe.** Every type a module emits lives in its one-segment namespace `Cobol.<S>` (`<S>` the assembly simple name made one identifier, `CsNames.ModuleNamespaceOf`), with every foreign name `global::`-rooted, so two COBOL assemblies never collide on a program class or on `__CobolModule`. The module carries `[assembly: CobolRepository(schemaVersion, runtimeVersion, callAbi, Registrar = "Cobol.<S>.__CobolModule")]` and ONE public registration member, `__CobolModule.EnsureRegistered`, whose body is `ProgramTable.RegisterModule(registrar, runtimeVersion, callAbi, Register)` over the private `Register` that performs the `ProgramTable.Register(...)` calls (the generated program classes stay `internal` — `Lowering/ProgramEmitter.cs::EmitModuleRegistrar`). `Program.Main`, the probe and a host composing a run unit all reach a module through it. `ProgramTable.RegisterModule` returns at once for a module already in the run unit's registration set; refuses a module compiled against another runtime MAJOR or call ABI (`RuntimeAbi.Skew`, DESIGN-external-repository §11.3, §15.4); and runs the registrar into a staging list it commits only when no outermost name of the module is already registered by another module (§2023:8.3.2.2 2): "Within a run unit, all instances of a given name that is externalized to the operating environment shall identify the same kind of entity or item"), so a module is registered whole or not at all. A refusal is EC-PROGRAM-NOT-FOUND naming the reason, and so is EVERY other registrar fault (a registrar that throws, the containee-before-container guard, a static storage object whose creation throws): `RegisterModule` classifies them itself and registers nothing of the module, so the probe, the emitted `Main` and a host's `EnsureRegistered` all see a `CobolCallException`. Outermost programs and functions are kept in one dictionary per kind keyed by externalized name (`ProgramCatalog._programs`, `_functions`), so rule 4, `EntryOf` and `FunctionAddressOf` are lookups. `ProgramTable.ResolveVisible`'s rule-4 fallthrough (and `EntryOf` / `FunctionAddressOf`) asks `RepositoryLocator` (DESIGN-external-repository §7.4) for the unit in `AppContext.BaseDirectory`: the file named after the program first (`PAY.dll` beside `PAY - Copy.dll` keeps working), and only on a miss the index every module carries in its `CobolRepository` record (a program whose assembly is not named after it is found too; two different assemblies carrying one name are a collision). The record (schema, runtime version, call ABI, registrar, `Units`) is read as metadata BEFORE anything is loaded, so a module of another schema, runtime major or call ABI is refused with its reason rather than loaded; only then is the assembly loaded into `AssemblyLoadContext.Default` and the registrar's `EnsureRegistered` invoked, and rule 4 retried once; probed names are cached hit-or-miss per name and kind (one probe per run unit). A directory with no file that could carry the name is the plain miss; every other failure (a file that does not load or is no assembly, no record or registrar, another schema, a version skew, a collision, a failing registrar, a refused module, a module that does not carry the name) is recorded and appended to the EC-PROGRAM-NOT-FOUND / EC-FUNCTION-NOT-FOUND message, and never escapes the activation. A registered program whose class or dependency the CLR cannot load or initialize when its instance is created is not located either (`ProgramTable.Create`: EC-PROGRAM-NOT-FOUND, EC-FUNCTION-NOT-FOUND for a function, with the loader's message), however early or late the CLR happens to load it. Spec basis: §2023:14.6.1 ("A run unit contains one or more runtime modules"), §2023:14.9.4.4 GR3b (the locate step is implementor-defined beyond §2023:8.4.6.3 name scope). The host-composed run unit (AOT/trimming) registers every module through its `EnsureRegistered` and the probe never fires (DESIGN-external-repository §11.4, §15.5): the probe is the one reflection of the runtime and sits behind the feature switch `WiseOwl.Cobol.Runtime.DynamicProbe` (`RuntimeFeatures.DynamicProbe`; on unless the application sets it false, which a native-AOT application must: AOT has no assembly loader by path, and a probe that reaches one is EC-PROGRAM-NOT-FOUND naming that), and with it off a CALL no registered module answers is EC-PROGRAM-NOT-FOUND saying so.
- A .NET host as the activator — **SETTLED (owner decision R48; DESIGN-external-repository §4.1, §4.3 "The exception contract"; docs/CONFORMANCE.md DOC-A.1-167):** a host activates through the D2 boundary like any caller — through the program's generated host entry (`Cobol.<S>.<NAME>.Call`/`Cancel`, `Lowering/HostEntryEmitter.cs`, DESIGN-external-repository §4.3), a generated CALLER that lands each value exactly into storage of its formal's description, renders the CALL lane's `CobolArg`s and decodes the write-back by the validity rule — `ProgramTable.CallProgram` with `callerPath: null` — an activator outside every program, so only §2023:8.4.6.3's outermost-program rule locates the program (`""` is a CALL written in a METHOD, which is contained in no program but runs inside the run unit). The null arm, `ProgramTable.CallFromHost`, is the run unit's OUTERMOST boundary, the host's counterpart of `RunMain`: a STOP RUN or a run-unit fatal (`ProgramTable.EndsRunUnitAbnormally`: `CobolFatalException`, `CobolImplementorFatalException`) reaching it ends the run unit — the §2023:14.6.11 actions and a new ambient run unit (`RunUnit.EndForHost`) — and leaves as the one documented `RunUnitEndedException(ExitStatus, Abnormal)`; a `CobolCallException` leaves as itself. The ending is recognized by an exception filter and the epilogue runs after the try statement, never in a catch block (the stack reason). `ProgramTable.Cancel` takes the same nullable `callerPath`. Witness: `conformance-test:HostRunUnitEndingTests`.
- Category-mismatch BY REFERENCE byte boundary — **SETTLED (§18 #1; SSOT §9.4):** the transient, never-persisted byte image IS the one sanctioned boundary for this narrow case (category mismatch is legal COBOL exercised by NIST — not a compile error); same-category stays 100% typed.
