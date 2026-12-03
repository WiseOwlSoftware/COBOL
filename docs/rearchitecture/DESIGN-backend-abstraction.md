# DESIGN — Backend Abstraction & the Backend-Neutrality Contract (dual codegen backends)

**Dimension:** The `ICodeGenBackend` seam made *real and enforced* — the precise, testable contract the bound tree /
`Place` must satisfy so a second codegen backend (direct CIL via Mono.Cecil) is droppable in **without touching the
frontend, binder, or bound tree**; the interface both backends implement; how both call the ONE
`WiseOwl.Cobol.Runtime`; the concrete additions each of PHASE-05/06/07 needs; and the executable **backend-contract
test** that fails the build if a bound node ever exposes C#.

**Status:** DESIGN (rearchitecture target). Author: backend-abstraction elevation pass. Date: 2026-07-07.

**Relationship to the existing plan — BUILD ON, do not contradict.** This document is the decision-complete
elaboration of the dual-backend goal the plan already names but under-weights. It **extends**:
- `DESIGN-codegen-backend.md` (§2.2 `ICodeGenBackend`, §2.3 structural `Place`, §3 `RuntimeApi`, §6 R5 neutrality
  test) — every decision here is compatible with that doc; where it adds detail it says so explicitly.
- `DESIGN-binder-bound-tree.md` (§3.3 "no lowered IR; semantic normalization on the bound tree") — this doc **adds
  the missing guarantee** that §3.3 states as intent but does not make enforceable: the bound tree carries **no C#**.
- `DESIGN-module-topology.md` (§2.1 deferred `WiseOwl.Cobol.BoundTree` assembly; Open Q4 "is a second backend
  scheduled?") — this doc answers **yes** (PHASE-16) and fixes the CIL backend's assembly home.
- `docs/DESIGN.md` §1.1 (the 5-phase pipeline; `--backend roslyn|cil`; "NO *shared* lowered IR"), §1.3
  (`Place` is "the ROSLYN backend's RENDERING of a backend-neutral structural resolution"), §18 #23.

**Upholds the four owner-locked invariants** (SSOT §1.2) and the dual-backend goal (`project_dual_backend_goal`,
SSOT §1.1/§18 #23): typed-native data only; native scaled-integer numerics; one PC dispatcher; idiomatic C# where
the construct allows — **plus** the fifth, elevated here to first-class: *the bound tree is backend-neutral, and that
neutrality is enforced by a test, not by convention.*

---

## 0. TL;DR — the decisions

1. **Neutrality is a CONTRACT with a test, not a comment.** Today the bound tree's own doc-comment claims neutrality
   (`BoundTree.cs:7-13`) while `Place` returns C# strings (`Place.cs:22-25`) and several `Bound*` statement nodes
   carry pre-rendered C# access-path strings (`BoundSearch` and `BoundIndexRef`, §1.3 L3/L4). §1 defines exactly
   what a bound node **MAY** and **MUST NEVER** contain and enumerates every current leak with its removal.
2. **`ICodeGenBackend` consumes an immutable `BoundCompilation` and produces a `BackendArtifact`** (§2) — the same
   seam `DESIGN-codegen-backend.md §2.2` declares, with the **shared vs per-backend** split made concrete: the
   exhaustive `IBound*Visitor<T>` interfaces, the bound tree, the ONE CLR name allocator `CsNames.Allocate` (§2.4),
   and a new backend-neutral `RuntimeMembers` catalogue are **shared**; the visitor *implementations*, the `Place` rendering, and all
   structure→branch lowering are **per-backend**.
3. **Both backends call the ONE `WiseOwl.Cobol.Runtime` through ONE ABI catalogue.** `DESIGN-codegen-backend.md §3`'s
   `RuntimeApi` (a C#-fragment-string façade) is **Roslyn-specific**; it is generalized here into a neutral,
   `nameof`-anchored `RuntimeMembers` (the typed list of runtime members) with two thin renderers over it —
   `RoslynRuntimeApi` (→ C# text) and `CilRuntimeApi` (→ Cecil `MethodReference`) — so a runtime rename breaks
   **both** backends at compile time, singular-pattern preserved.
4. **The second backend is Mono.Cecil, in its own assembly** `WiseOwl.Cobol.Backend.Cil` (§3.2) — recommendation with
   rationale over `System.Reflection.Emit` in §3.3. The seam-proof milestone (PHASE-16 Milestone 0) deliberately
   uses an **in-box** `System.Reflection.Emit` DISPLAY-only backend + a `NullBackend` so the seam is proven real
   **before** the Cecil dependency is taken.
5. **PHASE-05/06/07 each gain one concrete guarantee** (§5) so the IR is neutral and the seam is executably proven
   the moment `Place` goes structural — the neutrality can then never silently rot across phases 08–15.
6. **The backend-contract test** (§6) is the enforcement: a reflection + analyzer test that FAILS the build if any
   `Place` subtype or `Bound*` node exposes a `string`-returning render member or stores a raw C# identifier/path.

---

## 1. The backend-neutrality contract (the core deliverable)

The bound tree (`BoundCompilation`) is the **single semantic model both backends consume**. For a CIL backend to be
droppable in without touching the frontend/binder/bound tree, every fact a backend needs must be present in a
**target-independent** form, and no fact may presuppose C#.

### 1.1 What a bound node MAY contain (the pure semantic model)

- **Resolved symbols** — a `DataItem`, `FileModel`, `ReportModel`, `Condition88`, `IntrinsicSig`, `OoMethodSymbol`,
  a paragraph **pc index** (`int`), a `FileOpenMode`/`SetCapacityKind`/`CobolRounding` enum. References, not names.
- **A STRUCTURAL `Place` lvalue** — an accessor chain of `AccessSegment`s (root symbol + member steps + `BoundExpr`
  subscripts + a ref-mod `BoundExpr` span), per `DESIGN-codegen-backend.md §2.3` / `DESIGN.md §1.3`. The
  *structure* of the location, never its C# rendering.
- **Categories & scaled-integer numeric facts** — `PicCategory`, `Usage`, `StorageForm` (the P5 discriminator),
  fractional `Scale`, `ImageWidth`, `Real`/`Dec` flags. These are COBOL/`.NET-shape` facts (scale is compile-time
  metadata per SSOT §1.2 #2), target-independent.
- **Literal *values*** — a decoded string value (`BoundStringLiteral.Value`), or numeric **source text** kept for
  the backend to scale (`BoundNumLiteral.Text` `BoundTree.cs:93`, `BoundNumericLiteral.Text`). Source text is
  neutral: it is *data to be scaled*, and the scaling rule is identical for both backends.
- **Neutral runtime-data strings** — e.g. `EcStatementInfo.Location` (`BoundTree.cs:606-610`), the
  §2023:15.30.3-formatted `"element; para; line"` string. This is a **COBOL runtime datum** (it ends up in a program's
  last-exception state), not C# code — allowed.
- **Allocated CLR names** — the type, field and method names the module EMITS (`DataItem.ClrName`,
  `OoClassSymbol.ClrName` / `FactoryClrName`, `OoMethodSymbol.ClrName`, `BoundMethod.ClrName`,
  `RedefinesClass.BackingClrName` / `BackingCellClrName`, `CallExternalBacking`, `BoundInvoke.ClassClrName` /
  `MethodClrName` / `OwnerClrName`, `ModuleNamespace.ClrName`). They are decided ONCE, at bind time, by
  `CsNames.Allocate` (§2.4), and they are the module's ABI: a program compiled by one backend calls, and inherits
  from, a class compiled by the other only if both emit the SAME names (DESIGN-external-repository §4.5, kb/Work
  PB2104). A CLR name is therefore not a target decision of either backend, and a node may carry it. Its field says
  so: `ClrName`, never `CsName` (kb/Work PB4265).
- **Structured control-flow shape** — `BoundIf(cond, then, else)`, `BoundInlinePerform(control, body)`,
  `BoundOutOfLinePerform(startPc, endPc, control)`, `BoundParagraph.Sentences`. The structure both backends walk;
  each lowers it as far as its target needs (Roslyn: not at all; CIL: to branches, privately).

### 1.2 What a bound node MUST NEVER contain

- **C# fragment strings** — no `Read()`/`Write(rhs)` returning C# (`Place.cs:22-25`), no `"{Path} = {rhs};"`
  (`Place.cs:45`), no C# statement blocks (`RenamesPlace.Write` `Place.cs:124-138`).
- **.NET / runtime type names as text** — no `"CobolString.SpliceInto(...)"` (`Place.cs:101`),
  `"CobolNum.FormatDisplay(...)"` (`Place.cs:160`), `"{TablePath}.Capacity"` (`Place.cs:185`). Runtime members are
  referenced through the `RuntimeMembers` catalogue (§2.3), never spelled in a node.
- **C#-only spellings of a name, and C# text built from names** — a node may carry an allocated CLR name (§1.1), but
  never its C# SPELLING (the `@int` keyword escape — which is why the allocator refuses a C# keyword, §2.4), never an
  ACCESS PATH spelled from names (`__outer.X`, `carrier.Value`, `a.b.c`), and never the name of a C# METHOD LOCAL (a
  CIL method addresses its locals by slot, so a local's name is the Roslyn backend's alone). A local is referenced
  by its IDENTITY, a `MethodLocal` (`Binding/Model/MethodLocal.cs`): the binder's are `StatementLocal`s (the
  declaring construct's `StatementLocalRole` and an ordinal), and the Roslyn backend spells every one in
  `CodeGen/Roslyn/LocalNames.cs` (`LocalNames.Of`), its own locals being `CSharpLocal`s it makes itself (§1.3 L8,
  DONE). An access path rooted at a local starts at a `LocalRootSegment`; a `RootFieldSegment` holds only the CLR name
  of a MEMBER of the program class (kb/Work PB4380). A METHOD's own data is a local too: each level-1 LOCAL-STORAGE and
  LINKAGE root is a `MethodDataLocal` (`DataItem.ActivationLocal`) and a method Tier-B REDEFINES class's string backing a
  `MethodRedefinesBackingLocal` (`RedefinesClass.BackingLocal`), so a backend never infers slot versus field from an
  item's section and owner (kb/Work PB4416). The current leaks of this shape are §1.3 L4; L7, the access text, is removed. A field that carries a C# spelling or fragment is named for it
  (`CsName`, `*Path`, `*Field`), and the §6 contract test never classifies such a name neutral.
- **Roslyn `Syntax*` nodes or `using` decisions** — the `using WiseOwl.Cobol.Runtime;` / `using WiseOwl.Cobol.Runtime.IO;`
  choices (`ProgramEmitter.cs`) are a C#-source concern; a CIL backend has no `using`s. These live in
  the Roslyn backend, keyed off which `RuntimeMembers` members were referenced.
- **Format literals of the target language** — no C# escape/`SymbolDisplay.FormatLiteral` output stored on a node
  (that is a Roslyn-render step over a decoded value).

### 1.3 The current leaks (grounded) and how each is removed

| # | Leak (file:line) | Why it breaks a second backend | Removal |
|---|---|---|---|
| L1 | **`Place.Read()` / `Place.Write(rhs)` abstract C#-string contract** — `Place.cs:22-25`; every subtype hard-codes runtime text: `MemberPlace` `Place.cs:42,45`, `RedefViewPlace` `Place.cs:94,97-101`, `NumericImagePlace` `Place.cs:160-164`, `RenamesPlace` (a full C# block) `Place.cs:120-138`, `RefModPlace` `Place.cs:215-230`. | The lvalue's public API *is* "emit C#". A CIL backend cannot lower a string. | **P7 Step 11**: `Place` becomes structural (`AccessPath`/`AccessSegment` + `BoundExpr` subscripts); a Roslyn-side `PlaceRenderer` and a CIL-side `CilPlaceLower` own rendering. `Read/Write` deleted from `Place`. |
| L2 | **`DynTablePlace(string SendingPath, string ReceivingPath, …)`** — `Place.cs:58,67,70`: TWO pre-rendered C# path strings encoding OCCURS DYNAMIC read/write polarity. | Two C# strings; polarity baked as text. | Replace with a `DynTableSegment(BoundExpr OneBased, AccessDir Dir)` in the `AccessPath`; polarity is a render-time choice from `AccessDir` + operation (P7 Step 11 already sketches `AccessDir`). |
| L3 | **Bound STATEMENT nodes carrying C# access-path strings** — `CapacityRegisterPlace.TablePath` `Place.cs:176`; `BoundSetCapacity.TablePath` `BoundTree.cs:493`; `BoundSearch.IndexField / DependCount / DynTable` `BoundTree.cs:508-511`. | The *bound tree itself* (not just `Place`) presupposes a C# path — the leak `DESIGN-binder-bound-tree.md` does not guard. | Carry the **table `Place`/symbol** (a `CapacityRegisterPlace` holding a `Place Table`, per `DESIGN-codegen-backend.md §2.3`) and an index **symbol**; the backend renders `.Capacity`/the field. `BoundSetCapacity(Place Table, …)`; `BoundSearch(DataItem Index, …, Place? DynTable)`. **(Addition to P6 — §5.)** |
| L4 | **Storage-member text on bound and model nodes (OPEN)** — the index cells `BoundIndexRef.IndexField`, `SetIndexTarget.IndexField`, `BoundSearch.IndexField` (`Binding/Bound/BoundTree.cs`), `IndexDeclaration.Cell` and `PositionIndexCell.Cell` (`Binding/Model/Position.cs`); the data-address pointers `PositionPointerOffset.PointerField`, `PositionPointerDynBase.PointerField`, `RedefinesClass.BasedPointerField` and `BoundOdoExtent.BasedAddress`; the ALTER fields `BoundAlterEntry.AlterField` and `BoundGoToAlterable.AlterField`; a file's `FileModel.InstanceKeyField` (kb/Work PB3251); a factory class's `BoundSetObjectRef.SourceFactoryCs`; and, measured since the frozen data binding replaced the binder on the backend input (kb/Work PB2361), the storage tier's channels, cell backings and bridges (`StorageTierSlice.StaticRootFields`, `.StaticBasedBridgeAddrs`, `.StaticAddressableCells`, `.StaticIndexCells`, `.AddressableBackings`, `.BasedBridges`, `.AddressableCellOf`), the cell lifetimes keyed by cell field (`DataBindResult.CellLifetimes`, `.CellFieldsOf`) and the linkage root fields the emitter does not declare (`LinkageFacts.SuppressedRootFields`). (`BoundMethod` is not a leak: its `ClrName` is the method's allocated CLR name, §1.1.) | The node names a storage member by text instead of carrying the symbol it belongs to; a backend that lowers that storage differently has no symbol to start from. | Store the **symbol** — the index `DataItem` (SSOT §3.5: an index IS its 1-based occurrence field), the BASED item, the altered paragraph, the file, the class — and read its CLR name off it. **(Addition to P6 — §5.)** |
| L5 | **The backend seam — IN PLACE.** `ICodeGenBackend` (`CodeGen/ICodeGenBackend.cs`) is the ONE seam; `RoslynBackend : ICodeGenBackend` consumes the immutable `BoundCompilation` and performs no binding; `BinderDriver` produces the tree; `CSharpEmitter` is now only the bind-host facade whose `EmitBound` renders C# from the bound tree. | (Resolved — a second backend now has a defined `ICodeGenBackend` to implement against `BoundCompilation`.) | **DONE**: binding is extracted into the Binder phase (`BinderDriver` → `BoundCompilation`); `ICodeGenBackend` is materialized so the driver hands `BoundCompilation` to a selected backend. |
| L6 | **The backend input carries the binder and the parse tree** — (removed, kb/Work PB2361) `BoundUnit.Data`/`.Refs`, `OoClassUnit.Data`/`.Refs`/`.FactoryData`/`.FactoryRefs`, `BoundCompilation.InterfaceData` and `EmitContext.Data` held the `DataBinder` and the `ReferenceResolver`; (removed, kb/Work PB2398) `BoundUnit.Ctx` and `BoundCompilation.Tree`; the bound layer still DECLARES a binder, `StatementBinder` (`Binding/Bound/StatementBinder.cs`, namespace `WiseOwl.Cobol.Compiler.Binding.Bound`), whose member returns the parse tree (`Children`; `InputOutputStatement` left it for `Binding/InputOutputStatementForms.cs`, kb/Work PB6032); (removed, kb/Work PB2401) the OO symbols held parse contexts too (`OoClassSymbol.Ctx`, `OoInterfaceSymbol.Ctx`, `OoMethodSymbol.Ctx`, the class and interface `Expansion`), and the method's signature record held its bound declaratives (`OoMethodBinding.Declaratives`); (removed, kb/Work PB4319) the emitters encoded each unit's external-repository record at emit time through the binder-side `RepositoryCodec`; and (removed, kb/Work PB2403) the emitters asked the class table (`BoundCompilation.OoClasses`, `EcState.OoClasses`) and the binder's description builder and pair-mode relation (`ActivationDescriptions`, `OoConformance.SignatureDifference`) at emit time. | A second backend cannot form a `Place` or read a data fact without driving the binder and the ANTLR tree; §1.1 lists neither. | **`PlaceBuilder` is in the model layer and runs at bind time (DONE, kb/Work PB2375):** `Binding/Model/PlaceBuilder.cs` builds the `Place` of an item from the model and `IPlaceFacts` (two facts the binder implements), the `PlaceTablePass` (after the storage-form pass) fills each unit's `PlaceTable` (`BoundUnit.Places`, `OoClassUnit.Places`/`FactoryPlaces`) and every report CONTROL operand's `ReportControlModel.Place`, and the emitters read finished `Place`s: `UnitEmitters.Refs` and the emit-time `ResolveItem` calls are gone. What remains is the Format-2 table SORT, which windows its elements and keys at its own comparator's run-time element numbers (`PlaceTable.Window`, `.CurrentOccurrenceCount`: three call sites in `SortEmitter`, pinned at exactly those by `PlaceTableBoundaryDriftTests`, which also refuses any emitter that names `PlaceBuilder` or a by-item entry), so those positions are not known at bind time; **the frozen data binding in place of the binder (DONE, kb/Work PB2361):** `DataBindResult` (`Binding/Model/DataBindResult.cs`), made once per element by `DataBinder.Result` after the group tail (`ElementBinders.Freeze`), is what `BoundUnit.Data`, `OoClassUnit.Data` / `FactoryData`, `BoundCompilation.InterfaceData` and `EmitContext.Data` carry: the frozen forest, file and storage-tier slices (in `Binding/Model`), the report scope, the checking flags, `ConfigurationFacts`, `LinkageFacts`, and the answers the emitters asked the binder; the binders and resolvers stay on the bind session (`BindSession.Binders`); **the unit and compilation parse contexts are binder-side (DONE, kb/Work PB2398):** `BoundUnit.Ctx` is the bind session's `SourceMap` (`Of`, `NameOf`, read by the binders and the bind-time validation passes only), `BoundCompilation.Tree` is gone (the conformance pass walks `GroupBindContext.Tree`), and the `CSharpEmitter.Bind` facade that took the parse root is deleted, every caller binding with `BinderDriver.Bind`; **the OO symbols' contexts are binder-side (DONE, kb/Work PB2401):** `OoClassTable.Build` records each source class's, interface's and method's definition, and what made a class or an interface an expansion, in the same bind session `SourceMap` (`Of(symbol)`, `ExpansionOf`), the method's declaratives are on the class's bound program beside its statements (`BoundMethod.Declaratives`), its body is the data binder's (`OoDataBinder.BodyOf`), and the OPTIONS float-phrase factories are the binder's `FloatFormatPhrase`, so the symbols, `OoMethodBinding` and `OptionsModel.cs` name no parse context or bound node; **they are in the model (DONE, kb/Work PB2402):** with `NamingConvention`, `StandardMethod`, `OoFormal` and `OoMethodDataScope` in `Binding/Model`, the method's census and constant tables staying binder state (`OoClassTable.CensusOf(OoMethodSymbol)`, the class half's `ConstantEntryBinder`) ( `DESIGN-architecture-review.md` §8.1 and §8.3 (1), (4); kb/Work PB2293, and the waves PB2375, PB2361, PB2398); **the repository records are model data and the encode runs at bind time (DONE, kb/Work PB4319):** `RepositoryRecord` and its sub-records are in `Binding/Model`, `RepositoryPublication.Publish` writes each published unit's record at the end of `BinderDriver.Bind` (`BoundUnit.Record`, `OoClassUnit.Record`, `BoundCompilation.InterfaceRecords`, `PublishesSignatures`, `EntryUnits`), and `BoundUnit.RepositoryKind` replaced `RepositoryCodec.KindOf`, so the record crosses the seam as data and no emitter names the codec; **the OO answers are bound data (DONE, kb/Work PB2403):** `AdapterPair`, `OoStandardClasses` and the crossing-form predicates (`ActivationCrossing`) are in `Binding/Model`, `BoundCompilation` carries the defined interfaces and the imported types (`Interfaces`, `Imported`) in place of the class table, and `BackendAnswers.Write`, at the end of `BinderDriver.Bind`, writes the activation descriptions (`BoundUnit.FormalDescriptions` / `ReturningDescription`, `OoMethodBinding.FormalDescriptions` / `ReturningDescription`), the host entry's one-description formal pairs (`BoundUnit.FormalsOfOneDescription`), the RAISING phrase's resolved classes and interfaces (`RaisingObject`) and an external file's §2023:12.4.5.3 GR1 identity (`FileModel.SelectFingerprint`, `FileEntryIdentity.Of`), so no emitter names `WiseOwl.Cobol.Compiler.Oo` (the edges file has no `CodeGen → Compiler.Oo` row); `StatementBinder` moves to `Binding/Procedure` (kb/Work PB2347). |
| L7 | **C# access text built from names in the binder (DONE, kb/Work PB4320)** — a carrier-resident linkage formal's `DataItem.ClrName` was rewritten to `__lnk{Uid}.Value` (`LinkageBinder.CallBindLinkage`, `OoDataBinder.BindMethodData`); a path re-anchoring (`AccessPath.Reroot`, since deleted: a GLOBAL file's clause operands are bridged like a global root, kb/Work PB4454) joined `__outer.` / a container's class name onto `RootFieldSegment.CsField`; `LinkageBinder.GlobalBridgesOf` built each `CallBridge`'s path as `anchor + member` (`CallBridge.Field`, `.Path`) through `BoundUnit.AnchorOf`; `BoundUnit.ClassRef` joined nested class names with `.`; `MemberSegment.CsMember` held a runtime member's name (`StorageCell.Ref`) beside the CLR names; `SortBinder.SortMemberPath` joined a key's member names with `.` (`BoundTableSortKey.MemberPath`). | Each was a C# member-access expression, or a runtime member's spelling, in a field that should hold a name; a CIL backend has no `.Value` property access to lower from text, and `ClrName` was false for the carrier formal. | **Removed.** A carrier-resident formal keeps its name and carries its carrier as a fact (`DataItem.ResidentCarrier`); its access path is the carrier root then a `CarrierValueSegment`, and the guard's carrier pass-through is a flag (`OmittedFormalGuard.PassesCarrier`), not a prefix searched for in root text. A containing program's member is the contained class's own by a bridge, which carries the member's CLR name and its `ContainerAnchor` (`Instance(depth)` or `Static(class)`, decided by `BoundUnit.AnchorOf`; `CallBridge.MemberClrName`, `.Anchor`), so a root segment names no program. A cell-backed area's step to its backing string is a `CellBackingSegment`, so a `MemberSegment` holds only a member's CLR name (`MemberSegment.MemberClrName`). A sort key carries its member chain of items (`BoundTableSortKey.MemberChain`). The Roslyn backend spells each access (`PlaceRenderer.RenderPath`, `PlaceRenderer.RootStorage`, `PlaceRenderer.Anchored` for a bridge, the class reference in `ProgramEmitter`); `ModelAccessStructureTests` pins it, and the §6 contract test holds no L7 leak row. |
| L8 | **C# method locals in the model (DONE, kb/Work PB4321, PB4380 and PB4416)** — were `PositionLocal.CsName` and `LocalVector.CsName` (`Binding/Model/Position.cs`), `BoundReportVaryingRef.CsName` with `ReportVaryingModel.CsName` (`__kv{Uid}`), and the siblings the sweep found: `InitializeLoop.Var` (`__iniN`), `TableElementMove.Var` (`__vlmN`), `CorrespondingHoist.Local` with the anchor's `RootFieldSegment` (`__corrNs`/`__corrNt`), and the table(ALL) vectors `__allN`/`__holdN` the binders formatted; and three access paths `RootFieldSegment.CsField` rooted at a C# method local's name (kb/Work PB4380): the method arm's carrier local (`DataItem.ResidentCarrier`, a string set from `OoFormal.CarrierLocal` by `OoDataBinder.BindMethodData`), the Roslyn backend's hoisted cell (`PlaceIdentification.FreezeView`) and the element cell `ViewCursor.AtElementCell` was handed (`Binding/Procedure/PlaceCursor.cs`); and a METHOD's own data (kb/Work PB4416): its LOCAL-STORAGE and LINKAGE roots and its Tier-B REDEFINES backing are locals of the method, but `PlaceBuilder.AddRoot`, `PlaceBuilder.BuildBackingPath` and `OoEmitter.MethodRootPlace` rooted them at `RootFieldSegment(DataItem.ClrName)` / `RootFieldSegment(RedefinesClass.BackingClrName)`, the segment of a class member. | A local's name is a Roslyn decision; CIL addresses a local by slot. These were honestly named `CsName`, but they were a backend's names on a neutral node. | Each now carries a `MethodLocal`: a `StatementLocal(StatementLocalRole, Ordinal)` the binder makes, and a CORRESPONDING anchor's member paths start at a `LocalRootSegment`. The Roslyn backend spells them in `LocalNames.Of` (the binder's statement locals keep their former C# names; a method's carrier local is `__mlnk{Uid}`) and a CIL backend allocates a slot per identity. `MethodLocalIdentityDriftTests` refuses a local-named string on a `WiseOwl.Cobol.Compiler.Binding` type and a local's stem in binder source. Every root is a `RootSegment`, which carries the formal's omitted-argument guard: a `RootFieldSegment` holds only a CLR name (`MemberClrName`), and a local is a `LocalRootSegment` (kb/Work PB4380). A carrier-resident formal's carrier is a fact, `DataItem.ResidentCarrier` a `FormalCarrier` (`Member`, the program class's carrier member; `Local`, the method's carrier local, a `StatementLocalRole.MethodFormalCarrier` identity spelled `__mlnk{Uid}`), which makes its own root; the backend's hoisted cell and a recreation's element cell are `CSharpLocal`s on a `LocalRootSegment`. A method's data root carries its local's identity, `DataItem.ActivationLocal` (a `MethodDataLocal` over the root, set by `OoDataBinder.BindMethodData`), and a method Tier-B class its backing's, `RedefinesClass.BackingLocal` (a `MethodRedefinesBackingLocal`, derived: a stored class whose canonical is a level-1 method root); `PlaceBuilder.StorageRoot` is the one choice between a member root and a local root, and the Roslyn backend spells both identities by the storage's allocated CLR name, so the emitted C# is unchanged (kb/Work PB4416). `ModelAccessStructureTests` pins the carrier (`AMethodsResidentFormal_IsRootedAtItsCarrierLocalsIdentity`) and the method's data (`AMethodsDataRoots_AreRootedAtTheirLocalsIdentity`, every root of its fixture, with the area formal and object data as member roots), and the §6 contract test holds no L8 leak row. |
| L9 | **C# source text, runtime spellings and C# operators on the model and the bound tree (OPEN)** — the model's C# text (kb/Work PB3252): `PicInfo.ClrType`, `.DefaultInitializer`, `DataItem.ElementType` and `.FieldType` (C# type text), `ObjectRefDescriptor.ClrTypeName`, `OmittedFormalGuard.Presence` (a C# boolean expression), `.PresenceMember`, `OmittedProbe`'s `Carrier.CarrierField` and `MethodFlag.FlagParam`, and `HostType.CsType`, the C# type text `HostSurface.TypeOf` returns for a description (built on `PicInfo.ClrType`); and on condition and START nodes, the C# operator as text (`BoundRelational.Op` "the mapped C# operator", `BoundLogical.Op` `&&`/`||`/`^`, `BoundKeyedStart.Op`) and `BoundCodedSetClassCondition.Kind` (a runtime enum member's name). | §1.2's first two bullets: C# a CIL backend would have to parse back, and runtime names it would have to resolve from text. | Carry the fact (the PICTURE profile's fields, a relational-operator enum, the coded-set kind as the runtime enum value); each backend spells it, the Roslyn backend through `RuntimeApi`. Removed so far (kb/Work PB3252, first slice): `PicInfo.SignKind` is the runtime's `NumericSign` enum, read as the enum by every screen (one `PicInfo.HasSeparateSign`, one `PicInfo.ZonedWidth`), and persisted by the member's name only in the repository attribute; the `NumProfile` initializer is the backend's `RuntimeApi.NumProfileOf(PicInfo, SignEncoding)`; the HIGHEST-ALGEBRAIC carrier choice (§2023:15.43.4 RV2) asks `PicInfo.IsBinaryFloat`, not the carrier type's name. The pattern's removed member: `IntrinsicCarrierRules` keys its sets (`CrossAligningFunctions`, `SdidiQuotientFunctions`, `ExactParseFunctions`) and `AlignmentMayLeaveCarrier` on the intrinsic-function-name as its catalog row spells it (`IntrinsicSig.Name`: `"MOD"`, `"NUMVAL"`), never on a runtime body (`"ModScaled"`), and each backend spells the call (kb/Work PB4370); the §6 contract test holds them as COBOL words and `IntrinsicCarrierRuleKeyDriftTests` holds every key to its catalog row. |

L1/L2 are already scheduled by `DESIGN-codegen-backend.md §2.3` + PHASE-07 Step 11. **L3/L4 are NOT** — they live in
`BoundTree.cs` records the bound-tree design treats as neutral but which still carry C# path/identifier strings. §5
adds them to PHASE-06 explicitly. L5 (the P6→P7 seam extraction) is **DONE** — `ICodeGenBackend` is in place and a `BoundCompilation` crosses the backend boundary. L6 is **DONE** for what it names (kb/Work PB2293 is its record, closed with PB2375, PB2361, PB2398 and PB2401): no `BoundCompilation`, bound unit or `EmitContext` carries a binder, a resolver or a parse context. One residue stays a tolerated row of the architecture review's edges file (DESIGN-architecture-review §8.1), with its remover: the binder the bound layer still declares (`StatementBinder`, kb/Work PB2347). The emitter's call into the binder driver is gone: the external item identity is a model member, `DataItem.ExternalItemIdentity` (kb/Work PB2418, PB5069). L7 and L8,
the residue of the name-allocator correction (kb/Work PB4265), are **DONE**: the access text the binder built from
names is structure on the model now (kb/Work PB4320), and a method local is a `MethodLocal` identity on the node, an
access path rooted at one included, a method's own data among them (kb/Work PB4321, PB4380, PB4416). L4 and L9 are OPEN. Every member the OPEN rows name is a tolerated leak row of the §6 contract test, which refuses any text
member of the backend input it does not classify, so the rows can only shrink.

---

## 2. `ICodeGenBackend` — the seam (concrete)

### 2.1 The interface (as `DESIGN-codegen-backend.md §2.2`, restated for reference)

```csharp
namespace WiseOwl.Cobol.Compiler.CodeGen;

/// The ONE seam between the backend-neutral BoundCompilation and a target. NEVER binds.
public interface ICodeGenBackend
{
    BackendArtifact Emit(BoundCompilation program, BackendOptions options);
}

public enum BackendId { Roslyn, Cil }

public sealed record BackendOptions(           // what EVERY backend reads; nothing one target's (kb/Work PB4272)
    string OutputPath, string AssemblyName, EditionInfo Edition,
    bool EmitPdb = true, CompilationInputs? Inputs = null, IReadOnlyList<string>? RepositoryReferences = null,
    string? DocumentRoot = null);
// EmitPdb: a portable PDB beside the assembly with one sequence point per COBOL statement at BoundStatement.Span, every
// other code hidden; DocumentRoot: the directory the PDB names each document relative to, with '/' (the main source's), so
// the assembly is the same wherever the source tree lies (DESIGN-listing.md section 6.9, listing step 8). The names and the
// root come from ONE decider, SourceDocuments (RootOf, NameOf, and PathOf for every reader).

// A backend diagnostic is the front end's Diagnostic(Code, Severity, Message, SourceLocation? Location, Span): no Roslyn
// type crosses the seam (kb/Work PB4272); null Location names no position; it renders through Diagnostic.Render. A
// position in a COBOL file names that file by its full path (SourceDocuments.PathOf of the PDB document name against
// DocumentRoot), so the listing places it on its line (listing step 8, review round 1). One record
// serves every phase (DESIGN-listing.md section 6.3; the seam's former BackendDiagnostic was deleted by listing step 3).

public sealed record BackendArtifact(
    bool Success,
    IReadOnlyList<Diagnostic> Diagnostics,
    string? GeneratedSourcePath,               // .g.cs for Roslyn (always written); null for Cil
    string? AssemblyPath, IReadOnlyList<string> OutputFiles, bool Library);

public static class BackendFactory
{
    // Roslyn is in-assembly; Cil is resolved from the plugged WiseOwl.Cobol.Backend.Cil (§3.2) when present.
    public static ICodeGenBackend For(BackendId id, ICodeGenBackend? cil = null) => id switch
    {
        BackendId.Roslyn => new RoslynBackend(),
        BackendId.Cil    => cil ?? throw new NotSupportedException("--backend cil: WiseOwl.Cobol.Backend.Cil not loaded"),
        _ => throw new NotSupportedException(),
    };
}
```

- **The seam is Roslyn-free (kb/Work PB4272).** Nothing the contract names is a Roslyn type or a C#-only choice:
  each backend translates its own diagnostics into the front end's `Diagnostic` (`RoslynBackend.Neutral`, which renders the
  line Roslyn's own formatter renders), the driver reads only those, and the `.g.cs` is the Roslyn backend's own
  artifact rather than a seam option. The seam file, the model, the binders and the driver reference no
  `Microsoft.CodeAnalysis` type; the facts the model used to ask Roslyn (the identifier characters,
  `CsNames.IsIdentifierStartCharacter`/`IsIdentifierPartCharacter`, and the C# reserved keywords) it states, each
  pinned to Roslyn by a drift test (`RoslynFreeSeamDriftTests`, `CsNameReservationDriftTests`). The factory still takes
  the bind host until kb/Work PB2290 deletes it; PB4273 then makes a Roslyn use outside the Roslyn backend a build error.
- **Consumes:** the immutable `BoundCompilation` (P6 result) — units, the OO class model, the `SymbolTable`, and
  structural `Place`s — plus `BackendOptions`. **Performs no binding** (binding is the Binder phase's job —
  `BinderDriver` produces the `BoundCompilation`, per `DESIGN-binder-bound-tree.md §3.1`).
- **Produces:** a `BackendArtifact` (success + diagnostics + optional `.g.cs` path + assembly path). Roslyn writes a
  `.dll` + `.runtimeconfig.json` (via `AssemblyPackager`); Cil writes a `.dll` + `.runtimeconfig.json`
  + `.pdb` via Cecil.

### 2.2 Shared visitor vs per-backend visitor

**Decision: the visitor *interface* is shared; the *implementation* is per-backend.** The exhaustive
`IBoundStatementVisitor<T>` / `IBoundExprVisitor<T>` / `IBoundConditionVisitor<T>` / operand + bool visitors are
source-generated from `[BoundNode]`. Those interfaces + the generated `Accept<T>` + the sealed hierarchy are the
**shared model walk**. Each backend implements them once:

| Concern | Roslyn (P7) | Cil (PHASE-16) |
|---|---|---|
| statement dispatch | `StatementEmitter : IBoundStatementVisitor<bool>` | `CilStatementEmitter : IBoundStatementVisitor<CilFlow>` |
| numeric expr | `ExpressionRenderer : IBoundExprVisitor<NumX>` (C# text) | `CilExpressionEmitter : IBoundExprVisitor<CilVal>` (IL stack) |
| condition | `ConditionRenderer : IBoundConditionVisitor<string>` | `CilConditionEmitter : IBoundConditionVisitor<CilBranch>` |
| lvalue | `PlaceRenderer` (structure → C# read/write) | `CilPlaceLower` (structure → ldfld/stfld/ldelema…) |
| control flow | preserves structure (`if`/`while`/`switch`) | private structure→branch lowering (SSOT §1.1: **NOT** a shared phase) |

The **exhaustiveness guarantee is inherited for free**: a new `BoundStatement` leaf is a compile error in *both*
`StatementEmitter` and `CilStatementEmitter` — the source generator forces every backend's visitor to add an arm.

### 2.3 One runtime, one ABI catalogue — how both backends call `WiseOwl.Cobol.Runtime`

`DESIGN-codegen-backend.md §3`'s `RuntimeApi` returns **C# fragment strings** — correct for Roslyn, useless for Cecil
(which needs `MethodReference`s). To keep the singular-pattern rule (`feedback_one_mechanism_per_job`) across two backends,
split it into a **neutral catalogue** + two thin renderers:

> **Amended 2026-10-07 (DESIGN-architecture-review §8.3 (9), R1 Draft 3):** the catalogue is named `RuntimeMembers`, not
> `RuntimeAbi`. The owner-approved `DESIGN-external-repository.md` (2026-10-05, the later decision) has the RUNTIME
> declare `RuntimeAbi` (its `Version` and `CallAbi`, read by `ProgramTable.RegisterModule`), and two types of one name
> would meet in every emitter that has `using WiseOwl.Cobol.Runtime` (CS0104). Nothing else in this section changes.

```csharp
// SHARED (WiseOwl.Cobol.Compiler) — the ONE typed description of the runtime ABI, nameof-anchored.
public static class RuntimeMembers
{
    // Each member is a typed descriptor: declaring type + method name + arity, anchored to the real symbol so a
    // runtime rename is a COMPILE error here (the single codegen↔runtime contract, for BOTH backends).
    public static readonly RuntimeMember NumStore        = M(typeof(CobolNum),    nameof(CobolNum.Store));
    public static readonly RuntimeMember NumFormatDisplay= M(typeof(CobolNum),    nameof(CobolNum.FormatDisplay));
    public static readonly RuntimeMember StrRefMod       = M(typeof(CobolString), nameof(CobolString.RefMod));
    public static readonly RuntimeMember StrSpliceInto   = M(typeof(CobolString), nameof(CobolString.SpliceInto));
    // … one per emitted runtime member (~60) …
}
public sealed record RuntimeMember(Type Declaring, string Name /* + arity/overload key */);
```

```csharp
// PER-BACKEND renderers over the ONE catalogue:
internal sealed class RoslynRuntimeApi(EmitContext ctx)   // → C# fragment strings
{ public string NumStore(string expr, string profile) => Call(RuntimeMembers.NumStore, expr, profile); /* $"CobolNum.Store(…)" */ }

internal sealed class CilRuntimeApi(ModuleDefinition mod) // → Cecil MethodReference (resolved once, cached)
{ public MethodReference NumStore => Import(RuntimeMembers.NumStore); }
```

Both derive their target-specific form from the SAME `RuntimeMembers` descriptor, so a runtime member rename breaks the
catalogue's `nameof` at compile time and both renderers with it. This **reconciles** `DESIGN-codegen-backend.md §3`:
the Roslyn `RuntimeApi` stays (renamed `RoslynRuntimeApi`), now sourced from `RuntimeMembers`; the CIL backend gets its
own resolver for free.

### 2.4 The one CLR name allocator — `CsNames.Allocate`

> **Amended 2026-10-31 (kb/Work PB4265):** this section specified a shared `NameMangler` applied at RENDER time, with
> no name ever stored on a node. The owner-approved `DESIGN-external-repository.md` (2026-10-05, the later decision)
> made the emitted names an ABI allocated at BIND time, and the code follows it; this section, §1.1, §1.2, L4, §4,
> §5 and §6 assertion 2 now state that design.

Every name the module EMITS for a COBOL word — the record structs' members, the program class's roots, the REDEFINES
backings and cells, the OO classes, interfaces and methods, the host-entry classes, the published records and their
members — is decided ONCE, at bind time, by ONE function, `CsNames.Allocate(baseName, scope)`
(`Binding/Model/CsNames.cs`; DESIGN-external-repository §4.5, kb/Work PB2093, PB2098): the base
(`DataItem.Sanitize`: the word's characters made identifier characters by an injective mapping, a leading digit
prefixed with `_`) when it is free, else the smallest free `_2`, `_3`, …, against a scope SEEDED with every name the
scope already holds. Both backends read the allocated name off the model and emit it unchanged, because the names are
an ABI: another compilation unit, another assembly and a host bind to them, and a CIL-built module must expose the same
names as a Roslyn-built one (kb/Work PB2104). A per-backend name mangler applied at render time would be the defect.

**A CLR name is never a C# keyword (kb/Work PB4265).** Every scope kind is seeded with
`CsNames.CSharpReservedKeywords` (written in the model, which references no Roslyn, and pinned to Roslyn's
`SyntaxFacts.GetReservedKeywordKinds` by `CsNameReservationDriftTests`; kb/Work PB4272), so a
lowercase data-name `int` is allocated `int_2`. The allocated name is then the same text in the metadata and in the
generated C#, needs no `@` spelling anywhere, and stays a valid identifier when a prefix or suffix is joined to it
(`_redef_int_2`). The `@int` escape it replaced was a C#-only spelling on the model, and the names derived from it
(`_redef_@int`, `__cap_@int`, `__sum_@int_1`) were refused by the C# compiler. A CIL backend loses nothing: `int_2` is
an ordinary CLR name. The imported-type-name seed is the same kind of rule: harmless to CIL, required by the C# the
Roslyn backend writes, and therefore part of the shared ABI rather than a per-backend rename.

**The one name not allocated is the module namespace** (`CsNames.ModuleNamespaceOf`, `Cobol.<S>`): an assembly
simple name is the user's, so `class.dll` keeps the namespace `Cobol.class` in metadata, and the Roslyn backend
writes its C# spelling, `namespace Cobol.@class;` (`CsNames.CSharpNamespace`). Synthesized names whose prefix
no COBOL word can spell (`__`-prefixed temporaries, `_T_n` struct types, `_P_n` profiles) are formed by
`NameAllocator` and `NamingConvention` from a prefix and a unique stem, and are CLR names on the same terms.

What stays per backend is the spelling of things that are not ABI: a method local's name (§1.3 L8; the Roslyn
backend's `LocalNames.Of` spells each `MethodLocal`) and the access text a renderer forms from the names (§1.3 L7).

---

## 3. The two concrete backends

### 3.1 `RoslynBackend` (default, primary) — reconciled with `DESIGN-codegen-backend.md`

Unchanged from `DESIGN-codegen-backend.md`: **string emit stays; SyntaxFactory rejected** (§2.1 there) — readable
`.g.cs` is owner-locked (SSOT §1.2 #4). `RoslynBackend : ICodeGenBackend` drives `ProgramEmitter` per unit over an
immutable `EmitContext`, renders via `PlaceRenderer`/`ExpressionRenderer`/`ConditionRenderer`/`RoslynRuntimeApi` to a
`CodeWriter` text sink, compiles with `CSharpCompilation` (cached framework refs), and
hands packaging to `AssemblyPackager`. It is the **only** owner of C# syntax knowledge. This document changes nothing
about it except: its runtime-call rendering routes through `RoslynRuntimeApi` **over `RuntimeMembers`** (§2.3).

### 3.2 `CilBackend` (future-additive) — assembly home

`CilBackend : ICodeGenBackend` lives in a **NEW assembly `WiseOwl.Cobol.Backend.Cil`** that references
`WiseOwl.Cobol.Compiler` (for `BoundCompilation` + `RuntimeMembers` + the visitor interfaces), `WiseOwl.Cobol.Runtime`
(metadata, to import `MethodReference`s), and the `Mono.Cecil` NuGet. **Rationale for a separate assembly** (answers
topology Open Q4): the whole point of the CIL backend is "*no Roslyn dependency*"; symmetrically, Roslyn-only callers
should not carry the `Mono.Cecil` dependency. Isolating Cecil in a leaf backend assembly the CLI plugs into
`BackendFactory` keeps the default path Cecil-free and the core compiler backend-agnostic. It does its **own private**
structure→branch lowering (SSOT §1.1) — no shared lowered IR.

### 3.3 Mono.Cecil vs System.Reflection.Emit — recommendation

**Recommendation: Mono.Cecil** for the production `CilBackend`; **System.Reflection.Emit** for the throwaway
seam-proof only (§ PHASE-16 Milestone 0).

| Axis | Mono.Cecil — **CHOSEN** | System.Reflection.Emit |
|---|---|---|
| Persisted `.dll` on disk (must match Roslyn's `AssemblyPath` output) | ✅ native — writes a full PE to a path | ⚠ only since .NET 9 `PersistedAssemblyBuilder`; pre-9 was in-memory only |
| **Debug symbols (PDB)** — the decisive factor | ✅ full portable-PDB / sequence-point control | ✗ `PersistedAssemblyBuilder` has essentially no usable sequence-point/PDB story on .NET 9/10 |
| Explicit metadata control (cross-assembly refs for EXTERNAL/GLOBAL FDs + cross-CALL; OO type hierarchies) | ✅ inspectable, hand-authored metadata | ⚠ more constrained; newer persisted API, less battle-tested |
| Startup / AOT for the *emitted* program | ✅ plain assembly, no Roslyn | ✅ plain assembly |
| Licensing | ✅ MIT | ✅ in-box (.NET Foundation) |
| Maturity for a "decades-sustainable, commercial-quality" compiler (SSOT north star) | ✅ industry standard for IL authoring (Unity, ILSpy-adjacent, obfuscators — the owner's own Demeanor domain) | ⚠ persisted-builder path is new as of .NET 9 |
| Dependency cost | one external NuGet, **isolated** to `WiseOwl.Cobol.Backend.Cil` | none (in-box) |

The single external NuGet is an acceptable, isolated cost; the **PDB gap** is the decisive disqualifier for
Reflection.Emit as the production backend (a compiler must be able to emit debuggable assemblies). The SSOT already
names Cecil (§1.1). The seam-proof deliberately uses **in-box Reflection.Emit** precisely so the seam is proven real
**before** the Cecil dependency is added — a cheap, dependency-free proof that `ICodeGenBackend` and the neutral tree
are genuine.

### 3.4 Shared vs backend-specific — the summary

- **Shared** (`WiseOwl.Cobol.Compiler`, consumed by both): the frontend, the binder, `BoundCompilation` + the sealed
  bound hierarchy, the structural `Place`/`AccessSegment`, the source-generated `IBound*Visitor<T>` interfaces + the
  exhaustive `Accept<T>`, the `RuntimeMembers` catalogue, the ONE CLR name allocator (`CsNames.Allocate`, §2.4), the
  ONE `WiseOwl.Cobol.Runtime`.
- **Backend-specific**: the visitor *implementations* (text vs IL), `PlaceRenderer` vs `CilPlaceLower`, the
  runtime-call renderer (`RoslynRuntimeApi` vs `CilRuntimeApi`), the control-flow lowering (Roslyn preserves;
  Cil branches privately), the assembly writer (`CSharpCompilation` + `AssemblyPackager` vs Cecil `ModuleDefinition`
  + PDB writer), and `.g.cs` (Roslyn only).

---

## 4. Module changes (current → target)

Consistent with `DESIGN-module-topology.md §2.1/§2.3` (which already homes `Backend/RoslynCompiler.cs` +
`AssemblyPackager.cs`, and defers the second-backend assembly). Adds only what the dual-backend goal needs beyond
what P7 already lists.

| Action | From → To | Why |
|---|---|---|
| create | `CodeGen/ICodeGenBackend.cs` (`ICodeGenBackend`, `BackendId`, `BackendOptions`, `BackendArtifact`, `BackendFactory`) | The seam (also in P7 Step 1 / `DESIGN-codegen-backend.md §2.2`). |
| refactor | `RoslynBackend` → `RoslynBackend : ICodeGenBackend` consuming `BoundCompilation` | The default backend behind the seam; owns all C# syntax. |
| create | `Model/RuntimeMembers.cs` (neutral catalogue) + `CodeGen/Roslyn/RoslynRuntimeApi.cs` (was `RuntimeApi`) | ONE runtime ABI for BOTH backends (§2.3); generalizes `DESIGN-codegen-backend.md §3`. |
| exists | `Binding/Model/CsNames.cs` (`CsNames.Allocate`, the seeded `CsNameScope`s) — the ONE allocator of the CLR names both backends emit | §2.4; no per-backend name mangler is created. |
| refactor | `Binding/Model/Place.cs` `Read()/Write()` strings → structural `Place` + `AccessSegment` | L1/L2 removal (also P7 Step 11 / `DESIGN-codegen-backend.md §2.3`). |
| refactor | `BoundTree.cs` C#-text node fields (`BoundSearch.IndexField`; `BoundIndexRef.IndexField`; `SetIndexTarget.IndexField`) → symbol/`Place` references; the binder's C# access text (§1.3 L7) → structure (DONE, kb/Work PB4320); the model's C# locals (§1.3 L8) → `MethodLocal` identities (DONE, kb/Work PB4321, PB4380, PB4416) | **L3/L4 removal — NEW; not in P7.** (§5, addition to P6.) |
| create | `CodeGen/BackendContractTest` fixture (reflection + `CodeGen/**` analyzer scan) | Enforce §1: no `string`-returning render member / no raw-C#-identifier field on any `Place`/`Bound*` (§6). Generalizes `DESIGN-codegen-backend.md §6 R5`. |
| create *(PHASE-16)* | assembly `WiseOwl.Cobol.Backend.Cil/` (`CilBackend`, `CilStatementEmitter`, `CilExpressionEmitter`, `CilConditionEmitter`, `CilPlaceLower`, `CilRuntimeApi`, `CilDispatcher`) | The second backend, Cecil, isolated (§3.2). Answers topology Open Q4. |
| create *(PHASE-16 M0)* | `CodeGen/NullBackend.cs` + `CodeGen/DisplayBackend.cs` (in-box `System.Reflection.Emit`) | Dependency-free seam-proof (§3.3 / PHASE-16 M0). |
| edit | `Cli/CliOptions.cs` + `CompilerDriver.Options` (`CompilerDriver.cs:34`) — add `BackendId Backend = Roslyn`; `Cli/Program.cs` add `--backend {roslyn|cil}` | CLI selection (default Roslyn). |
| create *(PHASE-16)* | `tests/WiseOwl.Cobol.Tests.BackendEquivalence/` | Byte-compare Roslyn vs Cil stdout on the corpus (§ PHASE-16). |

---

## 5. Required additions to existing phases (the concrete guarantees)

These are the **exact** additions so the IR is backend-neutral and the seam is real. Each is a one-line guarantee to
splice into the named phase file (fuller bullets follow).

- **PHASE-05 (`PHASE-05-unified-data-model-storageform.md`) — one-line addition:**
  > *Declare `Place`/`AccessSegment`/`StorageForm` in `Model/` as **backend-neutral value types carrying zero target
  > text** (segments hold a symbol + `BoundExpr` subscripts, never a C# path string); the ONE place a COBOL name
  > becomes an emitted name is `CsNames.Allocate`, at bind time, and what it allocates is a CLR name (never a C#
  > spelling) — so no `Place`/`DataItem` ever stores a C# spelling or a C# fragment.*

  Fuller: P5 owns the structural `Place` shape and the `StorageForm` discriminator; it must specify them as neutral
  (symbol references + `BoundExpr`, per §1.1); the names come from `CsNames.Allocate` (§2.4). This makes L1/L2/L4
  removable in P7 without inventing a naming service there.

- **PHASE-06 (`PHASE-06-binder-pipeline-symbol-table-bindphase.md`) — one-line addition:**
  > *Replace the C# text fields on bound nodes (`BoundIndexRef.IndexField`, `SetIndexTarget.IndexField`,
  > `BoundSearch.IndexField`) with **symbol/`Place` references** resolved
  > through the `SymbolTable` (a symbol's emitted name is its allocated CLR name), and add a `Produces` capability `BackendNeutral`
  > that the pipeline-completion gate asserts (the backend-contract precondition).*

  Fuller: P6 already builds `BoundCompilation` and the `SymbolTable`; it must additionally **de-C#** the L3/L4 node
  fields (they are produced by the binder — `BoundSearch`/`BoundSetCapacity` are built in
  the SEARCH/SET binders `Binding/Procedure/Verbs/SearchBinder.cs` / `SetBinder.cs`) so the bound tree that crosses the seam is neutral.
  The `BackendNeutral` capability makes "the tree is neutral" a declared, asserted pipeline fact (§3.1 there).

- **PHASE-07 (`PHASE-07-visitor-dispatch-emitter-decomposition.md`) — one-line addition:**
  > *Add **Step 13** — land the executable **backend-contract test** (§6) AND a **seam-proof second backend** (a
  > `NullBackend` + a tiny in-box `System.Reflection.Emit` `DisplayBackend`) behind `ICodeGenBackend`, run right
  > after Step 11's structural `Place`, so neutrality is **proven by a second consumer**, not merely asserted —
  > before phases 08–15 can silently re-introduce C# into a node.*

  Fuller: P7 Step 11 already makes `Place` structural and adds the neutrality *reflection* test (§6 R5 there). This
  addition **strengthens** it: (a) the contract test also scans `Bound*` node fields for raw C# identifiers (L3/L4),
  not just `Place` render methods; (b) a real second `ICodeGenBackend` implementation compiles against
  `BoundCompilation` at the end of P7, catching any residual C#-in-node by *construction* (it simply won't compile /
  won't have a string to lower). This is the "seam never silently rots" guarantee.

---

## 6. The backend-contract test (the enforcement)

One test fixture in the Characterization/Unit project, three assertions — all fail the build if violated:

1. **No `string`-returning render member on the neutral tree.** Reflect over every `Place` subtype and every
   `Bound*` record; assert none declares a public/internal `string Read(...)`, `string Write(...)`, or any member
   whose name matches `^(Read|Write|Render|Emit|AsCs|ToCsharp)` returning `string`. (Generalizes
   `DESIGN-codegen-backend.md §6 R5`.)
2. **No C# spelling or C# fragment on a bound node.** Assert no `Place`/`Bound*` record has a `string` field whose
   name matches `(CsName|CsField|CsMember|Path|Field|IndexField|TablePath|SendingPath|ReceivingPath)` — the
   L2/L3/L4/L7/L8 shapes. A `ClrName` (or `*ClrName`) field is an allocated CLR name (§1.1, §2.4) and is neutral by
   construction. (A curated allow-list covers the other *legitimately-neutral* strings: `BoundStringLiteral.Value`,
   `*.Text` source literals, `EcStatementInfo.Location`, `SectionName`/`CobolName`.)
3. **The seam has ≥2 real consumers.** Assert `ICodeGenBackend` has at least the `RoslynBackend` and the seam-proof
   backend implementations, and that a fixed tiny `BoundCompilation` (a DISPLAY-only program) round-trips through
   **both** producing byte-identical stdout. This is the executable proof that the tree carries no C#: a
   non-C# backend can consume it.

The test is **incremental-friendly**: assertions 1–2 land as a ratchet (an allow-list shrinks to the curated set as
nodes convert); assertion 3 lands with the seam-proof (§3.2, §3.3). In CI it is a hard gate — a new node with a C#
string field fails the build, exactly the "missing-arm-is-a-compile-error" culture extended to neutrality.

**As built (kb/Work PB4266): `tests/WiseOwl.Cobol.Tests.RepoDrift/Architecture/BackendContractDriftTests.cs`** (in the
repository-drift assembly since kb/Work PB5230: it reads the architecture edges file's layers).
- **The population is measured, not named.** A backend reaches a model type three ways: by holding a value (a field
  of a value it holds), by calling a member (what a method or property returns: `HostSurface.TypeOf` returns a
  `HostType`) and by naming a type outright (a static function or table, a constant, the generated visitor interface it
  implements). So `BackendInput` walks from EVERY type `docs/rearchitecture/architecture-edges.json` places in
  `compiler.model` and `compiler.bound`, following each field's type (instance and static) and each member's return
  type through arrays and generic arguments, and to every subtype of a reached type; a member whose type lies outside
  those layers is a walk exit, not descended. A walk from `BoundCompilation` by instance field alone missed 83 of the
  layers' types, `HostType` among them, whose `CsType` the host-entry emitter writes verbatim (kb/Work PB4266 review
  R1-1). The test therefore holds every `Bound*` record, every `Place` and access-path type and every model type and
  function a backend can reach (§1.1), and a new node, function result or table is held the day it is declared. A
  FIELD typed `object` or a delegate is refused: the walk cannot see through it, and a delegate is code, not a fact (a
  method returning `object`, the generated `BoundStatementTree.OwnValueParts`, is a traversal over parts already on the
  input). A type the source generator declares carries `[GeneratedCode]` naming it, so the test knows its declaring
  file.
- **Assertions 1 and 2 classify every text member.** A member that carries text (an instance field whose type holds
  `string`, directly or as an element) or returns it (a method or computed property) is either neutral by construction
  (a field named `ClrName` or `*ClrName`, §2.4), a NEUTRAL row of `BackendContract.Table` (the curated allow-list, by
  kind: COBOL word, CLR name, literal value, run-time datum, diagnostic text, identity key), or a LEAK row naming its §1.3
  row and the kb/Work notes that remove it. An unclassified member fails, a row whose member is gone fails (the leak rows
  only shrink), and a name matching assertion 1's render pattern or assertion 2's C#-spelling pattern (`Cs` as a word,
  `Path`, `Field`) cannot be neutral. This is stricter than the name pattern alone: `PicInfo.DefaultInitializer` (C#
  initializer text) and `BoundRelational.Op` (a C# operator) match neither pattern and are leak rows (L9).
- **The parse-context half is the edges file's.** `architecture-edges.json` allows no edge from `compiler.model` or
  `compiler.bound` to `frontend.parse` or `compiler.binding`, so its walk (ArchitectureEdgesDriftTests) pinned each such
  field at a tolerated row until its removal (L6: `BoundCompilation.Tree` and `BoundUnit.Ctx`, removed by kb/Work PB2398;
  the binder fields, removed by PB2361); the contract test asserts the file keeps refusing those edges, and refuses the one parse-tree reference that
  walk cannot see, a member holding or returning an ANTLR runtime type, unless an L6 leak row names it (today only
  `StatementBinder`'s, kb/Work PB2347).
- **Assertion 3 is held open by a pin.** Until the seam-proof lands, the test asserts `RoslynBackend` is the only
  `ICodeGenBackend`, so a second backend cannot land without the round-trip assertion that replaces the pin.

---

## 7. Risks & open questions for the owner

**Risks**
1. **Node-field de-C#-ing (L3/L4) touches binder verb files (MEDIUM).** `BoundSearch`/`BoundSetCapacity` are built in
   the OCCURS DYNAMIC / SORT / SEARCH binders; swapping their string fields for symbol/`Place` refs is a P6 change
   with a P7 render follow-through. Mitigation: prove-then-delete (compute the symbol form alongside, assert the
   rendered path is byte-identical corpus-wide, then delete the string field), exactly as P7 Step 8 does for
   `StoreAsImage`.
2. **`RuntimeMembers` overload identity (MEDIUM).** ~60 members, several overloaded (`FormatDisplay`/`StoreDisplay`
   families). A descriptor must key on the overload the backend needs. Mitigation: `RuntimeMember` carries an arity
   / parameter-shape key; `nameof`-anchor the type + method; the Roslyn compile-step still catches a wrong overload
   in the generated C#, and the CIL resolver throws loudly on an ambiguous import.
3. **Neutrality bit-rot if PHASE-16 is deferred (the original problem).** Mitigation: the §6 contract test +
   assertion 3's seam-proof backend keep neutrality enforced *even with no full CIL backend built* — the whole point
   of pulling the seam-proof forward into P7 Step 13.
4. **CIL control-flow lowering parity (HIGH, PHASE-16 only).** The PC dispatcher (`while(true)switch`), inline
   PERFORM loops, EVALUATE chains, and EC try/finally must lower to correct branches privately. Mitigation: the
   backend-equivalence harness byte-compares stdout on a growing corpus subset; CIL is additive and never default.

**Open questions**
1. **CIL backend scope — full parity or a subset first?** Recommendation: **subset-first, additive.** PHASE-16
   Milestone 0 (seam-proof, DISPLAY-only) then grows the equivalence corpus feature-by-feature (numerics → moves →
   control flow → files → OO → EC); full parity is the exit criterion, not the entry cost. Roslyn stays default
   throughout, so a partial CIL backend never blocks a release.
2. **Debug-symbol strategy for the CIL backend.** Recommendation: **portable PDB via Cecil**, sequence points mapped
   to the COBOL source lines (the frontend already carries line info the binder can thread onto bound nodes as an
   optional neutral `SourceSpan`). (Listing step 8:) the neutral span exists, `BoundStatement.Span` (`StatementSpan`,
   stamped by `StatementBinder.BindStatement`), and the Roslyn backend writes its sequence points and PDB from it; the CIL
   backend writes the same points from the same span, and the listing's `SequencePointCoverageDriftTests` holds both. Confirm whether COBOL-source-level debugging of the emitted assembly is a v1 goal
   or a follow-on (it does not affect the seam or neutrality — only the CIL backend's PDB writer).
3. **Separate `WiseOwl.Cobol.Backend.Cil` assembly vs a `CodeGen/Cil/` folder in Compiler.** Recommendation: **separate
   assembly** (isolates the Cecil dependency from the default Roslyn path; answers topology Open Q4 affirmatively).
   Acceptable alternative if the extra project is unwanted: a `CodeGen/Cil/` folder with Cecil referenced by the
   whole Compiler assembly — simpler, but every Roslyn-only caller then carries Cecil.
4. **Does the neutral `SourceSpan` (for CIL PDBs + EC location) belong on every bound node now, or added with
   PHASE-16?** Recommendation: add it opportunistically in P6 as an optional neutral field (it is data, not C#), so
   the CIL backend has it when needed and the Roslyn backend can ignore it.
