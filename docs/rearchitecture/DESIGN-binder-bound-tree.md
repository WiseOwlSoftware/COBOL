# DESIGN — Target Binder Pipeline & Bound-Tree / IR

Status: IMPLEMENTED (rearchitecture — PHASE-07 Steps 1–12, phase complete). The binder decomposition in this design
is built in the tree: the DAG-validated pass framework, the immutable `BoundCompilation` + the ONE scoped
`SymbolTable`, the source-generated exhaustive bound-tree visitor, the god-class dissolution into
`BinderContext`-threaded per-verb collaborators, the `StorageFormPass`, the structural (non-string) `Place`
(Step 11), and the FUNCTION-argument grammar (Step 12 — arguments bind through the ONE `ArithmeticExpressionBinder.BindExpr`;
the hand-rolled intrinsic argument parser is deleted). The §7 open questions were resolved during execution (the
source generator was adopted).
Scope: the binding middle-end of the greenfield compiler (`src/WiseOwl.Cobol.Compiler/Binding/**`) and the
bound-tree contract it produces (`Binding/Bound/`). Dimension: **Target binder pipeline &
bound-tree/IR design**. Sibling design docs own the data model (`DataItem`/`PicInfo`/`Place`/`StorageForm`),
the emitter decomposition, the editions framework, and the driver/pipeline shell; this doc cites them where
they meet the binder and declares the dependencies explicitly at the end.

SSOT alignment: `docs/DESIGN.md` §1.1 (no shared branch-level IR; one shared emit tree), §2 (bind-once bound tree), §16 (build
order), §18 (settled decisions). This design **keeps** the §1.1/§18.23 rejection of a shared CIL-shaped branch IR and
works within it — see §3.3 for the precise distinction between the *rejected* branch IR, the *adopted*
semantic-normalization-on-the-bound-tree, and the structured **emit tree** below the bound tree (kb/Work PB6838,
`DESIGN-emit-tree.md`).

> **The binder is edition-agnostic (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1).** Version conformance is one mechanism, and this doc's binder contract reflects it
> in three ways: (1) the binder makes ZERO `ConstructRegistry.Check` calls — edition gating is a single
> `VersionConformancePass` over the bound tree (the sole syntactic+semantic gate). (2) NO
> `.Syntax` back-reference is added to any bound node — the bound tree's invariant (the header of `BoundProgram.cs`) stands. The pass identifies
> syntactic introduction/removal/phrase gates via a PRESENCE-based parse-tree arm (over `GroupBindContext.Tree`, running
> after bind) — introduction gates must fire on the construct's RECOGNITION, not its bound node, which a below-edition +
> semantically-invalid construct never produces; semantic gates use bound-node type/attribute. (3) Bind and emit are separate driver-gated
> phases — codegen runs emit-only-if-clean, never on an errored tree. Pipeline: parse → edition-agnostic bind →
> VersionConformancePass → emit-if-clean → backend; there is no `ReservedWordEditionHints`. Full design:
> `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`.

---

## 1. Current problem (grounded)

This section records the problems this design removes. The single C# emitter it names is gone: its work is the
lowering's emitters (`src/WiseOwl.Cobol.Lowering`), and its binding half is `BindPipeline`, run by `CompilationGroupBinder`.

The binding middle-end is one of the two worst architectural-debt centers in the tree. Five concrete,
code-anchored problems:

### 1.1 Implicit pass ordering — the prime latent-bug class
`DataBinder.BindResolve` (`Binding/DataBinder.cs:210-258`) is a hand-ordered sequence of ~15 post-build passes
(`ExpandTypes → UsageInheritancePass → InheritSignClauses → ResolveRedefines →
ClassifyRedefinesClasses → CheckStrongTypeDeclarations → OoRouteMethodRedefinesBackings → OdoResolve →
DynamicResolve → ResolveFiles → GateNationalRecords → ResolveReports → CallBindExternalAndGlobal →
PtrBindBasedAndAddressables → the FILE-record whole-group loop`). The ordering constraints are real (the code
comment at :212-217 explains that `InheritSignClauses` MUST precede `ClassifyRedefinesClasses` because a
SEPARATE sign widens the image that feeds class-max width) but they exist ONLY as prose + call order. Nothing
asserts that a pass's inputs were produced. Reordering, inserting, or a future feature's new pass silently
mis-computes with no failure. This is the exact "check gated on the wrong condition → silent mis-compile" class
the rearchitecture targets.

There is a SECOND, hidden pass pipeline: the real middle-end orchestrator is the emitter's run-unit
entry — ~12 more implicit sequential passes (collect units, bind
interface/class/program data, validate overrides, bind bodies, build the UDF table, bind procedures, re-sync
`StoreAsImage`, `MarkStoreAsImage`, compute the EC gate, qualify file connectors) buried INSIDE the codegen
class. The driver's own phase names (Bind / Emit / Roslyn) are a fiction: there is no Binder phase boundary.

### 1.2 No symbol table — a public-mutable-dictionary blackboard
`DataBinder` exposes ~30 public get-only-but-mutable collections (`Roots`, `ByName`, `Conditions`,
`IndexFields`, `CapacityRegisters`, `TypeDecls`, `Files`, `FilesByName`, `Switch*`, `Alphabets`, `UserClasses`,
`Reports`, `WholeGroupReferenced`, `OoPendingPropertyOps`, `CompilerTemps.Clones`, …). These ARE the module's API.
Downstream phases both read AND write them: `ReferenceResolver` writes `WholeGroupReferenced` during procedure
binding (`ReferenceResolver.cs:280,303`); `StatementBinder.MoveFigurative` writes `DataItem.StoreAsImage`;
The emitter writes `StoreAsImage` via `MarkStoreAsImage` AFTER binding and re-syncs `CompilerTemps.Clones`.
There is no ownership boundary and no immutability — every collection is an open write channel.

Name lookup is quadrupled: `LookupData`, `LookupDataInScopeOf`, `TryGetVisibleIndexField`, `IndexFieldFor` —
because OO method scoping (`ActiveMethodScope`, `OoMethodDataScope`) is a parallel shadow name-model that
consumers must opt into. Callers pick the wrong overload and silently miss method-local shadowing.

### 1.3 God-class binders
`StatementBinder` is ONE `sealed partial class` shattered across 23 files (~9.4k LOC) doing five fused jobs:
procedure-table construction, statement dispatch, expression/condition binding, the single relation checkpoint,
and inline SR/edition validation. The partials share full private state, so "how binding works" requires opening
23 files. `DataBinder` is the same pattern across 7 files (~3.9k LOC). Feature partials give the *illusion* of
decomposition (`Binding/Bound/StatementBinder.KeyedIo.cs`, `.Sort.cs`, `.Intrinsics.cs`, …) but they are the same
object with no enforced boundary.

### 1.4 Hand-maintained god-switches, no exhaustiveness
Statement dispatch is two parallel hand-switches kept in lockstep by convention: `BindStatementCore`
(`StatementBinder.cs:170-231`, ~50 arms) and the emitter's `EmitStatement` (~79 cases), each
ending in a loud `_ =>` / `default` that defers an unhandled node to a RUNTIME `LoudStmt`/`BoundUnsupported`
rather than a compile error. The same bound tree is walked by ≥5 more independent type-switches
(`BoundStores.StoreKindOf`, `NumericRenderer.Render/AsNum`, `OperandText.AsString/IsString`,
`ConditionRenderer.Render`, `AlterCollectFields`). Adding a bound node is shotgun surgery across ≥7 sites with
zero compiler help; a forgotten arm ships as a runtime throw.

### 1.5 Smart emitter / semantics leaking past the bound tree
The bound tree is supposed to be the SSOT (the header of `BoundProgram.cs` — "the backend renders the bound tree, it never
re-walks the parse tree"). In practice the emitter re-derives semantics the binder resolved: `EmitMove`'s
`ConvertSource` re-classifies MOVE category at emit time; the emitter reads
binder-set `DataItem.StoreAsImage`/`IsStrongGroup`/`ImageWidth` — a binder→emitter channel OUTSIDE the bound
tree; and binder verb partials assemble runtime C# STRINGS directly (`CobolTable.At(...)`, `RefReceiving(v)`,
`$"{Path}.{child.CsName}"` in `Initialize.cs:327-385`) — bind-time code building emit-time C#, blurring the §2
bind/emit boundary. `Place.Read()/Write()` emit raw C# strings (`Place.cs:124-138`).

Net effect: correctness depends on an implicit, undeclared execution order spread across the binder, the shared
data model, and the emitter — the definition of the fragility the rearchitecture must remove.

---

## 2. Target design — overview

Four structural moves, each attacking one problem class, all preserving the HARD INVARIANTS (typed-native only,
spec-first, one canonical mechanism, no shared branch-level IR):

1. **A real `Binder` phase** with an explicit, **manifest-driven pass pipeline** (`BindPipeline`) whose passes
   declare `Requires`/`Produces` capability tokens; the DAG is validated at startup and a completion-phase gate
   makes "read a fact before its producing pass ran" a hard error, not a silent miscompile. This absorbs BOTH
   `BindResolve` and the binder half of `CallEmitRunUnit`.
2. **An immutable `BoundCompilation` result + a `SymbolTable`/`ScopeResolver`** replacing the 30 public mutable
   dictionaries. Mutation happens only inside passes via a write-capability handle; downstream phases (emitter)
   receive a read-only view. OO method shadowing folds into the ONE `ScopeResolver.Resolve`, deleting the lookup
   quadruple.
3. **Source-generated exhaustive dispatch** over the bound tree (`IBoundStatementVisitor<T>` + a generated
   `Accept`), so `EmitStatement`, `BoundStores`, and the renderer switches become exhaustive — a missing arm is a
   COMPILE error. The five error-node families get one `IBoundError` marker.
4. **Real collaborator classes** over an injected `BinderContext`, replacing the partial-class god objects; and a
   thin **semantic-normalization step on the bound tree** (NOT a lowered branch IR) that moves emit-time
   re-classification (MOVE kind, storage form, table-access polarity) back onto the bound node, making the
   emitter a pure renderer.

The pipeline shape becomes literal and matches the driver's phase names:

```
Frontend (parse) ──► Binder (BindPipeline: N ordered passes) ──► BoundCompilation ──► Backend (emit) ──► Roslyn
```

---

## 3. Target design — concrete

### 3.1 The pass framework (`Binding/Pipeline/`)

A pass is a unit of forest computation that declares what forest facts it consumes and produces. Capabilities are
an enum of named facts, NOT free strings, so the DAG is compile-time enumerable and greppable.

```csharp
namespace WiseOwl.Cobol.Compiler.Binding.Pipeline;

/// One computed forest fact. A pass may only READ a capability listed in Requires and may only
/// WRITE (mark produced) a capability listed in Produces. The manifest validates the DAG at startup.
public enum Capability
{
    EntryTree,             // the DataItem forest exists (produced by declaration binding)
    TypesExpanded,         // TYPEDEF/TYPE clones materialized (ExpandTypes)
    UsageMarkersResolved,  // USAGE INDEX/marker PicInfo resolved (was ResolveIndexItems)
    UsageInherited,        // group USAGE pushed to leaves (InheritUsageClauses)
    SignInherited,         // group SIGN pushed to leaves (InheritSignClauses)
    RedefinesResolved,     // REDEFINES/RENAMES targets bound (ResolveRedefines)
    RedefinesClassified,   // shared-storage classes + tiers assigned (ClassifyRedefinesClasses)
    StrongTypesChecked,    // §2023:13.18.57.3 SR3/SR4
    OdoResolved, DynamicResolved, FilesResolved, NationalGated, ReportsResolved,
    ExternalGlobalBound, PointersBound,
    ProcedureBound,        // PROCEDURE DIVISION bound to BoundProgram(s) (produces WholeGroupReferenced facts)
    StorageFormComputed,   // the single StorageForm/StoreAsImage decision (§3.4) — REQUIRES ProcedureBound
}

public interface IBindPass
{
    string Name { get; }
    IReadOnlyList<Capability> Requires { get; }
    IReadOnlyList<Capability> Produces { get; }
    void Run(BindContext ctx);
}
```

`BindPipeline` owns the ordered list, validates it once, and runs it:

```csharp
public sealed class BindPipeline
{
    private readonly IReadOnlyList<IBindPass> _passes;
    public BindPipeline(IReadOnlyList<IBindPass> passes) { _passes = passes; ValidateDag(); }

    // Startup assertion: for every pass, every Required capability is Produced by an EARLIER pass.
    // A violation throws a CompilerConfigurationException at construction (fail-fast, never at runtime
    // on a user program). This is the structural cure for the pass-ordering latent-bug class (§1.1).
    private void ValidateDag() { /* accumulate produced-set; assert Requires ⊆ produced-so-far */ }

    public void Run(BindContext ctx)
    {
        foreach (var p in _passes) { p.Run(ctx); ctx.MarkProduced(p.Produces); }
    }
}
```

**Completion-phase gate (the second half of the structural cure).** The manifest guards *pass* order; a
complementary guard protects *field reads* on the data model. `BindContext` carries a `Capability` "watermark"
(highest capability produced so far). Late-resolved `DataItem`/`OccursSpec`/`RedefinesClass` facts
(`Class`, `Tier`, `ClassOffset`, `CapacityRegister`, `StorageForm`) are read through accessors that assert the
watermark has reached the producing capability — in Debug builds this is an `assert`; it converts today's silent
"read a null Tier" into a loud, located compiler error. (Reads are pervasive, so the accessor is a thin
`ctx.Require(Capability.RedefinesClassified)` at the small number of pass entry points, not per-field.)

The canonical pass list (the manifest — the ONE place a maintainer reads to learn the order) lives in
`Binding/Pipeline/BindManifest.cs`:

```csharp
public static IReadOnlyList<IBindPass> Standard() =>
[
    new DeclarationPass(),          // Produces EntryTree (OPTIONS, SPECIAL-NAMES, FILE-CONTROL, FD/SD, WS, LINKAGE, PD formals)
    new ExpandTypesPass(),          // R:EntryTree            P:TypesExpanded
    new UsageMarkerPass(),          // R:TypesExpanded        P:UsageMarkersResolved   (renamed from ResolveIndexItems)
    new UsageInheritancePass(),     // R:UsageMarkersResolved P:UsageInherited
    new SignInheritancePass(),      // R:UsageInherited       P:SignInherited
    new RedefinesResolvePass(),     // R:SignInherited        P:RedefinesResolved
    new RedefinesClassifyPass(),    // R:RedefinesResolved    P:RedefinesClassified
    new StrongTypeCheckPass(),      // R:RedefinesClassified  P:StrongTypesChecked
    new OoRedefinesRoutePass(),     // R:RedefinesClassified  P:(routing)
    new OdoResolvePass(),           // R:RedefinesClassified  P:OdoResolved
    new DynamicResolvePass(),       // R:OdoResolved          P:DynamicResolved
    new FilesResolvePass(),         // R:RedefinesClassified  P:FilesResolved
    new NationalGatePass(),         // R:FilesResolved        P:NationalGated
    new ReportsResolvePass(),       // R:FilesResolved        P:ReportsResolved
    new ExternalGlobalPass(),       // R:EntryTree            P:ExternalGlobalBound
    new PointerBindPass(),          // R:EntryTree            P:PointersBound
    new ProcedureBindPass(),        // R:AllDataFacts         P:ProcedureBound      (runs StatementBinder over every unit)
    new StorageFormPass(),          // R:ProcedureBound       P:StorageFormComputed (§3.4 — the ONE StoreAsImage decision)
];
```

This single list REPLACES both `DataBinder.BindResolve:210-258` and the binder half of `CallEmitRunUnit`. Note
`ProcedureBindPass` runs BEFORE `StorageFormPass`: whole-group usage collected during procedure binding is an
INPUT to the storage-form decision, so the today's cross-phase mutation (emitter mutating the binder after the
fact) becomes a normal upstream→downstream data flow inside one pipeline.

### 3.2 The symbol table & the immutable result (`Binding/Model/`)

`Bind()` returns an immutable `BoundCompilation`; the emitter consumes a read-only view.

```csharp
public sealed record BoundCompilation(
    IReadOnlyList<BoundUnit> Units,          // one per program-unit / class-method-set
    OoClassModel Classes,                    // resolved class table (read-only projection)
    SymbolTable Symbols,                     // the ONE name/scope resolver
    IReadOnlyList<Diagnostic> Diagnostics);

public sealed record BoundUnit(
    DataModel Data,                          // the read-only data-division model (Roots + derived facts)
    BoundProgram Procedure,                  // the bound PROCEDURE DIVISION (unchanged node shapes)
    IReadOnlyList<BoundMethod> Methods);
```

`SymbolTable` collapses the lookup quadruple into ONE scoped resolver that already understands OO method
shadowing. There is exactly one lookup entry point:

```csharp
public sealed class SymbolTable
{
    // The ONLY name lookup. `scope` is the active method scope (or Program scope for non-OO code); OO
    // sibling-invisibility (§2023:11.7.4 GR5) is enforced HERE, not by callers choosing an overload.
    public bool TryResolve(QualifiedName name, Scope scope, out DataItem item);
    public bool TryResolveCondition(QualifiedName name, Scope scope, out Condition88 cond);
    public bool TryResolveIndex(QualifiedName name, Scope scope, out DataItem index);
    public IReadOnlyList<DataItem> Roots(Scope scope);
}
```

`LookupData` / `LookupDataInScopeOf` / `TryGetVisibleIndexField` / `IndexFieldFor` are DELETED; every call site
passes an explicit `Scope` (defaulting to `Scope.Program`). This makes scoped lookup the ONLY lookup — the
singular-pattern rule — and removes the "caller forgot the scoped overload → missed shadowing" bug class.

**Mutation discipline.** During binding, passes need to write into the model (register a condition, a capacity
register, a whole-group-referenced fact). They receive a `SymbolTableBuilder` (a write handle) inside
`BindContext`; the builder is sealed into the immutable `SymbolTable` when the pipeline completes. The emitter
never receives the builder — it receives `BoundCompilation`, whose collections are `IReadOnlyList`/read-only
interfaces. This closes every open write channel in §1.2 by construction. In particular the emitter's
`MarkStoreAsImage` write-back is DELETED (see §3.4).

### 3.3 The bound tree & the IR decision (§18.23)

**Decision: KEEP §1.1/§18.23 — there is NO shared branch-level IR.** The bound tree remains the single
backend-neutral model of the COBOL program; the C# printer preserves structure, and the IL emitter lowers structured
control to branches privately. **The bound tree is not the model every back end consumes (kb/Work PB6838):** `WiseOwl.Cobol.Lowering` lowers it once into a structured,
back-end-neutral **emit tree** (`DESIGN-emit-tree.md`), every code-generation decision is made there, and each back
end prints that tree. The emit tree is structured, not CIL-shaped, so the rejection below stands.

**And** we draw a sharp line the current code blurs, between things that all got loosely called "the bound
tree" or "the IR":

- **Lowered IR (REJECTED, unchanged):** CIL-shaped basic blocks / branch instructions. Would destroy the readable
  C# output. Not introduced.
- **Semantic normalization ON the bound tree (ADOPTED):** the bound node carries the fully-resolved *semantic
  classification* of the operation, so no consumer re-derives it. This is not a new IR layer — it is completing
  the bind-once contract that §2 and the header of `BoundProgram.cs` already promises but the emitter violates (§1.5).
- **The emit tree BELOW the bound tree (ADOPTED, kb/Work PB6838):** the .NET program the lowering
  decides (typed expressions, exact runtime members, explicit conversions, places, structured control, exception
  regions, closure environments, metadata declarations), printed as C# by one printer and as IL by another. It holds
  the code-generation decisions, never COBOL semantics: those stay on the bound tree, as the bullet above says.

Concretely, three classifications move from emit-time re-derivation onto the bound node:

```csharp
// MOVE: BindMove computes the category-conversion kind ONCE; EmitMove becomes a pure renderer.
public enum MoveKind { Group, ElementaryAlphanumeric, ElementaryNumeric, NumericEdited,
                       AlphaEdited, FigurativeFill, FigurativeToNumericImage, RefModSlice }
public sealed record BoundMove(Place Target, BoundOperand Source, MoveKind Kind, StorageForm TargetForm) : BoundStatement;

// Table access polarity travels on the Place, not re-decided at emit.
// Storage form (§3.4) travels on the Place/operand, not read off a mutated DataItem flag.
```

`ConvertSource`'s emit-time category switch is deleted; `EmitMove` reads `move.Kind`.
The emitter stops reading `DataItem.StoreAsImage`/`IsStrongGroup` — those facts arrive on the bound node.

**AS BUILT, the classification is PER RECEIVING OPERAND and carries the SENDER with it.** One `MOVE` has a list
of receivers (`BoundMove(BoundOperand Source, IReadOnlyList<Place> Targets)`), and they genuinely differ — a
ref-mod slice, a group and an elementary receiver can appear in one statement — so the sketch's scalar `Kind`
became `IReadOnlyList<MoveStore> Stores`, one `MoveStore(BoundOperand Sender, MoveKind Kind, MoveSenderOrigin Origin)` per target,
computed once at construction by `MoveClassifier.Classify`. The **sender** half is there because ISO §2023:14.9.25.4
GR2/GR3 rewrite the sending operand *per receiver*: a zero-length literal-1 "is treated as if it were the
figurative constant SPACE" (GR3: ZERO for a boolean literal) "and the receiving operand is other than a
dynamic-length elementary item", so `MOVE "" TO D-DYN, N-NUM` empties the dynamic-length item and space-fills
the numeric one from one statement. `MoveClassifier.Sender` is the one home of that rule,
`ZeroLengthItemRoute` the runtime half GR1's zero-length-*item* clause needs, `Origin` says WHICH rule
put the sender there (a written figurative is §2023:14.9.25.3 SR5's removed construct; a substituted one is
legal source, and a diagnostic about an unstorable fill must not blame the wrong rule), and every consumer — the
emitter's per-store renderer, `MoveBinder.MarkFillImageStorage`'s `StoreAsImage` fact — reads the answer off
`Stores` rather than re-deriving it. ⛔ `BoundMove.Source` remains the **written** sending operand and is what
every syntax screen reads (`MoveBinder`'s SR1/Table-16 arms, `VersionConformancePass.GateMove`'s SR5 gates):
GR2/GR3 substitute a *value*, and gating on the substitution would reject `MOVE "" TO PIC 9(3)`, which the
standard permits at every edition.

**AS BUILT, no kind names a PLACE SHAPE**: the sketch's `RefModSlice` is gone. The built enum
is `Group · GroupToElementary · FigurativeToNumericImage · FillNumber · Convert` — the CONVERSION one (sender, receiver) pair
takes — and a reference-modified receiver is classified like any elementary receiver, because ISO §2023:8.4.3.3.4 GR6
makes the slice "an elementary data item without the JUSTIFIED clause" (`MoveClassifier.ReceivingCategory` reads
its category through `RefModPlace.Category`, never numeric). A `RefModSlice` kind answered before the sender was
asked, so a signed numeric sender moved its operational sign into the slice, against §2023:14.9.25.4 GR6a. The slice
is only the place the emitter's receiving half writes: `MoveEmitter.SliceStore` (Convert; the run-time-length
splice and §2023:8.3.3.6.4 GR2's whole-slice figurative fill) over the ONE `SendingCharacters`, and
`ReceivingStore.SliceStorageArea` (GroupToElementary; GR4's unconverted storage bytes).

**A FILL THAT SENDS A NUMBER IS ITS OWN KIND, `FillNumber`, decided at bind**. A digit-only `ALL "literal"`,
or a HIGH-VALUE / LOW-VALUE whose character a PROGRAM COLLATING SEQUENCE makes a digit, into a numeric or
numeric-edited receiver sends a NUMBER, converted or edited by the receiver (§2023:14.9.25.4 GR6; the number's width by edition
is the register row `DialectBehavior.FillNumberSpansReceiverDigits`, VCR 7.138). The digit is a bind-time fact of the operand:
the one producer of a written figurative, `LiteralOperandBinder.FigurativeOperand`, records it in the alphanumeric and the national
sequence (`BoundFigurative.AlphanumericDigit`, `NationalDigit`), and `MoveClassifier.SendsNumber` / `FillDigit` pick the one of
the receiver's class (§2023:14.9.25.4 GR7 Table 17). `Kind` answers `FillNumber` before `FigurativeToNumericImage`, so
`MoveBinder.MarkFillImageStorage` never forces such a receiver into image storage and the emitter renders the bound kind
(`MoveEmitter.ElementaryStore` does not re-ask the classifier; `AllLiteralNumber` only renders the digits).

**GR1's zero-length-*item* clause is CONDITIONAL, and §2023:8.5.4 says on what.** `ZeroLengthItemRoute` emits a
runtime length test only for a sending shape that carries its own length field; a reference-modified or
function-identifier sender is first frozen into `SendingValueTemp`'s carrier by `MoveBinder`, and
`MoveClassifier.NeedsLengthFreeze` decides when. It asks `CanBeZeroLengthItem` — §2023:8.5.4's own enumeration —
because the *shape* is not the whole antecedent: item 9 admits a reference-modified item only "when that has
been permitted by use of the compiler directive REF-MOD-ZERO-LENGTH" (outside such a region §2023:7.3.23.3 GR1 raises
EC-BOUND-REF-MOD instead of producing a zero-length item), and item 6 admits "an intrinsic function that returns
a zero-length value", which a NUMERIC function never is — §2023:15.4 puts its returned value in a temporary
elementary data item with at least one digit position. Freezing on the shape alone would be a wrong answer rather
than a wasted temp: a numeric function sender re-described into a fixed S9(21)V9(9) item, narrower than a
standard-decimal or floating-point result, re-rounds `MOVE FUNCTION E` into a 31-digit item (the numeric
intermediate is described for its value, but a numeric function never needs the freeze).

**GR4's elementary-vs-group decision is ONE predicate asked of BOTH operands** — `MoveClassifier.IsGroupPlace`,
read by `IsGroupSender` for the sending side and by `Kind` for the receiving one, because GR4 states one rule
over both ("the sending operand is either a literal or an elementary item AND the receiving item is an
elementary item"). It is not purely structural in either direction: §2023:13.18.45.4 GR2 makes a level-66
`RENAMES … THROUGH` alias an alphanumeric GROUP item although this compiler models it as one composed
elementary alphanumeric view (`RenamesPlace`, which exists only for the THROUGH form — GR1's no-THROUGH alias
forwards to the renamed item's own place), §2023:13.18.29.4 GR1b/GR2b make a bit or national group act as an
elementary item, and §2023:8.4.3.3.4 GR6 makes a reference-modified result elementary. Re-spelling the test on the
receiving side is how the two sides came to disagree.

**GR4's "no conversion of data from one form of internal representation to another" is ONE codec asked in BOTH
directions** — `StorageImage.GroupMoveSender`, called by the group-receiver and group-sender arms of
`MoveEmitter` alike. For a field operand it is `StorageImage.Of`, the per-shape storage recipes (zoned, radix-2,
BCD, IEEE, UTF-16BE national, packed bits); for a literal or figurative it is the operand text, which has no
internal representation to preserve — except that a numeric literal sends its DIGITS only (no sign, no decimal point:
docs/CONFORMANCE.md D-B4), and a national or boolean value (a national literal, a national or boolean
function) sends the UTF-16BE pairs or packed bits its usage has (D-B3), which the call boundary also
carries beside the characters when it cannot see the formal (`MoveSending.StorageImage`). The operand *text* is the wrong reader for that clause on an elementary
sender: it renders a COMP-3 item as its zoned DISPLAY digits, which is the conversion the clause forbids and
also occupies the wrong number of character positions.

**Place stays the lvalue abstraction but stops being a string.** Today `Place.Read()/Write()` return raw C#
(`Place.cs:124-138`). Target: `Place` holds STRUCTURED path segments (root item + subscript `BoundExpr`s + optional
ref-mod span); the *emitter* owns rendering path→C# text. This removes the "binder builds emit-time strings"
leak (§1.5) and lets the CIL backend render the same structured Place differently. (Detailed Place shape is owned
by the data-model sibling design; this doc requires only that Place carry structure, not text, so the binder
produces no C# strings.)

**Dispatch: source-generated exhaustive visitor.** The generator adds, from the `[BoundNode]` roots:

```csharp
public interface IBoundStatementVisitor<out T> { T VisitMove(BoundMove n); /* … one per node … */ }
public abstract partial record BoundStatement { public abstract T Accept<T>(IBoundStatementVisitor<T> v); }
```

A small **source generator** (`Binding/Bound/BoundVisitor.g`) emits the per-record `Accept` overrides and the
visitor interface from the record hierarchy, so adding a `BoundStatement` record without handling it in every
visitor is a COMPILE error. `EmitStatement`, `BoundStoreAnalysis` (renamed from `BoundStores`),
`NumericRenderer`, `ConditionRenderer`, `OperandText`, `AlterCollectFields` all convert from a `switch`+`_ =>`
into `IBoundStatementVisitor<T>` implementations. The loud runtime defaults are DELETED. The five error families
(`BoundUnsupported`/`BoundOperandError`/`BoundExprError`/`BoundConditionError`/`BoundBoolError`) get one
`IBoundError` marker so a visitor handles "any error node" once. ⛔ **As built, the error families are CLOSED
types:** `BoundRejected` has a private constructor and is obtained only through its factories (`Report` / `Reported`), and
the four value-channel error nodes `BoundExprError`, `BoundOperandError`, `BoundBoolError` and `BoundConditionError` each wrap
the ONE failure payload `BoundFailure` (feature and unbuilt mark) behind a private constructor and are made
only by its four generic factories `BoundFailure.Refused<T>` / `Report<T>` / `Unbuilt<T>` / `Carry<T>` (over
`IBoundErrorNode<T>`, whose `Of` each node implements explicitly), so every channel has the same factories and the same
unbuilt mark; those factories put them on the `EditionContext` refusal ledger, which `StatementBinder.BindStatement` checks per statement (COBOL2362 for a
refusal that drew no error; COBOL1756 for an unbuilt operand) — `DESIGN.md` §1.4 is the contract. The reference resolver's own answer is closed the same way:
`RefResolution` — `Place | Reported | Deferred` — from which a caller picks its refusal node, with `DeferredShape` the one
census of unbuilt reference shapes. (If the owner declines a source generator, the
fallback is a hand-written `abstract` visitor base with no default method — the compiler then forces every
visitor to implement every node; slightly more boilerplate, same exhaustiveness guarantee. See OPEN QUESTION 1.)

### 3.4 The `StorageForm` pass — killing the `StoreAsImage` mutable flag

`StoreAsImage` is today recomputed/mutated at 7+ sites across three layers (§1.2, dossier duplication-dispatch
HIGH). The data-model sibling design defines a single computed `StorageForm` discriminator (NativeLong / Int128 /
Float / Double / StringImage / TierBWindow / TierCByte / DynTable / ObjectRef / Pointer). This binder design owns
WHERE it is computed: **`StorageFormPass`, a single pass running after `ProcedureBindPass`** so it sees all facts
including whole-group procedure-division use. It writes `StorageForm` as an init-only fact through the builder;
after the pipeline it is immutable. `MarkStoreAsImage` is `StorageFormPass`'s, and code generation writes no
`StoreAsImage` and re-syncs no `CompilerTemps.Clones`. The FILE-record whole-group loop at `DataBinder.cs:238-257` folds into
`StorageFormPass` (it is the same rule). This removes the last emitter→binder write-back.

### 3.5 God-class decomposition — collaborators over `BinderContext`

`BindContext` is the shared, mostly-immutable spine threaded to every pass and every collaborator:

```csharp
public sealed class BindContext
{
    public required Core.ProgramUnitContext Parse { get; init; }
    public required EditionInfo Edition { get; init; }          // immutable (editions sibling design)
    public required IDiagnosticSink Diagnostics { get; init; }  // the ONE sink (editions/driver sibling design)
    public required SymbolTableBuilder Symbols { get; init; }
    public required ReferenceResolver Refs { get; init; }
    public required RecordLayout Layout { get; init; }          // the ONE offset/width service (dossier reorg)
    public Capability Watermark { get; private set; }           // completion-phase gate (§3.1)
    // scoped push/pop for OO method binding, replacing ambient ActiveMethodScope mutation:
    public IDisposable EnterMethodScope(Scope s);
}
```

`StatementBinder`'s 23 partials become real classes over `BindContext`, matched to the existing seams:
`ProcedureTableBuilder` (paragraphs/sections/declaratives/pc + `ResolveProcedure`), `ArithmeticExpressionBinder`,
`LiteralOperandBinder`, `OperandBinder`, `ReceivingOperandBinder`, `ConditionBinder` (incl. `AbbrevCarry`, `CheckedRelational`), and per-verb binders `MoveBinder`, `ArithmeticBinder`,
`IfBinder`, `PerformBinder`, `KeyedIoBinder`, `SequentialIoBinder`, `SortBinder`, `StringBinder`, `InspectBinder`,
`InitializeBinder`, `IntrinsicBinder`, `UdfBinder`, `ReportWriterBinder`, `CallBinder`, `SetBinder`, `InvokeBinder` and the binders beside it (DESIGN-architecture-review §8.3).
The core `StatementBinder` shrinks to the dispatch table + shared helpers. `DataBinder` likewise splits into
`FileControlBinder`, `SpecialNamesBinder`, `ReportSectionBinder`, `RedefinesClassifier`, `TypedefExpander`,
`LinkageBinder`, `PointerBinder`, `OoMethodDataBinder` — each a pass or a pass-owned collaborator.

**Inline SR/edition validation moves out.** The `data.Edition.Error(...)` calls smeared through the binder
(MOVE figurative gates, composite-of-operands, boolean/class/pointer relation rules) route through a
rule types of `Binding/StatementRules/` (one per verb family or rule family: `OpenRules`, `InspectRules`,
`RelationConditionRules`, `ArithmeticCompositeRule`, …), keeping the binder about *producing bound
nodes* (`project_dual_backend_goal` spirit). The binder asks its rules type (`_openRules.CheckOpenModeForFile(...)`); the
edition behaviour tables own "what is legal at which edition" and reports to the `IDiagnosticSink`.

**Shared helpers deduplicated (one canonical mechanism per job):** `PhraseBlocks.BuildPair(blocks, notFirst)`
(the ON/NOT-ON extractor, ~8 clones → 1), `RecordLayout` (offset/width/key-index, replacing Sort vs KeyedIo vs
FieldEmitter vs OdoModel copies), `CobolLiteral.Decode` (the tripled `DecodeCobolString` → one Common/ codec),
`DataItem.Root` (the 4× RootOf walk → one accessor), `FigurativeConstants` (the 4-site figurative-fill → one
service). These are cross-cutting with the emitter-renderer sibling design; the binder owns the bind-side callers.

### 3.6 The §2023:8.8.1.1 operand funnel — every entry declares its rule

⛔ **An operand slot DECLARES that ISO §2023:8.8.1.1 governs it; it never acquires the rule BY DEFAULT by being
handed to `ArithmeticExpressionBinder.BindExpr`.** A default scatters the decision (an enum member, a call-site comment, a
private category switch, or **nowhere at all** in a token renderer), and every scattered copy is a defect of its own.

Every operand slot answers **four independent axes**, and all live in `OperandContextRules.Rules()`
(`OperandContextRules.cs`), a switch with no discard arm:

| Axis | Question | Clause |
|---|---|---|
| **A — NumericClassScreen** | Does §2023:8.8.1.1's class-numeric screen govern this position, or does the position have its own syntax rule? | §2023:8.8.1.1 |
| **B — IndexNameScreen** | Is the index-**name** screen applied here, or is this one of r7's five contexts? | §2023:13.18.38.3 SR7 |
| **C — IndexDataItemAdmitted** | May a class-index **data item** be referenced here? | §2023:13.18.60.3 SR10 |
| **D — BooleanOperandAdmitted** | Is the slot's written shape ALSO a boolean expression, so that a class-boolean operand is as legal as a numeric one? | §2023:8.8.2, §2023:8.4.3.2.3 SR8 |

| `OperandContext` | A | B | C | D | Why |
|---|---|---|---|---|---|
| `Arithmetic` | screen | screen | no | no | the plain arithmetic-expression position |
| `ArithmeticIndexWindow` | screen | exempt | yes | no | BOTH lists name it (SET amounts and values; a SEARCH or relation operand that is a bare name never reaches the expression spine) |
| `ArithmeticIndexNameWindow` | screen | exempt | no | no | r7 lists it, SR10 does not (subscript segment · PERFORM VARYING FROM/BY) |
| `FunctionArgument` | exempt | screen | yes | no | a SOLE intrinsic argument: the function's own §15.x argument rule governs (COBOL1627) |
| `GroupedFunctionArgument` | screen | screen | no | yes | a PARENTHESIZED sole intrinsic argument is an arithmetic expression (§2023:8.8.1.1) and also "a boolean expression enclosed in parentheses" (§2023:8.8.2), the two alternatives §2023:8.4.3.2.3 SR8 lists beside the identifier and the literal |

⛔ **AXIS C IS NOT A CONSEQUENCE OF AXIS A, and assuming it was is a measured mistake.** The two index lists
are genuinely different rules about different things:

- **r7** (index-**name**): *as a subscript · PERFORM VARYING · SEARCH VARYING · SET · a relation-condition operand.*
- **SR10** (index **data item**): *a SEARCH or SET statement · a relation condition · an intrinsic function
  argument · an inline method invocation argument · the USING phrase of a procedure division header · the USING
  phrase of a CALL or INVOKE statement.*

A **subscript** and **PERFORM VARYING** are on r7's list and not SR10's; an **intrinsic argument** and a **CALL
USING** phrase are on SR10's and not r7's. Deriving C from A ("class index is not class numeric") rejected
`SET IN1 TO IDN1` in **eight NIST programs** — every one a SET statement SR10 names outright. A rule that
enumerates CONTEXTS cannot be modelled as a property of the OPERAND
(`feedback_model_the_rule_shape_not_one_case`). The two lists are therefore TWO ROWS: the
contexts on both lists (`ArithmeticIndexWindow`) and the contexts on r7's alone (`ArithmeticIndexNameWindow`).
The Report Writer's VARYING (§2023:13.18.64.2, plain `arithmetic-expression-1/-2`) is on NEITHER list and needs no
member of its own — the row it would declare is `Arithmetic`'s, so it binds through `BindExpr`.

**The funnel's entry points, classified.** A slot is in exactly one row; a new statement operand belongs in one
before it is written.

Each row also declares its **LANE POSTURE** — what `--permissive` does — because r7 is enforced at four sites
and they do not all answer that the same way, and the split is legitimate. The axis is what the
SLOT IS, never which route reached it: an **arithmetic** position carries the documented GnuCOBOL
occurrence-number coercion (strict rejects · `--permissive` warns and computes); an **identifier** slot rejects
in BOTH lanes, because the slot needs an identifier and an occurrence number is not one — there is no coercion
to offer, and `dialect_two_axes` constrains the leniencies this compiler implements rather than requiring one.

| Entry | Rule that governs | Where | r7 lane |
|---|---|---|---|
| ADD/SUBTRACT/MULTIPLY/DIVIDE senders · COMPUTE RHS · CONTINUE AFTER · RETRY · ALLOCATE · START WITH LENGTH · boolean-shift count (bound here, then narrowed to §2023:8.8.2 SR5's ONE integer operand: Table 4 shape by `ExpressionFormationPass`, integer-ness by `OperandClass.IsIntegerOperand`) · CALL BY CONTENT/REFERENCE arithmetic arg | §2023:8.8.1.1 — genuinely `arithmetic-expression-1` | `BindExpr` | arithmetic: warn+coerce |
| SET TO / UP BY / CAPACITY / SIZE · pointer SET UP BY | §2023:8.8.1.1 + r7 window + SR10 | `BindIndexWindowExpr` | exempt (r7 lists them) |
| **COMPOUND** relation / EVALUATE operand (an arithmetic expression: `N < (K + 2)`, `IX + 1 = 4`) | §2023:8.8.1.1 — the index-name or index data item is an operand of the EXPRESSION, while r7 and §2023:8.8.4.2.13 name the relation's own operand | `BindExpr` | arithmetic: warn+coerce |
| PERFORM VARYING FROM/BY · D18 **subscript** segment | §2023:8.8.1.1 + r7 window; SR10 does NOT list them, so an index **data item** takes axis A | `BindIndexNameWindowOperandExpr` / `BindIndexNameWindowExpr` | exempt (r7 lists them) |
| RW VARYING FROM/BY | §2023:13.18.64.2 → §2023:8.8.1.1; on neither index list | `BindExpr` | arithmetic: warn+coerce |
| D18 **ref-mod** segment | §2023:8.4.3.3.3 SR4 → §2023:8.8.1.1; **r7 does NOT list a ref-mod position** | `BindExpr` | arithmetic: warn+coerce |
| simple/compound subscript name · ref-mod bound name (the token renderer's fast path) | §2023:8.4.2.3.2 / §2023:8.4.3.3.3 SR4 → §2023:8.8.1.1 | axis A: `PositionBinder.ScreenPositionOperandClass`; axis B: `ResolveSubscriptName`'s index arm → `IndexNameInPositionError` (a SEPARATE site) | arithmetic: warn+coerce |
| sign-condition operand | §2023:8.8.4.7.3 SR1 → §2023:8.8.1.1 | `BindOperandExpr` — reached by a **wrapper WALK**, not `BindExprCore` | arithmetic: warn+coerce |
| **SOLE** relation / EVALUATE comparand | §2023:8.8.4.2.1 + §2023:15.2 — **exempt**; the operand is a sending item of its own class | `RelationConditionBinder.ComparisonOperandOf` short-circuits — **one body**: EVALUATE's `BindValueOperand` calls it, since §2023:14.9.13.4 GR4a.6 makes each subject/object pair a relation. A COMPOUND comparand (an operator, a sign, or enclosing parentheses) is the computed operand of an arithmetic expression (`CompoundOperand`), never the item or literal it encloses | exempt (r7 lists a relation operand) |
| CALL … USING BY VALUE | identifier-4 and literal-2 alone: §2023:14.9.4.3 SR22 and SR23 — **exempt**; every other operand is `arithmetic-expression-1`: §2023:8.8.1.1 | `CallArgumentBinder.ExpressionOperand` + COBOL1628; `BindExpr` | identifier slot: SR22 refuses in BOTH lanes · expression: warn+coerce |
| intrinsic-function argument | the function's §15.x argument rule — **exempt** | `BindFunctionArgumentExpr` + COBOL1627 | arithmetic: warn+coerce |
| PERFORM … TIMES count | §2023:14.9.28.3 SR2 — **exempt** | `PerformBinder.CountOperand` | n/a |
| OCCURS DEPENDING ON data-name-1 | §2023:13.18.38.3 SR17 — **exempt** | `DataBinder.Odo` | n/a |
| ref-mod SUBJECT identifier-1 | §2023:8.4.3.3.3 SR1 — **exempt** | `RefModBinder.RefModExclusion` | n/a |
| STOP RUN / GOBACK … STATUS | §2023:14.9.42.3 SR2/SR3/SR4 · §2023:14.9.18.3 SR6/SR7/SR8 (SR6 over **identifier-2**) — **exempt**; the format is `{identifier-1 \| literal-1}`, so the screen is keyed on the BOUND SHAPE and reaches both parse arms — a constant-name substitutes literal-1 under §2023:13.10.4 GR1. The USAGE alternative asks `ItemCategory.UsageOf`, the ONE §2023:8.5.2.1 usage reader, so an alphanumeric group (*"treated as though it had a usage of display"*) is admitted and a strongly-typed / variable-length one is not | `TerminationStatusBinder.ScreenStatusOperand` + COBOL1704 | identifier slot: reject in BOTH lanes |
| arithmetic RESULTANTS | each verb's resultant SR — **exempt**; NOT a fourth copy of the §2023:8.8.1.1 sending question — a resultant turns on an axis §2023:8.8.1.1 does not have (numeric-edited is admitted at GIVING/REMAINDER/COMPUTE and barred at the in-place receivers) | `ArithmeticReceiverBinder.ScreenResultant` | n/a |
| GO TO … DEPENDING ON identifier-1 | §2023:14.9.17.3 SR1 — **exempt**; "a numeric elementary data item that is an integer" | `OperandPositions.GoToDependingSelector` → `OperandClassScreen` + COBOL2324 | identifier slot: reject in BOTH lanes |
| SEARCH … VARYING identifier-2 | §2023:14.9.37.3 SR5 — **exempt**; "a data item whose usage is index or a data item that is an integer", and not subscripted by identifier-1's first index-name (`SubscriptBinder.SubscriptNamesIndex`, shared with SR10) | `OperandPositions.SearchVaryingIdentifier` → `OperandClassScreen` + COBOL2325 | identifier slot: reject in BOTH lanes |
| SET Format-1 receiving identifier-1 | §2023:14.9.39.3 SR1 — **exempt**; "a data item of class index or an integer data item". SR2–SR4 are the sender relation, asked once per statement in `SetIndexBinder.ScreenIndexAssignmentReceiver` | `OperandPositions.SetIndexAssignmentReceiver` → `OperandClassScreen` + COBOL2326 | SR1/SR2: reject in BOTH lanes · SR3/SR4: `Removed` seam (strict rejects, `--permissive` warns and stores) |
| PERFORM VARYING / AFTER varied identifier | §2023:14.9.28.3 SR2 ("a numeric elementary item") and SR5 a) ("an integer data item" when the FROM phrase holds an index-name) | `OperandPositions.PerformVaryingIdentifier` / `OperandPositions.PerformVaryingIdentifierFromIndex` → `OperandClassScreen` + COBOL2120 | identifier slot: reject in BOTH lanes |
| WRITE … ADVANCING identifier-2 / integer-1 | §2023:14.9.51.3 SR14 ("an integer data item") and SR15 ("Integer-1 shall be positive or zero"); keyed on the BOUND shape so a constant-name is integer-1 (§2023:13.10.4 GR1) | `OperandPositions.WriteAdvancingIdentifier` → `OperandClassScreen`; integer-1 beside it in `SequentialIoBinder.ScreenAdvancingCount` — both COBOL2365 | reject in BOTH lanes |
| STRING … WITH POINTER identifier-4 · UNSTRING … WITH POINTER identifier-7 | §2023:14.9.43.3 SR7 · §2023:14.9.48.3 SR6 — **exempt**; "an elementary numeric integer data item" whose picture does not use the symbol P (`OperandClasses.UnscaledIntegerItem`); the size half (1 plus the size of identifier-3 / identifier-1) is `StringUnstringBinder.PointerTooSmall` beside the row | `OperandPositions.StringPointer` / `OperandPositions.UnstringPointer` → `OperandClassScreen` + COBOL1651 | identifier slot: reject in BOTH lanes |
| UNSTRING … COUNT IN identifier-6 · TALLYING IN identifier-8 | §2023:14.9.48.3 SR5 — **exempt**; "integer data items", and "the symbol 'P' shall not be used" | `OperandPositions.UnstringCountIn` / `OperandPositions.UnstringTallying` → `OperandClassScreen` + COBOL1651 | identifier slot: reject in BOTH lanes |
| VALIDATE identifier-1 | §2023:14.9.50.3 SR2 — a closure by EXCLUSION ("shall not reference a data item of class index, message-tag, object, or pointer"), so the row admits `NumericElementaryItem` and `OtherClassItem`; the elements of the operand (GR2) ask the same classifier through `OperandClassScreen.IsIn` | `OperandPositions.ValidateIdentifier` → `OperandClassScreen` + COBOL4778 | identifier slot: reject in BOTH lanes |

**⛔ A CLASS-CLOSED IDENTIFIER POSITION IS A ROW OF `OperandPositions`, NEVER A HAND CHECK AT ITS BINDER**
(`Binding/Procedure/OperandClassScreen.cs`). Where a statement's syntax rule reads
"identifier-n shall reference a data item of class …", the position is declared once — statement, operand, rule,
the rule's own words, the admitted `OperandClasses` set and the diagnostic — and the binder makes one call.
`OperandClassScreen.ClassesOf` answers the classes an operand is in from the ONE §2023:8.5.2.1 Table-2 classifier
(`ItemClass.ClassOfItem`) and the ONE §2023:5.5 integer primitive (`PicInfo.IsIntegerDescription`); a
reference-modified operand is none of them (§2023:8.4.3.3.4 GR6c), and an undecidable (recovery) class fails OPEN.
GO TO DEPENDING, SEARCH VARYING and the SET receiver were the SAME absence found three times — a bare
`FieldOperand` / `Refs.Resolve` and nothing asked — and the sibling sweep found the PERFORM VARYING induction
variable a fourth. The STRING and UNSTRING integer positions and VALIDATE's class closure were the other drift: each was
asked, by a private predicate at its binder, and the integer one was fixed twice in that copy alone until
the positions became rows. A rule that is not a row but is worded in the same classes (VALIDATE's elements,
§2023:14.9.50.4 GR2; SEND's "integer data item" operands) asks `OperandClassScreen.IsIn`, the same classifier. A FUNCTION-IDENTIFIER in a row's position is an
identifier (§2023:8.4.3.1.2 Format 1) that references a temporary elementary item (§2023:8.4.3.2.4 GR1), so the screen
classes it by its RESULT — the ONE integer classifier (`OperandClass.IsIntegerOperand`) and the ONE operand
category reader — rather than refusing it as "not a data item": an integer function meets "an integer data item",
a numeric one is refused under §2023:8.4.3.2.3 SR11 (the sending rows GO TO DEPENDING and WRITE
ADVANCING parse `sendingIdentifier`, bound by `SendingIdentifierBinder`). Positions whose rule also admits a LITERAL or a function
(PERFORM … TIMES, the STOP/GOBACK status) keep their bound-shape screens above; an arithmetic-expression position
is §2023:8.8.1.1's.

**⛔ The SOLE-vs-COMPOUND boundary is a RULE, not a statement property.** `IF FUNCTION LOWER-CASE(X) = Y` is
legal and `IF FUNCTION LOWER-CASE(X) + 1 = Y` is illegal **in the same statement kind**, because the second
operand is an arithmetic expression and the first is a §2023:15.2 sending item. No per-statement context member can
express that, which is why the comparand positions short-circuit their sole operands (data reference, numeric
literal, non-numeric literal, **function call**) instead of splitting the enum.

**⛔ "Is this operand of class numeric?" has exactly ONE answer**, `OperandClass.CandidateClasses`
(the §2023:8.5.2.1 Table-2 classifier) via `IsArithmeticOperandClass`; the receiving-side `ScreenResultant` asks the same classifier. A private category
switch misses the index arm and a `ResultCategory` test folds §2023:15.2 GR6 index functions into numeric; the one
classifier closes the index-data-item, pointer and object holes without a new rule, and keeps the owner's
numeric-edited decision by construction rather than by a hand-written arm.

**⛔ A word that stands for a literal is resolved in ONE place, `LiteralOperandBinder.LiteralAliasOf`.**
A constant-name ("as if literal-1 … were written where constant-name-1 is written", §2023:13.10.4 GR1) and a
symbolic-character ("defines a figurative constant", §2023:12.3.7.4 GR11a) both arrive as a bare data reference. The
resolution returns a `LiteralAlias` (the constant's definition or the symbolic character's value), `AliasOperand` binds
it to the shape the written literal takes (a symbolic-character is the bare `BoundAllLiteral`, `BeginsWithAll = false`:
fill when the context sizes it, one character when it does not, §2023:8.3.3.6.4 GR2/GR3), and every procedure position asks
it: `FieldOperand`, the numeric-expression `RefExpr` (COBOL0844 for a non-numeric alias), the receiving refusal
(COBOL1548), intrinsic and user-function arguments, INSPECT operands, the UNSTRING sender refusal, CALL Format 2's
keyword-less, BY CONTENT and BY VALUE literal-2 (§2023:14.9.4.3 SR23 asked of the alias) and INVOKE's literal-2 (§2023:14.9.23.3
SR16). A numeric constant-name in a BY CONTENT / BY VALUE / intrinsic-argument position keeps the expression path a
written numeric literal takes there. The chain had been written separately in six binders, and the positions missing a
half refused conforming source; every procedure binder asks the one resolution.

The resolution has two spellings of its input and no third: the bare data reference, for a position
the grammar writes `literal | dataReference` (the word may be identifier-1 there, so the §2023:8.4.6.1 own-item test is
asked first), and the bare `cobolWord`, for a position the grammar writes `literal | cobolWord` because no identifier
stands there (an inline method invocation's literal-1, §2023:8.4.3.4.2). Each position that names a PROGRAM — CALL literal-1
and its AS NESTED form, CANCEL, the program-address-identifier and the vendor `SET … TO ENTRY` — asks the alias FIRST and
hands the written literal or the alias to the ONE program-name reader, `ProgramNameLiteral` (§2023:14.9.4.3 SR2, §2023:14.9.5.3
SR2, §2023:8.4.3.13.3 SR2: an alphanumeric or national literal, not zero-length, formed by `ExternalizedNames.FormInEdition`);
INVOKE's literal-1 asks it before the identifier-2 arm. The DATA DIVISION positions read the constant table through
`DataBinder`'s own readers: the CODE clause's literal-1 (`BindCodeClause`), the Format-2 VALUE subscripts
(`TableValueSubscript`, grammar `valueTableSubscript : signedIntegerLiteral | cobolWord`) and the `integerOperand`
positions (`IntegerOperandValue`). A constant entry's own AS operand is §2023:13.10.2's literal-1 as well: an operand
written as one constant-name copies that constant's class, category and text (`ConstantEntryBinder.ConstantLiteralOperand`,
§2023:13.10.4 GR1/GR2; a numeric one is a single numeric literal by §2023:13.10.3 SR1, never the integer an expression makes),
and the pre-bind reader (`PreBindConstants.Identify`) follows the same chain for an AS phrase read before the data bind.

### 3.7 Statement PRE-ops and the ONE sending-value materialization

Several general rules say a value is computed **once, before the statement's effect**, and then used several
times. The bound tree expresses that with a statement-scoped **pre-op**: a binder appends a `BoundStatement` to
the shared `ProcedureBindState.PendingPreOps`, and the `StatementBinder.BindStatement` chokepoint drains its own suffix
into a `BoundSequence` placed ahead of the carrying statement (mark on entry, drain the suffix — the same
protocol a hoisted user-function activation and a §2023:15.4 function-bearing subscript temp already use). Registration
ORDER is evaluation order, so a nested materialization precedes its consumer without extra wiring.

**`Binding/Procedure/SendingValueTemp.cs` is the ONE materializer**, and the rule it implements is written in two
verbs' general rules:

- **§2023:14.9.25.4 GR1 (MOVE)** — "If identifier-1 is reference-modified, subscripted, or is a function-identifier,
  the reference modifier, subscript, or function-identifier is evaluated only once, immediately before data is
  moved to the first of the receiving operands", stated again as an equivalence: `MOVE a (b) TO b, c (b)` ≡
  `MOVE a (b) TO temp` / `MOVE temp TO b` / `MOVE temp to c (b)`, "where 'temp' is an intermediate result item
  provided by the implementor".
- **§2023:14.9.13.4 GR3 (EVALUATE)** — "At the beginning of the execution of the EVALUATE statement, each selection
  subject is evaluated and assigned a value, a range of values, or a truth value."

The materializer creates that intermediate result item through `CompilerTemps.Create` (the ONE
synthesized-temp constructor) with the **operand's own description**, so the store into it is an identity move
and the equivalence is exact: a data item clones its description (§2023:8.4.3.3.4 GR6's "unique data item" when
reference-modified, carried by a run-time-length item per §2023:8.5.1.10.4), and an ANY LENGTH item, a
dynamic-length item and a function-identifier of a character category take a run-time-length item, because their length is a run-time value
(§2023:13.18.2.4 GR1 b, §2023:8.5.1.10.4, §2023:15.4). A character function's text has no limit but the carrier's
(`CobolDynString.MaxLength`), so every character of it reaches each receiver.

**An operand that stands unchanged until its last use is not copied** (`SendingValueTemp.HeldExtent`). The selection subject of an EVALUATE no later
subject or object of which runs program code, and the sender of a MOVE to several receivers none of which can share its storage, keep their
characters for the whole statement. One that takes no evaluation to find (a whole item, an occurs-depending group included, whose count stays as well, or a part at literal positions) is read again where it
is used; one that does (a subscript or a reference modifier that is no literal) is held in a temporary of the PLACE of its characters
(`DataItem.HeldInPlace`), so it is evaluated once, as §2023:14.9.25.4 GR1 has it, and none of its characters is copied. A group element, which stays a group to
the rules that ask what it holds, is identified instead (`OperandIdentification`): its subscripts are evaluated once, and it is read where it stands. Where a receiver can share the
sender's storage the characters are copied, no more of them than the longest receiver takes.

**A NUMERIC value has no description, so it is held in no item.** The value of an arithmetic expression or of a numeric or integer function has as
many digits, and its point where, the computation gives it: a quotient, a power, NUMVAL's parse, a binary64, an SDIDI, an exact product of any
size. An item described at compile time is narrower than some value it would be given. `SendingValueTemp.Hold` therefore registers a
`BoundHoldValue` pre-op that evaluates the expression once into a statement local OF THE TYPE OF THE CARRIER IT WAS COMPUTED ON
(`NumericRenderer.Hold`), and puts a `BoundHeldValue` in the operand's stead, which reads that local with the carrier's own facts (scale, digit bound,
precision, whether it is an approximation). `MOVE FUNCTION PI TO Q1 Q2` stores in each what the one-receiver MOVE stores, and
§2023:14.9.13.4 GR3 c's subject is "assigned a numeric value according to the rules for evaluating an arithmetic expression", all of it. A question
about the operand as written (its type, whether it is an integer, the arithmetic that evaluates it, the text DISPLAY shows and LENGTH measures) is
asked of `BoundHeldValue.Source`. A native quotient that does not terminate is cut at guard digits past its receiver's scale (DOC-A.1-123), and a
held one is evaluated before what reads it is known, so it is evaluated for the largest scale a fixed-point receiver has
(`BoundHeldValue.WorkingScale`), and a condition evaluates the quotients beside a held value for the same scale (`ConditionRenderer.HeldScaleOf`):
`EVALUATE A / B WHEN A / B` compares one value with itself. The one numeric value that is moved into an item is an INVOKE's function argument, whose
item is the formal parameter's (`SendingValueTemp.MaterializeFor`; §2023:14.2.3 GR9).
A literal or figurative constant is NOT materialized: §2023:8.3.3.6.4 GR2 sizes it from the RECEIVER, so it has no
description of its own. **The identity store is the copy the operand's CLASS has** (`SendingValueTemp.IdentityStore`):
a MOVE for every item MOVE can store, and the SET that names the copy for the classes it cannot — an index data item
(§2023:14.9.39.4 GR2b), a data-pointer, function-pointer or program-pointer (§2023:14.9.39 Formats 7, 8, 9)
and an object reference (Format 5). A MOVE into a pointer clone stores nothing, so a MOVE copy would leave a pointer EVALUATE subject read by two WHEN
arms comparing a null intermediate. An address-identifier is never materialized: it is a
unique item CREATED at the reference (§2023:8.4.3.11.4 GR1), with no storage an earlier store could change.

A subject that is a data item is held as its CONTENT, by the pre-op `BoundHoldContent` (`SendingValueTemp.HoldSubject`): the copy reads no value, so a class condition on
the subject raises nothing (§2023:14.9.13.3 SR8, §2023:14.6.13.2 GR1 to GR3). Whether content can be invalid is asked of the
operand as it is referenced, so part of a boolean item is held the same way. The class conditions, relations and sign conditions of the statement all read the held item, never the
subject in place, which a function in an earlier WHEN phrase can change; the rules for the operand of a class condition are asked of the operand as written. Where GR3a assigns the subject its value, because an object other than a partial expression
uses it or none does, a `BoundHoldValue` of the held content follows, and content that is not valid raises there. A numeric-edited operand is held by the same copy wherever
an operand is held, because a MOVE between numeric-edited items de-edits (§2023:14.9.25.4 GR5).

**A group whose length is decided at run time freezes its EXTENT as well as its value.** A variable-length group (§2023:8.5.1.12) is cloned with its dynamic-length items and
dynamic-capacity tables, and the group move that fills the clone gives each its current length or capacity (§2023:14.9.25.4 GR9, §2023:14.6.9.2). An
`OCCURS DEPENDING` table has no length of its own to be given: a cloned DESCRIPTION has its maximum, so an intermediate cloned from an `OCCURS DEPENDING` group would hold the group's MAXIMUM
extent rather than its current one, and that is observable: with a 3-of-5 occurs-depending group into a
`PIC X(5) JUSTIFIED` receiver, §2023:13.18.38.4 GR8a's current extent right-aligns to `"  125"` while a
maximum-extent intermediate gives `"125  "`. `SendingValueTemp.FreezeOdoExtent` therefore creates a SECOND temp
holding data-name-1's value, stored as a pre-op ahead of the group store, with the clone's `OccursSpec.Depending`
pointed at it (inside `CompilerTemps.Create`, because `DataItem.OccursSpec` is init-only). That is GR1's other
sentence — "The length of the data item referenced by identifier-1 is evaluated only once, immediately before the
data is moved to the first of the receiving operands" — and without it `MOVE ODO-G TO N, Z` re-read the length
AFTER storing into `N` and sent one character to the second receiver. A DYNAMIC-LENGTH elementary sender is
frozen by §2023:8.5.1.10.4's own carrier.

**The ORDER of the two identifications has two halves**. GR1 evaluates identifier-1's
reference modifier, subscript or function-identifier "immediately before data is moved to the first of the receiving
operands" and identifies identifier-2 "immediately before the data is moved to the respective data item" — the
sender first, as §2023:14.6.4's left-to-right order has it, and §2023:14.9.49.4 GR11 ("the first one that occurs in the order
of evaluation") makes the order observable. The STORE half is the emitter's: a ref-returning
`CobolTable.At(T, Occ(I)) = <sender>` identifies its left operand before it evaluates its right, so each store renders
through `PlaceIdentification.SenderFirst`, which evaluates the sending value into a local first whenever both sides
identify at run time (`PlaceIdentification.IdentifiesAtRunTime`, which also counts a literal subscript into an
occurs-depending or OCCURS DYNAMIC table: §2023:13.18.38.4 GR7's bound test rides the table step, so `MOVE N (I) TO O (1)`
raised the receiver's EC-BOUND-ODO first). The PRE-OP half is the binder's. A receiver whose identification registers
pre-ops (a subscript or reference modifier the resolver cannot read in place — a function-identifier, a division, an
item read through a shared REDEFINES area — lowered to a §2023:15.4 temporary, or a user-function activation in one) is
resolved by `ReceivingOperandBinder.ResolveReceivingAtStore`, which takes those pre-ops off the statement's queue and keeps
them as the receiver's IDENTIFICATION BRACKET (`ReceiverBracket` keyed `WrittenReceiverKey`, on
`ProcedureBindState.ReceiverIdentifications`, wrapped by `BindStatement` into the statement's `BoundReceiverBrackets`),
which `ReceiverBracketEmitter.Receive` opens immediately before that receiver's store. Every statement
whose rules identify a receiver as it is stored resolves it that way: MOVE (§1985:VI.6.19.4 GR2), the arithmetic
statements (§2023:14.7.7 GR4b, DIVIDE's REMAINDER §1985:VI.6.11.4 GR4, the boolean COMPUTE's receivers among them), SET's identifier-1
(§2023:14.9.39.4 GR2), the receivers of its pointer formats 7 to 10 (GR12, GR14, GR16, GR20) and the conditional variable of each condition-name of
Format 4 (GR8: a separate SET statement each; `IdentifiedAtStore`), the PERFORM
VARYING induction variable (§2023:14.9.28.4 GR12) and the INTO phrase of READ and RETURN, whose identifier-1 is identified
"after the record has been read" (§2023:14.9.30.4 GR4b, §2023:14.9.34.4 GR5b, §1985:XI.4.3.4 GR6b). Before that, the
pre-ops were hoisted before the statement, so `MOVE 2 TO I, WE (I)` stored into WE (1) and `RETURN SF INTO WE (SEQ)` stored
each record where the previous one's SEQ pointed. A statement that is several implicit ones (INITIALIZE §2023:14.9.20.4 GR3, FREE §2023:14.9.15.4 GR2,
VALIDATE §2023:14.9.50.4 GR3, OPEN §2023:14.9.27.4 GR20, DELETE FILE §2023:14.9.10.4 GR12) needs no bracket: each identifier is bound through
`StatementBinder.ImplicitStatement`, which gives its implicit statement its own operand steps, and an operand the statement names once for all of
them (INITIALIZE's identifier-2, OPEN's RETRY expression) is evaluated by each. The bracket opens before the store's sending value is evaluated, so
when a receiver has one and the sender identifies at run time `MoveBinder.BindMoveOf` freezes the sender at N = 1 as
well (`MoveBinder.ReceiverOpensAtRunTime` asks both bracket kinds). An OBJECT-PROPERTY receiver is the same arm in another form: its identifier-3's pre-ops move into its accessor
bracket (`OoPendingPropertyOp.Prelude`), which `ReceiverBracketEmitter.Receive` opens just before the store, together
with identifier-3's evaluation into the identified-object temporary and the GET of a part store, so
`MoveBinder.ReceiverOpensAtRunTime` asks whether that bracket evaluates anything and the binder freezes on it too
(`MOVE X (1:L) TO P OF R (I)` raised R's EC-BOUND-SUBSCRIPT first; golden `conformance:cases/_unassigned/pb370_move_property_receiver_order`).
The bracket's steps and that question read the same `OoPendingPropertyOp` members (`IdentifiedReceiver`,
`GetsBefore`). The freeze is placed on the pending list at the point the sender finished binding
(`OperandEvaluationWindow.RegisterAt`, the one placement `OperandOrder` uses for a function argument too - a scalar argument through
`Materialize`, a table(ALL) argument as a compiler-temporary TABLE of its elements through `MaterializeTableAll`, whose
`BoundHoldTableAll` pre-op copies them in §2023:15.3's order), so it also
precedes a receiver's pre-ops at N > 1. A NUMERIC function-identifier is held there as a value (above); golden
`pb370_move_function_value_digits` checks every receiver set against its single-receiver twin.

**The intermediate's CAPACITY is counted in §2023:8.4.3.3.4 GR5 positions, not in characters.** GR5 a) fixes the unit —
"If the usage of identifier-1 is bit, positions used in evaluation are bit positions; otherwise, positions used
in evaluation are character positions" — and `DataItem.ImageWidth` answers a different question, the item's
OCCUPANCY: a `PIC 1(8) USAGE BIT` item occupies ONE character (§2023:8.5.1.6.3 packs eight boolean positions into a
byte) where GR5 counts EIGHT positions, and a DYNAMIC LENGTH item occupies none statically. `RefModPlace.PositionCount`
is the ONE reader of that count; the bit and national arms go through `DataItem.OperandPic` so §2023:13.18.29.4
GR1 b)/GR2 b)'s as-if PICTURE answers for a bit group and a national group. Measured before it existed:
`MOVE BE(1:4) TO B1 B2` kept only the leading bit.

**GR1's ZERO-LENGTH-ITEM clause changes the move's KIND, so it is not a group-path concern.** "If identifier-1 is
a zero-length item, it is as if literal-1 were specified as a zero-length literal" substitutes a LITERAL, and
GR4's first sentence — "Any move in which the sending operand is either a literal or an elementary item and the
receiving item is an elementary item is an elementary move" — then makes the statement elementary. Whether the
sender IS zero-length is a run-time state, so `MoveClassifier.ZeroLengthItemRoute` decides when a test is owed
and `MoveEmitter` emits it with the statement's OWN store (`EmitStore`) in the else arm. The predicate for a
GROUP sender is `DataItem.MinimumLengthIsZero` — §2023:8.5.4's stem ("a data item … whose minimum length is zero and
whose length at runtime is zero") as ONE recurrence over the non-redefining children at their MINIMUM occurrence
count, never a copy of the clause's four group bullets. Which of those four is reachable is §2023:14.9.25.3 SR9's
business: a variable-length group may move only to or from a compatible group, so items 5 and 7 are refused at
compile time and item 1 — the occurs-depending group with integer-1 zero — is the shape that gets here.

**The route's RECEIVER set is GR2/GR3's, asked through one predicate**.
`MoveClassifier.SubstitutesForZeroLength` — "the receiving operand is other than a dynamic-length elementary
item" — is asked by all three arms of the substitution: `Sender` (the written literal), `ZeroLengthItemRoute`
(the item) and `NeedsLengthFreeze` (the freeze that serves it). The item arms carry no NUMERIC /
NUMERIC-EDITED category filter: such a filter is sound only for an elementary alphanumeric or national sender
into an unedited receiver. A zero-length GROUP sender is a GR4 group move (no editing, alphanumeric fill), so under
such a filter an edited receiver would lose its insertion characters and a boolean one take alphanumeric spaces,
and a zero-length BIT group's GR3 ZERO would become spaces in a character receiver. The zero arm is therefore the statement's own dispatch (`MoveEmitter.EmitStore` over
`Kind(figurative, target)`), so whatever SPACE / ZERO means for that receiver — an image fill, an edited fill,
a slice fill, a group fill — is what it stores. ⚠ One DETERMINATION: when both operands are groups and one is a
VARIABLE-LENGTH group, GR9 governs and no test is emitted (SR9 admits the statement only as a compatible-group
move, which a figurative is not). `ZeroLengthLiteralMoveTests.Gr1_ZeroLengthItem_IsTheWrittenLiteral_AtEveryReceiverOfGr2sSet`
tests each zero-length sender shape against every receiver category Table 16 admits for it, the
item and the matching zero-length literal into twin receivers, the two images required equal.

**A group SENDER's value has one reader, and a group move's receiving AREA is in storage units**. `PlaceTree.SendingGroupValue` is the §2023:13.18.29.4 dispatch — a bit group sends its boolean
positions, a national group its national positions, an alphanumeric group its storage image — and every
consumer asks it (`FieldCharacters`, `NumericRenderer.ReadOf`, the zero-length test); a numeric
decoder reading every group through the image alone would decode a national group's UTF-16BE bytes as digits
into `PIC 9(3)`. GR4's group move into an ELEMENTARY receiver (`MoveEmitter.EmitGroupToElementaryMove`) fits the
sending image to the receiver's STORAGE width (`DataItem.ByteWidth`) and decodes the receiver's representation
from it — a USAGE NATIONAL receiver's two bytes per position (D-N1), a USAGE BIT receiver's packed bits, a native
numeric receiver's zoned / radix-2 / BCD / IEEE bytes in its OWN byte form — because GR4 forbids "conversion of data
from one form of internal representation to another"; the sending characters are never re-encoded into it. The
decode is `ReceivingStore.StorageArea`, the receiving inverse of `StorageImage.Of`, shared with the
READ / RETURN store into an elementary record area. And the §2023:13.18.38.4 GR8 current extent (`OdoModel.WrapGroup`) computes its
per-occurrence stride on the same PHYSICAL basis as the group total it is subtracted from
(`RecordLayout.PhysicalOccurrenceWidth`); a character-width stride against a byte-width total made a zero-count
national table send half its maximum image.

**Who calls it, and when.** `MoveBinder.BindMoveOf` materializes the sender when there is more than one
receiving operand; `EvaluateSubjectBinder`'s per-subject `SubjectSlot` materializes a value subject when more than one
selection pair reads it (a THRU object reads it twice — GR4 a) 5.). At ONE use the single render already IS one
evaluation and the intermediate is unobservable, so it is not created — MOVE and EVALUATE are hot verbs.

**The emitter half is `EmitContext.SendOnce`** — the same rule where a C# local suffices because the receivers
do not CONVERT from the value: the SET address formats (§2023:14.9.39.4 GR12/GR14/GR16/GR18, "stored in each data item
referenced by identifier-N in the order specified"). The arithmetic family's `ArithmeticEmitter.Snapshot` is the
third face of the rule, for §2023:14.7.7 GR4's one initial evaluation. Three carriers, one rule, each named for the
clause it serves.

### 3.8 The SET statement's general-format selection — one table over the WHOLE receiving list

ISO §2023:14.9.39.2 prints seventeen general formats for one verb, and several of them share a token shape exactly.
A reserved word settles most of them at the grammar (`SET LOCALE`, `SET CONTENT`, `SET … TO TRUE`, `SET SIZE OF`,
`SET … TO ENTRY`, `SET … TO ADDRESS OF FUNCTION`); what is left is two written shapes
carrying nine formats:

| written shape | grammar rule | formats it can be |
| --- | --- | --- |
| `SET receivers… TO sender` | `setToStatement` (sender `setToSender`: NULL · ADDRESS OF identifier · arithmetic-expression) | 1 · 5 · 7 · 8 · 9 · 14 · 16 · 17 |
| `SET receivers… {UP\|DOWN} BY arithmetic-expression` | `setIndexStatement` | 2 · 10 · 14 |

One `setToStatement` carries every `SET … TO` shape, Format 7's printed receiving brace
`{ ADDRESS OF data-name-1 | identifier-5 } …` included. Its ADDRESS phrase is the one thing the PARSE decides: a
statement with an `ADDRESS OF data-name-1` receiver or a data-address-identifier sender is Format 7 by spelling
(`SetToStatementCst.SpellsAddressPhrase`), so `SetBinder.BindSet` sends it to `PtrBinder.BindSetAddress` before any
receiver is resolved, `VersionConformancePass` gates it on recognition (`set-address-2002`), and the FLAG-02 e index
flag skips it. Everything else is selected here: a NULL sender through `SetBinder.BindSetToNull`, every other sender
through `BindSetTo` after the one classifier (`SetSenders.Classify`) has read it. The grammar does not split the shape
across rules by the SENDER's form: such a split defeats SLL prediction on every `SET x TO NULL`
(DESIGN-frontend-grammar §3.14).

**`Binding/Procedure/Verbs/SetFormatSelection.cs` is the ONE place that choice is made**, and the fact it reads
is that EVERY receiving brace in §2023:14.9.39.2 is written `{ … } …` — one or more operands of one kind. So the
format is a property of the WHOLE receiving list: classify each operand once (`KindOf` — a pure R30 probe, never
a committing resolve), then pick the single table row whose brace admits all of them. When no row does, pick the
NEAREST row — the first, in specificity order, that admits any of them — and the selected format's own syntax
rule refuses the operands it does not admit, by name and in its own words. Nothing at all matching is the
RESIDUAL, `COBOL2112`: no printed general format admits this receiving list.

The sender does not participate, with ONE exception the table carries as a column. §2023:14.9.39.2 writes a format's
identity into its receiving brace; the sending brace is then constrained by that format's own rules (SR9 for
Format 5, SR17/SR20/SR21 for the carriers), which is why each carrier binder reports its own rule for a sender
that is not a reference at all. The exception is the case where the receiving brace says nothing: Format 1's
`identifier-1` admits any identifier, so a receiving list can select Format 1 while the SENDER is of a category
Format 1's own sending brace cannot hold — §2023:8.8.1.1 admits only numeric operands in `arithmetic-expression-1`
and SR2 makes `identifier-2` "a data item of class index". A data item of class object, or of category
data-pointer / program-pointer / function-pointer, is admissible in no Format-1 sending position and is named by
exactly one other format's sending brace, so `SelectForTo` picks that format and its own receiving rule refuses
the receiver by name. Without the column, `SET N4 TO U` would reach the ARITHMETIC screen and be reported as "'U' … is not a
numeric operand" (§2023:8.8.1.1) — true, and silent about §2023:14.9.39.3 SR8, the rule the program broke. The column is
`Row.SendsOnly`, so a new carrier format is still one row and nothing else, and no kind
Format 1 CAN send ever appears in it — otherwise the tie-break would take a legal Format-1 statement away from
its own format.

**The sender is an IDENTIFIER, of any of §2023:8.4.3.1.2's formats — `SetSender` / `SetSenders.Classify`.** Every sending brace of the To-formats names an identifier (identifier-2, -4, -6, -8, -13) and §2023:8.4.3.1.3
SR1 makes that "any of the formats for an identifier". Three of them are not a data-name reference — a
function-identifier, an inline method invocation, and the keyword-omitted function (§2023:8.4.3.2.3 SR2, which parses as a
subscripted data reference) — and each references a DATA ITEM (§2023:8.4.3.2.1; §2023:8.4.3.4.4 GR1), so the sender's class and
category are the RETURNING item's. The classifier reads the parse shape once and binds a sole such identifier ONCE
(its activation registers a statement pre-op, so a second bind would run a user function twice), returning one
`SetSender`: a `Ref` (a data reference, still to be resolved by the format that takes it), a bound identifier (whose
temporary data item — `TemporaryItem` — is what the carrier formats 5, 7, 8 and 9 read through
`CarrierSenderPlace`/`OoBindSetObjectRef`, and whose CLASS — `IdentifierClass` — decides Format 1: class index is
identifier-2, any other non-numeric class draws §2023:8.8.1.1's screen through `ArithmeticOperandScreen.ScreenIdentifierOperand`),
or neither (a literal or an expression, which each format's own rule refuses). The formats whose binder takes the
amount as an expression of its own (14, 16) are decided from the receiving list BEFORE the sender is classified, for the
same single-bind reason. What the operand consists of is `SoleOperand.FormOf`'s answer, the closed `SoleOperandForm`
that the CALL and INVOKE arguments, the relation operand, the EVALUATE operand and the sending identifier switch over too: a
new identifier format is a case each of them answers before the build succeeds.

**An alphabetic item stands as an alphanumeric one at COBOL-2002 alone, asked in ONE place.** §2002:8.5.2.1: "An alphabetic data item may be specified wherever an elementary alphanumeric data item is permitted as an operand. Where an alphabetic data item is not expressly permitted, the alphabetic data item is treated as though it were an alphanumeric data item." §2014:E.2 item 2 withdrew it and §2023 has no such sentence. The edition fact is `EditionInfo.AlphabeticIsAlphanumeric` (Year == 2002); the Place reader `ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)`, the DataItem readers `ItemCategory.IsAlphanumeric(DataItem, EditionInfo)` and `IsAlphanumericOrNational(DataItem, EditionInfo)` (the file control clause operands, which the 2002 text words in the category and none of its rules expressly permits an alphabetic item: ASSIGN USING, RECORD KEY, ALTERNATE RECORD KEY, FILE STATUS, PADDING CHARACTER, the report CODE operand and a READ / RETURN INTO record-name; the key rows reach it through `FileKeyOperand.Edition`) and the function-argument class screen `IntrinsicArgumentRules.Violation(rule, op, edition)` ask it, so SET ADDRESS OF PROGRAM / FUNCTION, CALL and CANCEL targets, STRING and UNSTRING operands, INVOKE identifier-2, READ / RETURN INTO identifier-1, every function argument position whose class set holds alphanumeric, and the RECEIVE / SEND screens (`CommunicationBinder`) share it. The file-control clause operands (record keys, FILE STATUS, ASSIGN USING, SORT keys) still take the `DataItem` overloads, which keep category alone.

**The name operand of an address-identifier is one rule in one place.** §2023:8.4.3.12.3 SR1 and
§2023:8.4.3.13.3 SR1 print the same sentence — "Identifier-1 shall be of category alphanumeric or national" — and
`AddressIdentifierBinder.ScreenAddressName` asks it of the data item, through `ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)` (the
`Place` form reads a reference-modified view's §2023:8.4.3.3.4 GR6 category). Neither site tests the raw
`Item.Pic?.Category`, which is null for a GROUP and alphanumeric for a PIC A item. Identifier-1 is any identifier format too, so both grammar rules take `sendingIdentifier` (DESIGN-frontend-grammar.md §3.15; `functionAddressIdentifier` is its own rule, as `programAddressIdentifier` is);
`SendingIdentifierBinder.NameOf` yields the returned temporary of such an operand (an intrinsic's character result
is materialized by `SendingValueTemp`; one folded to a literal is the compile-time name), for these two and for INVOKE's
identifier-2 and the report CODE clause. The emitter reads every such
name through `PtrEmitter.NameImage`, the operand's character image, because a group's `Read` is its record struct.

**A strongly-typed group's class is its type-name outside a function argument.**
`OperandClass.ClassOf` answers ALPHANUMERIC for a strongly-typed group, and that is §2023:15.3 AR2's reading of a
function ARGUMENT; §2023:8.5.2.1 makes the class and the category of the group its type-name everywhere else, so a rule outside
an argument position must not read the lattice's alphanumeric answer. Two shapes, two readers: a rule worded in a CATEGORY
("Identifier-1 shall be defined as an alphanumeric or national data item" — CALL §2023:14.9.4.3 SR1, CANCEL §2023:14.9.5.3 SR1, the
report CODE clause §2023:13.18.12.3 SR2; §2023:8.5.2.1: a class or category named in the rules "refers to the category unless class
is specifically indicated") asks `ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)` / `IsAlphanumeric(DataItem, EditionInfo)` and prints
`ItemCategory.Face`; a PAIR rule worded in CLASS (EVALUATE's range-expression §2023:14.9.13.3 SR4, "the same class") asks
`OperandClass.SameClass`, which takes a strongly-typed group to be of the class of another operand only when that
operand is a strongly-typed group of the same type. None of the three screens asks the lattice: asking it accepts the group in CALL and CANCEL and reads its character
image as a program-name at run time. No Binding source but a function-argument position or a lattice consumer reads `Table2Class.Alphanumeric` /
`National`. Moving the CALL / CANCEL / CODE screens from class to category also
refuses an alphanumeric-edited, numeric-edited, national-edited and variable-length-group target, which the rule's category
wording excludes (the same reading ASSIGN USING and the record keys take).

**What this replaced, and why a table rather than a chain.** The nine formats each peeked at `receivers[0]` — and,
in the TO direction, at the sender — in a fixed contract order, returning `null` to let the next candidate try.
Three defects follow structurally from a scalar standing in for a set-valued question, and all three were
measured: the same two operands gave a correct SR23 diagnostic in one order and a run-time
crash in the other; a receiving list no printed format admits (`SET WS-N UP BY 4` over a `PIC 9(4)`) fell through
to Format 1/2 and EXECUTED; and a re-route that declined — Format 5's, whose precondition was "the sender is
exactly one bare data reference" — left nothing behind it, so `SET U TO 5` over an object reference compiled with
zero diagnostics. The table holds invariants a chain could not: within
one direction no kind is admitted by two rows, every classifiable kind has a row, a receiving list and its
reverse select the same format, and no sender kind names two formats or names one Format 1 could have sent.

**A predefined object reference is classified before the general lookup.** `EXCEPTION-OBJECT` is spelled as an
ordinary word rather than a reserved token, so it arrives as a written data reference that no data description
entry declares — and the general resolver therefore answered "'EXCEPTION-OBJECT' is not defined", false about a
name the standard declares (§2023:8.4.3.6.3 SR2: "implicitly described as class object and category object
reference"). `KindOf` asks `PredefinedObjectRules.OoIsExceptionObject` first, which is the ONE place that spelling is
compared, so the receiving list selects Format 5 and §2023:8.4.3.6.3 SR1 — "EXCEPTION-OBJECT shall not be specified
as a receiving operand" — is the rule the statement draws. Its three siblings need no arm: NULL, SELF and SUPER
are grammar tokens (`objectReference`), so §2023:8.4.3.7.3 SR1 and §2023:8.4.3.8.3 SR2 are enforced by the syntax in a
receiving position.

**Format 1's row is deliberately the wide one and deliberately last.** Its brace is `{ index-name-1 |
identifier-1 } …`, and SR1's "a data item of class index or an integer data item" is a CATEGORY screen over that
brace, not a selection question — enforcing it here would make a missing screen look like a missing FORMAT.
That screen is the `OperandPositions.SetIndexAssignmentReceiver` row, asked by `BindSetTo` once Format 1 is
selected, and SR2–SR4 are ONE receiver-class × sender-alternative table beside it
(`ScreenIndexAssignmentReceiver`): the sender is classified once as arithmetic-expression-1, index-name-2 or an
index-data-item identifier-2 — a bare numeric identifier IS arithmetic-expression-1 (the rendered figure prints
three alternatives, so SR2 governs the identifier-2 alternative and refuses only a bare identifier that is neither
of class index nor numeric) — and §2023:14.9.39.4 GR2's two defined pairings are the only ones admitted. Format 2 has no such catch-all: its brace is `{ index-name-3 }
…` with no identifier alternative and no syntax rule, and §2023:14.9.39.4 GR4 is written "For each occurrence of
index-name-3", so the UP/DOWN direction admits an index-name, a data-pointer (SR23) and a capacity register
(SR29) and nothing else.

**The literal amount is the same shape one level down.** §2023:14.9.39.2 writes each amount-taking format as a choice
between a literal and an arithmetic expression, with a SYNTAX rule on the literal (SR30 for Format 14's
integer-1, SR34 for Format 16's integer-2) beside a GENERAL rule on the expression (GR29/GR30, GR37/GR38).
`SetLiteralAmount` is the one screen: it answers "is this operand a single integer literal" through
`SoleOperand.NumericLiteral` — THE §2023:8.3.3.3.2 rule-2 contiguity reading, shared with DEFINE, CONSTANT and
EVALUATE — and compares it against a `SetAmountBound` the call site declares, so each format names its own
operand and its own rule (`COBOL2113`) and the next amount-taking format is a bound, not a fourth `if`.

### 3.9 The typed position carrier — subscripts and reference-modification positions (D10's second half)

**The rule: a position is a typed node from the parse to the code generator.** A subscript (ISO §2023:8.4.2.3.2
`arithmetic-expression-1`), a reference-modifier leftmost position or length (§2023:8.4.3.3.3 SR4), and every offset and
ordinal the place model computes from them is a `Position` (`Binding/Model/Position.cs`). The binder builds STRUCTURE;
`PlaceTree.PositionOf` (`Lowering/Roslyn/PlaceTree.cs`) is the one place a position becomes an emit-tree expression (the
§3.3 rule "Place stays the lvalue abstraction but stops being a string", applied to the positions inside a place). No
position travels between the binder and the lowering as text: every `string` property of a `Place`, `AccessSegment`,
`WindowCoding` or `Position` record is a name.

**Why.** A position carried as C# text forces byte offsets computed as string arithmetic
(`0 + (Occ(I) + 1 - 1) * 3 + 1`), a character scan to decide "is this a constant" for the evaluate-once identification,
a second, isolated grammar entry to re-parse what the binder cannot render, and a hand-written evaluator for the
bit-alignment proof of §2023:14.9.4.3 SR6.

#### 3.9.1 The node shapes (`Binding/Model/Position.cs`)

```csharp
public abstract record Position;                                    // an integer-valued run-time address term
public sealed record PositionConstant(long Value) : Position;       // an integer literal, an integer constant-name
public sealed record PositionIndexCell(IndexDeclaration Index) : Position;   // an index-name: the occurrence number its cell holds
public sealed record PositionItemRead(AccessPath Path, DataItem Item, PositionReadForm Form) : Position;
        // a data item read as an ordinal position through its own profile (CobolPosition<PositionUse.Subscript>.Read / CobolPosition<PositionUse.RefMod>.Read)
public sealed record PositionLocal(MethodLocal Local, bool AsLong = false) : Position;   // a statement local: a hoisted
        // identification, a report VARYING counter, an INITIALIZE loop variable, a CORRESPONDING view anchor — by its
        // identity (Binding/Model/MethodLocal.cs; the Roslyn backend spells it in LocalNames.Of)
public sealed record LocalVector(MethodLocal Local);                // a table(ALL) enumeration's index vector (ISO §2023:15.3)
public sealed record PositionLocalElement(LocalVector Vector, int Index) : Position;   // one ALL level's occurrence
public sealed record PositionBinary(Position Left, PositionOperator Op, Position Right) : Position;   // + - *
public sealed record PositionNegate(Position Operand) : Position;
public sealed record PositionGroup(Position Inner) : Position;     // a WRITTEN parenthesis, kept so the order is the source's
public sealed record PositionLiteralExpression(Position Value, LiteralOperands Operands, long? Integer, bool? IsPositive) : Position;
        // numeric literals alone, with a division or a decimal or floating-point literal: what it is written with, beside where its value is read
public sealed record PositionPointerOffset(string PointerField) : Position;   // CobolPtr.OffsetOf(pointer), a BASED displacement
public sealed record PositionPointerDynBase(string PointerField) : Position;   // CobolPtr.DynBaseOf(pointer), its ordinal twin
public sealed record PositionOffset(Position Origin, IReadOnlyList<OffsetTerm> Terms) : Position;
public readonly record struct OffsetTerm(Position Index, long Stride, OccurrenceBound? Bound = null);   // + (Index - 1) * Stride
public sealed record OccurrenceBound(int Highest, OdoReferenceCheck? Odo);   // the range the subscript is tested against
```

A Tier-B window locates its element by this arithmetic, not through `CobolTable.At`, so the checks a table step carries ride
the term as its `Bound`: §2023:8.4.2.3.4 GR2's subscript range (EC-BOUND-SUBSCRIPT) against the
level's highest permissible occurrence number, and §2023:13.18.38.4 GR7's data-name-1 bound test (EC-BOUND-ODO) at an
occurs-depending level when the group can enable it. `PlaceTree.TermIndex` builds a bounded term's index as a call of
`CobolTable.Displacement` (its longer overload at an occurs-depending level), the window's twin of `CobolTable.At`; `PlaceBuilder.WindowScopeOf` and the ADDRESS OF displacement
are the only producers that set it (through `PlaceBuilder.BoundOf`); the group cursor's terms carry none, its loop index being
in range by construction.

`PositionOffset` is the ONE structured form of every address the place model computes from subscripts: an origin plus
Σ (index − 1) × stride, outermost level first. A Tier-B view's byte offset (`ClassOffset + Σ (index − 1) × level
width`, ISO §2023:13.18.44), its bit twin (`displacement in bits + ClassBitOffset + Σ (index − 1) × stride bits`), a cell
component ordinal (`ClassDynOrdinal + Σ (index − 1) × components per occurrence`) and the ADDRESS OF displacement are all
this node. The ORIGIN is any position: the static in-class offset or ordinal (a `PositionConstant`), that constant
displaced by a BASED pointer (`PositionPointerOffset + c`), or an enclosing window's own offset — so a member window a
cursor builds from a group window is the group's offset displaced again, `PositionOffset(group offset [+ delta], terms)`.
A component ordinal in a class laid over storage through its data-address pointer (a BASED item, an AREA formal) has the origin `c + PositionPointerDynBase` (`WindowScope.OrdinalOf` over `PlaceBuilder.CellOrdinalBase`), carried
by the window walk's scope and by a whole-table cursor until a dynamic-capacity table's element cell opens its own scope.
(A fixed `Displacement` plus a `long Constant` cannot hold the cursor's origins — `k + (o) − e`,
`L + (c − e)` over a CORRESPONDING anchor local `L` — and a general origin renders every one of them
exactly.)

| carrier | field(s) | type |
|---|---|---|
| `AccessPath` table segments | `FixedTableSegment.OneBasedIndex`, `DynTableSegment.OneBasedIndex` | `Position` (a subscript) |
| | `CellTableSegment.Ordinal` | `Position` (a `PositionOffset` component ordinal) |
| `RedefViewPlace` | `Offset`, `DynOrdinal` | `Position` (a `PositionOffset`, or a hoisted `PositionLocal`) |
| `BitWindow` | `Offset`, `ClassRelative` | `Position` (`PositionOffset` in bits) |
| `DynSlotWindow` / `VarGroupWindow` | `Ordinal` / `DynBase` | `Position` |
| `TableAllPlace` | `Indices` | `LocalVector` (its elements are the ALL subscripts) |
| `RefModSpec` / `RefModPlace` | `Start`, `Length` | `Position` |
| bound nodes | `BoundAddressOf.OccursDisplacement`; `InitializeOccurrenceSelect.Occurrences` | `OffsetTerm` list; `Position` list |

**What a position MAY be is not decided by the node set.** ISO §2023:8.4.2.3.2 makes a subscript `ALL`,
`arithmetic-expression-1` or `index-name-1 [{+|-} integer-1]`, and §2023:8.4.3.3.3 SR4 makes both reference-modifier
positions arithmetic expressions. The node set is the set of shapes that RENDER DIRECTLY as an ordinal; every other
arithmetic expression (a function-identifier, `/`, `**`, a decimal literal, a scaled operand inside a compound, a
floating-point or group operand, the figurative ZERO) is bound by the ONE `ArithmeticExpressionBinder.BindExpr` into the §2023:15.4
position temporary (`BoundPositionValue`) and is then a `PositionItemRead` of that temporary. The
integrality rule of §2023:8.4.2.3.4 GR1b is therefore asked once, of the result. An expression of numeric literals alone (`T (4 / 2)`,
`T (1.5 + 0.5)`) is a `PositionLiteralExpression`, read from the parse tree by `LiteralExpressionReader`: its value is a constant when
every arithmetic mode computes the same integer, and the temporary's read otherwise (`T (7 / 2)`). It keeps what the expression is
written with, because the rules that place a bit data item on a byte boundary ask that and not the value (`BitAlignmentRule.Admits`):
fixed-point literals and no exponentiation, and in COBOL-2023's CALL, INVOKE and function-identifier a positive integer result.

Two structural questions are answered by the node, never by text: `Position.ConstantValue` (the compile-time value of
a position built only from constants, an offset included — what the §2023:14.9.4.3 SR6 / SR8 bit-alignment proof asks of
`BitWindow.ClassRelative`) and `Position.IsSelfEvaluating` (a non-negative constant, or an offset with no term over
one — what the evaluate-once identification asks before it hoists).

#### 3.9.2 The binder: the position walk

`PositionBinder.BindPosition(node, kind, indexNames)` walks the `functionArgument` PARSE NODE — never its tokens
— through the arithmetic grammar (`additiveExpression` → `multiplicativeExpression` → `powerExpression` →
`unaryExpression` → `primaryExpression`):

- an integer literal → `PositionConstant`; a written parenthesis → `PositionGroup`; `+ - *` → `PositionBinary`;
  a unary sign → `PositionNegate`;
- a bare (possibly qualified) name → the existing resolution: an index-name → `PositionIndexCell` (§2023:8.4.2.3.3 SR4's
  collector, §2023:13.18.38.3 SR7's ref-mod screen); an integer constant-name → `PositionConstant`; a report VARYING counter
  → `PositionLocal(AsLong)`; a data item with a position overload → `PositionItemRead`, with the §2023:8.8.1.1 class screen
  queued to the commit point;
- anything else, at any depth, routes the WHOLE position to the D18 temporary: the statement site's `IStatementSite.MaterializeSegment`
  (`StatementSite.BindPositionTemporary`) takes the position's own `arithmeticExpression` node and binds it through
  the expression binder. A `functionArgument` that is not an `arithmeticExpression` (a nonnumeric literal, a boolean
  expression, `OMITTED`, an address identifier, a phrase word) and the word ALL outside §2023:8.4.2.3.3 SR6's two contexts
  never reach the hook: the resolver refuses them by name — COBOL2363.
- ⛔ **an expression whose worst case passes the host's `long` routes the WHOLE position to the D18 temporary too**.
 `PlaceTree.PositionOf` builds `+ - *` as `long` arithmetic (`PlaceTree.Arithmetic`), but §2023:8.4.2.3.4 GR1b takes the
  subscript from "the evaluation of arithmetic-expression-1", so a product past 18 digits must not wrap into another
  occurrence. `Position.ExceedsLongArithmetic` decides it at COMPILE TIME from the operands' digit bounds (a literal is
  its own magnitude, an item read is `10^digits − 1` widened by trailing P positions, `+ -` add the bounds, `*`
  multiplies them; index cells and statement locals are bounded by the host's `int`), after the walk has built its
  node and before its screens flush. Narrow operands (`T(I + 1)`, `T(I * 2)` over `PIC 9(18)`) keep the `long` fast
  path; `A * B - C * D` over `PIC 9(21)` takes the expression binder's exact lane and then meets the §2023:8.4.2.3.4 GR2
  bound check once, on the result.

The declaration-informed cut (Annex D.3.5.3 `DOG (XCOUNTER (- YCOUNTER))`: a name that cannot be subscripted
gives its paren to a NEW subscript) is applied to the tree by ONE list reader, `WrittenListReader.ReadByDeclarations`,
which every list whose items a space separates asks (§2023:8.3.5 SR1): the subscript list (`SegmentsOf`), the argument list of both function-identifier forms (`FUNCTION MIN (A
(- B))` with A no table is two arguments, the §1985:VI.6.2.3 SR4 reading), the USING list of CALL and INVOKE, and an inline
invocation's argument list. The expression the paren begins may go on past its `)` (`FUNCTION SUM (A (B - 1) * 2)` has the arguments A and
`(B - 1) * 2`, and `T (A + X (- Y) + 1)` the subscripts `A + X` and `(- Y) + 1`), so the reader does not edit the reference:
it parses the outermost LIST again, once, with every such paren in it, at every depth, typed as a plain one (`ListReading.ReadAsNextItems`, over the list's own tokens), and the new list takes the old one's
place in the tree. It asks again until no name of the list holds a paren it cannot own, so every later reader, the
position walk, the expression binder behind a materialized position (`T (X / 1 (B - 1))` binds), an argument's bind and the edition gates of
`VersionConformancePass`, reads one tree and needs no mark on it. A paren that begins no expression (`A (B C)`, `A ("X")`) has no such reading:
the list stays as parsed and is refused by name (COBOL2363 for a subscript, COBOL1543 for an argument).

The place model's producers build the offsets as nodes. ONE per-OCCURS-level step, `WindowScope.Cross` (a fixed level's byte, bit and ordinal terms side by side, `WindowScope.FixedLevelTerm` the byte one; a dynamic-capacity
level opening its element cell's scope), is folded over a reference's levels by `PlaceBuilder.WindowScopeOf` and applied
once per occurrence by the `ViewCursor` that INITIALIZE, VALIDATE, the group MOVE and the strongly-typed group comparison
walk (its `Base` and its `WindowScope`), and CORRESPONDING too: its pair items are that cursor walked from the group's
anchor, re-based on the statement-start hoisted local (`CorrespondingBinder.CorrOperand`). The ADDRESS OF
displacement takes `FixedLevelTerm`; the cell walk of `IntrinsicBinder`'s length composer builds its own origins. Every view window is built by
`RedefViewPlace.For` from a byte `Position`, a runtime displacement in bits (`Position?`) and the bit terms (`WindowScope.ViewOf` for
the walk and the cursor). A cursor entered at a bit window takes that displacement from the window's own first bit
(`RedefViewPlace.FirstBit`), because the byte offset strides whole bytes per occurrence.

#### 3.9.3 The lowering builds positions; identification hoists nodes

`PlaceTree.PositionOf(Position)` is the ONE builder of a position's tree: a constant is a `long` constant, an index cell
a load of its cell (`PlaceTree.IndexCellPlace`), an item read `CobolPosition<PositionUse.Subscript>.Read` /
`CobolPosition<PositionUse.RefMod>.Read` of its value through its profile or `CobolPosition.Digits` of it (the path
through `PlaceTree.PathPlace`), a statement local its variable, a binary node the operation (`PlaceTree.Arithmetic`,
which promotes each operand as C# does), a written group its inner position (the printer parenthesizes where the
structure needs it), a pointer offset `CobolPtr.OffsetOf(p)` and its ordinal twin `CobolPtr.DynBaseOf(p)`, an offset
`origin + (i - 1) * s …` term by term. A term over a constant index is built as written, not folded.
`PlaceTree.LongPositionOf` and `PositionAsLong` give the same tree as a `long`. `PlaceTree` itself (a slice's start and
length, `SliceLengthOf`; a window's offset), `ArgumentFacts`' argument area, `PtrEmitter`, `GroupMove`,
`InitializeEmitter`, `ValidateEmitter`, `DebugTriggerEmitter` and `NumericRenderer` call it wherever they read a position
field. A formal's *-ARG-OMITTED root guard is built by `PlaceTree.Guarded`, beside the one path walk that builds a root.

`ItemIdentification.Freeze` (the bound tree's walk, driven by the binder's `OperandIdentification`, section 3.10) hoists NODES: `Hoist(p) => p.IsSelfEvaluating ? p : hoist.Hoist(p)` (a position over a local
the hoist declares: a `StatementLocal`, or an `IdentifyingLocal` over one where a store identifies the position again),
over every position of the place model's own walk (`FreezePath`, `FreezeView`, `FreezeCoding`, `FreezeRefMod`): the
table indices, the cell ordinals, the view offset and ordinal, the ref-mod bounds. A `BitWindow`'s offset is not
hoisted, because no verb that identifies its operands there can receive a USAGE BIT item with a run-time subscript: a
BY REFERENCE bit argument's subscripts are numeric literals or all-literal expressions (§2023:14.9.4.3 SR6, §2023:14.9.23.3
SR12), and INSPECT, STRING and UNSTRING take only usage display or national operands (§2023:14.9.22.3 SR1, §2023:14.9.43.3 SR1,
§2023:14.9.48.3 SR4).

Freeze hoists a position's VALUE; the range test that raises EC-BOUND-SUBSCRIPT or EC-BOUND-REF-MOD runs where the
operand is read or stored, so the ORDER of reads and stores is the order of evaluation §2023:14.9.49.4 GR11 selects a
declarative by. Two `PlaceIdentification` members carry that order.
`IdentifiesAtRunTime(Place | BoundOperand)` asks whether identifying an operand evaluates anything at run time — an
address fragment Freeze would hoist (asked of Freeze itself), an occurs-depending length, an omitted formal's guard,
or, for an operand, any value that is not a literal or figurative constant. `SenderFirst(sender, receiver, value,
store)` renders a store whose verb identifies the receiver after evaluating the sender: when both sides answer true it
evaluates the value into a block-scoped `__sending` local before the store, because C# evaluates the left operand of
`<receiver> = <value>` (and a splice's start and length arguments) first. Its callers are every MoveEmitter store arm
(§2023:14.9.25.4 GR1; INITIALIZE keeps the receiver first, `ImplicitMovePhrase.ReceiverIdentifiedFirst`, §2023:14.6.4 GR7) and
the pointer-family SET stores (§2023:14.9.39.4 GR12, GR14, GR16). The arithmetic statements materialize their initial
evaluation (`ArithmeticEmitter.MaterializesInitialEvaluation`, §2023:14.7.7 GR4) for a receiver that identifies at run
time, as they always did for several receivers, and STRING reads each sending operand and delimiter that identifies at
run time, in statement order, before identifier-3 and the POINTER item (§2023:14.6.4 GR7).

---

### 3.10 Identification points — a bound step that anchors an identified place on a `MethodLocal`

**The rule.** "Unless otherwise specified, item identification is done for an identifier as the first step in the evaluation of that
identifier and the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that
statement" (§2023:14.6.4 GR7). INSPECT states it for itself (§2023:14.9.22.4 GR6: "Item identification for any identifier is done only
once as the first operation in the execution of the INSPECT statement"); STRING and UNSTRING state no other timing
(§2023:14.9.43.4, §2023:14.9.48.4), and INVOKE and CALL fix the area a BY REFERENCE argument names when the statement begins
(§2023:14.9.23.4 GR7a, §2023:14.9.4.4 GR3a). A CORRESPONDING phrase identifies "at the start of the execution of the statement
containing the CORRESPONDING phrase, not at the start of the implied statement" (§2023:14.7.6). Two rules identify AGAIN, at a point of
their own: MOVE in COBOL-85, where "any length evaluation or subscripting associated with identifier-2 … is evaluated immediately
before the data is moved to the respective data item" (§1985:VI.6.19.4 GR2), and INITIALIZE's implicit statement per identifier-1
(§2023:14.9.20.4 GR3; at 85 §1985:VI.6.17.4 GR2, "as if a series of MOVE statements had been written", with §1985:VI.6.19.4 GR2, the
"otherwise specified" of §1985:IV.4.3.8: docs/conformance/3/D-INIT85.md).

**The tests of an operand's bounds are part of its identification.** The step holds them beside the fragments
(`OperandIdentification.Test`, `IdentifiedFragment.WhenChecked`): each subscript against its table (§2023:8.4.2.3.4 GR2), the reference
modification (§2023:8.4.3.3.4 GR5c), the occurs-depending bounds (§2023:13.18.38.4 GR7), so the statement stores nothing before one fails. An
operand that is identified and not held (a receiving one, an argument that crosses BY REFERENCE) has its tests made where it is written when a
later operand activates something (`OperandOrder.Sequence.Identified`), so nothing after it is activated either. A function has
no place the step could hold: written before an operand whose bounds the step tests, its value is taken before the step, where it is written
(`OperandOrder.LastEvaluatedBeforeATest`), so its own condition comes first. Of an expression written there the operands are taken before the step, and its
operators are performed after every operand of the unit. Inside one unit the lowering keeps that order (`OperandUnit`,
docs/conformance/3/D-OPERAND-ORDER.md): an operand the tree would evaluate after an operator that can fail is held in a local first. The numeric subjects of
an EVALUATE are one unit in several steps, so each has a step for its operands and one for its operators (`HoldPart`). A test is emitted where the
statement checks its condition, and a compilation group that enables none of the three states none (`CheckingReach.OperandBounds`, asked of the statement; `GroupChecking` owns the question for a group).

**The value of a sending operand is part of its evaluation.** §2023:14.9.4.4 GR3a sets "evaluated" (identifier-2, whose value is passed)
apart from "item identification is done" (identifier-3, passed by reference), and a function's value "is determined when the function is
referenced at runtime" (§2023:8.4.3.2.4 GR1). A user-defined function's activation, an inline method invocation and a property's get method
are pre-ops of the statement, so an operand to their left that the statement reads in place would be read after them. The binder of every
statement, expression and relation that has a list of sending operands therefore binds them through one `OperandOrder.Sequence`
(`host.OperandOrder.Operands()`): it notes where each operand's pre-ops end, and an operand that a later operand's pre-ops would overtake is
held in an intermediate result item stored at that place (item by item in an expression; a function by holding its arguments, and by its value
when it reads the clock, the random sequence or the current locale). A list whose operands activate nothing holds nothing. The binder asks
its operand rules of the operands as written and builds its node from the held ones (`Sequence.Of`). What is bound inside the sequence is
`SendingIdentifierBinder`'s (DESIGN-frontend-grammar.md §3.15): the sequence orders operands and never reads the format one is written in. A receiving operand and a BY REFERENCE
argument are identified and not held; the second and later operands of AND and OR keep their own evaluation window (§2023:8.8.4.13 GR2);
an arithmetic receiver is identified at its store. A property that an invocation, an object view or a computed position reads is fetched
immediately ahead of that step (`OperandEvaluationWindow.PlacePropertyGetsAtArgument`), so it moves with the operand. EVALUATE assigns its
subjects' values itself (§2023:14.9.13.4 GR3, `EvaluateSubjectBinder`), left to right by the same rule: a property that a subject after the first
reads is fetched ahead of that subject's store.

**One mechanism, in the bound tree.** An identification point is two bound facts and nothing rendered:

- `IdentifiedFragment(MethodLocal Local, Position? Value, RootFieldSegment? Cell)`: one run-time address fragment (a subscript, a
  reference-modification start or length, a window offset; or a class's storage cell, which the activation machinery re-seats) and the
  statement local, by identity, that holds its value. `CorrespondingHoist` is its neighbour for a member-path group
  operand of CORRESPONDING, whose storage a `ref` local aliases; a group in a redefined area or in a dynamic-capacity table is identified by fragments.
- `BoundIdentify(IReadOnlyList<IdentifiedFragment> Fragments)`: the bound step that evaluates the fragments, in SOURCE order, into their
  locals. It is a pre-op of the statement it precedes (`ProcedureBindState.PendingPreOps`, after the operands' own pre-ops), so every
  reader of the bound tree (`BoundStores`, `UsageCollectionPass`, the debug trigger planner) meets it where it runs. A step with no run-time
  fragment is not queued.

The statement's own `Place`s are rewritten by the binder (`OperandIdentification`, over the walk `ItemIdentification.Freeze` already
drives) so each fragment reads `PositionLocal(local)` or a `LocalRootSegment` over the cell local: the statement node carries the
IDENTIFIED places, and a store, a read or a debug fire built from them cannot re-evaluate a subscript the statement changed.
`UNSTRING S INTO I UE(I)` stores into `UE(1)`, the occurrence `I` named before the first store changed it. The implicit MOVEs of an
UNSTRING receiver are retargeted onto the identified places in the binder (`BoundMove.Retargeted`), so each keeps the classification
bound over the written place.

**What a backend does.** It renders `BoundIdentify` (the Roslyn backend: `var <local> = <fragment>;` per fragment,
`PlaceIdentification.Emit`, the local spelled by `LocalNames.Of`, stem `__idn` for `StatementLocalRole.IdentifiedOperand`) and renders the
frozen places like any place. A second backend allocates a slot per local and stores the evaluated fragment. No verb emitter decides what
to identify, in what order, or remembers to call a freeze.

**Re-identification (COBOL-85, §1985:VI.6.19.4 GR2).** The same step, repeated, into the SAME locals. Two shapes carry it, both bound facts:

- `BoundIdentify(Fragments, Again: true)` is the step run a second time as an ASSIGNMENT into the locals the statement-start step declared (the fragment
  names the local it assigns; `Again` says the backend does not declare it). INITIALIZE's implicit statement per identifier-1 (§2023:14.9.20.4 GR3) runs it.
- `IdentifyingLocal(Into, Fragment)` / `IdentifyingCell(Into, Root)` are the position and cell that, read, evaluate the fragment, assign it to the statement local and
  are its value: the place a verb stores a receiver through where its rules identify the receiver "immediately before the data is moved" (MOVE, §1985:VI.6.19.4 GR2; the
  arithmetic statements, §1985:VI.6.4.6 GR2; DIVIDE's REMAINDER, §1985:VI.6.11.4 GR4; SET, §1985:VI.6.23.4 GR3d) is the identified place with each fragment so assigned.

`BoundCorresponding.PairIdentification` is the older neighbour: the pre-op steps a pair's group operands registered (a function-bearing subscript's temporary),
run again before each pair's MOVE. It re-runs the operands' own steps and identifies no fragment into a statement local, so it stays.

**The debug triggers.** `BoundDebugTriggered` carries the identification of the references its fires describe (§1985:IV.4.3.8; §1985:XV.3.2.4 GR14 and GR24):
`Identify` is the one `BoundIdentify` that runs before anything of the statement does, each `DebugFire.Referenced` reads its locals, and `Identifications` holds,
per reference the statement itself holds (`DebugIdentification.Written`, by identity), the place its store identifies it through (`AtStore`) and the `Again` step.
`DebugTriggerIdentification` (the binder, called from the one funnel `StatementBinder.BindStatement`) decides which references are identified: not a place a verb's own
`BoundIdentify` already identified, a loop phase, a fire guarded by a phrase or a fire with no data place. `DebugTriggerEmitter` renders the step and hands the
verbs' emitters the bound place (`IdentifiedAtStore`) and step (`IdentifyAgain`); it decides nothing.

**Where it stands.** Every statement that identifies identifies in the binder: STRING, UNSTRING, INSPECT (`StringUnstringBinder`, `InspectBinder`), CALL and a
user-defined function's activation (`CallBinder.IdentifyAliasing`, called by `UdfBinder` too), RECEIVE (`CommunicationBinder` for a cd-name, `MessagingBinder` for a message-tag),
ACCEPT (`AcceptDisplayBinder`), the item of SEARCH's VARYING phrase (`SearchBinder`), INVOKE (`PropertyAccessBinder.Identified` at the
statement forms and the inline invocation, `PropertyAccessBinder.IdentifiedSteps` at an object-property accessor's GET and SET, whose step sits where the accessor runs and is no
operand evaluation) and the debug triggers with INITIALIZE (`DebugTriggerIdentification`). CANCEL has sending operands only: `CallSiteEmitter.EmitCancel` takes the name
of every program into a local before it cancels the first. `PlaceIdentification` (Lowering) holds the rendering only
(`Declarations`, `Declare`) and the sender-before-receiver order of a store (`SenderFirst`, which is ordering, not identification). A hoisted local's name is the backend's:
the Roslyn backend spells `__idn<serial>` (`LocalNames`), so a family's move renamed the locals its statements hoist and nothing else.

## 4. Current → target module changes

| Action | From | To | Why |
|---|---|---|---|
| create | — | `Binding/Pipeline/IBindPass.cs`, `BindPipeline.cs`, `BindManifest.cs`, `Capability.cs`, `BindContext.cs` | Explicit, DAG-validated pass ordering; the structural cure for §1.1 |
| split | `DataBinder.BindResolve` (`DataBinder.cs:210-258`) | ~15 `IBindPass` classes (`ExpandTypesPass`, `RedefinesClassifyPass`, …) | Each pass declares Requires/Produces; ordering asserted at startup |
| move | binder half of the emitter's run-unit entry | `ProcedureBindPass` + `StorageFormPass` + `ExternalGlobalPass` in `BindPipeline` | Extract the hidden second pipeline out of CodeGen into the real Binder phase |
| create | — | `Binding/Bound/BoundCompilation.cs`, `BoundUnit.cs`, `DataModel.cs` | Immutable result the emitter consumes; ends the mutable-blackboard API |
| create | — | `Binding/Model/SymbolTable.cs` + `SymbolTableBuilder.cs` | One scoped resolver; write only via builder inside passes |
| merge/delete | `LookupData`, `LookupDataInScopeOf`, `TryGetVisibleIndexField`, `IndexFieldFor` | `DataNames.TryResolve*` (scope-aware) | Collapse the lookup quadruple; scoped lookup is the ONLY lookup |
| refactor | `DataBinder` ~30 public mutable dictionaries (`DataBinder.cs:26-77`) | private builder state → sealed into `BoundCompilation`/`SymbolTable` | Close every open write channel; no cross-phase mutation |
| split | `DataBinder` (7 partials, 3.9k LOC) | `FileControlBinder`, `SpecialNamesBinder`, `ReportSectionBinder`, `RedefinesClassifier`, `TypedefExpander`, `LinkageBinder`, `PointerBinder`, `OoMethodDataBinder` | God-class → focused pass collaborators over the model |
| split | `StatementBinder` (23 partials, 9.4k LOC) | `ProcedureTableBuilder`, `ArithmeticExpressionBinder`, `ConditionBinder`, + per-verb `*Binder` classes | Real class boundaries over `BinderContext`; kill shared-private-state coupling |
| create | — | `Binding/StatementRules/*Rules.cs` | Move inline `data.Edition.Error` SR/edition gates out of the binder |
| create | — | `Binding/Bound/BoundVisitor.g` (source generator) + `IBoundStatementVisitor<T>` etc. in namespace `Binding.Bound` | Exhaustive dispatch; missing arm = compile error |
| refactor | `BindStatementCore` switch (`StatementBinder.cs:170-231`) | thin `Accept`-dispatching binder table (parse→bound stays a switch; it is the ONE parse-tree seam) | Parse dispatch is inherently a switch; only the BOUND-tree consumers become visitors |
| refactor | the emitter's `EmitStatement` switch, `BoundStores.StoreKindOf`, `NumericRenderer`, `ConditionRenderer`, `OperandText` | `IBoundStatementVisitor<T>` implementations | Delete the loud `_ =>` defaults; exhaustiveness by type system |
| add | `BoundMove` (`BoundMove.cs`) et al. | `MoveKind` + `StorageForm` fields on the node | MOVE classification computed once in binder; `EmitMove`/`ConvertSource` become pure renderers |
| create | — | `Binding/Pipeline/StorageFormPass.cs` | Single owner of the storage-form decision, after procedure binding |
| delete | the emitter's `MarkStoreAsImage`, `CompilerTemps.Clones` re-sync, FILE whole-group loop (`DataBinder.cs:238-257`) | folded into `StorageFormPass` | Remove the emitter→binder write-back; one StoreAsImage rule |
| rename | `StatementBinder.Accept.cs` and the emitter's ACCEPT partial (the ACCEPT *verb*) | `Binding/Procedure/Verbs/AcceptDisplayBinder.cs` + `Lowering/Verbs/AcceptDisplayEmitter.cs` (the AcceptDisplay* names) | End the Visitor-term collision once a real visitor exists |
| rename | `BoundStores` | `BoundStoreAnalysis` | It is an analysis, not storage |
| create | — | `Common/CobolLiteral.cs` (Decode), `Binding/RecordLayout.cs`, `Binding/PhraseBlocks.cs`, `DataItem.Root` | One canonical helper per job (dedup) |
| move | `ReferenceResolver` subscript readers (`SegmentsOf`/`BindPosition`/`WindowScopeOf` — the hand-rolled token splitter is gone, and positions are the typed `Position` carrier, §3.9) | `NameResolver` collaborator | Thin the resolver; it becomes an orchestrator over SymbolTable |
| retire (G8) | `using Core = CobolParserCore; using legacy-root.Generated;` (`StatementBinder.cs:6,11`) | `WiseOwl.Cobol.Frontend.Parsing` | Decouple from the legacy generated namespace at cut-over (driver/frontend sibling) |

---

## 5. Migration notes

The migration is a sequence of behavior-preserving refactors, ordered so each step is independently shippable and reversible.

1. **Introduce the pass framework as a no-op wrapper first.** Wrap each existing `BindResolve` method body in an
   `IBindPass` with correct `Requires`/`Produces`, keep the SAME call order, add `BindPipeline.ValidateDag()`.
   Zero behavior change; the manifest now documents the order and the DAG assert catches future reorders. (This alone retires §1.1's silent-reorder risk.)
2. **Extract the binder half of the emitter's run-unit entry into passes.** Move `ProcedureBindPass`/`ExternalGlobalPass`
   into the pipeline; `CompilationGroupBinder` runs `BindPipeline`, and the lowering only lowers. The driver's Phase 2 splits
   into Bind + Emit (a pure move).
3. **Wrap the mutable collections behind `SymbolTableBuilder`/read-only views WITHOUT changing lookup semantics.**
   Keep `LookupData` etc. as thin shims over `DataNames.TryResolve` initially; delete the shims once all callers
   pass a `Scope`. This is the riskiest step for OO shadowing — land it behind the OO conformance goldens and the
   method-scope unit tests; do OO last.
4. **StorageForm pass.** Introduce `StorageFormPass` computing the discriminator; have the emitter READ the new
   fact while `MarkStoreAsImage` still runs, assert they agree across the whole corpus (a temporary
   cross-check), THEN delete `MarkStoreAsImage`. This is the safe way to retire a 7-site mutable flag: prove
   equivalence before deletion. (Ties to the data-model sibling design landing `StorageForm` first.)
5. **Semantic normalization on BoundMove (and peers) + the visitor.** Add `MoveKind` to `BoundMove`, compute it
   in `BindMove`, switch `EmitMove` to read it, delete `ConvertSource`'s re-classification. Then land the source
   generator and convert consumers to `IBoundStatementVisitor<T>` ONE consumer at a time (emitter first, then
   `BoundStoreAnalysis`, then renderers) — each conversion is mechanical and independently testable.
6. **Class-boundary split.** Convert partials to real collaborators over `BinderContext` incrementally, verb by
   verb (the existing per-verb partial files map 1:1 to the new classes). Each verb: extract class, inject
   context.
7. **Helper dedup + renames** (`CobolLiteral.Decode`, `RecordLayout`, `PhraseBlocks`, `DataItem.Root`,
   `BoundStores`→`BoundStoreAnalysis`, ACCEPT-verb rename) as small independent commits.
8. **G8 namespace retirement** happens with the frontend/driver cut-over, not here.

Rule throughout: **prove-then-delete** for every mutable flag / duplicated computation (compute the new form,
cross-check against the old across the corpus, delete the old). Never delete a mutation site on faith.

---

## 6. Risks

- **R1 — OO method-scope shadowing regression (HIGH).** Collapsing the lookup quadruple into one scoped resolver
  is the single most behavior-sensitive change; §2023:11.7.4 GR5 sibling-invisibility is subtle. Mitigation: land last,
  behind the OO goldens + method-scope unit tests, with a temporary shim-and-cross-check.
- **R2 — StorageForm equivalence gaps (HIGH).** `StoreAsImage` has accreted special cases (SORT SD records, FILE
  whole-group, compiler temps). A single `StorageFormPass` must reproduce ALL of them. Mitigation: the
  prove-then-delete cross-check in step 4 across the full corpus before removing `MarkStoreAsImage`.
- **R3 — Source-generator build complexity (MEDIUM).** Adds a Roslyn source generator to the build; regen must be
  portable across both OSes (matches the existing ANTLR-regen constraint).
  Mitigation: the hand-written `abstract` visitor fallback (§3.3) removes the generator dependency if it proves
  costly.
- **R4 — Pass granularity churn (MEDIUM).** Over-fine passes multiply forest re-walks (the efficiency critique
  notes ~15 passes each re-walk via a fresh `AllItems()`). Mitigation: passes may share a single cached
  `BindContext.AllItems` snapshot; granularity is chosen at the natural capability boundaries above, not finer.
- **R5 — Long-lived migration branch drift (MEDIUM).** The split spans many commits while feature work
  continues. Mitigation: each step is independently shippable to `main`; no long branch.

---

## 7. Open questions for the owner

1. **Source generator vs hand-written abstract visitor** for exhaustive bound-tree dispatch? The generator gives
   the cleanest ergonomics (auto `Accept` + interface) but adds a build-time generator (portability/regen cost,
   like ANTLR). The hand-written `abstract` visitor base achieves the same compile-time exhaustiveness with more
   boilerplate and no generator. Default recommendation: **source generator**, fallback ready.
2. **Capability granularity — enum vs per-pass typed tokens?** The `Capability` enum is simple and greppable but
   a pass could technically read a capability it did not declare (the enum does not enforce field-level access).
   A stricter design keys each late-resolved field behind a phase token type. Recommendation: **enum + the
   watermark accessor gate** (§3.1) — full field-level enforcement is likely over-engineering.
3. **Does the completion-phase gate ship in Release builds?** Debug-only `assert` is free but catches nothing in
   production; a Release guard costs a branch per pass entry. Recommendation: **Debug assert + a one-time Release
   DAG validation at pipeline construction** (the DAG validation is cheap and always on; the per-read watermark
   check is Debug-only).
4. **Scope of the "semantic normalization on the bound tree" (§3.3).** MOVE is the clear case. Should
   INSPECT/STRING/UNSTRING/arithmetic-store also carry fully-classified kinds now, or only where the emitter
   currently re-derives? Recommendation: **only where the emitter re-derives today** (MOVE, storage form, table
   polarity); expand opportunistically, do not pre-classify everything.
5. **Confirm the parse→bound dispatch stays a switch.** `BindStatementCore` is inherently a parse-tree switch
   (ANTLR contexts, no bound node yet to `Accept`). Only BOUND-tree consumers become visitors. Confirm this
   asymmetry is acceptable (it is the correct design — you cannot visit a node that does not exist yet).

---

## 8. Dependencies on sibling design dimensions

- **Data model (`DataItem`/`PicInfo`/`Place`/`StorageForm`):** owns the `StorageForm` discriminator shape and the
  structured (non-string) `Place`. This design REQUIRES those two and owns *where/when* StorageForm is computed
  (`StorageFormPass`) and that Place carries structure not text.
- **Emitter/renderer decomposition:** consumes `BoundCompilation` (read-only) and the exhaustive visitor;
  co-owns `RecordLayout`, `FigurativeConstants`, `CobolLiteral.Decode`, and the structured-Place render.
- **Editions framework:** provides the immutable `EditionInfo` + the single `IDiagnosticSink` that `BindContext`
  carries; the statement rules report through it.
- **Driver & pipeline shell:** the extracted Binder phase makes the driver's Phase 2 literally Bind then Emit;
  `CheckOnly`/`NoEmit` becomes "stop after `BindPipeline.Run`" (the efficiency critique's LOW item), enabled by
  this design's phase boundary.
