# WiseOwl COBOL — Project Organization, Rename & Code-Structure (deep-dive design)

> **Status: LIVE / authoritative.** The rename to WiseOwl COBOL / cobol.exe, target solution/folder/namespace
> layout, front-end extraction, no-god-class discipline, and C# 15 usage. Condensed view: `DESIGN.md` §17.

> **Execution state.** The §1.1 project set, the front-end extraction (§1.4), and the split + rename of the compiler/CLI/runtime (§1.5 steps 1–5) are complete — `src/WiseOwl.Cobol.{Frontend,Compiler,Runtime,Cli}` and `tests/WiseOwl.Cobol.Tests.{Unit,Conformance}` exist and are green. The no-god-class decomposition of §2 is complete: both the emitter and the binder god classes are fully dissolved (§1.2 / §2 / §2.2 describe the resulting structure). The legacy engine is deleted (P15 Cut 2, `docs/rearchitecture/LEGACY-ARCHIVE.md`); the remaining G8 work is the runtime namespace flip (P15 Cut 3).

---

# Project Organization & Code-Structure (deep-dive; condensed copy lives in `DESIGN.md` §17)

> Scope of this section: the solution/project layout, the front-end extraction, the rename, the no-god-class structural rules, and the C# 15/.NET 11 usage guidelines. It expands `ARCHITECTURE.md` §5. Implementation: **G0 is DONE** (the layout below reflects the current tree, and the emitter and binder god classes are fully decomposed); the legacy engine is deleted (P15 Cut 2) and the runtime namespace flip lands with P15 Cut 3.


---

## 1. Solution / project reorganization + rename

### 1.1 Target project set (exact names)

| # | Project (assembly) | Kind | `RootNamespace` | `AssemblyName` | Purpose |
|---|---|---|---|---|---|
| P1 | **`WiseOwl.Cobol.Frontend`** | library | `WiseOwl.Cobol.Frontend` | `WiseOwl.Cobol.Frontend` | Preprocessor + ANTLR lexer/parser + parse-tree + diagnostics. The single front-end. |
| P2 | **`WiseOwl.Cobol.Compiler`** | library | `WiseOwl.Cobol` | `WiseOwl.Cobol.Compiler` | Bind → backend-neutral bound tree → `CodeGenBackend` (three back ends, each its own assembly (DESIGN-backend-abstraction §3): RoslynBackend = primary/v1 C# source; the CIL back ends, with their OWN private structure→branch lowering; all print the one emit tree `WiseOwl.Cobol.Lowering` lowers, kb/Work PB6838 — NO shared branch-level IR). The compiler proper, minus the CLI shell. |
| P3 | **`WiseOwl.Cobol.Cli`** | exe | `WiseOwl.Cobol.Cli` | **`cobol`** | Thin command-line driver (`Main`, arg parsing, file orchestration). Produces **`cobol.exe`**. |
| P4 | **`WiseOwl.Cobol.Runtime`** | library | `WiseOwl.Cobol.Runtime` | `WiseOwl.Cobol.Runtime` | The typed-native runtime the *generated* programs call (`CobolNum`, `CobolString`, `NumProfile`, `ManagedPointer`, file/format helpers). |
| T1 | **`WiseOwl.Cobol.Tests.Unit`** | xUnit | `WiseOwl.Cobol.Tests.Unit` | — | Unit tests for the new compiler + runtime. |
| T2 | **`WiseOwl.Cobol.Tests.Conformance`** | xUnit | `WiseOwl.Cobol.Tests.Conformance` | — | NIST + post-85 conformance corpus + the differential harness + the VERSION TEST MATRIX (`VersionMatrixTests` — the compiler exercised as four per-edition compilers per `docs/VERSION_TEST_MATRIX_DESIGN.md`), run against the new compiler. |

> **Namespace roots (owner decision):** every namespace root is its project's name (the compiler's is
> `WiseOwl.Cobol.Compiler`), and every namespace is its project's root plus its folder path
> (`DESIGN-architecture-review.md` §8.2 rule 1).

**Decision — name form (owner, kb/Work PB3837).** The code takes the product's name: assemblies, projects, folders, the solution and the namespace roots are **`WiseOwl.Cobol.*`**; each project's root namespace is its project name (e.g. `WiseOwl.Cobol.Backend.CSharp`). The NuGet id stays `WiseOwl.COBOL` and the executable `cobol`. The product's earlier names are retired outside history (`scripts/rename_retired_names.py`, the rename and the RETIRED NAMES audit). The design SSOT, `docs/DESIGN.md` §17, carries the full decision.

**Decision — CLI split (P2/P3).** Today `Program.cs` lives *inside* the exe project, so tests cannot reference the compiler without referencing an exe. Split it: `WiseOwl.Cobol.Compiler` (library, everything except the CLI shell) + `WiseOwl.Cobol.Cli` (exe, `<AssemblyName>cobol</AssemblyName>`, ~120-line driver). This lets the test projects reference a library.

**Decision — Diagnostics/Common placement.** Fold `Diagnostics/` and `Common/` into `WiseOwl.Cobol.Frontend` (a `Diagnostics/` folder + a `Common/` folder) for v1. They are small (5 + 7 files), have no independent consumer, and a separate `WiseOwl.Cobol.Diagnostics` would be premature. Revisit only if a non-frontend consumer of diagnostics appears.

### 1.2 Folder layout per project (folder = subsystem)

```
src/WiseOwl.Cobol.Frontend/
  WiseOwl.Cobol.Frontend.csproj          (carries the ANTLR codegen targets)
  Grammar/         CobolParserCore.g4, CobolDialect/OO/JsonXml/Generics.g4, CobolPreprocessor.g4
    Core/          CobolLexer.g4, CobolData/ControlFlow/Expressions/IO/OO/ReportWriter/Screen/SpecialNames.g4
  Generated/       CobolLexer.cs, CobolParserCore.cs, *Visitor.cs  (build output; git-ignored or tracked per current policy)
  Parsing/         CobolParserCoreBase.cs, CobolErrorListener.cs, CobolErrorStrategy.cs, ZeroTokenRewriter.cs
  Preprocessor/    LogicalLineConverter.cs, FixedFormConverter.cs, FreeFormConverter.cs, LogicalLineBuilder.cs,
                   TextManipulationDriver.cs, TextManipulationRun.cs, LineSelection.cs, DefineDirective.cs, DisplayDirective.cs,
                   DirectiveEvaluator.cs, CopyProcessor.cs (with CopyTextLocator.cs, ReplacingOperandReader.cs,
                   ReplacingMatcher.cs, ReplaceStatementProcessor.cs, StatementCursor.cs), NistPreprocessor.cs
  Diagnostics/     Diagnostic.cs, DiagnosticBag.cs, DiagnosticDescriptor.cs, CompileOutputLine.cs, SourceTextFindings.cs
  Common/          SourceLocation.cs, SourceLineMap.cs, TextSpan.cs, CobolLiteral.cs, NumericLiteral.cs, CobolWordRule.cs,
                   CompilerDirectiveWords.cs
  ANTLR4/          antlr-4.13.2-complete.jar
  Invoke-Antlr4CSharp.ps1   (the one ANTLR generator, run by the csproj's EnsureGeneratedFiles target)
  Pipeline/        Frontend.cs        (the orchestrator — MOVED from src/WiseOwl.Cobol/Frontend/, the one client of all of the above)

src/WiseOwl.Cobol.Compiler/
  WiseOwl.Cobol.Compiler.csproj   (root: CompilerDriver.cs, CompilationGroupBinder.cs, the bind phase order)
  Binding/         DataBinder.cs (+ .Linkage/.Odo/.Oo/.Ptr/.Reports/.Switches partials), ReferenceResolver.cs,
                   PictureAnalyzer.cs (+ PictureCharacterString.cs, EditingPhraseAnalyzer.cs, …), IntrinsicCatalog.cs, OptionsBinder.cs, OptionsModel.cs, RoundingModes.cs,
                   CollatingModel.cs, EditionContext.cs, OoClassTable.cs, IOoBindHost.cs, TurnState.cs
    Model/         the bound data model: DataItem.cs, PicInfo.cs, Place.cs, Condition88.cs, FileModel.cs,
                   RedefinesModel.cs, RecordLayout.cs, StorageForm.cs, StrongTypeModel.cs, OdoModel.cs, SymbolTable.cs,
                   BoundCompilation.cs, BoundUnit.cs, OoClassUnit.cs
    Passes/        BindPipeline.cs, IBindPass.cs, GroupBindPass.cs, StorageFormPass.cs, UsageCollectionPass.cs
    Bound/         the Bound*.cs node records, one file per root (BoundExpr.cs, BoundStatement.cs, …) and per verb family
                   (BoundMove.cs, BoundFileIo.cs, …), and the computations over them (MoveClassifier.cs) — the backend-neutral bound tree. ALL semantics bind here; there
                   is NO shared branch-level IR (DESIGN §1.1): `WiseOwl.Cobol.Lowering` lowers the bound tree into
                   one structured emit tree (kb/Work PB6838), and structure→branch lowering is PRIVATE to the IL emitter.
    Procedure/     the decomposed statement binder: BinderContext.cs (the spine), ArithmeticExpressionBinder.cs, the operand binders,
                   ProcedureTableBuilder.cs, PhraseBlocks.cs, MnemonicRegistry.cs, EcBindState.cs, OoMethodScope.cs,
                   SectionInfo.cs, and Verbs/*Binder.cs (one binder per statement family)
    StatementRules/  the pure syntax-rule checks a verb binder applies, one type per verb family or rule family
                   (OpenRules.cs, ReadRules.cs, InspectRules.cs, RelationConditionRules.cs, FileOperandResolution.cs, …)
  Lowering/Emit/    EmitCore.cs (the `EmitContext`), NumericRenderer.cs and NumNodes.cs (the NumX machinery), ConditionRenderer.cs,
                   BooleanRenderer.cs, IntrinsicRenderer.cs (with the function renderers), OperandCharacters.cs — the shared expression/condition renderers,
                   each building emit-tree nodes
  Lowering/DataDivision/  DataEmitter.cs, RecordStructEmitter.cs, GroupImageCodec.cs, BitImageCodec.cs,
                   ImageInitializer.cs, GroupValueSlicer.cs, PhysicalModel.cs, ValueInitializer.cs — DATA DIVISION → C# fields / record structs
  Lowering/Verbs/   one *Emitter.cs per statement family (MoveEmitter, ArithmeticEmitter, EvaluateEmitter, CallSiteEmitter, …)
  Lowering/        (its own assembly, kb/Work PB6839) The emitter god class is dissolved — ProgramEmitter.cs (run-unit orchestration) →
                   UnitEmitters.cs (per-unit composition root) → DispatchEmitter.cs/StatementEmitter.cs + the
                   Verbs/*Emitter.cs, with ConditionRaiseEmitter.cs, EcCheckingEmitter.cs,
                   DeclarativeDispatchEmitter.cs, EmitterState.cs, NameAllocator.cs and the Roslyn/ helpers
                   (PlaceTree*.cs, PlaceFacts.cs, ConstantFold.cs, ReceiverContext.cs); every
                   emitter builds emit-tree nodes through `EmitBuilder` (Tree/), returns the statements it lowers, and
                   Lowerer.cs answers the EmitModule; no Microsoft.CodeAnalysis reference.
  Backend.CSharp/         The `CodeGenBackend` seam: RoslynBackend.cs (primary — C# source), CSharpPrinter.cs (replays the
                   EmitModule), CSharpDirectiveWriter.cs (the sequence-point directives). The
                   CIL back ends (built; one IL emitter translates the same emit tree, and two writers, SRM and Cecil, write it) slot in as assemblies
                   of their own beside the C# back end, behind the same abstract class (DESIGN §1.1/§18.23).
  CompilerDriver.cs                  (the library entry: source path → result; what Program.Main calls)

src/WiseOwl.Cobol.Cli/
  WiseOwl.Cobol.Cli.csproj               (<OutputType>Exe</OutputType>, <AssemblyName>cobol</AssemblyName>)
  Program.cs                         (Main + arg orchestration)
  CliOptions.cs                      (the parsed-options record — extracted from Program.cs)

src/WiseOwl.Cobol.Runtime/
  WiseOwl.Cobol.Runtime.csproj
  Numeric/   CobolNum.cs, NumProfile.cs, CobolRounding.cs, (later CobolDecimal.cs)
  Text/      CobolString.cs
  Control/   StopRun.cs
  Pointers/  ManagedPointer.cs       (ported clean at G7)
  Files/     (G6: typed-record ↔ byte serialization at the medium boundary)
```

> The runtime subsystem folders (`Numeric/`, `Text/`, …) mirror `ARCHITECTURE.md` §3's data-model rows, so a reader maps "COBOL national string" → `Text/` and "USAGE POINTER" → `Pointers/` directly.

### 1.3 Mapping from the pre-extraction tree — retired
The G0 extraction is complete and the tree in §1.2 is the record. Nothing maps from the legacy engine, which is deleted from
`main` (`docs/rearchitecture/LEGACY-ARCHIVE.md`); `tests/nist/` and `tests/conformance/` are compiler-agnostic corpora and stay in place.

### 1.4 Front-end extraction — how, precisely

The new `WiseOwl.Cobol.Frontend.csproj`:
- Inherits TFM/lang from `Directory.Build.props` (net11.0 / C# 15) — **do not** re-declare.
- `<PackageReference Include="Antlr4.Runtime.Standard" />` — **no `Version`** (central package management via `Directory.Packages.props`). It needs `Antlr4.Runtime`; it does **not** need `Mono.Cecil`.
- `ProjectReference`s: `WiseOwl.Cobol.Editions` (edition metadata) and `WiseOwl.Cobol.Runtime`. **Why the Runtime edge:** the compile-time expression evaluator (`>>DEFINE`/`>>IF`/`>>EVALUATE` and the CONSTANT binder) carries its values in the runtime's ONE SDIDI decimal engine (`CobolDec`) and selects its arithmetic mode through the ONE per-edition behaviour register (`DialectBehaviors`); ISO Annex E.2 6) and 21) prescribe standard arithmetic for compile-time arithmetic at 2002/2014. The alternative was a second copy of that engine in the front-end, which CLAUDE.md rule 5 rejects (one arithmetic engine). **Layering: `WiseOwl.Cobol.Editions` and `WiseOwl.Cobol.Runtime` are leaves (they reference nothing in the solution) → Frontend → Compiler → Cli. `WiseOwl.Cobol.Runtime` must NEVER reference `WiseOwl.Cobol.Frontend` (or the Compiler)**: the runtime is the assembly every generated program loads, and an edge back up would pull the parser into each compiled program's closure and close a cycle.
- Carries the ANTLR generation: the `WriteAntlrGenerationStamp` + `EnsureGeneratedFiles` + `CleanGenerated` targets, the `AntlrGrammar` item (`Grammar/**/*.g4`) and the `AntlrNamespace`/`AntlrJar`/`AntlrGenerator` properties live in its csproj; `EnsureGeneratedFiles` is the one up-to-date decision over every generation input, and its `Inputs`/`Outputs` paths are relative.
- `<InternalsVisibleTo Include="WiseOwl.Cobol.Tests.Unit" />` if any internals need testing.

**Namespaces.** The five front-end sub-namespaces are `WiseOwl.Cobol.Frontend.{Common,Diagnostics,Generated,Parsing,Preprocessor}` (rearchitecture PHASE 01, `docs/rearchitecture/PHASE-01-mechanical-rename-deadcode.md`); the legacy tree that once shared them is deleted.

### 1.5 Ordered git-mv sequence — executed
The extraction, the runtime and compiler renames, the new test projects and the solution/script/CI update were executed in
G0 (Steps 1–5); the tree above is the record. The legacy engine and its test projects are not on `main` and are preserved at a git tag (`docs/rearchitecture/LEGACY-ARCHIVE.md`); the runtime's root namespace is its assembly's, `WiseOwl.Cobol.Runtime`.

> **`.sln` / config implications, summarized:** central package management means every `.csproj` `PackageReference` is **version-less**; `Directory.Build.props` is the single TFM/lang/nullable/warnings-as-errors source — projects never re-declare those; the `.sln`, the scripts and the CI YAML are the only places project/solution *paths* are hardcoded.

---

## 2. No god classes — structural discipline

The legacy `CilEmitter` reached 2600 lines before being split into 11 `Cil*Emitter`s sharing an `EmissionContext`. The WiseOwl COBOL backend follows the same discipline — emission is split one-file-per-statement-family rather than accreting into a single class, with the proven legacy shape as the template. `Lowerer.Lower` returns the `EmitModule` and `Backend.CSharp/CSharpPrinter.cs` prints it (`RoslynBackend.Render`); emission proper lives on `Lowering/ProgramEmitter.cs` (run-unit orchestration) → `Lowering/UnitEmitters.cs` (per-unit composition root) → `Lowering/DispatchEmitter.cs`/`Lowering/StatementEmitter.cs` + the `Lowering/Verbs/*Emitter.cs` family emitters, over the shared `Lowering/Emit/{EmitCore (the EmitContext), NumericRenderer, ConditionRenderer, BooleanRenderer, IntrinsicRenderer, OperandCharacters}` renderers and `Lowering/DataDivision/*` for the DATA DIVISION. The binder is decomposed the same way: `Binding/Procedure/StatementBinder.cs` is dispatch + composition-root over `Binding/Procedure/*`, `Binding/Procedure/Verbs/*Binder.cs`, and the rule types of `Binding/StatementRules/`. Continue the one-file-per-statement-family split as verb families are added.

### 2.1 Rules (non-negotiable, in PROMPT.md spirit)

1. **Shared state lives in a context object, never a mega-class.** An immutable `EmitContext` (the unit's `TreeEmission`, which holds its `EmitBuilder` and `PlaceTree`, the `DataBindResult`, the `NameAllocator`, the dialect config) is passed to every emitter; the per-render receiver travels by a `ReceiverContext` parameter, never as mutable context state. Emitters are stateless-but-for-the-context cooperating units.
2. **One file per statement-family emitter.** A verb family = a file. Adding a verb = a method in its family's emitter (or a new file for a new family), never a new branch threaded into a shared switch in a 2000-line file.
3. **Respect the bind → emit boundary** (and `project_dual_backend_goal`): the **binder** produces the backend-neutral bound tree (`BoundProgram`, `DataItem`/`PicInfo`, `Place`) and resolves ALL references and semantics; **the lowering** (`WiseOwl.Cobol.Lowering`) is the one code generator: it lowers the bound tree to the one emit tree every back end behind `CodeGenBackend` consumes (the C# printer prints it as source; the IL emitter translates it to an IL module), and there is NO shared branch-level IR: structure→branch lowering is PRIVATE to the IL emitter (DESIGN §1.1). An emitter must not re-discover semantics the binder owns (e.g. category compatibility), bound nodes must not carry pre-rendered C#-specific fragments where a structured form is feasible, and the binder must not emit text.
4. **Dispatch generically, refactor-first** (`feedback_change_the_dispatch_not_the_callers`): the statement dispatcher routes by node type to the owning emitter; you never add per-caller if-else chains. New variant ⇒ extend the dispatch table, not each call site.
5. **Size is a *smell*, not the law — SRP is the law.** Heuristic thresholds: a class > ~400 lines or a method > ~60 lines triggers a "does this have one responsibility?" review. *But note `CilDataEmitter.cs` is 44 KB even after the split* — data is intrinsically broad; the test is cohesion, not line count. A 500-line class with one job is fine; a 200-line class doing two jobs is not.
6. **Runtime split by concern** (already followed): `Numeric/`, `Text/`, `Control/`, `Pointers/`, `Files/` — never a `CobolRuntime` god class.
7. **Edition gating is structural (G1 — four compilers in one executable).** `--std 85|2002|2014|2023` (default 2023) is parsed in `WiseOwl.Cobol.Cli`, flows as the dialect level through the binder and `EmitContext`, and every edition-varying construct carries BOTH obligations in code: the per-edition spec behavior AND the correct diagnostic in every edition that lacks the construct (not-yet-introduced or removed — `docs/VERSION_CHANGE_REFERENCE.md` is the checklist). No binder/emitter hard-codes a single edition's semantics, and no edition check is an ad-hoc comparison scattered per call site — gate through the one canonical dialect-level carrier.

### 2.2 Concrete decomposition of the single C# emitter (the class list)

> **Note:** read the table below for the target file granularity, not for method signatures. Dispatch is over **bound
> nodes** (`BoundDisplay`, `BoundMove`, … from `Binding/Bound/`), not the parse-tree `*Context` types shown
> in the "Lifted from" column — emitters only render the bound tree, so that column names each responsibility's original
> home, not the emitter's input. The realized family emitters live under `Lowering/Verbs/*Emitter.cs` (see §1.2).

| New class (file) | Responsibility | Lifted from the single emitter |
|---|---|---|
| `EmitContext` (in `Emit/EmitCore.cs`) | Holds the unit's `TreeEmission` (`EmitBuilder`, `PlaceTree`), `DataBindResult`, `NameAllocator`, dialect config. Immutable — the per-render receiver travels by a `ReceiverContext` parameter. The shared spine. | the private fields scattered today |
| `CSharpProgramEmitter.cs` | Top-level orchestration: class shell, `Main`, the paragraph→method loop. ~80 lines. | `Emit`, the Main/paragraph loop |
| `Emit/Data/FieldEmitter.cs` | DATA DIVISION → C# fields/profiles; VALUE initializers; (G2) group→`record struct`, OCCURS→`T[]`. | `EmitWorkingStorage`, `EmitFieldRecursive`, `InitializerFor`, `UnscaledDigitsAtScale`, `ProfileName` |
| `Emit/Statements/DisplayEmitter.cs` | `DISPLAY` (and later `ACCEPT`). | `EmitDisplay` |
| `Emit/Statements/MoveEmitter.cs` | `MOVE` (+ later CORR). | `EmitMove`, `ConvertToTarget`, `SendAsString`, `SendAsNumber` |
| `Emit/Statements/ArithmeticEmitter.cs` | `ADD`/`SUBTRACT`/`MULTIPLY`/`DIVIDE`/`COMPUTE`; GIVING/ROUNDED/SIZE ERROR. | `EmitAdd`…`EmitCompute`, `AssignScaled`, `AssignDivide`, `EmitArithAssign` |
| `Emit/Statements/ConditionalEmitter.cs` | `IF`/`EVALUATE` block splitting + branch emit. | `EmitIf`, `EmitBlocks` |
| `Emit/Statements/PerformEmitter.cs` | `PERFORM` (inline/out-of-line/THRU/TIMES/UNTIL; G4 VARYING/GO TO). | `EmitPerform`, `EmitInlinePerform`, `EmitUntil`, `EmitLoop`, `TimesCount` |
| `Emit/StatementDispatcher.cs` | Routes a `StatementContext` to its owning emitter (the generic switch). | `EmitStatement` |
| `Emit/Numerics/NumericExprRenderer.cs` | The whole `NumX` scale-tracked renderer (`Num`, `NumChain`, `Combine`, `Align`, `UnscaledLit`, `FieldNum`, …). One cohesive unit. | the `NumX` region |
| `Emit/Conditions/ConditionRenderer.cs` | COBOL condition → C# boolean (`RenderCondition`, logical chains). | `RenderCondition` |
| `Emit/Conditions/ComparisonRenderer.cs` | Relational comparison + `MapOperator` + operand string/number rendering. | `RenderComparison`, `MapOperator`, `IsStringOperand`, `OperandAsString`, `OperandNum` |
| `Binding/ReferenceResolver.cs` | `DataReferenceContext` → `DataItem` (name/qualified/subscript). | `Resolve`, `ReadAsString` |
| `Backend.CSharp/CSharpDirectiveWriter.cs` | unchanged (already single-purpose). | — |
| `Backend.CSharp/RoslynBackend.cs` | split: keep `Compile`; extract `ReferenceAssemblies.cs` + `RuntimeConfigWriter.cs` (each already a distinct concern in the file). | — |

The free helpers (`DecodeCobolString`, `CsStringLiteral`, `Children`, `FirstToken`) become a small internal `EmitHelpers` static class or move next to their primary user. `RenderLiteralAsString` lives with whoever owns literals (the renderers).

---

## 3. C# 15+ / .NET 11+ feature usage guideline

> Toolchain floor: .NET 11 / C# 15 — **or later**. Upgrading is pre-authorized
> whenever newer features make the compiler clearer, safer, or more productive; the TFM/lang live in exactly one place
> (`Directory.Build.props`), so the flip is a one-line change.

**Principle: readability and correctness first, not feature golf.** A modern feature earns its place only when it makes the *emitter* code clearer or safer. Examples below are drawn from constructs already in this codebase.

| Feature | Use it when | Avoid when | In-repo example |
|---|---|---|---|
| `record` / **`record struct`** | immutable value bundles with value equality — bound model, small renderer results | a type with identity/mutable lifecycle | `readonly record struct NumX(EmitExpr Node, int Scale, …)`; `record struct Result(bool, IReadOnlyList<Diagnostic>)` |
| **primary constructors** | a class/struct whose ctor just captures collaborators into fields | when the param needs validation/transformation before storing | `readonly struct NumNodes(EmitBuilder b)`; apply to the new emitters: `sealed class MoveEmitter(EmitContext ctx)` |
| **collection expressions `[]`** | initializing lists/arrays | — (always clearer than `new List<T>()`) | `List<Para> _paras = [];`, `_copySearchPaths = []` |
| **property / list patterns** | inspecting the bound model without temp vars | deeply nested patterns that out-clever the reader | `is { Pic: { Category: PicCategory.Numeric, IsFloat: false } } t` |
| **switch expressions** | total mapping from one closed set to another | side-effecting branches (use a `switch` statement) | `RelationalOperators.Negated`, `Combine`, `PicInfo.Carrier` |
| **file-scoped namespaces** | every file (one ns per file here) | — | every `.cs` in the project |
| **`using` aliases** | taming a long generated type name | aliasing for brevity's sake | `using Core = CobolParserCore;` |
| **`required` members** | a non-nullable field with no sensible default | optional/defaulted state | `DataItem.Level`/`.ClrName` are `required` |
| **raw / interpolated string literals** | emitting multi-line C#/JSON templates | single tokens | the `$$"""…"""` `runtimeconfig.json` in `RoslynBackend` |
| **`static` lambdas** | a closure that captures nothing (signals + prevents capture) | when capture is intended | `.Where(static p => p.EndsWith(".dll", …))` |
| **`params` collections (C# 13+)** | variadic helpers taking spans/lists | — | `EmitBuilder.Call(target, receiver, params ImmutableArray<EmitExpr> args)` |
| **`field` keyword (C# 14)** | a property needing light backing-field logic without declaring the field | trivial auto-props (no gain) | future: a lazily-built profile cache on `PicInfo` |

**Before / after (compiler-relevant):**

*Statement dispatch — switch statement with cohesive arms (keep) vs. an if-else ladder (avoid):*
```csharp
// GOOD — the existing pattern-switch dispatch, one arm per family, easy to extend:
case var _ when s.moveStatement()    is { } m: _move.Emit(m);   break;
case var _ when s.addStatement()     is { } a: _arith.EmitAdd(a); break;
// BAD — a growing if/else ladder in every caller (forbidden by feedback_change_the_dispatch_not_the_callers)
```

*Result bundle — `record struct` vs. out-params:*
```csharp
public readonly record struct Result(bool Success, IReadOnlyList<Diagnostic> Diagnostics); // GOOD: named, immutable, value-equal
// BAD: bool Compile(..., out IReadOnlyList<Diagnostic> diags)  — positional, easy to misuse
```

*Emitter construction — primary ctor + context, statements returned:*
```csharp
internal sealed class ArithmeticEmitter(EmitContext ctx)   // GOOD: collaborators captured once
{
    public ImmutableArray<EmitStmt> EmitCompute(BoundCompute s) { var b = ctx.NodeBuilder; ... return [b.Do(...)]; }
}
// BAD: one emitter class holding every verb's state and every Emit* method.
```

**Standing conventions** (already in force, restated): full XML doc comments on public surface + inline rationale on non-obvious COBOL semantics (with ISO §citations — `feedback_spec_is_the_oracle`); generated C# written to `<name>.g.cs`, always inspectable; `SymbolDisplay.FormatLiteral` for every emitted string literal (never hand-rolled escaping).

