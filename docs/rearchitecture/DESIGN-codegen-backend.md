# DESIGN — Codegen and the back-end seam

**Dimension:** the `CodeGenBackend` seam between the bound compilation and a target; the lowering's decomposition into
collaborators over an immutable `EmitContext`; the backend-neutral structural `Place` and the one place builder; the
source-generated exhaustive bound-tree visitor; the typed runtime coupling. The emit tree the lowering builds is
`DESIGN-emit-tree.md`; the back ends and their assemblies are DESIGN-backend-abstraction §3.

**Status:** current. The C# back end's lowering lives in `src/WiseOwl.Cobol.Lowering` (kb/Work PB6839) and its printer
and Roslyn compile in `src/WiseOwl.Cobol.Backend.CSharp`; the IL back ends are `Backend.Cil`, `Backend.Cil.Srm` and
`Backend.Cil.Cecil`.

**Upholds the four owner-locked invariants** (DESIGN §1.2): typed-native data only; native numerics;
single PC dispatcher; idiomatic/readable C# where the construct allows. **Upholds the multi-back-end goal**
(`project_dual_backend_goal`, SSOT §1.1 / §18 #23): a **backend-neutral bound tree** is lowered once to one emit tree,
which every back end consumes (DESIGN-backend-abstraction §3); every semantic decision lives in the binder, the bound
nodes and the lowering; a back end only prints or translates the tree.

---

## 0. TL;DR — the decisions

1. **The lowering builds a tree; no back end receives text.** `Lowerer.Lower` answers an `EmitModule` whose every node
   is made through `EmitBuilder` (DESIGN-emit-tree.md §4). The C# printer (`CSharpPrinter`, with `CSharpExprPrinter`,
   `CSharpStmtPrinter` and `CSharpDeclPrinter`) prints the tree as source, readable as hand-written C# (the owner-locked
   invariant §1.2 #4, §1.4); the IL emitter (`IlEmitter`, `Backend.Cil/Emission/`) translates it to an IL module, which
   the Cecil or SRM writer writes as an assembly. Roslyn `SyntaxFactory` is used nowhere (§2.1).
2. **The runtime coupling is typed.** A lowering names a runtime member only as a `RuntimeRefs` reference, generated from
   the runtime's compiled symbols, so a runtime rename stops the compiler's build (§3).
3. **The seam is `CodeGenBackend`.** Each back end is an assembly of its own that derives it; the compiler references
   none (§2.2).
4. **The bound tree and `Place` are backend-neutral.** `Place` is a structural description (an `AccessPath` of
   segments, `Position` subscripts and reference-modification spans); `PlaceTree` builds its reads and stores as
   emit-tree nodes (§2.3). No C# fragment survives in a bound node.
5. **One exhaustive dispatch, source-generated.** A generated visitor over the sealed bound hierarchy; a missing arm is a
   **compile error**, not a runtime `LoudStmt`. The lowering implements each visitor **once**, for every back end (§2.4).
6. **The lowering is real collaborators over an immutable `EmitContext`**, with the numeric receiver passed as a
   `ReceiverContext` parameter (§2.5).

---

## 1. The current shape

### 1.1 The seam
`docs/DESIGN.md` §1.1 and §18 #23 state `CodeGenBackend` with three back ends, each its own assembly
(DESIGN-backend-abstraction §3). The contract is `src/WiseOwl.Cobol.Model/Backend/CodeGenBackend.cs`; the host constructs a back end
(`Backends.Create`). The compile path binds the whole compilation group to an immutable `BoundCompilation`
(`CompilationGroupBinder.Bind`), lowers it once (`Lowerer.Lower` → `EmitModule`, through `TreePrinterBackend.Emit`), and hands the
module to the chosen back end: `RoslynBackend` prints it (`CSharpPrinter.Print`) and compiles the text, a `CilBackend`
translates it. `Place` is structural, so nothing on that boundary carries C#.

### 1.2 Dispatch — source-generated and exhaustive
The emit and analysis walks over the sealed bound hierarchy are a **source-generated exhaustive visitor**
(`WiseOwl.Cobol.Compiler.SourceGen`'s `BoundVisitorGenerator` emits one visitor interface per root, `IBoundStatementVisitor<T>` and its siblings, + `Accept`):
`StatementEmitter : IBoundStatementVisitor<Lowered>`, `NumericRenderer : IBoundExprVisitor<NumX>`/`IBoundOperandVisitor<NumX>`,
and `ConditionRenderer : IBoundConditionVisitor<EmitExpr>` each implement their visitor once. **Adding a bound leaf
without a visitor arm is a compile error**, not a runtime `LoudStmt` fall-through. The binder's statement dispatch
works over *parse* contexts (not the bound tree), so it stays a switch, and no emit switch is kept in lockstep with it.

### 1.3 The lowering's collaborators
Emission lives on real collaborators — `ProgramEmitter` (run-unit orchestration) → `UnitEmitters` (the per-unit
composition root) → `DispatchEmitter`/`StatementEmitter` + the `Verbs/*Emitter` set + the exception emitters (`ConditionRaiseEmitter`, `EcCheckingEmitter`, `DeclarativeDispatchEmitter`) + the `DataDivision/`
emitters — over an immutable `EmitContext`. Binding is a real phase boundary: `CompilationGroupBinder.Bind` runs the bind passes
(collect units, bind interface/class/program data, validate overrides, bind bodies, build the UDF table, bind
procedures, compute the EC gate, qualify file connectors) and returns an immutable `BoundCompilation`; the lowering
performs no binding. Each collaborator returns the nodes it builds (DESIGN-emit-tree.md §4, "How a lowering hands back
its statements").

### 1.4 Per-render receiver state
`EmitContext` (`Emit/EmitCore.cs`) is immutable and holds no receiver. The receiver travels as a `ReceiverContext`
value (§2.5) — required on every public render entry and read from one private renderer field the visitor recursion
assigns at entry — so a render can never run under a stale receiver: the H1 staleness class is closed by construction.

### 1.5 Literals and figuratives
One literal boundary decodes a COBOL literal: `CobolLiteral` (`Frontend/Common/CobolLiteral.cs`: `Decode`,
`AllLiteralText`), which treats the quotation-mark and apostrophe delimiters as equal-standing (§2023:8.3.3.1: "may be either apostrophes or quotation marks").
`FigurativeConstants` (`Binding/Model/FigurativeConstants.cs`) is the one figurative service (§2.5's table).

### 1.6 `RoslynBackend` throughput + packaging
The framework `MetadataReference` set is built once and cached (`static readonly Lazy<ImmutableArray<MetadataReference>>`
in `RoslynBackend.cs`) and reused by every compile. Packaging (runtimeconfig + runtime-dll deploy) lives outside the
compile path, in `AssemblyPackager`, so the `RoslynBackend.Compile` step is pure compilation with no packaging/deploy
side effects — its only writes are the emitted assembly itself and the failed-emit cleanup of that partial output.
The `runtimeconfig.json` sets `System.GC.Concurrent` to false (`AssemblyPackager.WriteRuntimeConfig` gives the reason, and
`Sdk.props` sets the same for a `.cobproj`): the time of a deep recursion then follows its depth, not the square of it.
It also sets `System.Runtime.TieredCompilation.CallCountingDelayMs` to 0, in both places, so that a method that is called often is optimized
at once and not only after 100 ms in which no new method was called. On one processor .NET multiplies the delay by ten, so its default is a second there.
Measured on Linux with .NET 11, milliseconds, medians of 6 interleaved runs, on 32 processors and on one (`taskset`; a CPU quota of one processor gives the same picture):

| program | 32: default | 32: 0 | one: default | one: 0 | one: 10 | one: 0, PGO off |
|---|---|---|---|---|---|---|
| no statement but STOP RUN | 24 | 25 | 24 | 27 | 24 | 26 |
| SORT | 209 | 156 | 207 | 263 | 206 | 186 |
| MERGE | 453 | 381 | 453 | 689 | 445 | 466 |
| 2,000 indexed records | 157 | 219 | 158 | 274 | 159 | 186 |
| 8,000 indexed records | 497 | 462 | 438 | 788 | 496 | 480 |
| 500,000 sequential records | 1808 | 784 | 1412 | 1106 | 1920 | 1078 |
| PERFORM loop, 5 million | 390 | 216 | 1053 | 235 | 398 | 436 |
| PERFORM loop, 50 million (2 runs) | 2105 | 1860 | 3511 | 2045 | 2313 | 4042 |

With 0 a job of less than a second on one processor takes up to 0.35 s longer, once, because the second compilation has no processor of its own. No other setting is without a loss:
1 and 5 lose the same there; 10 and 20 spare the short jobs on one processor but make the sequential job 0.4 to 0.5 s slower there, and MERGE and the indexed job up to 0.2 s slower on 32.
Profile-guided optimization off (`TieredPGO`) with 0 has the smallest loss for short jobs, but a program that computes then takes twice as long for as long as it runs.
A loss that occurs once is preferred to one that grows with the job. `BackgroundWorkerTimeoutMs` is no choice: .NET reads it from the environment only, so a program cannot carry it.
Where only short jobs run on one processor, the setting is deleted from the `.runtimeconfig.json`, or `DOTNET_TC_CallCountingDelayMs=64` (hexadecimal) overrides it.

**Output kind (DESIGN-external-repository §7.2):** a compilation group with a main program — its first
top-level PROGRAM definition, `ModuleRegistrarEmitter.MainUnit`, the one answer the entry wrapper's `Main` reads too — is
`OutputKind.ConsoleApplication` with a `runtimeconfig.json`; a group with none (functions, prototypes, classes only) is
a LIBRARY: `OutputKind.DynamicallyLinkedLibrary`, no `Main`, no `runtimeconfig.json` (`AssemblyPackager.Package`'s
`library`), reached through its host entries and, from a COBOL CALL, through the sibling probe's `EnsureRegistered()`.
`BackendArtifact.Library` / `CompilerDriver.Result.Library` carry it, and `cobol --run` refuses a library.

**Deterministic PE (§2023:15.99.3 RV3):** `RoslynBackend.Compile` sets `deterministic: true` — the COFF `TimeDateStamp` is a content hash and the MVID is content-derived, so the generated object code provides NO compilation date and time and §2023:15.99.3 RV3's “if provided in … the generated object code” condition is not engaged; the only compilation time a produced program carries is WHEN-COMPILED's own baked constant, and the source listing's heading states the same instant (DESIGN-listing.md section 5). Identical source + references → a byte-identical assembly (the module name embeds the output FILE name, so “identical” includes the output name). The WHEN-COMPILED stamp itself is COMPILATION-scoped, not process-scoped: `ProgramEmitter` captures it once per compilation through the injectable `CompilationInputs.CompileClock` seam and threads it via `EmitContext.WhenCompiledStamp`, so a container and its contained units bake the SAME constant (§2023:15.99.3 RV2) while each successive compilation in a long-lived process gets its own.

---

## 2. Design

### 2.0 Layer map

```
Binding (backend-neutral, NO C# text)
  BoundCompilation ──────── the immutable SSOT the lowering consumes
    ├─ BoundUnit / OoClassUnit / OoInterfaceSymbol
    ├─ BoundStatement/BoundExpr/BoundCondition/BoundOperand  (closed, [BoundNode] → generated visitor)
    └─ Place (STRUCTURAL: AccessPath segments + Position subscripts + ref-mod span)

Lowering (WiseOwl.Cobol.Lowering, every back end)
  Lowerer.Lower(BoundCompilation) → EmitModule   (EmitBuilder nodes; DESIGN-emit-tree.md)
    EmitContext (immutable per unit) + TreeEmission (the unit's EmitBuilder + PlaceTree) + RuntimeRefs (typed catalogue)
    ProgramEmitter → DataEmitter, DispatchEmitter, StatementEmitter(+per-verb), PlaceTree,
                     NumericRenderer, ConditionRenderer, IntrinsicRenderer

CodeGen (backend-selectable)
  CodeGenBackend  ── Emit(BoundCompilation, BackendOptions) → BackendArtifact
    └─ TreePrinterBackend : CodeGenBackend     (lowers once, hands the EmitModule to Print)
         ├─ RoslynBackend                      (the default; C# printer → Roslyn compile)
         └─ CilBackend → SrmBackend, CecilBackend (IL emitter → IL module → SRM or Cecil writer)
  AssemblyPackager  ── runtimeconfig + runtime-dll deploy, shared by every back end
```

### 2.1 Decision A — a tree the printer spells; SyntaxFactory rejected

| Axis | Emit tree + C# printer — CHOSEN | Roslyn `SyntaxFactory` — rejected |
|---|---|---|
| Readable `.g.cs` (owner invariant §1.2 #4/§1.4) | ✅ the printer spells each node as hand-written C# | ✅ only after `NormalizeWhitespace()`, still machine-shaped |
| Authoring cost | `EmitBuilder` factories, one per node kind | 5–10× verbose builder trees |
| A second back end | the IL emitter translates the same tree | C#-only |
| Type-safety of generated code | the tree checker (`EmitTreeChecker`) and the Roslyn compile | from the builder API |
| Catches runtime-API drift at author time | ✅ `RuntimeRefs` (§3) | partial |

**Conclusion:** the lowering states .NET semantics as nodes (DESIGN-emit-tree.md §3), and presentation is the printer's.
Adopt SyntaxFactory **nowhere**: its one advantage, compile-time validity of the emitted code, is delivered by the
tree checker and the mandatory Roslyn `Compile` (a bind-success-⇒-emit-compiles ICE per §1.4).

### 2.2 Decision B — `CodeGenBackend`

The contract is the COMPILER's (`src/WiseOwl.Cobol.Model/Backend/CodeGenBackend.cs`; kb/Work PB6832,
DESIGN-backend-abstraction §2.1). Each back end is an assembly of its own that derives it; the compiler references none.

```csharp
namespace WiseOwl.Cobol.Compiler.Backend;

/// The one seam between the backend-neutral BoundCompilation and a target. An abstract class, not an interface:
/// BoundCompilation is internal, so a public interface could not name it. Any host can hold and pass a back end;
/// only an assembly the model grants its internals (InternalsVisibleTo) can be one.
public abstract class CodeGenBackend
{
    public abstract BackendId Id { get; }
    /// Render + build. NEVER binds — receives a fully-bound, desugared BoundCompilation.
    internal abstract BackendArtifact Emit(BoundCompilation program, BackendOptions options);
}

/// C# through Roslyn (the default, which the name `auto` also selects), and CIL through System.Reflection.Metadata and through Cecil.
public enum BackendId { CSharp, CilSrm, CilCecil }

public sealed record BackendOptions(
    string OutputPath, string AssemblyName /* the output file's base name */, EditionInfo Edition,
    bool EmitPdb = true /* a portable PDB, one sequence point per COBOL statement (DESIGN-listing.md section 6.9) */,
    CompilationInputs? Inputs = null,
    IReadOnlyList<string>? RepositoryReferences = null /* the external repository's assemblies the code names a type of */,
    string? DocumentRoot = null /* the directory the PDB names its documents relative to: the main source's */,
    IReadOnlyList<AssemblyAttributeValue>? Attributes = null, IReadOnlyList<AssemblyResource>? Resources = null,
    StrongName? StrongName = null /* what the assembly states of itself, the files it carries, its strong name */);

/// A backend diagnostic is the front end's Diagnostic(Code, Severity, Message, SourceLocation? Location, Span): no Roslyn type
/// crosses the seam (DESIGN-backend-abstraction §2.1), and one record serves every phase (DESIGN-listing.md section 6.3).

/// The result the driver consumes; backend-agnostic.
public sealed record BackendArtifact(
    bool Success,
    IReadOnlyList<Diagnostic> Diagnostics,
    string? GeneratedSourcePath,               // .g.cs for the C# back end (always written); null for a CIL one
    string? AssemblyPath,
    string? PdbPath,                           // the portable PDB the back end wrote, so the driver derives no name
    IReadOnlyList<string> OutputFiles, bool Library);   // + Refused and BeyondLimit (DESIGN-backend-abstraction §2.1)
```

- The driver takes the back end as an argument, `CompilerDriver.Compile(Options, CodeGenBackend)`: it is not an
  `Options` property, because every public property of `Options` is a key of the compiled-program cache. The host
  constructs it by name, `Backends.Create(BackendId)` (`src/WiseOwl.Cobol.Cli/Backends.cs`), with no reflection and no
  factory in the compiler.
- `RoslynBackend` (assembly `WiseOwl.Cobol.Backend.CSharp`, `Id` `CSharp`) derives `TreePrinterBackend`: `Lowerer.Lower`
  (`WiseOwl.Cobol.Lowering`) → `EmitModule` → `CSharpPrinter` text → `CSharpCompilation` → assembly, then hands packaging
  to `AssemblyPackager` (kb/Work PB6838). It is the **only** owner of Roslyn.
- The CIL back ends (`Backend.Cil.Srm`, `Backend.Cil.Cecil`) derive `CilBackend`, which admits the same `EmitModule`
  (`Admission.Decide`), translates it to an IL module with the IL emitter, lowering structured control to branches
  privately (SSOT §1.1: no branch-level IR shared with the C# back end), and writes it through its writer. What a module
  PUBLISHES is backend-independent: the external repository's record of every unit (DESIGN-external-repository §6) is a
  value, `RepositoryRecord` (`Binding/Model`), built by the BINDER, not the backend: at the end of `CompilationGroupBinder.Bind`,
  under `--repository-update on` (`EditionContext.RepositoryUpdate`), `RepositoryPublication.Publish` runs
  `RepositoryCodec.Of` over the finished bound data for every unit the module publishes (programs, functions,
  prototypes, classes and interfaces), and the bound compilation carries the results (`BoundUnit.Record`,
  `OoClassUnit.Record`, `BoundCompilation.InterfaceRecords`), beside `BoundCompilation.PublishesSignatures` and
  `EntryUnits`, the units that publish. No backend names the codec; the compiler's `RepositoryAttributes`
  (`WiseOwl.Cobol.Model/Backend`) turns a record into `AttributeApplication` values (where every encoding rule lives) and the
  lowering builds those as emit-tree attribute nodes (`RepositoryAttributeNodes`, called through `HostEntryEmitter` and
  the OO emitter), which the C# printer prints as attribute text and a `CilBackend` encodes as custom-attribute blobs
  (ECMA-335 II.23.3); `RepositoryReader` reads either back to an equal record (`RepositoryBackendIndependenceTests`,
  §17.4).
  **The expansion emission (DESIGN-external-repository §10.5).** What the backend is handed for a parameterized
  definition is `BoundCompilation.Expansions` (`ExpansionPlacements`, a model-layer value): each skeleton to publish (a
  `public static class` with `[CobolUnit]` + `[CobolSkeleton]`) and, per expansion, where it lives. An expansion placed in
  another assembly (imported, or written to one of its own) is emitted NOWHERE in this module: the module names its types by
  `using` aliases of the symbol's simple names and its `BackendOptions.RepositoryReferences` carry the assembly. The SECOND
  EMISSION of an own-assembly expansion is not a second code path in the backend: the driver (`ExpansionAssemblies`) calls
  `CompilerDriver.Compile` on the expansion's text, so the same bind, the same `Emit` and the same `AssemblyPackager` produce
  `<externalized name>.dll` beside the output, before the group's own `Emit` (which references it).
- The host composes the back end (`CodeGenBackend backend = Backends.Create(id);`, `src/WiseOwl.Cobol.Cli/Backends.cs`) and passes it to `CompilerDriver.Compile(options, backend)`; the driver never looks one up.

**Hard boundary:** the backend's `Emit` receives a `BoundCompilation` and produces an artifact. It performs **no
binding**. The bind orchestration lives in the binder phase (`CompilationGroupBinder.Bind` → `BoundCompilation`), owned by the
**binder/driver dimensions**; this dimension **consumes** that immutable tree.

### 2.3 Decision C — backend-neutral `Place` (structural)

**Invariant C-1 — THE ONE GROUP-IMAGE CHANNEL.** The character image of a group operand has exactly four arms,
and they are stated once, in `PlaceTree`: a Tier-B / BASED string-canonical view's read (a level-66 alias's and the DEBUG-ITEM register's too) ALREADY IS the
image (§2023:13.18.44.4 GR1 — one storage area, so a second encoding would be a second storage); an `OdoGroupPlace`
is unwrapped first, and sliced to §2023:13.18.38.4 GR8's CURRENT extent exactly when `UsesCurrentExtent(odo, dir)` says
so — the direction law written once (GR8a and GR8b agree on the SENDING direction; only a depending-INSIDE group as a
RECEIVING operand takes the maximum), asked by every channel (`AsImage` / `AsBits` / `AsNat`), by the reference-
modification READ (a sending reference, §2023:8.4.3.3.4 GR5) and by the ref-mod receiver's splice BASE (`SpliceBase`, the
receiving direction); an imageless OPERAND (`Place.ImageCapable` false — asked of the referenced
operand, never of the declaring entry, so a subscripted dynamic-capacity-table element is image-capable although its
table entry is not) stages the Tier-C loud; otherwise it is the struct's generated `AsImage()`. `PlaceTree.GroupImage` /
`SendingGroupImage` / `WriteGroupImage` / `WriteFullGroupImage` are those arms. **No consumer may build `AsImage` /
`FromImage` for itself**, and each takes a `context` string so routing through the ONE reader costs no diagnostic quality.

Note the trap: `DataItem.IsImageCapable` answers "does the
struct have a codec", NOT "is this Place already a string window" — a Tier-B group view is fully image-CAPABLE
and is still a string window, so adding another capability check instead of routing through the ONE reader fixes nothing.
See also DESIGN-data-model §2.3's Tier-B section: the window's "read IS the image" fact is what this protects.

`Place` (`Binding/Model/Place.cs`) is a pure structural value with no rendering member. A `MemberPlace` is an
`AccessPath` (`Binding/Model/AccessPath.cs`): an ordered chain of `AccessSegment`s — a root (`RootFieldSegment`, a
CLR-named member anchored in a container, or `LocalRootSegment`, a method local by identity, either guarded when it is a
formal's), `MemberSegment`, `CarrierValueSegment`, `CellBackingSegment`, `FixedTableSegment` (with its
`OdoReferenceCheck`), `DynTableSegment` and `CellTableSegment` — each carrying its `StorageType` and its subscripts as
`Position` values, never strings (DESIGN-emit-tree.md §4, "Places and types"). The wrapping and register places
(`RefModPlace`, `RedefViewPlace` with its `WindowCoding`, `RenamesPlace`, `OdoGroupPlace`, the image decorators
`NumericImagePlace`, `NationalBytesPlace`, `GroupImagePlace`, `BitImagePlace` and `NatImagePlace`,
`CapacityRegisterPlace`, the report and debug registers, `ExceptionObjectPlace`) carry structure and resolved
`DataItem`s, never call text.

`AccessDir` (`Sending`/`Receiving`) is the OCCURS DYNAMIC polarity, a lowering-time choice from the operation
(`PlaceTree.PathValue(path, dir)`), so no segment carries it.

**`PlaceTree`** (`Lowering/Roslyn/PlaceTree*.cs`) is the one builder of a place's access as emit-tree nodes:
`Read(Place)` answers an `EmitExpr`, `Write(Place, EmitExpr)` an `EmitStmt`, `WriteFill(RefModPlace, EmitExpr)` the
figurative seed repeated over a slice (§2023:8.3.3.6.4 GR2), and `TryRead`/`TryWrite` answer false for exactly the forms
it builds no tree for (`PlaceTree.UnbuiltPlaceException`). Every runtime member it calls is a `RuntimeRefs` reference
(§3). The facts of a place that are no rendering (`RecordsReceipt`, `RootGuard`, `UsesCurrentExtent` and the rest) are
`PlaceFacts`'. A store into the read-only `CapacityRegisterPlace` throws in `PlaceTree.Write` as an ICE: the binder
refuses it (COBOL6001).

### 2.4 Decision D — generated exhaustive visitor

The closed roots are marked and `Compiler.SourceGen`'s `BoundVisitorGenerator` emits the exhaustive `Accept`:

```csharp
[BoundNode] public closed record BoundStatement;   // 100+ sealed leaves
public interface IBoundStatementVisitor<out T> { T Visit(BoundMove n); T Visit(BoundIf n); /* …every leaf… */ }
// generated: partial method  T BoundStatement.Accept<T>(IBoundStatementVisitor<T> v) => v switch { … exhaustive … };
```

- The generator emits one `Visit(TLeaf)` per sealed leaf; **adding a leaf without a visitor arm is a compile error**.
- Same treatment for every other `[BoundNode]` root: `BoundExpr`, `BoundCondition`, `BoundOperand`, `BoundBoolExpr`,
  `BoundPerformControl`, `BoundSetTarget`, `InitializeAction`, `ValidateStep`.
- Each value channel's error node (`BoundExprError`, `BoundConditionError`, `BoundOperandError`, …) implements
  `IBoundErrorNode<TSelf>` and wraps the one `BoundFailure`, which only `BoundFailure`'s factories make, so a refusal is always on the
  statement funnel's ledger.
- The lowering implements each visitor once, for every back end: `StatementEmitter : IBoundStatementVisitor<Lowered>`
  (the statements and whether control transfers unconditionally); `NumericRenderer : IBoundExprVisitor<NumX>`;
  `ConditionRenderer : IBoundConditionVisitor<EmitExpr>`; `PlaceTree` walks `AccessSegment`. `BoundStores.StoreKindOf`
  is an analysis over the bound tree. No back end reads a bound statement.
- The **binder** side (`BindStatementCore`) is not a bound-tree walk — it dispatches over *parse* contexts, so it stays
  a switch.

### 2.5 Decision E — the lowering over an **immutable** `EmitContext`

`EmitContext` (`Lowering/Emit/EmitCore.cs`) is read-only per-unit configuration: the bound data (`DataBindResult`), the
`NameAllocator`, the run unit's `GroupAtomTable`, the WHEN-COMPILED stamp, the THROUGH range carriers
(`RangeCollationFields`), the unit's `ElementEmissionScope`, and the unit's `TreeEmission` (its `EmitBuilder` and
`PlaceTree`). It holds no receiver state.

The receiver is a **value passed as a parameter** to the numeric renders:

```csharp
internal readonly record struct ReceiverContext(int Scale, bool Real, CobolRounding Rounding, SizeChecks Checks, /* … */);
NumX NumericRenderer.Render(BoundExpr e, in ReceiverContext rcv);   // no ambient state, no reset dance
```

*(Because the render dispatch is the source-generated single-arg `Visit`/`Accept<T>`, it cannot thread a parameter
through the recursion. So `ReceiverContext` is REQUIRED on every PUBLIC render entry and carried in ONE private
renderer field the internal `Visit` recursion reads — freshly assigned at every entry, so no render can run under a
stale receiver: the by-construction guarantee lives at the API boundary. One render tree serves exactly one receiver,
so field-vs-parameter is semantically identical inside the recursion. The CONDITIONS the statement takes ride
`ReceiverContext.Checks` (a `SizeChecks` value: every condition for the phrase, else the names `>>TURN EC-SIZE-*`
enables — checking is per level-3 NAME, §2023:14.6.13.1.1) — and receiver-less sites pass `ReceiverContext.None`,
whose renders take the enclosing statement's `EcState.EnabledChecks`.)*

A function's renderers render numeric arguments through the **one** expression renderer under `ReceiverContext.None` (the
public render entries save and restore, so the mid-render default-receiver call is re-entrant).

**Collaborator structure** (real classes, not partials of one god class), matching SSOT §2:

| Class | Owns |
|---|---|
| `RoslynBackend` | `TreePrinterBackend.Print`: the C# printer, the `.g.cs` write, the Roslyn compile, packaging |
| `ProgramEmitter` | the run unit: the `ModuleDecl` and each `EmitUnit` in the order the program is written (DESIGN-emit-tree.md §5) |
| `DataEmitter` | DATA DIVISION facade in `Lowering/DataDivision/`: record structs, `NumProfile` decls, fields, initializers, group image codec — over `RecordStructEmitter`/`GroupImageCodec` (with `BitImageCodec`)/`ImageInitializer`/`GroupValueSlicer`/`PhysicalModel`/`ValueInitializer`/`FieldInitializer` |
| `DispatchEmitter` | the PC dispatcher (`__Dispatch`, pc cases, ALTER fields) |
| `StatementEmitter` | the `IBoundStatementVisitor<Lowered>` core + shared helpers |
| per-verb emitters | `KeyedIoEmitter`, `SortEmitter`, `StringEmitter`, `InspectEmitter`, `ReportWriterEmitter`, `CallSiteEmitter`, `InvokeEmitter`, `ClassUnitEmitter`, … — real classes over `EmitContext`, invoked by `StatementEmitter` |
| `NumericRenderer` | `IBoundExprVisitor<NumX>`, every numeric value as nodes through `NumNodes` |
| `ConditionRenderer` | `IBoundConditionVisitor<EmitExpr>` |
| `IntrinsicRenderer` | §15 FUNCTION dispatch — single channel — to the renderer of the function's recipe (DESIGN-intrinsic-functions.md §5.6) |
| `PlaceTree` | `Place`+`AccessSegment` → read and store nodes (§2.3) |
| `FigurativeConstants` | ONE figurative service in `Model/Binding/Model/` (word → kind; kind + PicCategory + collate → the fill character, `FillChar`): the character is the SEED an ISO §2023:8.3.3.6.4 GR2 sizing repeats; it carries no width, because a figurative's width is the associated operand's and belongs to `CobolString.FigToWidth`/`CompareFig` at runtime. It is also the ONE OPERAND CLASSIFIER (`Classify` → `FigurativeOperand{Kind, AllLiteral}`): §2023:8.3.3.6.2's Formats 1–5, where the word `ALL` is OPTIONAL, versus Format 6 `ALL literal-1`, where it is required — in both the glued spelling `GetText()` produces and the spaced one. Every reader of a VALUE-clause / level-88 operand text asks it (the VALUE initializer, the group-VALUE slicer, the SET store, the condition test, the SR9 implied picture, the §2023:13.18.63.3 class validator, and `InitializeBinder.InitializeValueOperand`, the §2023:14.9.20.4 GR6a.3 sender), so the store and the test of ONE condition-name agree |
| `RuntimeRefs` | the typed runtime catalogue (§3) |
| `NameAllocator` | C#-identifier generation (SSOT §2) |
| `GroupAtomTable` | the ONE place an ISO §2023:8.5.1.12 atom array enters the emitted module: one per run unit, on `EmitContext.Atoms`; each distinct array is a `static readonly` field of the module's `__GroupAtoms` class, every use names the field, and the runtime caches its pair plans on the arrays' references |
| `EditMaskTable` | the ONE place an edited item's mask enters the emitted module: one per run unit, on `EmitContext.Masks`; each distinct mask (`EditMask`, or `FloatEdit.FloatMask` for the floating-point form: the picture with the item's BLANK WHEN ZERO, DECIMAL-POINT IS COMMA, PICTURE EDITING rules and currency string) is a `static readonly` field of the module's `__EditMasks` class, every edit, de-edit and VALIDATE test names the field, and no statement analyzes a picture when it runs |
| `MethodResolutionTable` | the ONE place what a typed INVOKE states of itself for the class of the object to resolve (`InvocationMatch`, a runtime `MethodInvocation`) and the returning descriptions a class selects among its methods by enter the emitted module: one per run unit; each distinct value is a `static readonly` field of the module's `__MethodResolution` class (OO_DESIGN, "Method resolution") |

OO orchestration is bind orchestration (`CompilationGroupBinder.Bind`); `ProgramEmitter` emits the already-bound
class/factory/interface units.

---

## 3. `RuntimeRefs` — the typed runtime catalogue

A lowering names a runtime member as a typed reference, never as text. `Compiler.SourceGen`'s `RuntimeMembersGenerator`
reads every `[GeneratedCodeCallable]` member of the runtime assembly from its compiled symbols, and the base-library
members `Lowering/Tree/base-library.members.txt` names, and writes `RuntimeRefs` into the Lowering compilation:
`RuntimeRefs.Types.X` is a type a signature names and `RuntimeRefs.X.Name` the `MethodRef`, `CtorRef`, `FieldRef` or
`PropertyRef` of that member. A runtime rename or re-shape moves the reference, and a lowering that names a vanished
member stops compiling. The same generator
writes the CIL catalogue (`RuntimeMembers`) into `Backend.Cil`, so the tree and the IL emitter name one list
(DESIGN-emit-tree.md §4, "The runtime catalogue"; DESIGN-backend-abstraction §2.3).

---

## 6. Risks

5. **R5 — backend neutrality.** A bound or model member that carries C# text would tie the tree to one back end. Two
   things hold it: the neutrality contract (DESIGN-backend-abstraction §6) holds every text member of a bound or model
   node to the invariant, and the IL emitter is a live second consumer that reads only the emit tree, so a lowering that
   states C# instead of .NET semantics fails its translation.
