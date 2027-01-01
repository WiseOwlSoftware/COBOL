# Wise Owl COBOL — Project Organization & Code Structure (deep-dive design)

> **Status: LIVE / authoritative.** The solution, folder and namespace layout, the front end's project, the
> no-god-class discipline, and the C# 15 / .NET 11 usage guideline. Condensed view: `DESIGN.md` §17.

---

## 1. Solution / project organization

### 1.1 The project set (exact names)

Every project is `src/<name>/<name>.csproj` (`tests/` for the T rows), its assembly has the project's name, and its root namespace is the project's name, except where the table says otherwise.

| # | Project (assembly) | Kind | Purpose |
|---|---|---|---|
| P1 | **`WiseOwl.Cobol.Runtime`** | library | The typed-native runtime the *generated* programs call (numbers, strings, editing, files, exceptions, intrinsic functions, screens, messages). NuGet `WiseOwl.COBOL.Runtime`. It references no other project. |
| P2 | **`WiseOwl.Cobol.Editions`** | library | What differs by edition, as data: the edition set, the reserved words, the construct registry, the diagnostic catalogue. |
| P3 | **`WiseOwl.Cobol.Frontend`** | library | Text manipulation + ANTLR lexer/parser + parse tree + diagnostics. The single front end. |
| P4 | **`WiseOwl.Cobol.Model`** | library | The bound data model, the bound tree and the `CodeGenBackend` contract. Its root namespace is `WiseOwl.Cobol.Compiler`: the model is the lower half of the compiler's namespace. |
| P5 | **`WiseOwl.Cobol.Listing`** | library | The source listing's document model and its text, HTML and JSON writers. It references no other project. |
| P6 | **`WiseOwl.Cobol.Compiler`** | library | Binding and validation (parse tree → bound tree), and `CompilerDriver`, the library entry. |
| P7 | **`WiseOwl.Cobol.Lowering`** | library | Bound tree → the one emit tree every back end consumes (kb/Work PB6838). There is NO shared branch-level IR: structure→branch lowering is private to the IL emitter. |
| P8 | **`WiseOwl.Cobol.Backend.CSharp`** | library | The C# back end (the default): prints the emit tree as C# and compiles it with Roslyn. |
| P9 | **`WiseOwl.Cobol.Backend.Cil`** | library | The IL emitter: emit tree → an IL module, with no writer library. |
| P10 | **`WiseOwl.Cobol.Backend.Cil.Cecil`**, **`WiseOwl.Cobol.Backend.Cil.Srm`** | library | The two writers of the IL module, over Mono.Cecil and System.Reflection.Metadata. |
| P11 | **`WiseOwl.Cobol.Cli`** | exe | The command-line driver. Its assembly is **`cobol`** (`cobol.exe`); NuGet `WiseOwl.COBOL`. |
| P12 | **`WiseOwl.Cobol.Sdk`**, **`WiseOwl.Cobol.Templates`** | packages | The MSBuild SDK for a COBOL project, and the `dotnet new` templates (NuGet `WiseOwl.COBOL.Sdk`, `WiseOwl.COBOL.Templates`). |
| P13 | **`WiseOwl.Cobol.Compiler.SourceGen`**, **`WiseOwl.Cobol.Analyzers`** | build-time | The source generators (the bound-tree visitor, the emit nodes, the runtime member references) and the analyzers of the compiler's own source. |
| T1 | **`WiseOwl.Cobol.Tests.Unit`** | xUnit | Unit tests of the compiler and the runtime. |
| T2 | **`WiseOwl.Cobol.Tests.Conformance`** | xUnit | NIST, the conformance suite, the differential harness and the VERSION TEST MATRIX (`VersionMatrixTests` — the compiler exercised as four per-edition compilers per `docs/VERSION_TEST_MATRIX_DESIGN.md`). |
| T3 | **`WiseOwl.Cobol.Tests.Characterization`** | xUnit | What the compiler emits for a fixed set of programs. |
| T4 | `WiseOwl.Cobol.Tests.OptimizeAll`, `WiseOwl.Cobol.Tests.TerminalDriver`, `WiseOwl.Cobol.Tests.KeyedFileText`, `WiseOwl.Cobol.ArchOracle`, `WiseOwl.Cobol.Benchmarks` | exe | Processes the tests and the hand tools start; none is a test project. |

> **Namespace roots (owner decision):** every namespace is its project's root plus its folder path
> (`DESIGN-architecture-review.md` §8.2 rule 1).

**Decision — name form (owner, kb/Work PB3837).** The code takes the product's name: assemblies, projects, folders, the solution and the namespace roots are **`WiseOwl.Cobol.*`**. The NuGet id stays `WiseOwl.COBOL` and the executable `cobol`. The product's earlier names are retired outside history (`scripts/rename_retired_names.py`, the rename and the RETIRED NAMES audit). The design SSOT, `docs/DESIGN.md` §17, carries the full decision.

**Decision — the CLI is a project of its own.** `WiseOwl.Cobol.Compiler` is a library and `WiseOwl.Cobol.Cli` is the exe over it, so the tests and any other host reference the compiler without referencing an exe.

**Decision — diagnostics and common types.** `Diagnostics/` and `Common/` are folders of `WiseOwl.Cobol.Frontend`, not projects: every consumer of them references the front end anyway.

### 1.2 Folder layout per project (folder = subsystem)

```
src/WiseOwl.Cobol.Frontend/
  Grammar/         CobolParserCore.g4 and Core/ (the lexer and one grammar file per division or facility)
  Generated/       the ANTLR lexer, parser and visitor (build output, not tracked)
  Preprocessor/    reference formats, compiler directives, COPY and REPLACE (TextManipulationDriver)
  Parsing/         the lexer and parser bases, the token stream, error recovery and the syntax diagnoses
  Expressions/     the compile-time expression evaluator
  Cst/             the readers over the parse tree
  Diagnostics/  Common/
  Pipeline/        FrontendDriver.cs (the orchestrator, the one client of all of the above)

src/WiseOwl.Cobol.Model/
  Binding/Model/   the bound data model: DataItem, PicInfo, Place, FileModel, RecordLayout, StorageForm, SymbolTable, …
  Binding/Bound/   the bound tree's node records, one file per root and per verb family, and the computations over them
  Backend/         CodeGenBackend and what every back end shares (packaging, strong name, version resource)

src/WiseOwl.Cobol.Compiler/
  CompilerDriver.cs, CompilationGroupBinder.cs   (the library entry; the bind order of a compilation group)
  Binding/         the DATA and ENVIRONMENT DIVISION binders and the reference resolvers
    Passes/        the ordered bind passes (BindPipeline.cs, one IBindPass per file)
    Procedure/     the statement binder's spine and operand binders; Verbs/ has one binder per statement family
    StatementRules/  the pure syntax-rule checks a verb binder applies, one type per verb or rule family
    DataDescription/  NameTables/  ReportSection/  Repository/  ScreenSection/
  Oo/              classes, interfaces, methods and their conformance
  Validation/      the passes over the bound tree; EditionGates/ is the edition gate
  Listing/  Symbols/

src/WiseOwl.Cobol.Lowering/
  Lowerer.cs       (answers the EmitModule) → ProgramEmitter.cs (run unit) → UnitEmitters.cs (per-unit composition
                   root) → DispatchEmitter.cs / StatementEmitter.cs → Verbs/
  Verbs/           one *Emitter.cs per statement family
  Emit/            the shared expression, condition and function renderers and the EmitContext
  DataDivision/    DATA DIVISION → fields and record structs, group images, initial values
  Roslyn/          PlaceTree*.cs (a bound Place as emit-tree nodes) and the constant evaluator; no Roslyn reference
  Tree/            the emit tree: the node set, EmitBuilder, the checkers, the dump

src/WiseOwl.Cobol.Backend.CSharp/     RoslynBackend.cs, CSharpPrinter.cs, Printing/, CSharpDirectiveWriter.cs
src/WiseOwl.Cobol.Backend.Cil/        CilBackend.cs, Emission/, Model/ (the IL module), Catalog/

src/WiseOwl.Cobol.Runtime/
  Values/          the value carriers: Numeric/, Text/, Tables/, and the group and record forms
  Verbs/  Intrinsics/
  Control/         the run unit, activation and termination
  Exceptions/      the EC- conditions
  IO/              the file engine: Host/, Sharing/, Store/
  Collation/  Globalization/  Unicode/  Screens/  Communication/  Messaging/  Mcs/  Interop/  Repository/
```

### 1.3 The front end's project

`WiseOwl.Cobol.Frontend.csproj`:
- Inherits TFM/lang from `Directory.Build.props` (net11.0 / C# 15) — **do not** re-declare.
- `<PackageReference Include="Antlr4.Runtime.Standard" />` — **no `Version`** (central package management via `Directory.Packages.props`).
- `ProjectReference`s: `WiseOwl.Cobol.Editions` (edition metadata) and `WiseOwl.Cobol.Runtime`. **Why the Runtime edge:** the compile-time expression evaluator (`>>DEFINE`/`>>IF`/`>>EVALUATE` and the CONSTANT binder) carries its values in the runtime's ONE SDIDI decimal engine (`CobolDec`) and selects its arithmetic mode through the ONE per-edition behaviour register (`DialectBehaviors`); ISO Annex E.2 6) and 21) prescribe standard arithmetic for compile-time arithmetic at 2002/2014. A second copy of that engine in the front end would be a second arithmetic engine. **Layering: `WiseOwl.Cobol.Runtime` is the leaf → Editions → Frontend → Model → Compiler and Lowering → the back ends → Cli. `WiseOwl.Cobol.Runtime` must NEVER reference `WiseOwl.Cobol.Frontend` (or the Compiler)**: the runtime is the assembly every generated program loads, and an edge back up would pull the parser into each compiled program's closure and close a cycle.
- Carries the ANTLR generation: the `WriteAntlrGenerationStamp` + `EnsureGeneratedFiles` + `CleanGenerated` targets, the `AntlrGrammar` item (`Grammar/**/*.g4`) and the `AntlrNamespace`/`AntlrJar`/`AntlrGenerator` properties live in its csproj; `EnsureGeneratedFiles` is the one up-to-date decision over every generation input, and its `Inputs`/`Outputs` paths are relative.

> **`.sln` / config rules:** central package management means every `.csproj` `PackageReference` is **version-less**; `Directory.Build.props` is the single TFM/lang/nullable/warnings-as-errors source — projects never re-declare those (the build-time and package projects, which must be `netstandard2.0`, name their target framework); the `.sln`, the scripts and the CI YAML are the only places project/solution *paths* are hardcoded.

---

## 2. No god classes — structural discipline

Emission is one file per statement family over a shared context. `Lowerer.Lower` returns the `EmitModule` and `Backend.CSharp/CSharpPrinter.cs` prints it (`RoslynBackend.Render`); emission proper lives on `Lowering/ProgramEmitter.cs` (run-unit orchestration) → `Lowering/UnitEmitters.cs` (per-unit composition root) → `Lowering/DispatchEmitter.cs`/`Lowering/StatementEmitter.cs` + the `Lowering/Verbs/*Emitter.cs` family emitters, over the shared `Lowering/Emit/{EmitCore (the EmitContext), NumericRenderer, ConditionRenderer, BooleanRenderer, IntrinsicRenderer, OperandCharacters}` renderers and `Lowering/DataDivision/*` for the DATA DIVISION. The binder is decomposed the same way: `Binding/Procedure/StatementBinder.cs` is dispatch + composition-root over `Binding/Procedure/*`, `Binding/Procedure/Verbs/*Binder.cs`, and the rule types of `Binding/StatementRules/`. A new verb family is a new file in each.

### 2.1 Rules (non-negotiable, in PROMPT.md spirit)

1. **Shared state lives in a context object, never a mega-class.** An immutable `EmitContext` (the unit's `TreeEmission`, which holds its `EmitBuilder` and `PlaceTree`, the `DataBindResult`, the `NameAllocator`, the dialect config) is passed to every emitter; the per-render receiver travels by a `ReceiverContext` parameter, never as mutable context state. Emitters are stateless-but-for-the-context cooperating units.
2. **One file per statement-family emitter.** A verb family = a file. Adding a verb = a method in its family's emitter (or a new file for a new family), never a new branch threaded into a shared switch in a 2000-line file.
3. **Respect the bind → emit boundary** (and `project_dual_backend_goal`): the **binder** produces the backend-neutral bound tree (`BoundProgram`, `DataItem`/`PicInfo`, `Place`) and resolves ALL references and semantics; **the lowering** (`WiseOwl.Cobol.Lowering`) is the one code generator: it lowers the bound tree to the one emit tree every back end behind `CodeGenBackend` consumes (the C# printer prints it as source; the IL emitter translates it to an IL module), and there is NO shared branch-level IR: structure→branch lowering is PRIVATE to the IL emitter (DESIGN §1.1). An emitter must not re-discover semantics the binder owns (e.g. category compatibility), bound nodes must not carry pre-rendered C#-specific fragments where a structured form is feasible, and the binder must not emit text.
4. **Dispatch generically, refactor-first** (`feedback_change_the_dispatch_not_the_callers`): the statement dispatcher routes by node type to the owning emitter; you never add per-caller if-else chains. New variant ⇒ extend the dispatch table, not each call site.
5. **Size is a *smell*, not the law — SRP is the law.** Heuristic thresholds: a class > ~400 lines or a method > ~60 lines triggers a "does this have one responsibility?" review. The test is cohesion, not line count. A 500-line class with one job is fine; a 200-line class doing two jobs is not.
6. **Runtime split by concern** (the folders of §1.2) — never a `CobolRuntime` god class.
7. **Edition gating is structural (G1 — four compilers in one executable).** `--std 85|2002|2014|2023` (default 2023) is parsed in `WiseOwl.Cobol.Cli`, flows as the dialect level through the binder and `EmitContext`, and every edition-varying construct carries BOTH obligations in code: the per-edition spec behavior AND the correct diagnostic in every edition that lacks the construct (not-yet-introduced or removed — `docs/VERSION_CHANGE_REFERENCE.md` is the checklist). No binder/emitter hard-codes a single edition's semantics, and no edition check is an ad-hoc comparison scattered per call site — gate through the one canonical dialect-level carrier.

---

## 3. C# 15+ / .NET 11+ feature usage guideline

> Toolchain floor: .NET 11 / C# 15 — **or later**. Upgrading is pre-authorized
> whenever newer features make the compiler clearer, safer, or more productive; the TFM/lang live in exactly one place
> (`Directory.Build.props`), so the flip is a one-line change.

**Principle: readability and correctness first, not feature golf.** A modern feature earns its place only when it makes the *emitter* code clearer or safer. Examples below are drawn from constructs already in this codebase.

| Feature | Use it when | Avoid when | In-repo example |
|---|---|---|---|
| `record` / **`record struct`** | immutable value bundles with value equality — bound model, small renderer results | a type with identity/mutable lifecycle | `readonly record struct NumX(EmitExpr Node, NumCarrier Carrier, …)`; `record struct Result(bool, IReadOnlyList<Diagnostic>)` |
| **primary constructors** | a class/struct whose ctor just captures collaborators into fields | when the param needs validation/transformation before storing | `readonly struct NumNodes(EmitBuilder b)`; `sealed class MoveEmitter(EmitContext ctx, …)` |
| **collection expressions `[]`** | initializing lists/arrays | — (always clearer than `new List<T>()`) | `private readonly List<ReportModel> _named = [];` |
| **property / list patterns** | inspecting the bound model without temp vars | deeply nested patterns that out-clever the reader | `is { Pic: { Category: PicCategory.Numeric, IsFloat: false } } t` |
| **switch expressions** | total mapping from one closed set to another | side-effecting branches (use a `switch` statement) | `RelationalOperators.Negated`, `Combine`, `PicInfo.Carrier` |
| **file-scoped namespaces** | every file (one ns per file here) | — | every `.cs` in the project |
| **`using` aliases** | taming a long generated type name | aliasing for brevity's sake | `using Core = CobolParserCore;` |
| **`required` members** | a non-nullable field with no sensible default | optional/defaulted state | `DataItem.Level`/`.ClrName` are `required` |
| **raw / interpolated string literals** | emitting multi-line C#/JSON templates | single tokens | the `$$"""…"""` `runtimeconfig.json` in `AssemblyPackager` |
| **`static` lambdas** | a closure that captures nothing (signals + prevents capture) | when capture is intended | `.Where(static p => p.EndsWith(".dll", …))` |
| **`params` collections (C# 13+)** | variadic helpers taking spans/lists | — | `EmitBuilder.Call(target, receiver, params ImmutableArray<EmitExpr> args)` |
| **`field` keyword (C# 14)** | a property needing light backing-field logic without declaring the field | trivial auto-props (no gain) | `ConstantLengthOperand Length => field ??= new(owner);` in `ConstantEntryBinder` |

**Before / after (compiler-relevant):**

*Statement dispatch — switch statement with cohesive arms (keep) vs. an if-else ladder (avoid):*
```csharp
// GOOD — the existing pattern-switch dispatch, one arm per family, easy to extend:
_ when s.moveStatement() is { } m => host.Move.Bind(m),
// BAD — a growing if/else ladder in every caller (forbidden by feedback_change_the_dispatch_not_the_callers)
```

*Result bundle — `record struct` vs. out-params:*
```csharp
public readonly record struct Result(bool Success, IReadOnlyList<Diagnostic> Diagnostics); // GOOD: named, immutable, value-equal
// BAD: bool Compile(..., out IReadOnlyList<Diagnostic> diags)  — positional, easy to misuse
```

*Emitter construction — primary ctor + context, statements returned:*
```csharp
internal sealed class ArithmeticEmitter(EmitContext ctx, NumericRenderer num, …)   // GOOD: collaborators captured once
{
    public ImmutableArray<EmitStmt> EmitCompute(BoundCompute s) { var b = ctx.NodeBuilder; ... return [b.Do(...)]; }
}
// BAD: one emitter class holding every verb's state and every Emit* method.
```

**Standing conventions** (already in force, restated): full XML doc comments on public surface + inline rationale on non-obvious COBOL semantics (with ISO §citations — `feedback_spec_is_the_oracle`); generated C# written to `<name>.g.cs`, always inspectable; `SymbolDisplay.FormatLiteral` for every emitted string literal (never hand-rolled escaping).

