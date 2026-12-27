# DESIGN — Backend Abstraction & the Backend-Neutrality Contract (three back ends, each its own assembly)

**Dimension:** the `CodeGenBackend` seam: the contract the bound tree and `Place` satisfy so that every back end reads
the same backend-neutral input; the type every back end derives from; how every back end names the ONE
`WiseOwl.Cobol.Runtime`; and the **backend contract** that no bound node exposes C#.

**Status:** the seam and all three back ends are BUILT, each in an assembly of its own (kb/Work PB6832). The
lowering (`WiseOwl.Cobol.Lowering`) turns the bound tree into the one emit tree (DESIGN-emit-tree.md, kb/Work PB6838);
the C# printer prints the tree as source; the IL emitter translates it to an IL module, which the Cecil or SRM writer
writes as an assembly. Every construct family is `Converted`, so an explicit `--backend srm|cecil` compiles every
program the C# back end compiles, a class another assembly declares included (§3.6). `auto`, the default, compiles every
program as C#: no family is `Lowered`. IL as the default is a new decision that needs a measured benefit for users.

**Related designs.**
- `DESIGN-emit-tree.md`: the tree every back end prints or emits, the families and their admission.
- `DESIGN-codegen-backend.md` (§2.2 `CodeGenBackend`, §2.3 structural `Place`, §3 the runtime catalogue, §6 R5
  neutrality): the seam and the structural place this document's contract governs.
- `DESIGN-binder-bound-tree.md` (§3.3 "no shared branch-level IR; semantic normalization on the bound tree"): this
  document makes that intent enforceable, because the bound tree carries **no C#**.
- `DESIGN-module-topology.md` (§2.1, Open Q4): the back ends' assembly homes are §3.1 here.
- `docs/DESIGN.md` §1.1 (the 5-phase pipeline; the back-end selection; no shared branch-level IR, one shared emit tree,
  kb/Work PB6838), §1.3, §18 #23.

**Upholds the four owner-locked invariants** (SSOT §1.2) and the dual-backend goal (`project_dual_backend_goal`,
SSOT §1.1/§18 #23): typed-native data only; native scaled-integer numerics; one PC dispatcher; idiomatic C# where
the construct allows — **plus** the fifth, elevated here to first-class: *the bound tree is backend-neutral, and that
neutrality is proven by more than one back end compiling it, not by convention.*

---

## 0. TL;DR — the decisions

1. **Neutrality is a CONTRACT, not a comment.** §1 defines exactly what a bound node **MAY** and **MUST NEVER**
   contain, and §1.3 lists every leak, removed or open, with its removal.
2. **`CodeGenBackend` consumes an immutable `BoundCompilation` and produces a `BackendArtifact`** (§2). Shared by every
   back end: the exhaustive `IBound*Visitor<T>` interfaces, the bound tree, the ONE CLR name allocator `CsNames.Allocate`
   (§2.4), the lowering and the emit tree it builds, and the generated runtime catalogue. Per back end: the C# printer
   or the IL emitter and its writer.
3. **Every back end names the ONE `WiseOwl.Cobol.Runtime` through ONE catalogue generated from compiled symbols**
   (§2.3): the lowering names a runtime member as a typed reference (`RuntimeRefs`), the IL writers import it by its
   canonical signature (`RuntimeMembers`), and a runtime rename stops the build of every back end.
4. **Three back ends, each a DLL of its own, separate from the compiler and from each other** (owner, kb/Work PB6832;
   §3): `WiseOwl.Cobol.Backend.CSharp` (C# source compiled by Roslyn) and two CIL writers under ONE shared IL emitter,
   `WiseOwl.Cobol.Backend.Cil.Srm` (System.Reflection.Metadata) and `WiseOwl.Cobol.Backend.Cil.Cecil` (Mono.Cecil), over
   `WiseOwl.Cobol.Backend.Cil` (the IL emitter and the writer seam). The compiler references none of them and carries no
   Roslyn, Cecil or writer package; the host composes the one a compilation uses.
5. **Why the IL back ends:** Roslyn is half of a cold compile and more than half of a warm one, and the IL writers are a
   fraction of its cost (§4, the measurements).
6. **The backend contract** (§6) states what the neutral tree holds: no `Place` subtype or `Bound*` node exposes a
   `string`-returning render member or stores a raw C# identifier or path.

---

## 1. The backend-neutrality contract (the core deliverable)

The bound tree (`BoundCompilation`) is the **single semantic model the lowering consumes**, once, for every back end.
For a back end to be added without touching the frontend, the binder or the bound tree, every fact a back end needs is
present in a **target-independent** form, and no fact presupposes C#.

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
  the backend to scale (`BoundNumLiteral.Text`, `BoundNumericLiteral.Text`). Source text is
  neutral: it is *data to be scaled*, and the scaling rule is identical for both backends.
- **Neutral runtime-data strings** — e.g. `EcStatementInfo.Location`, the
  §2023:15.30.3-formatted `"element; para; line"` string. This is a **COBOL runtime datum** (it ends up in a program's
  last-exception state), not C# code — allowed.
- **Allocated CLR names** — the type, field and method names the module EMITS (`DataItem.ClrName`,
  `OoClassSymbol.ClrName` / `FactoryClrName`, `OoMethodSymbol.ClrName`, `BoundMethod.ClrName`,
  `RedefinesClass.BackingClrName` / `BackingCellClrName`, `CallExternalBacking`, `BoundInvoke.ClassClrName` /
  `MethodClrName` / `OwnerClrName`, `ModuleNamespace.ClrName`). They are decided ONCE, at bind time, by
  `CsNames.Allocate` (§2.4), and they are the module's ABI: a program compiled by one backend calls, and inherits
  from, a class compiled by the other only if both emit the SAME names (DESIGN-external-repository §4.5). A CLR name is therefore not a target decision of either backend, and a node may carry it. Its field says
  so: `ClrName`, never `CsName`.
- **Structured control-flow shape** — `BoundIf(cond, then, else)`, `BoundInlinePerform(control, body)`,
  `BoundOutOfLinePerform(startPc, endPc, control)`, `BoundParagraph.Sentences`. The structure the lowering keeps
  in the emit tree; the C# printer prints it as structure and the IL emitter lowers it to branches, privately.

### 1.2 What a bound node MUST NEVER contain

- **C# fragment strings** — no `Read()`/`Write(rhs)` returning C#, no `"{Path} = {rhs};"`, no C# statement blocks.
- **.NET / runtime type names as text** — no `"CobolString.SpliceInto(...)"`, `"ZonedImage.FormatDisplay(...)"` or
  `"{TablePath}.Capacity"`. The lowering names a runtime member through the generated catalogue (`RuntimeRefs`, §2.3);
  no node spells one.
- **C#-only spellings of a name, and C# text built from names** — a node may carry an allocated CLR name (§1.1), but
  never its C# SPELLING (the `@int` keyword escape — which is why the allocator refuses a C# keyword, §2.4), never an
  ACCESS PATH spelled from names (`__outer.X`, `carrier.Value`, `a.b.c`), and never the name of a C# METHOD LOCAL (a
  CIL method addresses its locals by slot, so a local's name is the Roslyn backend's alone). A local is referenced
  by its IDENTITY, a `MethodLocal` (`Binding/Model/MethodLocal.cs`): the binder's are `StatementLocal`s (the
  declaring construct's `StatementLocalRole` and an ordinal), and the Roslyn backend spells every one in
  `Lowering/Roslyn/LocalNames.cs` (`LocalNames.Of`), its own locals being `CSharpLocal`s it makes itself (§1.3 L8,
  DONE). An access path rooted at a local starts at a `LocalRootSegment`; a `RootFieldSegment` holds only the CLR name
  of a MEMBER of the program class. A METHOD's own data is a local too: each level-1 LOCAL-STORAGE and
  LINKAGE root has a `MethodDataLocal` (`DataItem.ActivationLocal`), the identity of the root's own storage, which the
  method declares and a path starts at only where the root has storage of its own (a formal reached through its carrier,
  a member of a Tier-B class or an area formal and a Tier-A view have none: `PlaceBuilder.AddRoot`), as is each compiler temporary of its statements and of a
  clause operand's evaluation (`CompilerTemps.Create`), and a method Tier-B REDEFINES class's character area a
  `MethodRedefinesBackingLocal` (`RedefinesClass.BackingLocal`), so a backend never infers slot versus field from an
  item's section and owner. The access text (§1.3 L7) is removed. A field that carries a C# spelling or fragment is named for it
  (`CsName`, `*Path`), and the §6 contract never counts such a name neutral.
- **Roslyn `Syntax*` nodes or `using` decisions** — the imported namespaces are a C#-source concern; a CIL back end has
  no `using`s. They are the module declaration's (`ModuleDecl.Imports`, from `CsNames.ImportedNamespaces`), which the C#
  printer prints and the IL emitter ignores.
- **Format literals of the target language** — no C# escape/`SymbolDisplay.FormatLiteral` output stored on a node
  (that is a Roslyn-render step over a decoded value).

### 1.3 The current leaks (grounded) and how each is removed

| # | Leak (file:line) | Why it breaks a second backend | Removal |
|---|---|---|---|
| L1 | **`Place.Read()` / `Place.Write(rhs)`, a C#-string contract on the lvalue (REMOVED).** | A C# string is nothing a CIL back end can lower. | **Removed.** `Place` is structural (`Binding/Model/Place.cs`, `AccessPath.cs`: an `AccessPath` of `AccessSegment`s with `BoundExpr` subscripts) and declares no render member; the lowering builds every read and store as emit-tree nodes (`PlaceTree`), which the C# printer prints and the IL emitter emits. |
| L2 | **A dynamic table's two pre-rendered C# paths (REMOVED).** | Two C# strings, with the read/write polarity baked in as text. | **Removed.** `DynTablePlace(AccessPath Path, DataItem ElementItem)`; the direction of a reference is a segment of the path (`RefSending`, `RefReceiving`), chosen by `AccessDir` when the place is built. |
| L3 | **Bound statement nodes carrying C# table paths (REMOVED).** | The bound tree itself, not only `Place`, would presuppose a C# path. | **Removed.** `CapacityRegisterPlace(AccessPath Table, DataItem RegisterItem)`, `BoundSetCapacity(AccessPath Table, …)` and `BoundSearch`'s `DynTable` (an `AccessPath`) and `DependItem` (a `Place`) are structure. `BoundSearch.SearchIndex` is the declaration of an index-name, row L4. |
| L4 | **Storage-member names on bound and model nodes (ALLOCATED CLR NAMES)** — an index-name's cell, `IndexDeclaration.Cell` (`Binding/Model/IndexDeclaration.cs`), which no bound node or position repeats: `BoundIndexRef.Index`, `SetIndexTarget.Index`, `BoundSearch.SearchIndex` and `PositionIndexCell.Index` carry the declaration, and `PlaceTree.IndexCellPlace` is the one reader that makes a class member of its name, or the method's local declared for it (`IndexCellLocal`); the data-address pointers `PositionPointerOffset.PointerField`, `PositionPointerDynBase.PointerField`, `RedefinesClass.BasedPointerField` and `BoundOdoExtent.BasedAddress`; the ALTER fields `BoundAlterEntry.AlterField` and `BoundGoToAlterable.AlterField`; a factory class's `BoundSetObjectRef.SourceFactoryCs`; and the storage tier's channels, cell backings and bridges (`StorageTierSlice.StaticRootFields`, `.StaticBasedBridgeAddrs`, `.StaticAddressableCells`, `.StaticIndexCells`, `.AddressableBackings`, `.BasedBridges`, `.AddressableCellOf`), the cell lifetimes keyed by cell field (`DataBindResult.CellLifetimes`, `.CellFieldsOf`) and the linkage root fields the emitter does not declare (`LinkageFacts.SuppressedRootFields`); and a formal parameter's carrier and argument area, which the binder formats as member text (`LinkageFormal.CarrierField`, `LinkageFormal.ArgumentAreaField`, `FormalCarrier.AreaPointerName`, `OoFormal.AreaPointerClrName`) and the backend declares from that text (which formal owns an area class's pointer is already the reference `RedefinesClass.AreaFormal`, never a name comparison). (`BoundMethod` is not a leak: its `ClrName` is the method's allocated CLR name, §1.1.) | Nothing: each is the CLR name of one field or property the module emits, allocated at bind time (§1.1, `NamingConvention`, `CsNames.Allocate`), never an access text. The lowering declares the member and builds every reference to it from that one name, and both back ends write the same emit tree, so no back end lowers the storage differently or spells the name a second time. | None owed. A member that holds an access text, a C# spelling or the name of a C# local is a leak of row L7 or L8. |
| L5 | **The backend seam (IN PLACE).** `CodeGenBackend` (`Compiler/Backend/CodeGenBackend.cs`) is the ONE seam; every back end consumes the immutable `BoundCompilation` and performs no binding; `CompilationGroupBinder` produces the tree; `Lowerer.Lower` (`WiseOwl.Cobol.Lowering`) turns it into an `EmitModule`, which `CSharpPrinter` prints and `IlEmitter` emits. | A back end implements `CodeGenBackend` against `BoundCompilation` and nothing else. | **Done.** Binding is the Binder phase (`CompilationGroupBinder` → `BoundCompilation`), and the driver hands the `BoundCompilation` to the selected back end. |
| L6 | **The backend input carrying the binder or the parse tree (DONE).** | A back end that must drive the binder and the ANTLR tree to form a `Place` or read a data fact is not independent of the front end; §1.1 lists neither. | **Done.** `PlaceBuilder` (`Binding/Model/PlaceBuilder.cs`) builds every `Place` from the model and `IPlaceFacts` at bind time, and `PlaceTablePass` fills each unit's `PlaceTable` (`BoundUnit.Places`, `OoClassUnit.Places`/`FactoryPlaces`) and every report CONTROL operand's `ReportControlModel.Place`; the Format-2 table SORT windows its elements and keys at its comparator's run-time element numbers (`PlaceTable.Window`), the one place a position is not known at bind time. `DataBindResult` (`Binding/Bound/DataBindResult.cs`), frozen once per element by `DataBinder.Result`, is what `BoundUnit.Data`, `OoClassUnit.Data` / `FactoryData`, `BoundCompilation.InterfaceData` and `EmitContext.Data` carry; the binders and resolvers stay on the bind session (`BindSession.Binders`). The parse contexts are binder-side: `BoundUnit.Ctx` is the bind session's `SourceMap`, which also records each OO class's, interface's and method's definition. The repository records are model data written at the end of `CompilationGroupBinder.Bind` (`RepositoryPublication.Publish`: `BoundUnit.Record`, `OoClassUnit.Record`, `BoundCompilation.InterfaceRecords`), and the OO answers are bound data written there too (`BackendAnswers.Write`: the activation descriptions, the host entry's one-description formal pairs, the RAISING phrase's resolved classes and interfaces, an external file's identity). The external item identity is a model member, `DataItem.ExternalItemIdentity`. The bound layer declares no binder: `StatementBinder` is in `Binding/Procedure/StatementBinder.cs`. |
| L7 | **C# access text built from names in the binder (DONE)** — the binder composing C# member-access text from CLR names: a carrier-resident formal's name with `.Value`, `__outer.` or a container's class name joined onto a root field, a GLOBAL bridge's `anchor + member`, nested class names joined with `.`, a runtime member's name on a member segment, a sort key's member names joined with `.`. | Each would be a C# member-access expression, or a runtime member's spelling, in a field that should hold a name; a CIL back end has no `.Value` property access to lower from text. | **Removed.** A carrier-resident formal keeps its name and carries its carrier as a fact (`DataItem.ResidentCarrier`); its access path is the carrier root then a `CarrierValueSegment`, and the guard's carrier pass-through is a flag (`OmittedFormalGuard.PassesCarrier`), not a prefix searched for in root text. A containing program's member is the contained class's own by a bridge, which carries the member's CLR name and its `ContainerAnchor` (`Instance(depth)` or `Static(depth)`, the container's depth either way, decided by `BoundUnit.AnchorOf`; `CallBridge.MemberClrName`, `.Anchor`), so a root segment names no program. A cell-backed area's step to its backing string is a `CellBackingSegment`, so a `MemberSegment` holds only a member's CLR name (`MemberSegment.MemberClrName`). A sort key carries its member chain of items (`BoundTableSortKey.MemberChain`). The lowering builds each access as nodes (`PlaceTree`'s path, `PlaceFacts.RootStorage`, `ProgramClassEmitter.Anchored` for a bridge, the class reference in `ProgramEmitter`). The §6 contract holds no L7 leak row. |
| L8 | **C# method locals in the model (DONE)** — were `PositionLocal.CsName` and `LocalVector.CsName` (`Binding/Model/Position.cs`), `BoundVaryingCounterRef.CsName` with `ReportVaryingModel.CsName` (`__kv{Uid}`), and the siblings the sweep found: `InitializeLoop.Var` (`__iniN`), `TableElementMove.Var` (`__vlmN`), `CorrespondingHoist.Local` with the anchor's `RootFieldSegment` (`__corrNs`/`__corrNt`), and the table(ALL) vectors `__allN`/`__holdN` the binders formatted; and three access paths `RootFieldSegment.CsField` rooted at a C# method local's name: the method arm's carrier local (`DataItem.ResidentCarrier`, a string set from `OoFormal.CarrierLocal` by `OoDataBinder.BindMethodData`), the Roslyn backend's hoisted cell (`PlaceIdentification.FreezeView`) and the element cell `ViewCursor.AtElementCell` was handed (`Binding/Procedure/PlaceCursor.cs`); and a METHOD's own data: its LOCAL-STORAGE and LINKAGE roots and its Tier-B REDEFINES backing are locals of the method, but `PlaceBuilder.AddRoot`, `PlaceBuilder.BuildBackingPath` and `MethodEmitter.MethodRootPlace` rooted them at `RootFieldSegment(DataItem.ClrName)` / `RootFieldSegment(RedefinesClass.BackingClrName)`, the segment of a class member. | A local's name is a Roslyn decision; CIL addresses a local by slot. These were honestly named `CsName`, but they were a backend's names on a neutral node. | Each now carries a `MethodLocal`: a `StatementLocal(StatementLocalRole, Ordinal)` the binder makes, and a CORRESPONDING anchor's member paths start at a `LocalRootSegment`. The Roslyn backend spells them in `LocalNames.Of` (a method's carrier local is `__mlnk{Uid}`) and a CIL backend allocates a slot per identity. Every root is a `RootSegment`, which carries the formal's omitted-argument guard: a `RootFieldSegment` holds only a CLR name (`MemberClrName`), and a local is a `LocalRootSegment`. A carrier-resident formal's carrier is a fact, `DataItem.ResidentCarrier` a `FormalCarrier` (`Member`, the program class's carrier member; `Local`, the method's carrier local, a `StatementLocalRole.MethodFormalCarrier` identity spelled `__mlnk{Uid}`), which makes its own root; the backend's hoisted cell and a recreation's element cell are `CSharpLocal`s on a `LocalRootSegment`. A method's data root carries its local's identity, `DataItem.ActivationLocal` (a `MethodDataLocal` over the root, set by `OoDataBinder.BindMethodData`), and a method Tier-B class its backing's, `RedefinesClass.BackingLocal` (a `MethodRedefinesBackingLocal`, derived: a stored class whose canonical is a level-1 method root); `PlaceBuilder.StorageRoot` is the one choice between a member root and a local root, and the Roslyn backend spells both identities by the storage's allocated CLR name, so the emitted C# is unchanged. The §6 contract holds no L8 leak row. |
| L9 | **C# source text, runtime spellings and C# operators on the model and the bound tree (OPEN)** — `BoundCodedSetClassCondition.Kind` (a runtime enum member's name). The condition and START nodes' operators are not in the row: `BoundRelational.Op` and `BoundKeyedStart.Op` carry the `RelationalOperator` enum (moved to `Frontend.Common`, a layer the bound tree may reference) and `BoundLogical.Op` the `LogicalOperator` enum, and the C# lowering spells both in one place, `Lowering.Emit.CSharpOperators`, for the condition renderer and the run-time START call. | §1.2's first two bullets: C# a CIL backend would have to parse back, and runtime names it would have to resolve from text. | Carry the fact (the PICTURE profile's fields, a relational-operator enum, the coded-set kind as the runtime enum value); the lowering builds it as nodes through `RuntimeRefs`. Removed: `PicInfo.SignKind` is the runtime's `NumericSign` enum, read as the enum by every screen (one `PicInfo.HasSeparateSign`, one `PicInfo.ZonedWidth`), and persisted by the member's name only in the repository attribute; the HIGHEST-ALGEBRAIC carrier choice (§2023:15.43.4 RV2) asks `PicInfo.IsBinaryFloat`, not the carrier type's name. `OmittedFormalGuard.Presence` is the formal's `OmittedProbe`, the one presence fact the condition and a forward read too (kb/Work PB6878); its `Carrier.CarrierField` and `MethodFlag.FlagParam` are allocated names (§2.4), the formal's carrier member and presence parameter. `HostType` carries the `Carrier` of the host's value, which the lowering makes a type of (`PublishedRecordEmitter.HostTreeType`), and `ObjectRefDescriptor.Class` is the one answer to what type a reference has. `DataItem.ListedFieldType` is text of the listing's data map, which no back end reads. An item's state with no VALUE clause is `PicInfo.InitialState` (a null, a run of spaces or boolean zeros, or the carrier's zero), and `SeedNodes.DefaultOf` is the one builder of its value; the type-identity key's text of it is `InitialState.KeyText`. The model states a numeric profile as values (`PicInfo.ProfileValues`) and the C# back end builds the initializer as an emit-tree node (`NumProfileTree.Of`, kb/Work PB6882). `IntrinsicCarrierRules` keys its sets (`CrossAligningFunctions`, `SdidiQuotientFunctions`, `ExactParseFunctions`) and `AlignmentMayLeaveCarrier` on the intrinsic-function-name as its catalog row spells it (`IntrinsicSig.Name`: `"MOD"`, `"NUMVAL"`), never on a runtime body (`"ModScaled"`), and each backend spells the call; the §6 contract counts them as COBOL words, and every key is a catalog row's. |
| L10 | **C# source text as the name of an imported class (REMOVED)** — an imported class's or interface's `ClrName` was `global::Cobol.@class.LEDGER`, rooted and `@`-escaped for C# at bind time. | A TypeRef names `Cobol.class.LEDGER`; a back end that reads the name would look up a type no assembly defines, and every reader told the two kinds of name apart by their first characters. | **Removed.** `ClrTypeName` (`Binding/Model/ClrTypeName.cs`) is the simple name and the declaring module's namespace: null for this module, `ModuleNamespace.Runtime` for a type the runtime declares (BASE, §2023:16.1). `CarrierTypes.OfClass` is the one function that makes it a tree type; `CSharpTypeText` spells it. |

L1, L2, L3, L5, L7 and L8 are **DONE**: the place, the table paths, the access text and a method's locals are
structure or identities on the model, and the seam carries a `BoundCompilation`. L6 is **DONE** for what it names: no
`BoundCompilation`, bound unit or `EmitContext` carries a binder, a resolver or a parse context, and the bound layer
declares no binder (`StatementBinder` is in `Binding/Procedure/`). L4 names allocated CLR names, which are no leak. L9 is
**OPEN**: every member it names is a tolerated leak of the §6 contract, and the row can only shrink.

---

## 2. `CodeGenBackend` — the seam (concrete)

### 2.1 The contract, as built

The contract lives beside the bound tree it hands over, `src/WiseOwl.Cobol.Model/Backend/CodeGenBackend.cs`, namespace
`WiseOwl.Cobol.Compiler.Backend`:

```csharp
/// The ONE seam between the backend-neutral BoundCompilation and a target. NEVER binds.
public abstract class CodeGenBackend
{
    public abstract BackendId Id { get; }
    public virtual string Composition => BackendNames.Of(Id);          // the compiled-program cache key's part (§3.6)
    public virtual IReadOnlyList<System.Reflection.Assembly> ClosureAssemblies => [GetType().Assembly];
    internal abstract BackendArtifact Emit(BoundCompilation program, BackendOptions options);
}

public enum BackendId { Auto, CSharp, CilSrm, CilCecil }

public sealed record BackendOptions(           // what EVERY backend reads; nothing one target's
    string OutputPath, string AssemblyName, EditionInfo Edition,
    bool EmitPdb = true, CompilationInputs? Inputs = null, IReadOnlyList<string>? RepositoryReferences = null,
    string? DocumentRoot = null);
// EmitPdb: a portable PDB beside the assembly with one sequence point per COBOL statement at BoundStatement.Span, every
// other code hidden; DocumentRoot: the directory the PDB names each document relative to, with '/' (the main source's), so
// the assembly is the same wherever the source tree lies (DESIGN-listing.md section 6.9, listing step 8). The names and the
// root come from ONE decider, SourceDocuments (RootOf, NameOf, and PathOf for every reader).

// A backend diagnostic is the front end's Diagnostic(Code, Severity, Message, SourceLocation? Location, Span): no Roslyn
// type crosses the seam; null Location names no position; it renders through Diagnostic.Render. A
// position in a COBOL file names that file by its full path (SourceDocuments.PathOf of the PDB document name against
// DocumentRoot), so the listing places it on its line (listing step 8, review round 1). One record
// serves every phase (DESIGN-listing.md section 6.3).

public sealed record BackendArtifact(
    bool Success,
    IReadOnlyList<Diagnostic> Diagnostics,
    string? GeneratedSourcePath,               // .g.cs for the C# back end (always written); null for a CIL back end
    string? AssemblyPath, string? PdbPath, IReadOnlyList<string> OutputFiles, bool Library)
{
    public bool Refused { get; init; }                // a CIL back end refused the program (§3.6); nothing was written
    public BackendId? Chosen { get; init; }           // the back end auto chose, and why
    public string? ChosenReason { get; init; }
}
```

- **An abstract class, not an interface.** `BoundCompilation` is internal, so a public interface cannot name it. The
  type is public (a host holds and passes one) and `Emit` is internal, so only an assembly the model grants its
  internals (`InternalsVisibleTo` in `WiseOwl.Cobol.Model.csproj`) can implement a back end. The grant list is the
  compiler, the lowering, the shipped back ends and the test hosts. A deliberate public bound-tree surface (kb/Work
  PB6832, package W9) is what a back end the model does not name would need.
- **Composition: the back end is an argument, never looked up.** `CompilerDriver.Compile(Options, CodeGenBackend)`
  takes it. The host holds the one factory, `WiseOwl.Cobol.Cli.Backends.Create(BackendId)`
  (`src/WiseOwl.Cobol.Cli/Backends.cs`): a `switch` over `BackendId` that constructs the back end directly
  (`BackendId.Auto` gives an `AutoBackend` over a `RoslynBackend` and the Cecil back end, `BackendId.CSharp` a
  `RoslynBackend`, `CilSrm` an `SrmBackend`, `CilCecil` a `CecilBackend`; an id the host does not ship throws naming the
  ones it does). There is no reflection and no assembly scan, so trimming, ahead-of-time compilation and the
  ReadyToRun closure of the compiler process see every back end the host can run. Tests compose the
  same way. The command line selects with `--backend` (§3.6).
- **Shared with every back end, in the model beside the contract** (`WiseOwl.Cobol.Model/Backend/`): `AssemblyPackager` (the
  runtimeconfig, the runtime deploy, the runtime's path and the framework reference set) and `OutputFileProtocol`,
  because every back end deploys the same runtime, writes the same runtimeconfig and emits against the same reference
  identities.

- **The seam is Roslyn-free.** Nothing the contract names is a Roslyn type or a C#-only choice:
  each backend translates its own diagnostics into the front end's `Diagnostic` (`RoslynBackend.Neutral`, which renders the
  line Roslyn's own formatter renders), the driver reads only those, and the `.g.cs` is the Roslyn backend's own
  artifact rather than a seam option. The seam file, the model, the binders and the driver reference no
  `Microsoft.CodeAnalysis` type; the facts the model does not ask Roslyn (the identifier characters,
  `CsNames.IsIdentifierStartCharacter`/`IsIdentifierPartCharacter`, and the C# reserved keywords) it states. A Roslyn use
  outside the C# back end is a build error: the compiler assembly holds no Roslyn reference (kb/Work PB6832).
- **Consumes:** the immutable `BoundCompilation` (P6 result) — units, the OO class model, the `SymbolTable`, and
  structural `Place`s — plus `BackendOptions`. **Performs no binding** (binding is the Binder phase's job —
  `CompilationGroupBinder` produces the `BoundCompilation`, per `DESIGN-binder-bound-tree.md §3.1`).
- **Produces:** a `BackendArtifact` (success + diagnostics + optional `.g.cs` path + assembly path + PDB path). Every
  back end writes a `.dll` + `.runtimeconfig.json` (via `AssemblyPackager`) + `.pdb`; only the C# back end has a `.g.cs`.

### 2.2 Shared visitor vs per-backend visitor

**Decision: the visitor *interface* is shared; the *implementation* is per-backend.** The exhaustive
`IBoundStatementVisitor<T>` / `IBoundExprVisitor<T>` / `IBoundConditionVisitor<T>` / operand + bool visitors are
source-generated from `[BoundNode]`. Those interfaces + the generated `Accept<T>` + the sealed hierarchy are the
**shared model walk**. The lowering (`WiseOwl.Cobol.Lowering`) implements them once, for every back end, and builds the emit
tree (DESIGN-emit-tree.md); the C# printer prints the tree as source; the IL emitter translates it to an IL module, which the Cecil or SRM writer writes as an assembly; neither reads a bound statement:

| Concern | The lowering (every back end) | C# back end | CIL back ends (one emitter shared by the two writers; the writers read only the finished `IlModule`) |
|---|---|---|---|
| statement dispatch | `StatementEmitter : IBoundStatementVisitor<Lowered>` → statement nodes | `CSharpPrinter` | `IlBodyEmitter` (`Backend.Cil/Emission/`) |
| numeric expr | `NumericRenderer` → expression nodes | printed as C# | `IlExprEmitter`, onto an `IlBodyBuilder` (IL stack) |
| condition | `ConditionRenderer` → condition nodes | printed as C# | a branch by kind to a label |
| lvalue | `PlaceTree` → place nodes | C# read/write | `IlPlaceEmitter`: `ldfld`/`stfld`/`ldelema`… |
| control flow | structured nodes (`if`/`while`/`switch`) | preserved | structure→branch lowering in the IL emitter, shared by the two CIL writers and by no other back end (SSOT §1.1) |

The **exhaustiveness guarantee is inherited for free**: a new `BoundStatement` leaf is a compile error in
`StatementEmitter`, the one visitor every back end's code comes from.

### 2.3 One runtime, one ABI catalogue — how a CIL back end names `WiseOwl.Cobol.Runtime` and the base library

> This section does not use a hand-written `RuntimeMembers` of
> `typeof`/`nameof` descriptors beside one thin renderer per back end. The catalogue is **generated from compiled
> symbols**, and the CIL writers import references from it by signature. The two names `RuntimeAbi` (the runtime's
> version and call ABI) and `RuntimeMembers` (the catalogue) stay distinct.

A CIL writer needs a reference to a member: its declaring type, its name and its exact signature. One catalogue,
generated from compiled symbols, serves the lowering and the writers, and nothing in a compile reads a reflection object
or looks a member up by name:

- **The runtime marks what generated code may call.** `[GeneratedCodeCallable]` (`WiseOwl.Cobol.Runtime`) is applied to
  each public member and type a compiled program names: a method, a constructor, a property (both accessors), a field, a
  type. D3 (below) holds it to what the emitters really emit.
- **`Compiler.SourceGen`'s `RuntimeMembersGenerator` emits `WiseOwl.Cobol.Backend.Cil.Catalog.RuntimeMembers`.** It reads
  the marked symbols from the referenced runtime assembly and the base-library members from
  the one manifest `Lowering/Tree/base-library.members.txt` (one canonical signature a line, exactly as `CatalogSignature`
  writes it, a value type's declaring type marked `~`; `type ` names a type), which it resolves against the compilation's
  reference assemblies, so a line naming a member no reference defines, or naming one in another spelling, is a build error.
  The Lowering reads the same file into `RuntimeRefs`, so the tree and the IL emitter name one list.
  Each entry is `MemberEntry(Signature, Parameters)` or `TypeEntry(Signature)`: the **canonical signature text** and the
  parameters' names and defaults. `RuntimeMembers.FixedPointStore.Store_Int128_Int32_RefNumProfile_CobolRounding`,
  `RuntimeMembers.Types.Int128` and `RuntimeMembers.AllMembers` are generated names; a runtime member that is renamed or
  re-shaped stops the build of `Backend.Cil`. **A name is a function of its member's own signature, never of its place among
  its overloads:** an overloaded member adds its parameter types' simple names (and its return type's, when overloads share
  their parameters); entries that still meet on a name all take their types' namespace-qualified names; a name that meets
  another even then is a build error, never a number. So a new overload can take a name away (the old name stops compiling)
  but never give it to another member.
- **The canonical signature text** is `static|instance [assembly]Declaring::name`arity(parameters)return`, a field
  `field static|instance [assembly]Declaring::name:type`, with `~` for a value type, `<…>` for an instantiation, `!n` and `!!n`
  for generic parameters, `T[]`, `T&` and `modreq(…)`/`modopt(…)`. Three writers state the one grammar:
  `CatalogSignature` (the generator, from a symbol), `SignatureReader` (the importer, into the seam's references) and
  `CanonicalSignatures` (from a built assembly's metadata).
- **`ReferenceImporter` imports by signature.** `Type(TypeEntry, arguments)`, `Method(MemberEntry, declaringArguments,
  methodArguments)` and `Field(MemberEntry, declaringArguments)` parse the text into `IlType`/`IlMethod`/`IlFieldRef` (a
  core-library built-in is the seam's primitive), naming the assembly by the reference assembly of its simple name. A
  declaring type is instantiated over exactly the arity its text states (`Func`2` takes two; a non-generic type none), or the
  import throws `IlModelException`: a reference to the open definition would pass the module validator and fail only when
  the program ran. A member's signature text is decoded
  once per module (`ReferenceImporter.Shape`), and the IL emitter resolves each type, call target, constructor and field
  node of the tree once (`IlReferences`, by the node's reference), since the runtime's are shared `RuntimeRefs` nodes a
  program names thousands of times.
- **D3:** every member reference to the runtime or the base library in a compiled program is a catalogue entry, and
  every catalogue entry is a definition in the reference assemblies and the runtime.

The lowering names every runtime member through `RuntimeRefs` (DESIGN-emit-tree.md section 4, "The runtime catalogue"),
so the C# printer and the IL emitter read the same typed references from the tree; the IL emitter resolves each through
`RuntimeMembers` and `ReferenceImporter`.

### 2.4 The one CLR name allocator — `CsNames.Allocate`

> No shared `NameMangler` applies at RENDER time, and no name is absent from a node. The owner-approved `DESIGN-external-repository.md`
> makes the emitted names an ABI allocated at BIND time, and the code follows it; this section, §1.1, §1.2, L4 and
> §6 rule 2 state that design.

Every name the module EMITS for a COBOL word — the record structs' members, the program class's roots, the REDEFINES
backings and cells, the OO classes, interfaces and methods, the host-entry classes, the published records and their
members — is decided ONCE, at bind time, by ONE function, `CsNames.Allocate(baseName, scope)`
(`Binding/Model/CsNames.cs`; DESIGN-external-repository §4.5): the base
(`CsNames.Sanitize`: the word's characters made identifier characters by an injective mapping, a leading digit
prefixed with `_`) when it is free, else the smallest free `_2`, `_3`, …, against a scope SEEDED with every name the
scope already holds. Both backends read the allocated name off the model and emit it unchanged, because the names are
an ABI: another compilation unit, another assembly and a host bind to them, and a CIL-built module must expose the same
names as a Roslyn-built one. A per-backend name mangler applied at render time would be the defect.

**A CLR name is never a C# keyword.** Every scope kind is seeded with
`CsNames.CSharpReservedKeywords` (written in the model, which references no Roslyn, and equal to Roslyn's
`SyntaxFacts.GetReservedKeywordKinds`), so a
lowercase data-name `int` is allocated `int_2`. The allocated name is then the same text in the metadata and in the
generated C#, needs no `@` spelling anywhere, and stays a valid identifier when a prefix or suffix is joined to it
(`_redef_int_2`). The `@int` escape it replaced was a C#-only spelling on the model, and the names derived from it
(`_redef_@int`, `__cap_@int`, `__sum_@int_1`) were refused by the C# compiler. A CIL backend loses nothing: `int_2` is
an ordinary CLR name. The imported-type-name seed is the same kind of rule: harmless to CIL, required by the C# the
Roslyn backend writes, and therefore part of the shared ABI rather than a per-backend rename.

**The one name not allocated is the module namespace** (`CsNames.ModuleNamespaceOf`, `Cobol.<S>`): an assembly
simple name is the user's, so `class.dll` keeps the namespace `Cobol.class` in metadata, and the C# printer
writes its C# spelling, `namespace Cobol.@class;` (`CSharpTypeText.Namespace`). A type of another module is named by
two facts, its simple name and that module's namespace (`ClrTypeName`), and stands in the tree by its full metadata
name (`ModuleType(QualifiedName, OfAnotherModule: true)`): the C# printer roots it at `global::` and escapes it, the IL
printer looks up its home (`EmitModule.OoTypes`). Synthesized names whose prefix
no COBOL word can spell (`__`-prefixed temporaries, `_T_n` struct types, `_P_n` profiles) are formed by
`NameAllocator` and `NamingConvention` from a prefix and a unique stem, and are CLR names on the same terms.

What stays per backend is the spelling of things that are not ABI: a method local's name (§1.3 L8; the Roslyn
backend's `LocalNames.Of` spells each `MethodLocal`) and the access text a renderer forms from the names (§1.3 L7).

---

## 3. The three back ends

The owner's decision: three back ends, each in a DLL of its own, separate from each other
and from the compiler. All three are built and each compiles every program; CI runs the whole Conformance population under
each. `auto`, the default, is the C# back end.

### 3.1 The assemblies

| Assembly | Holds | References |
|---|---|---|
| `WiseOwl.Cobol.Model` | The data and environment model (`Binding/Model/`), the bound tree (`Binding/Bound/`) and the back-end contract (`CodeGenBackend`, `BackendOptions`, `BackendArtifact`, `BackendId`, `BackendNames`, `AssemblyPackager`, `OutputFileProtocol`, `RepositoryAttributes` in `Backend/`) | Frontend, Editions, Runtime; no Roslyn, Cecil or writer package |
| `WiseOwl.Cobol.Compiler` | The driver, the binder, validation and the listing's builder | Model, Frontend, Editions, Runtime, Listing; no Roslyn, Cecil or writer package, no lowering and no back-end assembly |
| `WiseOwl.Cobol.Lowering` | The emitters of the bound tree (`ProgramEmitter`, `Emit/`, `Verbs/`, `DataDivision/`, `Roslyn/`), the emit tree (`Tree/`), `CSharpLiteral` and `Lowerer.Lower`, which answers an `EmitModule` (DESIGN-emit-tree.md) (`src/WiseOwl.Cobol.Lowering/`) | Model, and not the compiler; names no Microsoft.CodeAnalysis type |
| `WiseOwl.Cobol.Backend.CSharp` | The C# printer and the Roslyn compile: `CSharpPrinter` prints an `EmitModule` into `CSharpDirectiveWriter` (the directive half: sequence points, `#line`), and `RoslynBackend : TreePrinterBackend` is Lower, Print, Roslyn compile (`src/WiseOwl.Cobol.Backend.CSharp/`) | Model, Lowering, Microsoft.CodeAnalysis* |
| `WiseOwl.Cobol.Backend.Cil` | The shared CIL half: the IL data model and the writer seam (`IlModule`, `IlBodyBuilder`, `IIlWriter`, `Model/`), the reference importer and catalogue index (`Catalog/`), the IL emitter (`Emission/`: `IlEmitter`, `IlBodyEmitter`, `IlExprEmitter`, `IlPlaceEmitter`), and `CilBackend : TreePrinterBackend` | Model and Lowering (by the friend grant of each); no writer library, not even SRM |
| `WiseOwl.Cobol.Backend.Cil.Srm` | The System.Reflection.Metadata writer: `SrmWriter : IIlWriter`, and `SrmBackend : CilBackend` (`BackendId.CilSrm`) | Backend.Cil, System.Reflection.Metadata (shared framework) |
| `WiseOwl.Cobol.Backend.Cil.Cecil` | The Mono.Cecil writer, the same shape: `CecilWriter`, `CecilBackend` (`BackendId.CilCecil`) | Backend.Cil, Mono.Cecil |
| `WiseOwl.Cobol.Cli` (the host) | Selection and construction (`Backends.Create`, §2.1; `--backend`) | Compiler, and the back-end assemblies it ships |

- The two CIL back ends depend on the shared IL emitter and never on each other. The IL emitter depends on neither writer
  library. The writer seam's interfaces live in `Backend.Cil` because only IL writers implement them.
- No back end references another back end, and only the host and the test hosts reference a back end. The compiler
  names none: it declares `BackendId` as the set a host speaks of, and nothing more.
- `CodeGenBackend.Emit` is `internal abstract`, so a back end that reads the bound tree needs the model's friend
  grant. `TreePrinterBackend` (`WiseOwl.Cobol.Lowering`) seals `Emit`: it lowers once and hands the module to `Print`;
  the two writer assemblies derive from `CilBackend` through its public surface and take no grant, so a writer never sees
  the bound tree.
- The compiler stays free of Roslyn, so a deployment that ships only the IL back ends ships without Roslyn's images.
- A product that ships fewer back ends builds its host with fewer references. No plug-in directory is scanned.

### 3.2 `RoslynBackend` and the CIL back ends

**`RoslynBackend`** prints C# text, not Roslyn syntax trees (`DESIGN-codegen-backend.md` §2.1; readable `.g.cs` is
owner-locked, SSOT §1.2 #4). `RoslynBackend : TreePrinterBackend` lowers the bound compilation once (`Lowerer.Lower`,
`WiseOwl.Cobol.Lowering`: `ProgramEmitter` per unit over an immutable `EmitContext`, building emit-tree nodes through
`EmitBuilder`), prints the `EmitModule` as C# (`CSharpPrinter`), compiles it with `CSharpCompilation` (cached framework
refs), and hands packaging to `AssemblyPackager` (kb/Work PB6838, PB6839; `DESIGN-emit-tree.md`). It is the **only**
owner of Roslyn.

**The CIL back ends: two writers under one emitter.** Both are direct CIL writers that emit no C# and need no Roslyn.
The IL emitter (`Backend.Cil/Emission/IlEmitter.cs`) translates the same `EmitModule` the C# printer prints as source to an IL module, which the Cecil or SRM writer writes as an assembly, lowering its
structured control to branches privately; admission is the tree's (§3.6), and a CIL back end reads no bound statement.
No library's types cross the writer seam (§3.5). The
branch-level lowering is shared by the two CIL writers and by no other back end, so DESIGN.md §1.1's "no shared
branch-level IR" holds: the C# printer preserves structure and has no lowered form.

- **A custom attribute's value blob is encoded once, in the seam** (`Backend.Cil/Model/IlAttributeBlob.cs`, ECMA-335
  II.23.3), from the model's typed values alone, so no writer resolves an assembly to encode one; each writer stores the
  bytes as they are.
- **`Backend.Cil.Srm`** appends to SRM's builders and blobs (an append-only model: a row-order planning pass, then the
  body, reference and PDB encoders) and carries no third-party dependency, because
  System.Reflection.Metadata ships in the shared framework.
- **`Backend.Cil.Cecil`** builds through Cecil's mutable object graph (`CecilModuleBuilder`) and takes the `Mono.Cecil`
  package. Cecil resolves referenced assemblies on read, and on write when it encodes an attribute with an enum-typed
  argument, so its writer hands Cecil the finished blob (`new CustomAttribute(ctor, blob)`) and installs
  `NoLoadAssemblyResolver`, which never loads from disk: references are built by hand from the seam's data.
- **`CilBackend : TreePrinterBackend`** is the common half of both: it admits the tree (`Admission.Decide` under
  the explicit policy), translates it to an IL module (`IlEmitter.Emit`), and writes the PE (and the portable PDB when `BackendOptions.EmitPdb`) through the file protocol of every back end
  (`OutputFileProtocol.Replace`, the PDB after the assembly), then `AssemblyPackager.Package`. A back end is
  `CilBackend` plus an `IIlWriter`.
- **The repository attributes are the compiler's, not a back end's.** `RepositoryAttributes`
  (`Compiler/Backend/RepositoryAttributes.cs`) is the ONE place a repository attribute is decided (DESIGN-external-repository
  §3.9, §6.2): it yields each attribute as values (type, constructor arguments, named arguments). The lowering builds
  those values as emit-tree attribute nodes (`RepositoryAttributeNodes`), which the C# printer spells as attribute text; `Backend.Cil` encodes the same values as
  custom-attribute blobs. A rule of DESIGN-external-repository §6.2 therefore lives once for every back end.
- **Selection:** `--backend auto|csharp|srm|cecil` (default `auto`) through the host's `Backends.Create(BackendId)`, one
  direct construction per back end, no reflection. The names are `BackendNames`, the one set the option, the refusal
  diagnostic and the manual use.
- An explicit CIL back end never falls back to C#: it refuses (§3.6). Only `auto` chooses, per program.

Design sources (coordinator scratch, not part of the repository): `D1-cecil-vs-srm-rerun.md` §3a "Two writers under one
lowering" and `D1-compiler-backend.md`, whose measurements are §4.

### 3.3 Why not `System.Reflection.Emit`

`System.Reflection.Emit` is not a production back end: `PersistedAssemblyBuilder` (.NET 9 onward) has essentially no
usable sequence-point and PDB story, and a compiler must be able to emit debuggable assemblies. SRM and Cecil both
write a portable PDB with sequence points. An in-box `System.Reflection.Emit` `DisplayBackend` remains a possible
dependency-free seam-proof (PHASE-16 Milestone 0), not a shipped back end.

### 3.4 Shared vs back-end-specific — the summary

- **Shared** (`WiseOwl.Cobol.Model` and `WiseOwl.Cobol.Lowering`, consumed by every back end, after the one front end and
  the one binder): `BoundCompilation` + the sealed bound hierarchy, the structural `Place`/`AccessSegment`, the source-generated
  `IBound*Visitor<T>` interfaces + the exhaustive `Accept<T>`, the ONE CLR name allocator (`CsNames.Allocate`, §2.4), the
  lowering and the emit tree, the generated runtime catalogue, `AssemblyPackager` and `OutputFileProtocol`, the ONE
  `WiseOwl.Cobol.Runtime`.
- **Shared by the two CIL back ends only** (`Backend.Cil`): the structure→branch lowering, branch sizing and every
  final instruction form, max stack, clause and scope ordering, reference interning, the runtime member catalogue
  and the writer seam. The construct-family table (`EmitFamilies`) and `Admission` are the lowering's, shared by every
  back end.
- **Per back end**: the C# printer or the IL emitter, the assembly writer (`CSharpCompilation` vs SRM builders vs Cecil
  `ModuleDefinition`, each with its PDB writer), and `.g.cs` (the C# back end only).

### 3.5 The writer seam: a data model, not a call protocol

The IL emitter translates the emit tree to an `IlModule` (`Model/IlModule.cs`): the definitions in the order they are to be
written, every reference interned (one object per type, method, field, array, by-ref and modified type, so a writer
caches its handle per object), the assembly attributes, the documents the PDB names, and every method body finished.
A writer implements one method:

`IIlWriter.Write(IlFinishedModule module, Stream pe, Stream? pdb)`

An `IlFinishedModule` comes only from `IlModule.Finish()`, which runs `IlModuleValidator` (the one copy of every rule a
writer would otherwise refuse: generic parameters bound only where a reference binds them, a base type exactly when the
type is no interface, value-ness by the core library's own `System.ValueType`/`System.Enum`, no built-in type spelled as
a TypeRef, a generic method called only as an instance, the body and debug-data rules, and last the type-load rules of
`IlTypeLoadRules`: no abstract method in a class that is not abstract, every inherited abstract method overridden, every
member of every implemented interface mapped to a method by a MethodImpl row or by name and exact signature, every
MethodImpl row well formed; ECMA-335 II.10.1.4, II.10.3, II.12.2, II.22.27). The type-load rules read the classes and interfaces the module
references from the compilation's reference assemblies (`IlModule.ReferencedTypes`, `ReferencedTypeShapes`), so a
lowering defect that would make a type the CLR refuses to load fails the compile on both writers (CIL0003), as Roslyn's
CS0535/CS0534/CS0738 fails it on the C# back end, and never as a program that dies before its first statement. Then
`Finish` freezes the module: every mutator of it and of what it defines throws. Validation therefore runs in exactly one place, and the module a
writer reads is the one that was checked. The PDB's name in the debug directory is the model's
(`IlModule.PdbFileName`, the assembly name with `.pdb`), and so is each body's header form (`IlBody.TinyHeader`,
ECMA-335 II.25.4.2); a writer whose library chose another header form throws (Mono.Cecil recomputes max stack and picks
the form from it, so the Cecil writer can only check it, and patches a fat header's max stack to the model's).

It writes exactly what the module states and chooses nothing: every instruction in the form given, every definition in
the given order, the max stack given. A datum it cannot encode is an `IlModelException`, never an omission. One module
object goes to both writers in the differential (`CilWriterDifferentialTests`), so any difference in what they write is
a writer's doing; only heap order and identifiers may differ, and one module gives the same bytes on every run.

- **A body is built and finished once, below the seam.** The IL emitter emits onto an `IlBodyBuilder` in the long forms
  with labels for targets and branches by kind. `IlBodyBuilder.Build` then picks every final form (the shortest
  `ldloc`/`stloc`/`ldarg`/`ldc.i4` macros by operand; the branches and `leave` by a grow-only sizing pass that reaches
  the least fixed point), computes every byte offset and the max stack by walking control flow from the entry and every
  handler (ECMA-335 III.1.7.4), orders the exception clauses inner before outer (I.12.4.2.5) and the local scopes as the
  portable PDB requires (start ascending, length descending). The walk keeps the typed stack only where more than one
  path can enter (a branch, `leave` or `switch` target, a handler's or filter's first instruction), and a builder builds
  one body. No writer and not the IL emitter chooses a form, so Cecil's
  silent over-long `br.s` and SRM's silent unsorted scopes cannot be reached.
- **It fails loudly there.** An unmarked label, a stack underflow, two paths that meet at different depths, a `ret` at
  the wrong depth, control that falls off the end, and a region whose labels are out of order each throw
  `IlModelException` in `Build`, before any writer runs.
- **Opcodes are the seam's own enum `IlOp`**, whose values are the ECMA-335 encodings; each writer maps by value. No
  library type (`OpCodes`, `Mono.Cecil.Cil.OpCode`, a `MetadataBuilder` handle) crosses the seam.
- **Runtime and framework members come from one catalogue.** The generated `RuntimeMembers` (§2.3) names each member
  once, by its canonical signature, and `ReferenceImporter` turns it into the module's interned references. A renamed or
  re-shaped runtime member stops the compiler's build, never a compiled program at run time.
- **The PDB data is in the module**: documents, one sequence point per COBOL statement (hidden points as the portable
  PDB records them), the local scopes and local names, and the import scope. The IL image debugs as the Roslyn image of
  the same program does, and `CilDebugInfoTests` compares the two PDBs on every admitted witness:
  - The IL emitter gives the assembly Roslyn's `DebuggableAttribute` for the CLI's optimized build
    (`IgnoreSymbolStoreSequencePoints`).
  - The import scope is the chain Roslyn writes for the module's file-scoped namespace: a root, the compilation unit,
    then one scope per segment of the namespace. The innermost scope holds the module's usings, namespaces first and
    then aliases.
  - The body emitter opens a local scope wherever the C# printer writes a brace: a block, the scope of a `while` or a
    `for` statement around its body, and a catch clause around its variable. A local is declared in the scope that
    declares it. The display-class instance is named as Roslyn names it (`CS$<>8__locals<n>`).
  - `IlBodyBuilder.Build` writes only the scopes that declare a local, as Roslyn does. A scope that declares none is
    dropped, and its children go to the nearest kept ancestor.
  - Each writer writes the import scopes root first, points every local scope at the innermost, and writes the debug
    directory entry that names the PDB by file name.
  - `CilDebuggerTests` stops each back end's image at a statement under the CLR's debugging engine (ICorDebug through
    dbgshim) and reads COBOL items there by name.

- **The nullable metadata is in the module.** The emit tree states each annotation (`Nullability` on a declaration,
  `NullableType` on a type argument), and `IlNullability` derives from them the `NullableContextAttribute` and
  `NullableAttribute` rows Roslyn writes for source under `#nullable enable`: a type, its base and interfaces, a field, a
  property, a parameter and a return value. The attribute types are the base library's own. A C# program that references
  the assembly reads the same annotations from every image; `CilMetadataSurfaceTests` compares the rows with the C#
  image's on every admitted witness.

### 3.6 Construct families, coverage as data, and refusal

`EmitFamilies.All` (`WiseOwl.Cobol.Lowering/Tree/EmitFamilies.cs`) is the coverage of the lowering as data: one row per
`EmitFamily`, with its `Title` (how a diagnostic names it), its `EmitFamilyStatus` (`Converted`, which an explicit
`--backend srm|cecil` emits as IL, or `Lowered`, which `auto` emits as IL too; every family is `Converted` and none is
`Lowered`) and the bound-statement types whose lowering opens its
scope. Which code builds a family's nodes is the scope it opens, which stamps each node's `Origin`. A family is a set of bound-statement kinds (DISPLAY, MOVE, the arithmetic statements, STOP and GOBACK, the
control-flow statements, SET, the file statements, and so on) or a property of the program that no statement states
(the program shell, zoned integer data, other data, conditions, intrinsic functions, place access, numeric
expressions). The table is the one place that says what is lowered; the refusal a user reads, the
admission of the tree and the cache key's fingerprint (`EmitFamilyStatuses.Fingerprint`) all come from it. The CIL back
ends read it and keep no table of their own (kb/Work PB6855).

**`auto`, the default back end (kb/Work PB6838, kb/Work PB6855).** `AutoBackend` (`WiseOwl.Cobol.Lowering`) is the C# back
end: a user reads and debugs the C#, and a measured benefit of IL for users is what a change of the default needs. It can
compose the C# printer and the IL emitter over the one emit tree:

- With no family `Lowered`, the state of the table, it is the C# back end exactly: no tree is walked for admission and no IL emitter is
  constructed, so a default compile loads no `Backend.Cil*` assembly and no Mono.Cecil. `BackendArtifact.Chosen` names `csharp` and `ChosenReason` says no family is lowered yet.
- With a family `Lowered` it lowers once, asks `Admission.Decide` of the tree (a walk of the emit tree by the generated shape sink: every
  node is judged by its `Origin`, and a node of a family that is not `Lowered` or a node of no origin each declines with a
  reason), and translates that SAME module with the one IL emitter. A decline is
  a reason, not a diagnostic: the program compiles by C#. An explicit `--backend srm|cecil` takes every family, and its own
  refusal (`CIL0001`) names only a node of no origin.
- A class or interface another assembly declares (the external repository's, `EmitModule.OoTypes`, each with its home:
  assembly, namespace and name) is a TypeRef in that assembly's scope. The IL emitter reads the assemblies of
  `CodeGenOptions.RepositoryReferences` once (`ReferencedAssemblyCatalog`, the compiler's metadata reader, which writes each
  member's signature in the runtime catalogue's canonical text), resolves a member of such a class by that text
  (`IlReferences.Method`, `Field`), an interface it implements by its declared and extended interfaces' members
  (`InterfaceDeclares`), and a base call (`base.M()`) to the most derived declaration in the base chain: the module's own
  classes and copies, then the referenced assembly's classes by their metadata, then the first runtime class, through which
  the loader finds the inherited override (`IlReferences.BaseMethod`, ECMA-334 12.8.15). A class's base type is set in a
  pass after every type is defined, and a MethodImpl row (an explicit implementation, a covariant override) after every
  member is, so a class may derive from, and override, a class or copy declared after it.
- The host names Cecil as the IL writer `auto` would use (`Backends.Create(BackendId.Auto)`).
- `CodeGenBackend.Composition` and `.ClosureAssemblies` feed the compiled-program cache key (`CompiledProgramCache`
  format 8): auto's composition names its writer, the status it admits (`lowered`) and the fingerprint of the family statuses, so
  promoting or demoting one family is a different key; its closure is the C# part's, plus the IL part's once a family
  is `Lowered`.
- The selection is `--backend`, else the variable `WISEOWL_COBOL_BACKEND`, else `auto` (`BackendSelection`); a name that
  is no back end is an error naming its source, never a default. `--emit-csharp` is accepted under `auto` and `csharp`,
  where the `.g.cs` is always printed, and refused under `srm` and `cecil`.
- The phases are `Lower` (the one lowering), then `PrintCSharp` (the C# printer) or, under a CIL back end, `PrintIl`
  (admission and the IL emitter) and `WriteIl` (the writer). The IL emitter's internal failure on a tree it admitted is
  `CIL0003` (`IlModelException`), a defect of the compiler, never a refusal.
- `IlBodyBuilder` types the evaluation stack as it walks a body's control flow (`IlStackTypes`): an
  operand, store, argument, return or join of a verification type its rule does not accept (ECMA-335 III.1.5,
  III.1.8.1.2.3, III.1.7.5) is an `IlStackTypeException`, the back end's `CIL0002`, raised when the body is built
  instead of when the runtime JIT-compiles it. It is a model of the verifier's type rules; ILVerify still verifies
  every image the tests write. `CompilerDriver.Result.Backend` and
  `.BackendReason` carry the choice to `--timings` and to `ListingHeader.Backend` / `.BackendReason` (JSON and HTML).

**Refusal.** A program that uses what the lowering does not compile is refused, never compiled another way:

- Admission is the tree's (`Admission.Decide`, §3.6): every node is judged by the family that stamped it. Under an explicit
  back end a node of no family declines. There is no separate predicate that could drift from the IL emitter:
  what the lowering built is what the IL emitter emits.
- Every decline is reported, once per family and site, with the source position of the statement that holds it.
  `CilBackend` then writes no file and returns a `BackendArtifact` with `Refused = true` and one error diagnostic per
  decline.
- The diagnostic code is `CIL0001` (`CilBackend.RefusalCode`), the CIL back ends' own identifier as Roslyn's `CS` codes are
  the C# back end's: it says nothing against the source. The message names the back end, the reason and the back end
  that compiles the program: "the srm back end does not compile this program yet: *a Call was built outside every family
  scope*; compile it with --backend csharp".
- `CompilerDriver` maps a refused artifact to `Outcome.BackendRefused`, distinct from `Outcome.BackendError` (a back end
  failed on a program it should compile: the compiler is wrong, exit 70). The command line returns exit status **69**
  (POSIX sysexits `EX_UNAVAILABLE`) for `BackendRefused`: the program is legal and another back end compiles it. The
  listing's outcome is `ListingOutcome.BackendRefused`.

Every concrete bound statement type belongs to exactly one family (`EmitFamilies`); every family has a witness program
that compiles under both writers, runs, and gives the C# back end's output (`CilWitnesses`); the frontier witnesses
(`CilRefusalWitnesses`) each name the families a program waits on, and the test holds the refusal to exactly that set;
none waits on one today, so each compiles under both writers and runs as its C# image runs.
The node set has no text node, so no family can write C# text (DESIGN-emit-tree.md section 9). A family
`auto` would print as IL is one whose status is `Lowered` in `EmitFamilies.All`.

---

## 4. Why the IL back ends: the measurements

The figures below are copied from the design note that chose the IL back ends (`D1-compiler-backend.md` section 3,
coordinator scratch `E:\COBOL-coord\scratch\designs\`, not part of the repository; kb/Work PB6838 records the decision).
They were measured before the emit tree existed: `EmitCSharp` is that compiler's C# writing phase, whose work the
lowering and the C# printer now do. Each figure is as the note states it, measured unless the note labels it projected.

**Method (measured).**
- Host: Windows 11, 32 logical processors, busy (`\Processor(_Total)\% Processor Time` read 100 during the session).
  Read the shares and the ratios, not the absolute milliseconds.
- Builds ran at BelowNormal priority; measurement processes at normal priority.
- Every figure is a median. Cold figures: one new process per run, 9 to 15 runs. Warm figures: one process, the median
  of the later iterations (stated per row). Process CPU is `Process.TotalProcessorTime`.
- Programs. **S**: `conformance-suite/cases/A.2.10@1985-COS-FUNCTION/g85_f34_03.cob`, 40 lines, `--std 85
  --source-format fixed --listing off`. **N**: `tests/nist/programs/IX113A.cob`, 5,816 lines, `--nist IX113A --listing off`.
- Compiler: the Release `cobol.exe` of the scratch tree, with the ReadyToRun images of PB6808.
- Scripts: `coldrun.ps1`, `phases.py` and `warm.py` (`E:\COBOL-coord\scratch\designs\proto-host\scripts\`); logs in
  `E:\COBOL-coord\scratch\designs\out\logs\`.
- Prototype: `E:\COBOL-coord\scratch\designs\proto-host\Program.cs`, three writers on the same input. `roslyn` runs
  `RoslynBackend.Compile`'s parse, compile and emit on a generated `.g.cs`, with the product's options and the product's
  ReadyToRun Roslyn. `cecil` reads an emitted assembly and PDB into Cecil's object model and writes them back. `srm`
  writes, with `MetadataBuilder`, `InstructionEncoder`, `ControlFlowBuilder`, `PortablePdbBuilder` and
  `ManagedPEBuilder`, a new assembly and portable PDB of the same volume as the real one, and the result runs.

**What the pipeline costs, per phase (measured; `cobol --timings`).** Wall milliseconds; JIT milliseconds and
JIT-compiled methods in brackets for cold.

| Phase | S cold (15 runs) | S warm (requests 41-80 of one `cobol serve`) | N cold (9 runs) | N warm (requests 41-60) |
|---|---|---|---|---|
| Preprocess | 28 [9; 126] | 0.3 | 102 [13; 156] | 44.6 |
| LexParse | 272 [8; 97] | 0.5 | 344 [22; 160] | 52.2 |
| Bind | 298 [110; 1,050] | 2.1 | 658 [115; 1,137] | 188.2 |
| Validate | 10 [4; 46] | 0.2 | 51 [16; 157] | 12.4 |
| EmitCSharp | 77 [48; 432] | 0.6 | 124 [38; 356] | 22.1 |
| RoslynCompile (parse, create) | 57 [14; 155] | 0.8 | 144 [6; 71] | 55.4 |
| RoslynEmit (bind, lower, emit) | 695 [267; 3,571] | 14.0 | 1,116 [325; 3,907] | 364.0 |
| Write | 3 | 0.8 | 5 | 1.9 |
| **Total** | **1,504** [471; 5,634] | **20.2** | **2,628** [555; 6,102] | **754.1** |
| Roslyn's share (the two Roslyn rows) | 752 ms, 50 % | 14.8 ms, 73 % | 1,260 ms, 48 % | 419 ms, 56 % |
| Whole process CPU | 1,453 ms (1,344-1,594) | | 4,594 ms (4,234-5,047) | |

Roslyn is half of every cold compile and more than half of every warm one; in a warm process the front end, the binder
and the C# writer together took 5.4 ms for 40 lines, and Roslyn 14.8 ms. Roslyn still JIT-compiled about 3,600 methods
in a cold process although its assemblies are ReadyToRun (267 ms of the 695).

**The three writers on the same output (measured).** S's assembly is 6,656 bytes with a 11,008-byte PDB (16 methods,
885 bytes of IL, 40 member references, 13 sequence points, 9 exception regions); N's is 418,304 bytes with a 50,440-byte
PDB (278 types, 1,735 fields, 2,317 methods, 257,430 bytes of IL, 349 member references, 2,196 sequence points, 361
exception regions).

| Writer | S warm (median of iterations 4-60) | N warm | S cold: first call / whole process CPU (11 runs) | N cold: first call / whole process CPU |
|---|---|---|---|---|
| Roslyn from C# text (parse, compile, emit) | 19.2 ms | 421 ms | 750 ms / 797 ms | 1,280 ms / 3,375 ms |
| of which the text parse alone | 0.8 ms | 62 ms | | |
| Mono.Cecil 0.11.6: read model, then write PE and PDB | 7.2 ms; the write alone 0.6 ms | 75 ms; the write alone 54 ms | 157 ms / 219 ms | 253 ms / 312 ms |
| System.Reflection.Metadata: write PE and PDB of the same volume | 0.18 ms | 6.8 ms | 36 ms / 109 ms | 60 ms / 125 ms |
| An empty process of the same host (baseline) | | | - / 62 to 78 ms | |

The `srm` row measures writing, not deciding what to write (the tree walk). Cecil ran as plain IL (its package has no
ReadyToRun image), so its cold figure includes its own JIT (136 to 139 ms); its warm write is still 8 times the SRM
write at N's volume.

**What direct IL saves (projected).** The IL back end removes the two Roslyn rows and the C# text write, and adds the
IL emitter's walk. The Roslyn rows and the writer are measured; the walk is assumed to cost as much as `EmitCSharp` (the
same tree, the same number of nodes), and twice that as the pessimistic case.

| Compile | Today | Projected with the IL back end | Change |
|---|---|---|---|
| S cold, wall | 1,504 ms | 1,504 - 752 + 36 (writer) + 77 to 154 (walk) = 865 to 942 ms | -37 to -42 % |
| S warm | 20.2 ms | 20.2 - 14.8 + 0.2 + 0.6 to 1.2 = 6.2 to 6.8 ms | -66 to -69 % |
| N warm | 754 ms | 754 - 419 + 6.8 + 22 to 44 = 364 to 386 ms | -49 to -52 % |
| N cold, process CPU | 4,594 ms | 4,594 - about 3,300 (Roslyn's CPU, the Roslyn row of the writer table less the baseline) + 60 + 124 to 248 = about 1.5 to 1.6 s | about -66 % |

These are projections. A measurement of the product comes before a decision to make IL the default (kb/Work PB6838).

---

## 5. Where the neutrality is held

- **The seam is Roslyn-free** (§2.1): the compiler, the model, the binders and the driver reference no
  `Microsoft.CodeAnalysis` type, held by `RoslynFreeSeamDriftTests`.
- **The model states an access as structure** (§1.3 L7, L8): `ModelAccessStructureTests` binds a program group that
  exercises every binder site that could compose C# access text from names, and holds each to a bare name and the
  structural forms.
- **The places are built at bind time** (`PlaceBuilder`, `PlaceTablePass`, §1.3 L6), so no back end drives the binder.
- **Two consumers.** The C# printer prints and the IL emitter emits the same emit tree, and the CIL witnesses run each
  family's program under both writers against the C# back end's output (§3.6).

---

## 6. The backend contract

The neutral tree, every `Place` and `Bound*` record and every model type a back end can reach (§1.1), states facts and
carries no C# text:

1. **No `string`-returning render member on the neutral tree.** No `Place` subtype or `Bound*` record declares a
   `string Read(...)`, `string Write(...)`, or any member named `Read`, `Write`, `Render`, `Emit`, `AsCs` or `ToCsharp`
   that returns `string`. (Generalizes `DESIGN-codegen-backend.md §6 R5`.)
2. **No C# spelling or C# fragment on a bound node.** No `Place` or `Bound*` record has a `string` field named
   `CsName`, `CsField`, `CsMember`, `Path`, `TablePath`, `SendingPath` or `ReceivingPath`: the
   L2/L3/L7/L8 shapes. A `ClrName` (or `*ClrName`) field, and a storage member's name (§1.3 L4), is an allocated CLR name
   (§1.1, §2.4) and is neutral by construction. The other legitimately neutral strings are COBOL words, CLR names, literal values, run-time data,
   diagnostic text and identity keys (`BoundStringLiteral.Value`, `*.Text` source literals,
   `EcStatementInfo.Location`, `SectionName`/`CobolName`). A text member that is none of these is a leak, and §1.3
   names the rows that remove each one.
3. **The seam has at least two real consumers.** The C# and the CIL back ends compile the same `BoundCompilation`
   through the one emit tree, and the programs they build write the same stdout (§5). A non-C# back end consuming the tree is the executable proof that
   the tree carries no C#.

A back end reaches a model type by holding a value, by calling a member (`HostSurface.TypeOf` returns a `HostType`) and
by naming a type outright (a static function or table, a constant, the generated visitor interface it implements), so
the contract covers every type of the compiler's model and bound layers (`Binding/Model`, `Binding/Bound`), and every
subtype of one reached. A field typed `object` or a delegate is not a fact a back end can
read, and a delegate is code, not a fact. The parse-context half: no type of the model or bound layer depends on
the parse layer or on the binder (`Binding`), and a member holding or returning an
ANTLR runtime type is an L6 leak (none today).

---
