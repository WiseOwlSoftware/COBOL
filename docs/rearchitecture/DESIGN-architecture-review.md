# DESIGN — The comprehensive architecture review and restructuring (kb/Work PB1754)

> **Status: IN FORCE. §8 is the approved architecture and binds every change to the structure of the code; §2–§4 say when
> a restructuring change runs, what kinds there are and how one is proven (kb/Work PB7241).** `PROMPT.md` §4 requires a
> comprehensive pass over the whole source beside the review of each change; this document holds that pass's scope, its
> rules and the architecture it settled (kb/Work PB1754).

## 1. Scope

**In scope: every source artifact of the compiler.**

| Area | Where |
|---|---|
| The model and the compiler (binding, validation, OO, the listing's collector, the driver) | `src/WiseOwl.Cobol.Model`, `src/WiseOwl.Cobol.Compiler` |
| Lowering and the back ends | `src/WiseOwl.Cobol.Lowering`, `src/WiseOwl.Cobol.Backend.CSharp`, `src/WiseOwl.Cobol.Backend.Cil` and its two writers |
| Runtime | `src/WiseOwl.Cobol.Runtime` |
| Front end (preprocessor, lexer/parser drivers) and the ANTLR grammars | `src/WiseOwl.Cobol.Frontend` |
| Editions and the diagnostic registry | `src/WiseOwl.Cobol.Editions` |
| Listing writers, CLI, MSBuild SDK and templates | `src/WiseOwl.Cobol.Listing`, `src/WiseOwl.Cobol.Cli`, `src/WiseOwl.Cobol.Sdk`, `src/WiseOwl.Cobol.Templates` |
| Source generator, analyzers | `src/WiseOwl.Cobol.Compiler.SourceGen`, `src/WiseOwl.Cobol.Analyzers` |
| Tests, scripts, hooks, CI | `tests/`, `scripts/`, `.github/`: layout and duplication only (§5.6) |

**Out of scope: behavior.** No change to any compiled program's output, any diagnostic, or any conformance verdict. A
defect found while restructuring becomes a `kb/Work` note and is fixed in the normal fix lane, never inside a refactor
(§3, §4).

## 2. When restructuring runs

Restructuring runs between fix-lane changes, at any time. Two changes that edit the same member of a file are ordered by
git: the second rebases on the first and resolves the conflict. There is no quiet-lane hold and no phase gate before a
change. Leaves first (runtime values, then editions, the front end, binding and code generation) is the order to prefer,
so each move has a stable base and renames land before extractions in the same area; it is never a gate.

A structural finding is an ordinary `kb/Work` note.

## 3. Kinds of change

Each restructuring change applies one mechanism:
- **Extract**: a responsibility out of a god class, to the shape §8.3 gives it;
- **Unify**: a duplicate family into one rule in one place;
- **Move and rename**: layout, namespaces, file and type names, with EVERY caller changed in the same change and no
  alias, forwarder or shim (CLAUDE.md: there is no backward compatibility to keep);
- **Data-ize**: code that is a table becomes data plus a generator or loader;
- **Delete**: a dead member, type, file, script, doc or scaffold, removed with every caller; the change says how the
  item was found dead (find-references, a build with it removed);
- **Modernize**: one analyzer rule or language feature applied across the tree with its code fix or a `roslyn-analysis`
  rewriter (§5.5).

Every change updates the design docs it changes, in the same change. A defect found while restructuring is a `kind:
defect` note fixed in the fix lane, never folded into the refactor (§1).

## 4. How a change is proven

A restructuring change is proven by what the compiler does (kb/Work PB7241):
1. the tests that compile and run COBOL programs and check diagnostics: Conformance, Unit, and Characterization where it
   exists;
2. CI's merge group on Linux and Windows.

A change that alters a compiled program's output or a diagnostic is not a refactor: it fails those tests, or it is a
defect and goes to the fix lane.

Nothing else is required of a restructuring change (kb/Work PB7241).

Hand tool: `python scripts/arch/compare_oracle.py` diffs the emitted C# and diagnostics of two commits, for when a change
is suspected of moving output the tests do not see.

## 5. Standards applied

### 5.1 Architecture
Single responsibility per type; clean phase boundaries (no C# text in a bound node, no semantics in a renderer);
dependency direction as §8.1 states it; one mechanism per job; explicit registries over reflection discovery;
composition over deep inheritance; closed hierarchies with exhaustive switches.

### 5.2 Duplication
Clone families by structure, not text: `roslyn-analysis` type-2 detection. Duplicate RULES matter as much as
duplicate code (one rule in one place); parallel mechanisms are the anti-pattern.

### 5.3 Layout and naming
Folder equals namespace; one type per file; names state the responsibility (no `Helper`, `Utils` or `Manager`
without a noun that says what); a partial type splits only along named concerns.

### 5.5 .NET and C#
- **In use:** `net11.0`, C# 15 (`LangVersion` 15); `global.json` pins SDK 11.0.100 with `latestMinor` roll-forward.
- **An upgrade goes to the latest STABLE .NET and its C#.** Moving to a preview SDK is an owner decision (kb/Work PB1754),
  never a default. An upgrade's compile throughput is measured against the version it replaces
  (`brent-tools:performance-diagnosis`), and a regression blocks it, however the release notes describe it.
- **The named exceptions** target `netstandard2.0`, the contract of what loads them: `WiseOwl.Cobol.Compiler.SourceGen`
  and `WiseOwl.Cobol.Analyzers` (Roslyn hosts them) and `WiseOwl.Cobol.Sdk` (MSBuild loads its tasks in Visual Studio's
  .NET Framework process too). `WiseOwl.Cobol.Templates` targets it as well and holds no program.
- **Features applied analyzer-first** (`brent-tools:dotnet-engineering`, "Modernizing an existing codebase"):
  - primary constructors; collection expressions; the `field` keyword;
  - extension members (C# 14); `System.Threading.Lock`;
  - `params` spans; frozen collections for static tables;
  - `[GeneratedRegex]`; span-based parsing on hot paths;
  - `required` members; pattern matching over type tests.
  Each is one Modernize change (§3), proven by §4.

**C# 15** (owner decision): `closed` hierarchies are adopted (kb/Work PB6168; §8.5). `closed` gives the bound tree and the
binding model's hierarchies compile-time exhaustive switches with no change to the generator. Union types are a candidate
only for a sum whose cases share no base type. Collection-expression arguments, extension indexers, labeled
`break`/`continue` and non-virtual static interface members were measured as giving this code nothing, and memory safety is
preview only.

**Analyzer rules decided once:**
- **CA1062 (validate arguments of public methods) is off** in `src/.editorconfig` for every product assembly.
 `Nullable=enable` is the null contract: the compiler checks every caller of a non-nullable
  parameter, and a parameter that may really be null is annotated instead. A `ThrowIfNull` guard would be a second,
  run-time null mechanism on hot paths, so no change applies the rule's code fix. Whether a flagged member should be
  public at all is a separate visibility question.

**Considered and set aside:**
- **Runtime-native async.** No code under `src/` uses `async`/`await`, so there is nothing to gain.
- **NativeAOT for the CLI.** The compiler runs Roslyn in-process and loads the assemblies it emits, and NativeAOT
  supports neither. AOT-publishing a compiled COBOL program would be a separate feature, not part of this review.
- **SIMD for packed and zoned decimal.** It is only a candidate if profiling shows that codec is hot.

### 5.6 Tests, scripts and CI
Layout and duplication only. Test behavior is not rewritten, except to follow a renamed production type. Scripts follow
the same no-wrapper rule and the same one-rule-in-one-place rule.

## 6. Risks
- **Merge conflicts with the fix lane.** A whole-codebase rename touches everything. Mitigation: renames per subsystem,
  one change each, landed at once; a conflict is resolved by the change that lands second.
- **A neutral-looking refactor that changes behavior** through static-state or registration order (the PB1708
  lesson). Mitigation: the Conformance, Unit and Characterization populations (§4); `compare_oracle.py` by hand when a
  change is suspected of moving output those tests do not see.
- **Scope creep into fixes.** Mitigation: a defect found is a note, fixed in the fix lane (§1).

## 7. Owner decisions
Restructuring runs between fix-lane changes as §2 states; a preview .NET SDK needs the owner (§5.5); project and assembly
names may change, and do not (§8.2); the namespace roots are the project names (§8.2); `tests/` is in scope; Delete is a
kind of change; and a restructuring change is proven as §4 states (kb/Work PB7241).

## 8. Target architecture (R1)

> **Status: approved by the owner** ("Yes, approve and land"). It is the architecture every change to the structure of the
> code keeps (§2, §3). Every claim about COBOL cites the standard (`cite.py --check`). **This section holds shapes only**:
> work on them is a `kb/Work` note.

### 8.1 Layers and allowed edges

**The layers, as the code is.** The chain (Editions → Frontend → syntax tree → Binding → bound tree →
Validation → Lowering → CodeGen → Runtime) holds with three refinements. (1) **Lowering is a layer of its own,
and every back end sits above it**: the assembly `WiseOwl.Cobol.Lowering` lowers the bound compilation once
(`Lowerer.Lower`, run by `TreePrinterBackend.Emit`) to `EmitModule`, the one back-end-neutral emit tree
(`DESIGN-emit-tree.md`), and each back end prints that tree: the C# printer (`CSharpPrinter`, then Roslyn) or the IL
emitter (`IlEmitter`, then the Cecil or System.Reflection.Metadata writer). The emit tree keeps structured control, as
`PIPELINE_DESIGN.md` D1 requires (no basic-block or SSA IR); only the IL emitter lowers it to branches, privately
(`IlBodyEmitter` and `IlExprEmitter`, finished by `IlBodyBuilder`). The bound-tree computations a bound node calls and the lowering reads
(`MoveClassifier`, `MoveOverlap` in `compiler.bound`; `AccessPath`, `TableValuePlan` in `compiler.model`) stay below the
lowering. (2) **The runtime is a foundation, not the last stage**: `WiseOwl.Cobol.Runtime` references no other project,
and every compiler layer uses it, because the one numeric and text law is written there once (`CobolDec`, `CobolNames`,
`ExceptionCatalog` are runtime types the front end names) and the compiler folds constants with the same code the
generated program runs; the editions layer uses it for `CobolNames`, the Annex C fold its word tables are keyed by (the
`["editions", "runtime"]` edge below). (3) **The compiler's own layers are namespaces**: `WiseOwl.Cobol.Compiler.Binding.Model`,
`WiseOwl.Cobol.Compiler.Binding.Bound` (with `.Reports`, `.Rules` and `.Screens`), the binders (`WiseOwl.Cobol.Compiler.Binding` and its `.DataDescription`, `.NameTables`, `.Passes`,
`.Procedure`, `.Procedure.Verbs`, `.ReportSection`, `.Repository`, `.ScreenSection`, `.StatementRules`, with `WiseOwl.Cobol.Compiler.Oo` and
`WiseOwl.Cobol.Compiler.Symbols`), `WiseOwl.Cobol.Compiler.Validation`, `WiseOwl.Cobol.Compiler.Listing` and
`WiseOwl.Cobol.Compiler.Backend`; inside a layer the structure is §8.3's concern. They are two assemblies: `WiseOwl.Cobol.Model` holds
`Binding.Model`, `Binding.Bound` and `Backend`, what crosses to a back end, and `WiseOwl.Cobol.Compiler` the rest. Within the front end, the
ANTLR-generated parser and its hand-written superclass are one unit by construction (`CobolParserCore.g4` names
`superClass = CobolParserCoreBase`, and the build generates the parser into `WiseOwl.Cobol.Frontend.Parsing` through
`AntlrNamespace`), so they are one layer with the compile-time expressions that parse directive fragments.

**What the back end reads, and what it may read.** `DESIGN-backend-abstraction.md` §1.1 (given, §8.6) lists what a
bound node MAY contain — resolved symbols ("References, not names"), a structural `Place`, categories and numeric facts,
literal values, neutral runtime-data strings and the control-flow shape — and neither a binder nor a parse context is on
that list. The input that crosses `CodeGenBackend` holds neither: `BoundCompilation` carries each interface's
`DataBindResult` (`InterfaceData`) and no parse tree; each `BoundUnit` carries its `DataBindResult` (`Data`), its
`PlaceTable` (`Places`, built at bind time by `PlaceTablePass` through `PlaceBuilder`) and its `BoundProgram`, and no
parse context, `DataBinder` or `ReferenceResolver`; the lowering's `EmitContext` exposes the `DataBindResult`
(`Lowering/Emit/EmitCore.cs`).

The layers, bottom up:

| # | Layer id | Namespaces | ISO anchor |
|---|---|---|---|
| 0 | `runtime` | `WiseOwl.Cobol.Runtime` and every `WiseOwl.Cobol.Runtime.*` namespace (`.Collation` with `.Cache`, `.Cldr` and `.Locale`; `.Communication`, `.Control` with `.Control.Signals`, `.Exceptions`, `.Globalization`, `.Interop`, `.Intrinsics`, `.IO` with `.IO.Host`, `.IO.Sharing` and `.IO.Store`, `.Mcs`, `.Messaging`, `.Repository`, `.Screens`, `.Unicode` with `.Unicode.Segmentation`, `.Values` with `.Values.Numeric`, `.Values.Tables` and `.Values.Text`, `.Verbs`) | none: the standard defines no run-time library; its general rules assign duties to "the runtime system" (§2023:8.4.3.2.4 GR6b, "the runtime system attempts to locate the function being activated"), which this layer is part of. It is not a runtime module: "A runtime module results from compiling a compilation unit" (§2023:14.6.1), which is the emitted `Cobol.<S>` assembly |
| 1 | `editions` | `WiseOwl.Cobol.Editions`, `WiseOwl.Cobol.Editions.Diagnostics`, `WiseOwl.Cobol.Editions.Intrinsics` | the editions' word lists (§2023:8.9, Reserved words) and the conformance criteria (§2023:4.2.1: "To conform to this Working Draft International Standard, an implementation of standard COBOL shall provide the required normative elements") |
| 2 | `frontend.common` | `WiseOwl.Cobol.Frontend.Common` | source text, spans, literals, compilation inputs (`CompilationInputs`), and the vocabularies of the grammar a model fact names (`DataClauseKind`, `SpecialRegister`) |
| 3 | `frontend.diagnostics` | `WiseOwl.Cobol.Frontend.Diagnostics` | the front end's diagnostic bag, the compile's phase timings (`PhaseTimings`) and the stack a compile runs on (`DeepStack`); its severity is the one `DiagnosticSeverity` of `editions`, so a layer that writes a diagnostic's severity (the C# back end's Roslyn diagnostics, `backend.csharp → editions`) names that layer |
| 4 | `frontend.parse` | `WiseOwl.Cobol.Frontend.Parsing` (the generated parser's too, through `AntlrNamespace`), `WiseOwl.Cobol.Frontend.Cst`, `WiseOwl.Cobol.Frontend.Expressions` | the compilation stage's syntax: lexer, parser, parse tree, compile-time expressions (§2023:7.1) |
| 5 | `frontend.preprocessor` | `WiseOwl.Cobol.Frontend.Preprocessor` | the text manipulation stage (§2023:7.1) |
| 6 | `frontend.pipeline` | `WiseOwl.Cobol.Frontend.Pipeline` | the front-end orchestrator (`FrontendDriver`) |
| 7 | `compiler.model` | `WiseOwl.Cobol.Compiler.Binding.Model` (the assembly `WiseOwl.Cobol.Model`) | the compile-time facts: items, places, files, options and `PlaceBuilder` |
| 8 | `compiler.bound` | `WiseOwl.Cobol.Compiler.Binding.Bound`, `.Bound.Reports`, `.Bound.Rules`, `.Bound.Screens` (the assembly `WiseOwl.Cobol.Model`) | the bound tree (the nine `[BoundNode]` roots and their leaves); the report and screen descriptions, whose operands are bound nodes (`ReportModel`, `ReportScope`, `ScreenModel`, `ScreenScope`); what the binders hand to a back end (`BoundCompilation`, `BoundUnit`, `OoClassUnit`, `DataBindResult`); and the rules asked of a bound operand by the binders and the lowering alike (class, usage, MOVE Table 16, the intrinsic catalogue and its result and argument rules, the collating selection). `BoundOperandWalk` walks the types of `.Bound` itself, so a type that is no part of the tree is in a namespace below it |
| 9 | `compiler.binding` | `WiseOwl.Cobol.Compiler.Binding`, `.Binding.DataDescription`, `.Binding.NameTables`, `.Binding.Passes`, `.Binding.Procedure`, `.Binding.Procedure.Verbs`, `.Binding.ReportSection`, `.Binding.Repository`, `.Binding.ScreenSection`, `.Binding.StatementRules`, `WiseOwl.Cobol.Compiler.Oo`, `WiseOwl.Cobol.Compiler.Symbols` | data and procedure binding (§2023:10.3's source units; §13, §14); the symbol table and its name tables (`Binding/NameTables/`, the ownership unit of the name rules) and the finished symbol table the listing reads (`Compiler.Symbols`) |
| 10 | `compiler.validation` | `WiseOwl.Cobol.Compiler.Validation`, `.Validation.EditionGates` | the pre-bind syntax screens (`ValidationSchedule.Screen`, over the raw tree before the group is bound), the post-bind passes and the one edition gate (`VersionConformancePass`) |
| 10a | `listing` | `WiseOwl.Cobol.Listing`, `.Html`, `.Json`, `.Text` (the assembly `WiseOwl.Cobol.Listing`, which references no other project) | the listing document and its writers (`DESIGN-listing.md`) |
| 10b | `compiler.listing` | `WiseOwl.Cobol.Compiler.Listing` | the listing's collector and builder: the compile's facts placed into the listing document |
| 11 | `compiler.backend` | `WiseOwl.Cobol.Compiler.Backend` (the assembly `WiseOwl.Cobol.Model`) | the back-end contract (`CodeGenBackend`, `BackendId`, `BackendNames`, `BackendOptions`, `BackendArtifact`) and the deployment every back end shares (`AssemblyPackager`), beside the bound tree the contract hands over |
| 11a | `lowering` | `WiseOwl.Cobol.Lowering`, `.DataDivision`, `.Emit`, `.Roslyn`, `.Tree`, `.Verbs` (the assembly `WiseOwl.Cobol.Lowering`) | the bound compilation lowered once to the emit tree (`Lowerer`, `EmitModule`; `.Tree` holds the node kinds, `EmitTreeChecker`, the family table `EmitFamilies` and `Admission`) and the base of every tree-printing back end (`TreePrinterBackend`); §2023:14.1's statements rendered |
| 11b | `backend.csharp` | `WiseOwl.Cobol.Backend.CSharp`, `.Printing` (the assembly `WiseOwl.Cobol.Backend.CSharp`) | the C# back end: `CSharpPrinter` prints the emit tree as C#, `RoslynBackend` compiles it |
| 11c | `backend.cil` | `WiseOwl.Cobol.Backend.Cil`, `.Catalog`, `.Emission`, `.Model` (the assembly `WiseOwl.Cobol.Backend.Cil`) | the CIL half the two writers share: `IlEmitter` prints the emit tree as the writer-neutral `IlModule`, `CilBackend` and the writer seam `IIlWriter`, the runtime member catalogue; references no writer library |
| 11d | `backend.cil.srm` | `WiseOwl.Cobol.Backend.Cil.Srm` | the System.Reflection.Metadata writer and its `CodeGenBackend` (`SrmBackend`); reads only `backend.cil`'s seam and the contract |
| 11e | `backend.cil.cecil` | `WiseOwl.Cobol.Backend.Cil.Cecil` | the Mono.Cecil writer and its `CodeGenBackend` (`CecilBackend`), the same shape; no edge to `backend.cil.srm` |
| 12 | `compiler.pipeline` | `WiseOwl.Cobol.Compiler` (root: `CompilerDriver`, `CompilationGroupBinder`, `CompilationFiles`, `ParseNodeReader`, `ExpansionAssemblies`, `OptionsSectionBuilder`, `OtherDebuggingReadingCheck`) | the driver, a composition root; it is handed its back end and names none |
| 13 | `cli` | `WiseOwl.Cobol.Cli` | the command line, a composition root: it selects the back end (`BackendSelection`: `--backend`, else `WISEOWL_COBOL_BACKEND`, else the default, csharp) and constructs it (`Backends.Create`) |
| — | (tools) | `WiseOwl.Cobol.Compiler.SourceGen`, `WiseOwl.Cobol.Analyzers`, `WiseOwl.Cobol.Sdk` | build-time generators and analyzers, and the MSBuild tasks of the project SDK, with no product reference; outside the graph by rule, not by omission |

Inside `runtime`, the file I/O namespaces have an order of their own: `.IO.Host` (the host adapter: `HostFile`,
`HostFaultClassifier`, the region locks, the seam `IHostMedium`) uses no type of the other I/O namespaces, `.IO.Store` (the
page store) uses `.IO.Host`, and `.IO` with `.IO.Sharing` (the connectors, the sharing layer, the registry) uses both. The
I-O status a host failure takes is the connectors' (`HostFaultStatus`).

The ISO anchors are the seams the standard itself draws: §2023:7.1 names the "two logical stages of compilation group
processing — the text manipulation stage and the compilation stage" (layers 5 and 4); §2023:10.3's source units are what
layer 9 binds ("A source unit begins with an identification division and ends with an end marker or the end of the
compilation group"); §2023:14.1's statements are what layer 11a renders ("The procedure division in a function, a method,
or a program contains statements that are to be executed").

**The assembly rules.** The model, the lowering and the back ends are assemblies of their own. The model
(`WiseOwl.Cobol.Model`: the `compiler.model`, `compiler.bound` and `compiler.backend` layers) references the front end, the
editions and the runtime, and no code-generation package. The compiler (`WiseOwl.Cobol.Compiler`) references the model and
no lowering or back-end assembly. The lowering references the model and is referenced by the back ends and the host. No
back end references another: the C# back end references the model and the lowering; the CIL library
(`WiseOwl.Cobol.Backend.Cil`, the IL emitter, the IL model and the writer seam the SRM and Cecil back ends share)
references the model and the lowering and no writer; each writer references only the CIL library. Neither the lowering
nor a back end references the compiler, so one that reaches a binder, a validation pass or the driver does not compile.
Each toolchain's assemblies are referenced by its owner alone: `Microsoft.CodeAnalysis*` by the C# back end,
`Mono.Cecil*` by the Cecil back end. Only the host (`WiseOwl.Cobol.Cli`, the `cobol` command) references both the compiler
and a back end. The model's product friend grants (`InternalsVisibleTo`) are exactly the compiler, the lowering, the C#
back end and the CIL library; the lowering's are exactly the C# back end and the CIL library; the compiler grants its
internals to no product. A new back end that reads the bound tree or the emit tree itself is a new friend of the
assembly whose internals it reads. The parser is in the front end's assembly, which the model references for its positions,
diagnostics and inputs, so the absent pair `compiler.model → frontend.parse` is held by the list below and not by a reference.

**The allowed edges — the whole list.** An edge between two layers is allowed if and only if the pair is listed; an
edge inside a layer is always allowed; every product namespace is placed in exactly one layer. The list below is
`allowed` as the source has it; `tolerated` is for a row a named note removes, and it is empty. The project references
hold the pairs that cross an assembly; inside an assembly the list is a rule of review, and no test reads it:

```json
{
  "schema": 2,
  "rule": "DESIGN-architecture-review.md §8.1: a cross-layer dependency is allowed iff its (from, to) pair is listed; intra-layer edges are free; every product namespace is placed; a tolerated row's removedBy names the kb/Work notes that remove it",
  "layers": [
    { "id": "runtime", "namespaces": ["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime.*"] },
    { "id": "editions", "namespaces": ["WiseOwl.Cobol.Editions", "WiseOwl.Cobol.Editions.Diagnostics", "WiseOwl.Cobol.Editions.Intrinsics"] },
    { "id": "frontend.common", "namespaces": ["WiseOwl.Cobol.Frontend.Common"] },
    { "id": "frontend.diagnostics", "namespaces": ["WiseOwl.Cobol.Frontend.Diagnostics"] },
    { "id": "frontend.parse", "namespaces": ["WiseOwl.Cobol.Frontend.Parsing", "WiseOwl.Cobol.Frontend.Cst", "WiseOwl.Cobol.Frontend.Expressions"] },
    { "id": "frontend.preprocessor", "namespaces": ["WiseOwl.Cobol.Frontend.Preprocessor"] },
    { "id": "frontend.pipeline", "namespaces": ["WiseOwl.Cobol.Frontend.Pipeline"] },
    { "id": "compiler.model", "namespaces": ["WiseOwl.Cobol.Compiler.Binding.Model"] },
    { "id": "compiler.bound", "namespaces": ["WiseOwl.Cobol.Compiler.Binding.Bound", "WiseOwl.Cobol.Compiler.Binding.Bound.Reports", "WiseOwl.Cobol.Compiler.Binding.Bound.Rules", "WiseOwl.Cobol.Compiler.Binding.Bound.Screens"] },
    { "id": "compiler.binding", "namespaces": ["WiseOwl.Cobol.Compiler.Binding", "WiseOwl.Cobol.Compiler.Binding.DataDescription", "WiseOwl.Cobol.Compiler.Binding.NameTables", "WiseOwl.Cobol.Compiler.Binding.Passes", "WiseOwl.Cobol.Compiler.Binding.Procedure", "WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs", "WiseOwl.Cobol.Compiler.Binding.ReportSection", "WiseOwl.Cobol.Compiler.Binding.Repository", "WiseOwl.Cobol.Compiler.Binding.ScreenSection", "WiseOwl.Cobol.Compiler.Binding.StatementRules", "WiseOwl.Cobol.Compiler.Oo", "WiseOwl.Cobol.Compiler.Symbols"] },
    { "id": "compiler.validation", "namespaces": ["WiseOwl.Cobol.Compiler.Validation", "WiseOwl.Cobol.Compiler.Validation.EditionGates"] },
    { "id": "listing", "namespaces": ["WiseOwl.Cobol.Listing", "WiseOwl.Cobol.Listing.*"] },
    { "id": "compiler.listing", "namespaces": ["WiseOwl.Cobol.Compiler.Listing"] },
    { "id": "compiler.backend", "namespaces": ["WiseOwl.Cobol.Compiler.Backend"] },
    { "id": "lowering", "namespaces": ["WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Lowering.*"] },
    { "id": "backend.csharp", "namespaces": ["WiseOwl.Cobol.Backend.CSharp", "WiseOwl.Cobol.Backend.CSharp.Printing"] },
    { "id": "backend.cil", "namespaces": ["WiseOwl.Cobol.Backend.Cil", "WiseOwl.Cobol.Backend.Cil.Catalog", "WiseOwl.Cobol.Backend.Cil.Emission", "WiseOwl.Cobol.Backend.Cil.Model"] },
    { "id": "backend.cil.srm", "namespaces": ["WiseOwl.Cobol.Backend.Cil.Srm"] },
    { "id": "backend.cil.cecil", "namespaces": ["WiseOwl.Cobol.Backend.Cil.Cecil"] },
    { "id": "compiler.pipeline", "namespaces": ["WiseOwl.Cobol.Compiler"] },
    { "id": "cli", "namespaces": ["WiseOwl.Cobol.Cli"] }
  ],
  "compositionRoots": ["compiler.pipeline", "cli"],
  "excluded": [
    { "assembly": "WiseOwl.Cobol.Compiler.SourceGen", "reason": "build-time generator; references no product assembly" },
    { "assembly": "WiseOwl.Cobol.Analyzers", "reason": "build-time analyzers; reference no product assembly" },
    { "assembly": "WiseOwl.Cobol.Sdk", "reason": "MSBuild tasks of the project SDK; reference no product assembly" }
  ],
  "allowed": [
    ["editions", "runtime"],
    ["frontend.common", "editions"], ["frontend.common", "runtime"],
    ["frontend.diagnostics", "frontend.common"], ["frontend.diagnostics", "editions"],
    ["frontend.parse", "frontend.diagnostics"], ["frontend.parse", "frontend.common"], ["frontend.parse", "editions"], ["frontend.parse", "runtime"],
    ["frontend.preprocessor", "frontend.parse"], ["frontend.preprocessor", "frontend.diagnostics"], ["frontend.preprocessor", "frontend.common"], ["frontend.preprocessor", "editions"], ["frontend.preprocessor", "runtime"],
    ["frontend.pipeline", "frontend.preprocessor"], ["frontend.pipeline", "frontend.parse"], ["frontend.pipeline", "frontend.diagnostics"], ["frontend.pipeline", "frontend.common"], ["frontend.pipeline", "editions"],
    ["compiler.model", "frontend.common"], ["compiler.model", "editions"], ["compiler.model", "runtime"],
    ["compiler.bound", "compiler.model"], ["compiler.bound", "frontend.common"], ["compiler.bound", "editions"], ["compiler.bound", "runtime"],
    ["compiler.binding", "compiler.bound"], ["compiler.binding", "compiler.model"], ["compiler.binding", "frontend.preprocessor"], ["compiler.binding", "frontend.parse"], ["compiler.binding", "frontend.diagnostics"], ["compiler.binding", "frontend.common"], ["compiler.binding", "editions"], ["compiler.binding", "runtime"],
    ["compiler.validation", "compiler.binding"], ["compiler.validation", "compiler.bound"], ["compiler.validation", "compiler.model"], ["compiler.validation", "frontend.preprocessor"], ["compiler.validation", "frontend.parse"], ["compiler.validation", "frontend.diagnostics"], ["compiler.validation", "frontend.common"], ["compiler.validation", "editions"], ["compiler.validation", "runtime"],
    ["compiler.listing", "listing"], ["compiler.listing", "compiler.binding"], ["compiler.listing", "frontend.pipeline"], ["compiler.listing", "frontend.preprocessor"], ["compiler.listing", "frontend.diagnostics"], ["compiler.listing", "frontend.common"], ["compiler.listing", "editions"],
    ["compiler.backend", "compiler.bound"], ["compiler.backend", "compiler.model"], ["compiler.backend", "frontend.diagnostics"], ["compiler.backend", "frontend.common"], ["compiler.backend", "editions"], ["compiler.backend", "runtime"],
    ["lowering", "compiler.backend"], ["lowering", "compiler.bound"], ["lowering", "compiler.model"], ["lowering", "frontend.diagnostics"], ["lowering", "frontend.common"], ["lowering", "editions"], ["lowering", "runtime"],
    ["backend.csharp", "lowering"], ["backend.csharp", "compiler.backend"], ["backend.csharp", "compiler.bound"], ["backend.csharp", "compiler.model"], ["backend.csharp", "frontend.diagnostics"], ["backend.csharp", "frontend.common"], ["backend.csharp", "editions"],
    ["backend.cil", "lowering"], ["backend.cil", "compiler.backend"], ["backend.cil", "compiler.bound"], ["backend.cil", "compiler.model"], ["backend.cil", "frontend.diagnostics"], ["backend.cil", "frontend.common"], ["backend.cil", "editions"],
    ["backend.cil.srm", "backend.cil"], ["backend.cil.srm", "compiler.backend"],
    ["backend.cil.cecil", "backend.cil"], ["backend.cil.cecil", "compiler.backend"],
    ["compiler.pipeline", "compiler.backend"], ["compiler.pipeline", "compiler.listing"], ["compiler.pipeline", "listing"], ["compiler.pipeline", "compiler.validation"], ["compiler.pipeline", "compiler.binding"], ["compiler.pipeline", "compiler.bound"], ["compiler.pipeline", "compiler.model"], ["compiler.pipeline", "frontend.pipeline"], ["compiler.pipeline", "frontend.preprocessor"], ["compiler.pipeline", "frontend.parse"], ["compiler.pipeline", "frontend.diagnostics"], ["compiler.pipeline", "frontend.common"], ["compiler.pipeline", "editions"], ["compiler.pipeline", "runtime"],
    ["cli", "compiler.pipeline"], ["cli", "backend.cil.cecil"], ["cli", "backend.cil.srm"], ["cli", "backend.csharp"], ["cli", "lowering"], ["cli", "compiler.backend"], ["cli", "listing"], ["cli", "compiler.model"], ["cli", "frontend.preprocessor"], ["cli", "frontend.diagnostics"], ["cli", "frontend.common"], ["cli", "editions"], ["cli", "runtime"]
  ],
  "tolerated": []
}
```

The `allowed` pairs are the cross-layer edges the code has, read from the source with each type name resolved through its
file's namespace, enclosing namespaces and `using` directives; a pair that falls to zero is deleted, and a new edge
is added to this list in a reviewed change. No edge runs from the compiler to the lowering or to a back end, and none
runs between back ends: the project references forbid both. They forbid `lowering → compiler.binding` too, which keeps the
backend-neutrality contract (`DESIGN-backend-abstraction.md` §1): the lowering reads no type of the binders' layer. A rule or value both read is in `compiler.bound` or `compiler.model`.

**Where a moved type lands: its closure.** A Move changes no reference; it changes only the namespace a type is in. The
rule: a type moves to the lowest layer whose allowed list admits every type it names, and every type it names that is
not admitted moves with it in the same change (its closure); a reference no move can carry (a parse context, the binder
or resolver instance, a validation pass, a preprocessor type) is cut by an Extract first, so no change adds a tolerated
pair. By that rule `StatementBinder` is in `Binding/Procedure/` with the procedure binders, and `BoundUnit`,
`OoClassUnit`, `BoundCompilation` and `DataBindResult`, which hold bound nodes, are in `compiler.bound`.

**Cycles dissolved by placement.** `WiseOwl.Cobol.Compiler.Oo ↔ WiseOwl.Cobol.Compiler.Binding` is one layer, and the
generated parser and `CobolParserCoreBase` share `WiseOwl.Cobol.Frontend.Parsing`, for the reasons given above. The
runtime is one layer: `Control.RunUnit` owns the parts of a run unit (files, exceptions, locale, screens, messages), and a value kernel, a
function or a connector that needs one asks the run unit (§8.3 (7)), so `Values`, `Intrinsics`, `Exceptions`, `IO` and `Control` name each other and no
order of them holds. What does hold is pinned where it matters: the collation core names no locale and no CLDR type (below). The
text subsystems' start-up hook, `CollationRuntime` (the per-run-unit initialization and the
eager warm-up over the collation engine, the CLDR loader, the key cache, the normalizer, the grapheme table and the run
unit's default locale), lives in `Control/` beside `RunUnit`. The locale resolution sits above the
table and collator core: `Collation.Locale.LocaleCollationResolver` turns a tag or an `ORDER TABLE` name into a
`ResolvedLocaleCollation` through the CLDR loader and builder and asks `CollationEngine.For` for its collator, and the key
cache is reached from above (`CollationKeyCache.For(collator)`). The `.tailor` lookup, which walks the CLDR inheritance
chain, is `Collation.Locale.TailoringSearch`, so the core reads the rules a file holds (`TailoringRules`) and no core
type names a CLDR or a locale type; `CollationLayerDriftTests` pins that direction.

### 8.2 Layout and naming rules

The rules:
1. **Folder equals namespace**, the project's root namespace plus its folder path, in every project, the tests' included. The build enforces it:
   IDE0130 is an error (`WiseOwl.Cobol.globalconfig`). A folder whose name is not a namespace segment (`CLDR` versus `Cldr`) renames to the
   segment. The runtime follows the rule as every other assembly does (`DESIGN-runtime-library.md` §2.8 has what a host and generated code see).
2. **One public type per file.** The exception, stated once: **a closed node
   family is one file** — a `[BoundNode]` root (`closed`, §8.5) and the leaves that name it as a direct base, in the
   root's own file, or in a family file of the leaves of a root declared elsewhere (`BoundCall.cs` holds
   `BoundCallProgram`, `BoundCancel`, `BoundGoback`…, leaves of `BoundStatement`), whose root is the
   one `closed` direct base most of the file's public types share, at least two; and a small enum or record that exists
   only as a member of the type beside it (`PassPhase` with `IBindPass`, `BoundCallArg` in `BoundCall.cs`). No check
   enforces the rule, and some files hold public types that are no such family (`LinkageBinder.cs`).
3. **File name equals its type** (for a family file, its root; for a family file of a root declared elsewhere, the
   concern its leaves share, `BoundCall.cs`; for a partial, its type and the concern, rule 4). No check enforces this
   either, and a few files are named for no type they declare: `EmitCore.cs` holds `EmitContext` and `NumX`,
   `ReportWriter.cs` the report engine `CobolReport`.
4. **A partial type splits only along a named concern, and the partial is named for it** (`DataBinder.SignClause.cs`).
   `DESIGN-module-topology.md` §2.15 goes further ("partial files are allowed only for source-generated halves") and
   that is the end state for a hand-maintained type: a concern that deserves a partial deserves a type (§8.3), so a
   partial is a transitional seam. `DataBinder`, `SpecialNamesBinder`, `NumericRenderer` and `PlaceTree` are the
   hand-maintained types with the most partials.
5. **Names say the responsibility** (§5.3): no `Helper`, `Utils`, `Manager`, `Core` or `State` without the noun that
   says what.
6. **A schema-owned vocabulary has no hand-kept copy in `scripts/`.** The inventory schema
   (`tests/version-matrix/inventory-schema.json`) owns the verdicts and their `resolves` flags, the test-ref forms, the
   list separators and the retired-witness mark; a script reads them through `inventory_schema.load_schema()`
   (`Schema.resolving`, `Schema.defective`, `Schema.test_ref_forms`, `Schema.test_ref_sep`, `Schema.code_location_sep`,
   `Schema.editions_sep`) and the module's constants (`RETIRED_WITNESS_MARK`), splits a list field with `Schema.split`,
   and takes the raw entries (to plant in a self-test, or a history commit's) from `inventory_schema.raw_schema(tree)`,
   the one parse of the file; never by retyping them, by a second parse of the JSON or by a hand split on a separator.
   `scripts/spec/schema_readers.py` checks it.

**Names.**
- *The model keeps the compiler's namespace root.* `WiseOwl.Cobol.Model` has the root namespace `WiseOwl.Cobol.Compiler` and the
  folders `Binding/Model`, `Binding/Bound` and `Backend`, so rule 1 holds and a type keeps the name every layer calls it by.
- *Project and assembly names do not change.* `WiseOwl.Cobol.{Editions,Frontend,Compiler,Runtime,Cli}` and the
  `cobol` executable (`PROJECT_ORG_DESIGN.md` §1.1) stay: the host-entry and activation design
  (`DESIGN-external-repository.md` §4, §7.3) names `WiseOwl.Cobol.Runtime` as the assembly a host references, and the
  NuGet ids `WiseOwl.COBOL` and `WiseOwl.COBOL.Runtime` (`DESIGN-USER-DOCUMENTATION.md` §6, owner R50) are package
  ids, which NuGet keeps independent of assembly names.
- *The namespace roots are the project names* (owner decision): `WiseOwl.Cobol.Compiler`, `WiseOwl.Cobol.Frontend`,
  `WiseOwl.Cobol.Editions`, `WiseOwl.Cobol.Cli`, `WiseOwl.Cobol.Runtime`, and the same for the lowering, the listing, the
  back ends and the tests; the generated parser's comes from the single-sourced `<AntlrNamespace>`.
- *A runtime name is spelled once.* Every runtime reference of an emitted program is a node naming a generated catalogue
  member (`RuntimeRefs`, §8.3 (9)) and the C# printer spells each type once (`CSharpTypeText`), so a change of a runtime
  namespace is made in one place.
- *The emitted program's namespace* is `Cobol.<S>` (`DESIGN-external-repository.md` §4.5), and that design's attribute
  family, `WiseOwl.Cobol.Runtime.Repository`, is spelled under the runtime root.
- *The binding layer's rule types are `WiseOwl.Cobol.Compiler.Binding.StatementRules`*, the statement rules a binder applies
  while binding; `Validation` names one layer only, the post-bind passes (`WiseOwl.Cobol.Compiler.Validation`).

**Tests.** `tests/` is in scope (R64). A test of one subsystem lives in the folder of that subsystem, mirroring `src/`
(`tests/WiseOwl.Cobol.Tests.Unit/Binding/…` → `WiseOwl.Cobol.Tests.Unit.Binding`), and rule 1 gives its namespace. Most
files of `WiseOwl.Cobol.Tests.Unit` and `WiseOwl.Cobol.Tests.Conformance` are in the project's root folder and namespace.
**The linked shared harness (`tests/_shared/`) has its own root**, because rule 1's
"project root plus folder" names a different namespace for each project that links one file and no declaration can
satisfy them all: `tests/Directory.Build.props` links the whole folder into every test project under its REPOSITORY
path (`_shared\%(RecursiveDir)`), and the folder is one namespace named for that path, `WiseOwl.Cobol.Tests.Shared`, each
subfolder extending it (the test framework, shard and retry hooks and orderer are
`tests/_shared/Gate/`, `WiseOwl.Cobol.Tests.Shared.Gate`). Rules 1-3 hold there: every file's namespace is the root
plus its folders, every file is named for a type it declares, and a file's second public type is allowed only as a
member of its closed family (it names the file's type as its base, as the slot ladder of `ITestPartitionSlot.cs` does).

**Scripts: an artifact the tooling reads has ONE Python reader.**
The rules above are written for C#; for `scripts/` the same "one rule in one place" reads: a script that needs a
fact about a shared artifact imports that artifact's reader and keeps no parser of its own. The ANTLR grammar under
`src/WiseOwl.Cobol.Frontend/Grammar` is read by `scripts/spec/grammar_source.py` (`read()` → `Rule(name, kind, file,
first_line, last_line, body, source, lead)`, comments and actions blanked, the population asserted). The `docs/CONFORMANCE.md` register tables are read by
`conformance_source.Conformance.rows_at` (with each row's line, for a line-by-line reader such as the Phase-B
dossier), the rule catalog by `inventory_schema.Edition.rules` and the traceability inventory by
`inventory_view.inventory`.

### 8.3 Decomposition of each god class

**Method.** For each type the responsibilities are read from the members and partials, the types that hold them are named,
and the seam each exposes is named. The code, the tests and the inventories cite the entries by number and by name, so an
entry keeps its number. Work on a type below is a `kb/Work` note, never a step written here.

**(1) `WiseOwl.Cobol.Compiler.Binding.DataBinder`**.
*Responsibilities.* It orchestrates the data half of one source element's bind: it builds the state, runs the pass pipeline and
returns the result (`DESIGN-module-topology.md` §2.5's "thin orchestrator + named passes"). Each pass is one `IBindPass` class,
`Binding/Passes/<Name>Pass.cs`, from `SynthesizeImpliedPicturesPass` to `MarkFileRecordImageLeavesPass`, listed in order by
`BindPipeline.Build` (no reflection); a pass class holds its name, its phase contract, its `PassViews` and the rule code only it
asks. Some rows schedule a concern binder's entry (`ResolveFilesPass` calls `FileResolver.ResolveFiles` and the I-O-CONTROL
binders' resolutions; `ResolveReportsPass`, `CallBindExternalAndGlobalPass` and `OoRouteMethodRedefinesBackingsPass` call
`ReportResolver`, `LinkageBinder` and `OoDataBinder`). One binder per non-pass concern: `SpecialNamesBinder`, the file binders,
`ReportSectionBinder` (12), `ConstantEntryBinder`, `LinkageBinder`, `OoDataBinder` and the types of the data description entry,
all below.
*The phase order.* The rows run under the `PassPhase` watermark (`Passes/IBindPass.cs`), whose members state what each phase
makes. `BindPipeline.ValidateDag` checks each row's `Requires` and `Produces`. A row that reads what another row writes
`Requires` the phase that row `Produces`, so the order between them is an edge the check sees, never a list position. A phase key
is not the whole seam: the watermark describes what a pass declares, and rows whose `Requires` equals their `Produces` still
write (`CheckClauseSubjectsPass` and `CheckSignClausesPass` clear refused clauses). Most of a pass's output is mutation of the
`DataItem` forest (`item.Pic`, `item.OwnSign`, `item.Class`, `item.OccursSpec`), which no slice declaration covers: those writes
are ordered by the explicit pass list, and the tests of §4 prove the order.
*The shapes of binder state.* `DataBindState` holds a unit's data-binding facts in two shapes.
- A **value slice** is a record of the facts one producer writes, frozen when its producer is done and read only after it: each
  field in exactly one slice, with `internal` mutators and read-only views; `DataBinder` keeps no forwarder and declares no public
  or internal collection of its own.
- A **fact set** (`FactSet<T>`) accumulates across phases and is append-only, with an ordered read: `IAppends<T>` admits only
  `Add`; `IReadsEarly<T>` answers "recorded so far", the mid-bind read, whose statement order is the order in which the binder
  appends and reads; `IReads<T>` answers the complete set and is legal only after the last phase that appends. `FactSetKind` names
  the sets, and `FactSetContract` holds each one's appending phases: `WholeGroupReferenced`, `ImageForcedItems`,
  `CharacterChannelItems`, `NumericStores`, `ActivationSites`, `RangeCollations` and `ResolvedOperands`. `ImageForcedItems` is read
  mid-bind in statement order (`IsImageBackedEarly`: a fact recorded by an earlier statement's bind is visible to a later
  statement's, one recorded later is not), where it decides the `NumericImagePlace` wrap and so the emitted code: a slice frozen
  at its phase's end would hide the procedure-bind facts from later statements. `ResolvedOperands` is what each written
  operand of the procedure division resolved to, keyed by the parse node, with each source element's procedure state;
  `FlagConformancePass` reads it whole, so it resolves no name and enters no binder scope.

*What is checked.* Every pass states its `PassViews` (`IPassInfo.Views`: the fact sets it appends to, reads early, reads whole).
`ValidateDag` refuses an append in a phase the set does not admit and a whole read that is not after the last appender, and
`DataBinder.BindResolve` opens `AppendGate` around each pass, so an `Add` while a pass that did not declare it runs throws (the
binder code a pass calls is covered). The group-tail rows declare theirs in `BindPipeline.GroupTail`, checked by `ValidateDag`
alone. A pass takes the binder in `Run`, not only its views, so the check is at startup and at run time and not the C# compiler's.
*The procedure-bind state* is not in `DataBindState`: it is `ProcedureBindState` (`Binding/ProcedureBindState.cs`,
`DataBinder.Procedure`), which no data pass reads and which is never in `DataBindResult`. The statement walk, the reference
resolver and the binder's own name lookup reach it through the unit's binder (a class's methods bind through their half's
binder). It has three shapes (`Binding/Model/RestoringScopes.cs`, in compiler.model, because they hold no binder type):
- a **scoped override** (`Scoped<T>`: `Push(value)` returns the scope whose disposal restores the previous value, and
  `Over(root)` reads the innermost pushed value, else the root its reader passes). `Options` is one: its root is the unit's
  OPTIONS slice and its pushed value the method's own `MethodOptions`, pushed by `ProcedureDivisionBinder.BindMethodRoster`
  (§2023:11.9.4 GR1). Frozen as a value slice, a method's bare ROUNDED would take the class's mode;
- an **ordered drain queue** (`DrainQueue<T>`: `Add`, `Mark()`, `DrainFrom(mark)`, which returns and removes the entries after
  the mark in registration order, `InsertAt(position, …)`, the evaluation-order placement a freeze makes ahead of a later operand's
  entries (§2023:14.6.4), and `Since(mark)`, the read of an operand's entries without taking them). A statement marks the queue
  when it starts binding and takes only the entries registered after its mark, so a reference in an IF condition belongs to the
  IF, not to an arm that binds later. `PendingPreOps` and `PropertyOps` are two, and the window protocol over them (mark on
  entry, drain the suffix, stamp each step an operand evaluation, hoist it or attach it per evaluation) has one owner,
  `OperandEvaluationWindow` (`StatementBindContext.Window`): every `DrainFrom` of the two lists is the window's, save the
  property prelude (`ObjectPropertyResolver.ResolveObjectProperty` moves identifier-3's own pre-ops into the
  `OoPendingPropertyOp` it registers, and they travel with that reference's GET). `ReceiverIdentifications` is a third, which
  `StatementBinder` drains;
- a **scope cursor** (`Cursor<T>`: `Enter(value)` returns the restoring scope, and `Advance(value)` moves the cursor inside the
  open scope): `OperandEvaluations`, entered at zero per statement, and `ActiveMethodScope` (`OoMethodDataScope`), which the
  storage-claim resolution of a data pass also enters for the one method whose names it resolves.

A cursor and a scoped override change only through a restoring scope, and a drain queue admits no removal but `DrainFrom` its own
mark. That a statement drains exactly its own suffix is the statement walk's duty, and the tests of §4 prove it. The data phase
has no scoped override: the method whose entries bind is the data binder's cursor (`OoDataBinder.BindingMethod`), and
`OoDataBinder.EntryOptions` is the one answer for every OPTIONS fact an entry's description reads. Code generation has its own,
`EmitContext.Options`, which `MethodEmitter.EmitMethod` pushes.
*What is written around a unit's data phases*, by `UnitDataBinder.Bind` for a program or function and by `OoDriver` for a class,
an interface and their halves:
- the **configuration slice** (`ConfigurationSlice`), by its one producer `ConfigurationStep`, before every data phase that reads
  it, from a closed union with one arm per kind of unit the standard gives a configuration (`ConfigurationSource`). **Own**: an
  outermost program, function, class definition or interface binds its own CONFIGURATION SECTION. **Contained**: a contained
  program has none (§2023:12.3.3 SR1: "The configuration section shall not be
  specified in a program that is contained within another program") and takes its container's slice, because the container's
  entries "apply to each directly
  or indirectly contained source unit" (§2023:12.3.4 GR1). **ClassHalf**: an OBJECT or FACTORY half takes its class definition's
  configuration (`ConfigurationStep.ForClass` → `ClassConfiguration`, bound once per class), overlaid by the half's own
  SPECIAL-NAMES, the one configuration paragraph it may have (§2023:12.3.3
  SR3: "The SOURCE-COMPUTER, OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be specified in a factory definition
  or an instance definition"). A method is not a configuration unit (§2023:12.3.3 SR2: "The configuration
  section shall not be specified in a method definition"): it reads its half's slice. The OPTIONS model comes from the same step:
  the baseline the arm names (`ConfigurationSlice.InheritedOptions`), overlaid in `BindDeclarations` by the unit's own OPTIONS
  paragraph clause by clause (§2023:11.9.4 GR1: "unless
  overridden by a clause in an OPTIONS paragraph in a contained source element"), after the element's constant entries are declared
  (the INITIALIZE clause's literal-1 may be a constant-name, §2023:13.10.3 SR2). The REPOSITORY class- and interface-specifiers are
  not in the slice: the class table resolves them in pass 1, before any binder exists (`SourceElementScopes.RepositoryScopeFor`);
- the **checking slices**, by their one producer `CheckingFold`, which asks `GroupChecking` what the group can enable:
  `UnitChecking` for every program unit and every class half, after its data phases and before its procedure division binds, and
  `MethodChecking` for every method, folded from the group's directives at the method's own lines, after `ResolveOverrides` and
  before any body binds (`CompilationGroupBinder.Bind`), and read through the method symbol;
- the **inheritance merge** of a contained program (§2023:13.18.27.4 GR1: "A constant-name, data-name, file-name, report-name,
  or screen-name described using a GLOBAL clause is a global name"; §2023:8.4.6.2), by `InheritStep`. `Seed` runs before the
  unit's first data phase, because the unit's own data division names a container's GLOBAL items (FILE STATUS, KEY, DEPENDING
  ON, ASSIGN USING, SAME AS, LENGTH OF): it gives the unit its way to the containers' names (`ContainerGlobals`, the slice
  `InheritedGlobals`), which every name class asks by word after the unit's own declarations. `Merge` runs after the data phases:
  the formals' omitted-argument guards (`MarkFormals`) and the members of the container's bridged GLOBAL storage. No name is copied
  into the unit, so the step drops nothing: a nearer declaration hides an inherited name of any class at the reference, by the one
  rule `SymbolTable.NearerNameHides` (§2023:8.4.6.2.1 GR3).

`ConfigurationStep` and `InheritStep` read the containers through their binders (`BindSession.Binders`), because a container's
`DataBindResult` is made after the group tail and its children bind before it. `ValidateDag` does not see these producers: that
each runs for every unit, outermost programs and class halves included, is the driver's unit loop, and the tests of §4 prove it.
*Constants.* `ConstantEntryBinder` (`DataBinder.Constants`) declares the unit's
constant entries, binds each in order or on demand and reports a cycle; it constructs the
operand evaluators `ConstantOperandEvaluator` (AS literal-1, AS arithmetic-expression-1, FROM) and `ConstantLengthOperand`
(LENGTH OF, BYTE-LENGTH OF), and `IntegerOperandConstants` (`DataBinder.IntegerOperands`) reads an integer constant-name in an
`integer-n` position and a PICTURE repetition. The CONSTANT RECORD subtree walk is the data item's own
(`DataItem.IsWithinConstantRecord`) and its receiving prohibition is the
receiving chokepoint's (`ReceivingOperandBinder.ConstantStoreProhibition`).
*`SpecialNamesBinder`* binds SPECIAL-NAMES and the OBJECT-COMPUTER alphabets and classification (§2023:12.3.6–§2023:12.3.7). One
sealed class per unit, `DataBinder.SpecialNames` (made with the data binder, from the
binder and its `EditionContext`), over six partial files by clause family (the switches, ORDER TABLE and DYNAMIC LENGTH STRUCTURE and the
`Bind` walk in `SpecialNamesBinder.cs`; `.Alphabets`, `.Literals`, `.Classes` for CLASS and SYMBOLIC CHARACTERS, `.Currency`, `.Locales`). It
declares the NAMES into the unit's symbol table (`ConfigurationNames.cs`; `DESIGN-listing.md` section 6.7.1) and the other facts
into its `ConfigurationSlice` (`DataBindState.Configuration`: the
program collating sequences and classification, the decimal point, the currency set), and holds none of them, and it asks the data
binder only for what is not SPECIAL-NAMES: the §2023:8.3.2.2 declaration funnel, the constant-name readings, the method tier of a name lookup.
A binding reader of those facts (picture analysis, the literal binders, the procedure binders) reads
`Data.State.Configuration`, or identifies a name through the symbol table; a contained unit's names come from its container's by
`SymbolTable.InheritConfigurationNames`. The REPOSITORY specifiers
are `RepositorySpecifierBinder` (`DataBinder.RepositorySpecifiers`) and the configuration-literal readings `DataBinder.Configuration.cs`. The emitters read no slice: they read
`ConfigurationFacts`, the value the slice makes for `DataBindResult` (`ConfigurationSlice.Facts`).
*The file binders.* The FILE concern (FILE-CONTROL and I-O-CONTROL, §2023:12.4.5–§2023:12.4.6, with the FILE SECTION) is eight types, each made once by the data binder, from the binder and its
`EditionContext`, and each named for the entry or the clause it reads:
`FileControlBinder` (`DataBinder.FileControl`: the SELECT entries, `BindFileControl`, with one reader per clause family behind
`BindClause`, and §2023:12.4.5.2 SR2, one SELECT per file-name; it keeps the operands as written that the resolution asks for),
`FileSectionBinder` (`DataBinder.FileSection`: the FD and SD entries, §2023:13.4.5 and §2023:13.4.6: the RECORD, BLOCK CONTAINS, LINAGE and
CODE-SET clauses, the implied record of a record-less FD, the record-area link and the SELECT-has-a-description screen, §2023:12.4.5.2
SR3), `ObsoleteFdClauseBinder` (the LABEL RECORDS, VALUE OF and DATA RECORDS clauses), `PaddingClauseBinder` (PADDING CHARACTER,
which is a clause of the SELECT entry and not of the FD, with its post-build resolution), `FileCollatingResolver`
(`DataBinder.FileCollating`: the key-level and file-level COLLATING SEQUENCE clauses and their resolution), `FileResolver`
(`DataBinder.FileResolution`: the post-build half, `ResolveFiles`, one method per clause: FILE STATUS, the keys, ASSIGN USING, RECORD
DEPENDING ON and LINAGE with the syntax rules each applies over the resolved item), `IoControlBinder` (`DataBinder.IoControl`: the
I-O-CONTROL paragraph's SAME, MULTIPLE FILE and RERUN clauses) and `ApplyCommitBinder` (`DataBinder.ApplyCommit`: that paragraph's APPLY COMMIT
clause, which has a model of its own, `Clause`, and is resolved after every file). The files themselves are the `FileSlice` of
`DataBindState` (`State.Files`), where the FD, the report section and the file resolution reach them. What stays on the data binder is
what is not a file concern, in types of their own (*The data description entry*, below): the clause-operand resolvers every section shares
(`DataNameOperands`), the entry walk (`DataEntryBinder`) and the VALUE-literal readers (`ValueOperandReader`). The COLLATING SEQUENCE alphabet class test, shared by the file clause, PROGRAM COLLATING SEQUENCE and SORT/MERGE, is an alphabet
question and lives with the alphabets, `SpecialNamesBinder.CollatingAlphabetFault`. The data binder declares no member a binder declares (no forwarder), and each binder is made in one place. During
procedure binding the
binders read the value slices (frozen, but for the two late doors of `ForestSlice` and `StorageTierSlice` named below), append and early-read the fact sets, and use `ProcedureBindState`'s three
shapes.
*The result.* After the group tail, when every slice is frozen and every fact set complete, the output is `DataBindResult`
(`Binding/Bound/DataBindResult.cs`), which `BoundUnit.Data`, `OoClassUnit.Data` and `.FactoryData`,
`BoundCompilation.InterfaceData` and `EmitContext.Data` carry. It is
made once per element by `DataBinder.Result`, called by `ElementBinders.Freeze` after the group tail and the validation
passes (it refuses a binder whose watermark is not the tail's terminal phase, `EditionConformanceChecked`); it carries the
frozen `ForestSlice`, `FileSlice`, `CommunicationSlice` and `StorageTierSlice`, the
`ReportScope`, the `ScreenScope` and `UnitChecking`, `ConfigurationFacts` (the configuration facts the emitters read, made by
`ConfigurationSlice.Facts`), `LinkageFacts` (the linkage roots, formals, RETURNING item, suppressed root fields and EXTERNAL
backings), the range-collation carriers, APPLY COMMIT, the edition facts, and the answers the emitters ask
the binder (`HasStaticStorage`, `DeclaredCapacityRegisterTables`, the cell lifetimes `LifetimeOfCell` / `CellFieldsOf`).
The binders and resolvers are binder-side state, `ElementBinders` on `BindSession.Binders` (each program unit, each class
half, each interface): every binding phase that needs an
element's binder asks the table, and `CompilationGroupBinder.Session` hands a binder-side reader (a test of a binder rule) the
session after the bind. The C# type of a `DataItem` does not say that it is immutable after binding: its facts have setters, and
only the pass order keeps a later phase from writing one.
**A member's reach.** The C# type system says no more than "the
assembly" of an `internal` member, so the boundary is a rule: a member of `DataBinder`, of its concern binders (`ConstantEntryBinder`,
the file binders, `LinkageBinder`, `OoDataBinder`, `ReportSectionBinder`, `SpecialNamesBinder`) or of its services
(`ValueLiteralScreen`, `TypeExpansion`, `DescriptionInheritance`, `UserWordDeclarations`, and the types of
`Binding/DataDescription/` with their four neighbours, below) that no
other type reads is private, and a new reader of a binder's member is a decision written in the change that adds it.
**The data binder's own value slices.** The usage facts,
the sign facts, the REDEFINES classes and the OCCURS facts are fields of the `DataItem` forest, which the ordered pass list
writes and which no binder field holds. The rest are slices of
`DataBindState`, each field in exactly one, and every reader reads them through `State`; a slice's mutator is called only by its
writer:
- `ForestSlice` (`State.Forest`): `Roots`, `WorkingStorageRoots`, `LocalStorageRoots`, the element's own index declarations
  (`OwnIndexes`) and type declarations (`TypeDeclarations`) in order, and the inheritance
  tier of a container's GLOBAL names (`DeclaringDepth`, `InheritsGlobalData`). The names themselves are the symbol table's (10).
  Its writers are the declaration walk (`EntryRunWalk`, the section binders) and one LATE door,
  `AddTemporaryRoot`, which `CompilerTemps` uses for the temporaries the PROCEDURE binders mint (see below).
- `FileSlice` (`State.Files`): `Declared`, written by `Declare(file)` from the SELECT entry
  (`FileControlBinder`) and, by `FileSectionBinder`, from an FD or SD that no SELECT specified (§2023:13.4.5.3 SR1, §2023:13.4.6.3 SR1).
- `StorageTierSlice` (`State.StorageTier`): the four static channels and `IsStaticMember` (§2023:13.5.4 GR1), and the pointer pass's
  cell backings, BASED bridges and `AddressableCellOf` (§2023:13.18.5); written by `PtrBindBasedAndAddressablesPass` and
  `RouteStaticUnitStoragePass`, and through one LATE door, `ClaimTemporaryCell` (see below).
- **Two slices are not frozen when the data phases end.** The PROCEDURE binders mint compiler temporaries, and a temporary is a root
  of the forest: `CompilerTemps` appends it to `ForestSlice.Roots` (`AddTemporaryRoot`; the subscript, sending-value, ACCEPT and
  function-result temporaries), and a temporary that rides managed slots claims a cell
  (`DataBinder.ClaimTemporarySlotCarriedCell`, §2023:8.4.3.2.4 GR1 → `StorageTierSlice.ClaimTemporaryCell`),
  both after `RouteStaticUnitStoragePass` read the claims. A temporary is per-activation, so neither reaches a static channel.
  A program's or function's class has one instance per activation, so its temporary is a field; a method's, and a clause operand's, is
  a local of the code that evaluates it (`ProcedureBindState.TemporaryOwner`), or a cell saved and restored around that code.
  These are the slices' two LATE doors, each a method of its own with its one caller
  (`AddTemporaryRoot` and `ClaimTemporarySlotCarriedCell` from `CompilerTemps` only, `ClaimTemporaryCell` from `DataBinder.Ptr.cs`
  only, and the data-phase `ClaimSlotCarriedCell` from `PtrBindBasedAndAddressablesPass` only), and `ForestSlice.Roots` /
  `StorageTierSlice.AddressableBackings`
  are complete only when the procedure binders are done. `DataBindResult` is made after the group
  tail (`ElementBinders.Freeze`), so the two doors are shut when the forest roots and the cell backings are frozen into it.
- `ClauseFacts` (`State.Clauses`): the clause operands the capture already refused, the level-88 and content-validation
  associations in source order (§2023:13.16.3 SR24), and the validation clauses each entry wrote or composed.
- `ImplicitRegisters` (`State.Implicit`): the X3.23-1985 DEBUG-ITEM family and `EXCEPTION-OBJECT` (§2023:8.4.3.6.3 SR2).
And `DataBindState` holds `Reports` (the `ReportScope`), `Screens` and `Communication`, and the
pass-completion watermark (`Watermark`, `MarkProduced`, `Require`), which the gated reads of the slices
consult. What stays private to the entry walk's types and `DataBinder` is the walk's WORKING MEMORY (the VALUE-operand caches of
`ValueOperandReader`, the report-description caches, the once-reported sets; the not-yet-bound and bound-ahead entry maps, the open descriptions and the description-completion memos
are `DescriptionDemand`'s, the binder the walk reports each entry to and a constant's length phrase demands of):
no other phase can read a private field, so none of it is a fact.
**The report section.** The model types are in `Binding/Bound/Reports/`. None of them holds a parse tree: a written
entry is a `ReportEntry` and a written condition a `ReportPresentWhen`, each one object for every replay of the entry, an operand
keeps its position and the words it writes (`WrittenWords`), and the tree a binder still reads in the procedure phase stands in
`ClauseSyntax` (`Binding/ClauseSyntax.cs`, one per compilation group), keyed by the model object. The binder is
`ReportSectionBinder` with its parts (12). `ReportScope` (`Binding/Bound/Reports/ReportScope.cs`, `DataBindState.Reports`) is the read side the binder
writes: `Declared`, `Visible`, `Depth` and `NearestInScope`; it holds no binder, and
`DataBindResult` carries it. Its names are the symbol table's (`ReportNames`, (10)), and every reference to them is
`SymbolTable.Identify` (docs/rearchitecture/DESIGN-listing.md section 6.7.1).
`ReportScope` is in `compiler.bound` with the report model types it holds, whose operands are bound nodes, so the
lowering reads it there. The rules of an integer operand and of a level-number are binding's (`Binding/IntegerOperandRules.cs`,
`Binding/IntegerSlot.cs`, `Binding/LevelNumberRules.cs`): the binder reads them, and the two passes that screen the raw tree
(`IntegerOperandPass`, `LevelNumberPass`) read them from there.
*`LinkageBinder`.* `Binding/LinkageBinder.cs`, reached as `DataBinder.Linkage`, owns the LINKAGE /
EXTERNAL / GLOBAL facts (the linkage roots, the USING formals, the RETURNING item, the EXTERNAL backings, the GLOBAL roots,
the root fields the emitter must not declare, and the §2023:13.7.3 SR4/SR5 referenceability sets) and every writer of them; it
hands them out as read-only views and the emitter and the repository read them there. It binds over the forest its
`DataBinder` owns, so it takes that binder as `SymbolTable` does (the name tables, `BindEntries` and the unit-kind facts
stay the binder's). The inherited-depth tier (`DeclaringDepth`, `InheritsGlobalData`) is the forest slice's, and
the cell-backing forcer (`ForceStringCanonical`, `CellCanCarry`, `AssignCellComponents`) is in `DataBinder.Ptr.cs`
beside the BASED / ADDRESS OF claims that are its other callers. The views are read-only, and the data binder declares
no member of a linkage fact type.
*`ValueLiteralScreen`.* `Binding/ValueLiteralScreen.cs`, reached as `DataBinder.ValueLiterals`,
owns the VALUE-clause literal screen (§2023:13.18.63.3): the one funnel every VALUE format's literal passes
(`ScreenValueLiteral`), its category and range halves (`ValidateValueCategory`, `ValidateNumericValue`,
`ScreenNumericEditedNumericLiteral`), the THROUGH pair's one-finding merge (`ScreenRangeLiterals`), the format-2 per-occurrence
screen (`ScreenTableValueLiterals`) and the PICTURE digit-capacity screen (`ScreenPictureDigitCapacity`). The fixed-point stored
shape it compares with is the picture's own (`PicInfo.StoredShape`, which the §2023:14.7.7 composite reads too). It reads only the `EditionContext`, so the
entry walk, the condition-name binder, `ReportSectionBinder` and the two VALUE passes share one instance and none of them
needs a `DataBinder` member for the rule. Reading a literal out of the parse tree (`RawValueOperandText`) is
`ValueOperandReader`'s and ordering a condition-name's values against the collating sequence (`ConditionValueOf`)
`ConditionValueRules`'s.
*`TypeExpansion`.* `Binding/TypeExpansion.cs`, reached as `DataBinder.Expansion`, owns the
composition of a data description from another: the TYPE clause (§2023:13.18.57.1) and the SAME AS clause (§2023:13.18.49.1).
It completes each type declaration as a declaration (`ExpandTemplate`, with its in-progress map that detects the
§2023:13.18.58.3 SR2 recursion), clones the source's subordinates, condition-names and RENAMES aliases onto a subject
(`ExpandType`, `ExpandSameAs`, `CloneItem`, `CloneConditionOnto`, `CloneRenamesOnto`) and holds the composed subject to
the restrictions the two clauses share through one screen each (`CompositionClause`;
`ScreenComposedBased`, `ScreenExternalRecordTypes`). It composes over the forest its binder owns, so it takes the binder as
`LinkageBinder` does; the description copy itself (`DescriptionCopier`, which the compiler temporaries share), the
clause-copy wrapper and the late-binding entry points of the description completion stay with the binder, and
`InTypeDeclaration`, the model predicate a dozen readers ask, is a static of `DataForests`.
*`DescriptionInheritance`.* `Binding/DescriptionInheritance.cs`, reached as `DataBinder.Inheritance`,
owns the inheritance of a data description's USAGE and SIGN clauses: the §2023:13.18.60.4 GR1 usage walk
(`UsageInheritanceWalk` and its group and elementary arms, with the §2023:13.18.29.3 GROUP-USAGE screens and the one
`.Muted` scope a copied fact takes), the §2023:13.18.52.4 GR1 sign walk (`InheritSignWalk`), the
derivations both read (`DeclaredUsageOf`, `InheritedUsageAt`, `InheritedSignAt`) and the two appliers a TYPE or SAME AS
composition also asks (`ApplyEffectiveUsage`, `ApplyEffectiveSign` through the one `WithInheritedSign`). `UsageInheritancePass`,
`InheritSignClausesPass` and the description completion ahead of the pipeline (`CompleteDescriptionAhead`, which keeps only its
memo, asked through `DescriptionDemand.IsCompletedAhead`) drive it. It takes the binder as `TypeExpansion` does, reading its `Edition`
and `State`; the §2023:13.16.3 SR8 picture-less verdict (`Sr8PicturelessVerdict`) is `UsageClauseRules`'s, which the entry asks too.
*`UserWordDeclarations`.* `Binding/UserWordDeclarations.cs`, reached as `DataBinder.Words`, is
the one declaration funnel of a user-defined word (§2023:8.3.2.2): `DeclareUserWord` and the rules it asks of a word as
declared (one type per word, at least one letter, a second unqualifiable declaration, a REPOSITORY intrinsic-function-name
used as a user-defined word), the recorder of a configuration name's use, the unit's own name, the COPY words below 2002,
and the REPOSITORY intrinsic membership (`IsRepositoryIntrinsic`, `TryIntrinsicOfThisCompilation`). Every binder, pass and
driver that declares a word calls `Words.DeclareUserWord`. The census itself (`OwnWords`, `WordCensus`) and the COPY words
the driver hands over (`CopyWords`) are init-time facts of the binder and stay there.
*The data description entry (`Binding/DataDescription/`).* Binding one data description entry is three steps, each
in a type of its own: read the clauses as they are written, screen them, build the item. `DataEntryBinder`
(`DataBinder.DataEntries`) is the sequence: `BindEntry` calls `EntryClauseReader`, which makes one `EntryClauses` (the clauses
as written, the only carrier between the steps), then the rule sets in the order in which their diagnostics are reported, then
`BuildItem` and `CompleteItem`. A new clause is a member of `EntryClauses`, an arm of the reader and a rule in the set that
owns the clause. The order of the screens is behavior: it decides the order of the diagnostics and of the generated FILLER names.
A type with a door below derives from `DataDescriptionPart`, which gives it the data binder it works for, and is made once per
data binder.

| Type (`Binding/DataDescription/`) | Door on `DataBinder` | What it owns |
|---|---|---|
| `DataEntryBinder` | `DataEntries` | the entry points of a run of entries (`BindEntries`, `BindRecordOutOfOrder`, `BindSubordinatesOfOpenGroup`), `BindEntry`'s sequence, the item it builds, SELECT WHEN |
| `EntryRunWalk` | made per run | one run of entries: level numbers to hierarchy, level 66 and 88 entries, table bounds, type declarations, record close |
| `EntryClauses`, `EntryClauseReader` | made per entry; held by `DataEntryBinder` | the clauses as written, and their one reader |
| `EntryClausePlacement` | `EntryPlacement` | which clauses an entry may hold together and where (over `ClausePlacementRules`): composition, PROPERTY, leading clauses, CONSTANT RECORD, BASED with REDEFINES |
| `EntryLevelRules` | `EntryLevels` | what the level number admits: level 77, the first subordinate's level, elementary or group |
| `UsageClauseRules`, `EntryUsage`, `UsageClausePhrases` | `UsageClauses` | the USAGE clause: its phrases, its restriction (§2023:13.18.60.3 SR18, SR19), the picture-less verdict, message-tag exclusivity |
| `LengthClauseRules` | `LengthClauses` | ANY LENGTH and DYNAMIC LENGTH |
| `PictureClauseReader` | `PictureClauses` | the PICTURE clause's locale and editing phrases |
| `ValueOperandReader`, `LiteralPosition` | `ValueOperands` | one VALUE operand out of the parse tree: raw text, constant-name, symbolic-character, the IN alphabet-name phrase |
| `ValueClauseReader` | `ValueClauses` | the VALUE clause of a data item and of a table |
| `ConditionNameEntryBinder`, `ConditionValueRules` | `ConditionNameEntries`, `ConditionValues` | the level-88 entry, and the order and width of its values |
| `RenamesEntryBinder` | `RenamesEntries` | the level-66 entry |
| `DataNameOperands`, `DataNameOccurrences` | the same names | a data-name written as a clause operand in any section: its shape and its referent; its subscripts and the occurrence they select |

Four types beside them in `Binding/` hold what is not of one entry: `DataForests` (`Forests`: the enumerations of the item forest, one
per population a rule names, such as `ConformanceForest` and `PlaceableItems`), `RedefinesClassLayout` (static: the offsets in a
REDEFINES class), `ReferenceUniqueness` (`Uniqueness`: the one ambiguity report of §2023:8.4.2.2.3) and `RepositorySpecifierBinder`
(`RepositorySpecifiers`). `DataBinder.cs` keeps the doors, the phases (`BindDeclarations`, `BindResolve`), the
registration of names in the forest slice, the inherited GLOBAL names and the scopes. The partials that remain are `DataBinder.Configuration.cs`,
`.EntryOrder.cs`, `.ImpliedPicture.cs`, `.NameUniqueness.cs`, `.Odo.cs`, `.Ptr.cs`, `.ReportItemDescription.cs`, `.SignClause.cs`,
`.SynchronizedClause.cs` and `ScreenSection/DataBinder.ScreenItemDescription.cs`.
*`OoDataBinder`.* `Binding/OoDataBinder.cs` holds a class unit's
OO half, one per binder (`DataBinder.Oo`, made from the init-only `DataBinder.OoRole` the driver sets): the method roster
(`BoundMethods`), the method-scoped roots, the root-to-method owner map (`RootOwner`), the method declaration context
(`BindingMethodScope`, `BindingMethod`, `EnterMethodDeclarations`), `BindMethodData` (a method's LINKAGE and
LOCAL-STORAGE, its header formals), `BindPropertyClauses`, `BindObjectRefDescriptor` and the class-member-name
reservation. It asks the binder for the entry binding every element kind shares (`DataEntryBinder.BindEntries`, and the binder's own `DeclareDataEntries`,
`BindRemainingConstants`, `CompleteDescriptionAhead`, `SealLinkageRules`). What is not OO is in its own type:
`OoMethodDataScope` (the per-method name scope; in `Binding/Model/`), `CompilerTemps`
(`DataBinder.Temps`: THE ONE constructor of a compiler temporary, the object-reference families that go through it, and
the clone pairs `StorageFormPass` re-syncs), `OoPendingPropertyOp` (the entry type of
`ProcedureBindState.PropertyOps`), and `ProcedureBindState.ClaimInterleavedReceiver` (the receiver claims).
The boundary: no `DataBinder.Oo*` partial or member beyond the door; one maker of
the OO binder; one constructor of a compiler temporary.
*Seam:* `IBindPass` over its declared views, `ProcedureBindState`'s three shapes, and `DataBindResult`.

**(2) `WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog`**, with its twins `WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptors`
(the front end's descriptors, of a second record `(Code, MessageTemplate)`) and `WiseOwl.Cobol.Editions.EditionCodes` (the four codes of
the edition gate). *Data plus a generator, every identity kept.* A diagnostic is one JSON file,
`src/WiseOwl.Cobol.Editions/Diagnostics/Rows/<class>/<field>.json`: the directory is the generated class the row lands in, the file name
the C# field, the identity the callers use. One file for each row, and not one file for all, is the rule of every shared registry here
(`.gitattributes`, kb/Work PB5110): two branches that add a diagnostic, or reword two, edit no common source.
*The row schema* is the union of the records, in the terms of `scripts/gen_diagnostics.py`, which owns it. The code comes from exactly one of
`code`, **`family`** (COBOL0899 and COBOL1533, which several rows share by design) and **`twinOf`** (`<class>.<field>`: a parse-layer twin
of a catalog row, or a catalog row of the edition gate), so a code is written once in the tree. `id`, `severity`, `title`, `citation`,
`suppressKey`, `annex`, `rule1985`, `no1985Rule`, `title1985`, `title2002` and `title2014` are `DiagnosticDescriptor`'s parameters; a front-end
row has a `template` instead. `doc` is the field's summary and `comment` a maintainer's note. `Rows/tables.json` holds what rows share: the
`families`, the `suppressKeys`, the `no1985Reasons` (a row names one with `no1985Reason`), the `quotations` that several titles print, and the
**`retired`** codes with the reason each is gone, which no row may take again.
*The generator*, `scripts/gen_diagnostics.py`, writes `DiagnosticCatalog.g.cs` (the shared constants and `All`), one partial for each part of the
standard (`DiagnosticCatalog.<Band>.g.cs`; the band is read from the first clause the diagnostic cites, so no row states it), `EditionCodes.g.cs`
and `DiagnosticDescriptors.g.cs`, and renders `docs/DIAGNOSTICS.md`. `All` is a generated list, by code and then by id, made at its first use,
and no reader reflects over the class. `--check`, an audit of `doc_audits.py`, holds the schema (one owner for a code, a `twinOf` that
names a row, a shared name that is in its table) and the C# to the rows, byte for byte; `DiagnosticRegistryDriftTests` asks the compiled
descriptors. The two descriptor records stay two types: they serve two reporting channels with different contracts (a positional message
template in the front end's bag; a title, a citation and the suppression behaviour in the edition catalog), and the duplicated RULE, code
allocation, is unified by the one store. `DESIGN-edition-rules.md` section 6.2 designs what a row becomes when its rules are data too.
*The message is part of the row.* A row states each message of its diagnostic once, as an ARM of its `arms` column:
`{ name, template, citations }`. `template` is the message with a hole for each name or value the site supplies (`{0}`) and for each
citation (`{cite0}`, or `{rule0}` with its standard named); a citation is the four slots `EditionInfo.Cite` takes, every one written, so an
arm renders the clause of the edition in force. A null `y1985` is the rule the lineage derives from the 2023 one, as `CiteByChain` reads it.
A slot is text as the template is: it may hold a hole for a value of the site (`§2023:14.9.37.3 SR{1}`) or the words of an edition whose
sentence differs, and it is empty where that edition's message has nothing there.
The generator writes an arm as `DiagnosticArms.<row>.<name>`, a `DiagnosticArm` that holds its descriptor; the descriptor does not list
its arms, because a record that did would compare and print them with itself, and no reader at run time asks for them. The emit seam is
`EditionContext.Error` and `EditionContext.Warning` over an arm and the site's values (and the `Report` factories of the bound error nodes
over the same pair): the arm renders the message, and a site supplies names and values only. A count of values other than the template's
throws. No overload takes a descriptor or a code with a composed string, so a sentence and its citation are written in a row or in no message.
A rule that answers what is wrong and leaves the report to its caller returns a `DiagnosticMessage`, an arm with its values
(`DiagnosticArm.With`); a screen that several diagnostics share states its sentence in the row of one of them and reports it as the one its
caller names (`For`). An arm whose template is one hole reports the sentence of a reader that the compiler shares with the run-time library or the
preprocessor. WOCA0006 examines the values of an arm as it does an interpolated message: none is an enum member's name.
`gen_diagnostics.py` judges the shape of an arm (each hole a value or a citation, each edition's rule in the slot that edition
prints), and `rule_chains.py` and `edition_cite_sites.py` judge its slots with the calls that cite by edition.
*The citation is derived.* `DiagnosticDescriptor.IsoSection` is the union, by clause, of the rules the row's arms cite at COBOL-2023, and a
row's `citation` column holds only what no arm states: the rule of a value a site supplies, an annex item, or the citation of a row without
arms. The generator refuses a written part that an arm states. `title` stays written for every row: it is what `docs/DIAGNOSTICS.md` prints, it quotes
and explains the rule where the message names the program's words, and a template with its holes would say less. A decline's
title is its message (`EditionContext.Declined`), so its row has no arm.

**(3) The intrinsic functions of the runtime** (`Intrinsics/`); their members are emitted text.
*Responsibilities.* A numeric function has one body per carrier (`…Scaled`, `…Real`, `…Dec`, `…Exact` and `…Wide`), and a type per
carrier would invite a rule corrected in one arm only. The families are those of §15 ("Each intrinsic
function definition specifies: the name…, the type…, the arguments…, the returned value", §2023:15.1).
*The types:* one `public static class` per family in the namespace of the runtime, each holding every carrier's body of a function
side by side: `NumericFunctions` (ABS, SIGN, INTEGER, INTEGER-PART, FRACTION-PART, MOD, REM, FACTORIAL, SQRT, LOG, LOG10, EXP, EXP10, E, PI,
RANDOM), `StatisticalFunctions` (SUM, RANGE, MEAN, MIDRANGE, MEDIAN, VARIANCE, STANDARD-DEVIATION), `FinancialFunctions` (ANNUITY,
PRESENT-VALUE), `TrigonometricFunctions` over the internal `QuarterTurnReduction` (the exact reduction by π/2), `SelectionFunctions`
(MAX, MIN, ORD-MAX, ORD-MIN over one `ExtremeIndex`), `NumvalFunctions` (NUMVAL, NUMVAL-C, NUMVAL-F and their TEST- validators) over the
internal `NumvalCLocaleScan`, `TextFunctions` (characters and strings), `ConversionFunctions` (BASECONVERT, CONVERT, DISPLAY-OF,
NATIONAL-OF and the boolean conversions) and `DateTimeFunctions` over the internal `DateTimeFormat` (a format literal parsed once),
`DateTimeFormatter`, `DateTimeParser` and `NumericTimeForm` (§2023:15.5.5). What every family shares is two types: `NumericArguments` (the
landings of an integer argument and the argument-domain screens, asked before a body is chosen) and `NumericResults` (what becomes of a computed
value: the function without a value, the range of the intermediate, the size escape).
*Seam:* one static entry per function and carrier on its family type. The emitter chooses the carrier from the types of the arguments, so an entry
keeps its carrier's name; the lowering names a body by its type and its method (`RuntimeBody`, `Emit/IntrinsicBodies.cs`) and every other
entry through a `RuntimeMembers` handle (9). Constant folding may call the types of `ConstantEvaluator.Scope`, which holds every family.
*Beside them:* `FunctionValueField` and `IntrinsicArguments` (the `table(ALL)` argument-list ABI, `AllArgs`, `ArgConcat`, `With`,
and the one §2023:15.3 empty-list raise `RequireOccurrences`/`RequireArguments` share) are in `Intrinsics/`; `Values/` names no type of `Intrinsics/`.
*Not an intrinsic:* the arithmetic operator `**` is no §15 function. Its binary64 arm and the one §2023:8.8.1.2 rule-6 screen
every carrier's power asks are `CobolPower` in the value library (`Values/Numeric/`, beside `CobolDec.Pow` and
`CobolExact.Pow`), emitted as `CobolPower.Binary64` or `Binary64Checked` (`NumNodes`).

**(4) `WiseOwl.Cobol.Compiler.Binding.ReferenceResolver`** (its partial and nested types). *Responsibilities, from the members.* Qualification ("Qualification is the specification of superordinate names from the
hierarchy to which a user-defined name belongs", §2023:8.4.2.2.1); subscripts ("Subscripts are used when reference is made to an
individual element within a table of like elements", §2023:8.4.2.3.1) including ALL and index-name subscripts; reference
modification ("Reference modification defines a unique data item by specifying an identifier, a leftmost position, and a
length", §2023:8.4.3.3.1); the item-to-`Place` construction (the ONE builder); the report
counters; object properties; and the closed answer `RefResolution`.
*The types* (each `internal sealed class X(ReferenceResolver refs, DataBinder data)`, composed lazily by the
funnel):
`NameResolution` (`Binding/NameResolution.cs`: §2023:8.4.2.2 over `SymbolTable`, candidates in, uniqueness decided, the COBOL1639
report, the index-name lookup, the §2023:13.7.3 SR4 LINKAGE screens), `SubscriptBinder` (`Binding/SubscriptBinder.cs`: §2023:8.4.2.3, the
subscript list read into typed `Position`s with its SR2/SR3/SR4/SR5/SR6 screens, the subscript-shape screen and the SEARCH
enclosing-occurrence capture), `PositionBinder` (`Binding/PositionBinder.cs`: the ordinal-position binder a
subscript and a reference modifier's bounds both bind through, their landing place: the direct walk, the D18
materialization, the §2023:8.8.1.1 operand screens and the direct-read admission, decided from the item's description and
never from a backend carrier; the carrier sets that read must find are `PlaceTree.PositionReadCarriers`
and `PositionDigitsCarriers`, the overloads the runtime declares, kb/Work PB6849), `WrittenListReader` (`Binding/WrittenListReader.cs`: the static reader of a
written list, the leaf-token walk, the subscript segmenter and the declaration-informed '(' cut, called by name by the
subscript and reference-modification binders, the intrinsic argument lists, CONSTANT entries, the report writer and the
SEARCH ALL rules), `RefModBinder`
(`Binding/RefModBinder.cs`: §2023:8.4.3.3), `ObjectPropertyResolver` (`Binding/ObjectPropertyResolver.cs`: §2023:8.4.3.1.2 Format 7 and the
object views), `CounterResolver` (`Binding/CounterResolver.cs`) and `PlaceBuilder` (`Binding/Model/PlaceBuilder.cs`, in
`compiler.model` over `IPlaceFacts`, with `PlaceTable`, `OccurrenceCounts` and `DeferredShape`), whose places `PlaceTablePass`
builds at bind time so the backend reads finished `Place`s. `CounterResolver` owns the REPORT SECTION SUM counter
(§2023:13.18.54.4 GR5) and has no arm for LINAGE-COUNTER, PAGE-COUNTER and LINE-COUNTER: the identification step
stops at `SpecialRegister` and the statement binder routes them to `BoundLinageCounterRef` / `BoundReportCounterRef`.
`ReferenceResolver` stays the funnel (`Identify`, the three `RefResolution` entries, the CAPACITY, EXCEPTION-OBJECT and DEBUG-ITEM
register views). *What a resolution sees and may do is fixed at construction*: the statement site is ONE immutable interface, `IStatementSite` (`Binding/IStatementSite.cs`, implemented by `StatementSite`:
the D18 materializer, the §2023:14.6.4 ODO pin, the EC-BOUND-REF-MOD checking query, the property object, the object view),
passed to the funnel's constructor by the composition root that owns both (`StatementBindContext.Ctx`), absent for a data-division
resolver, so the two are two constructions and no part holds a settable delegate; a PROBE is a second construction of the
funnel over the same site (`ReferenceResolver.Prober`), so `Probing` is a constant every part reads and nothing saves, sets or
restores it (a commit asked while probing goes back to the committer); the REPORT SITE (`ReportSite`: the enclosing report and the
VARYING counters in scope) and the reading of a SEARCH WHEN phrase's enclosing occurrence (`EnclosingOccurrenceReading`) are arguments
of the resolver constructed for that clause or phrase (`ReferenceResolver.At`, `.Naming`), which shares the ledger, and the clause's binder
puts it in force for one scope through `BinderContext.Resolving`, the one place that says which resolver the binders ask; what a
resolution finds out on its way, that an operand of a position is deferred, is a value `PositionBinder.BindPosition` returns
to the subscript and reference-modifier readers and they to `SegmentFailure`; and one report per written reference is ONE ledger,
`ReferenceReports` (`Binding/ReferenceReports.cs`, keyed by the written node's identity and a `ReferenceReportRule`), asked
through `ReferenceResolver.ReportOnce`, which a probe is never granted. *Not built, by
decision:* returning a resolution's effects as data for one commit step to apply. The effects a commit causes are
not the resolver's to hand back: the D18 materializer binds a whole expression through the statement binder (its diagnostics,
its pre-ops, its compiler temps, whose names are numbered in allocation order), so a probe that ran it and discarded the
effects would renumber every later temporary and reorder the in-order diagnostic stream; the probe
keeps its effect-free readings (the materializer's occurrence 1, `PropertyObjectBinder.OoBindPropertyObject`'s descriptions) instead.
*Seams:* `RefResolution` and
`PlaceBuilder` / `PlaceTable`. The Format-2 table SORT of shared storage still asks `PlaceTable.Window` and
`.CurrentOccurrenceCount` at its comparator's run-time element numbers (three `TableSortEmitter` sites): bound-tree data when SortBinder
builds those windows over `StatementLocal` positions.
*The written reference is the funnel's input.* `ReferenceResolver.ReadWritten` is the one decomposition of a
written reference, and the funnel reads the suffix chain only through it: `WrittenReference` (`Binding/WrittenReference.cs`), an
immutable value every funnel member takes, carries the head word, then each part in written order (a qualifier's word, a
subscript list, a reference modifier, the property object), and the node the programmer wrote it at. A parsed `dataReference`
converts to it, so a caller passes the node. A reference the resolved symbols split is a SLICE of that value and never a new
parse node: `WithoutTrailingWord` (a THROUGH range's alphabet-name), `SubjectOfView` (the subject of an object view),
`ObjectOfProperty` (identifier-3 of a property reference); a function result's reference modifier is the property's, so the object
is bound without it (`IntrinsicBinder.BindIntrinsic`, `resultModified`). A slice's node, the key of `ReferenceReports`, is the node
the programmer wrote it at: the data reference for a slice that keeps the head word, the qualifier's word for identifier-3, because
the property reference and its object each have reports of their own (`SET P IN LK TO O` breaks a rule at each). `Whole` is null for
a slice: a fact recorded about a parse node (`ResolvedOperands`, `ActivationSites`) is the whole reference's. No binder constructs a
generated context for a data reference (semgrep rule `wiseowl-cobol-no-constructed-reference-context`).

**(5) `WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs.IntrinsicBinder`**, with `IntrinsicArgumentRules` and `IntrinsicCatalog`
(a table written as code).
*Responsibilities.* FUNCTION-reference binding per §15 family: argument binding and the argument screens, result
typing (`IntrinsicResultType`), the catalog lookup, the keyword-omitted routing below 2002 (§2023:8.4.3.2.3 SR2, the
sanctioned behavioural read of `DESIGN-version-conformance-pipeline.md` §1.1 item 3), and the per-function windows
(TRIM's argument 2, the FORMATTED-* family, the NUMVAL family, RANDOM, LENGTH and BYTE-LENGTH, the EC-ARGUMENT
functions).
*The types.* A family is not what decides how a function binds; its general format is, so the split is by format
(`DESIGN-intrinsic-functions.md` §5.5), not one binder per family of (3):
- `IntrinsicBinder`: what a function-identifier is (the keyword and keyword-omitted forms and the routing read, whether a
  parenthesis is an argument list, reference modification of the value, user functions and function-pointers, the edition window);
- `IntrinsicArgumentBinder`: a written argument to an operand, `table(ALL)`, and the function's keywords among the arguments;
- `IntrinsicCallBinder`: the call of a catalogued function, by its format's binder or, for a list of operands, from its row;
- `IntrinsicCallTail`: what every call ends in, once (row arity, the §2023:15.3 class screen, the §15.x.1 type, the node);
- one binder per format that is no list of operands: `TrimBinder`, `FindStringBinder`, `SubstituteBinder`, `ConvertBinder`,
  `NumvalCBinder`, `StandardCompareBinder`, `LocaleFunctionBinder`, `ExceptionFileBinder`, `ModuleNameBinder`, and the
  compile-time values, `LengthBinder` and `AlgebraicLimitBinder`;
- the rules of a function's own over bound operands: `DateTimeFormatScreen`, `RepertoireArgumentScreen`; and `OperandWidth`, which
  the statement binders and the migration flags ask as well.

The catalog is one hand-written C# row per function (`IntrinsicCatalog.Build`, a switch the build checks for a missing
function) carrying arity and domain, the edition windows and the argument column `IntrinsicArgumentRules` screens
(`IntrinsicSig.Arguments`), so a new function with a list of operands is a row. It is not a JSON source with a generated
file: the row's parts are typed references the build checks (`Constructs.…`, closed records), and no reader of it is outside C#
(`DESIGN-intrinsic-functions.md` §5.8). The row carries no runtime member name: the function's name is the key the carrier rules and
the lowering's arms read, and the lowering names each body it emits through a `nameof`-anchored constant
(`IntrinsicBody`, `DateBody`, `LocaleBody`, `EcBody`), bound to its `RuntimeRefs` member by `IntrinsicNodes` (9). *Seams:*
`IntrinsicSig` (the catalog row) and `IntrinsicCallTail.PhraseCall(IntrinsicSig, operands) → BoundIntrinsicCall`, to which a format
binder adds its phrase facts; the tail has one copy.

**(6) `WiseOwl.Cobol.Compiler.Validation.VersionConformancePass`** (the bound arm) and `Validation/EditionGates/` (the parse arm).
*Responsibilities.* The ONE edition gate (D7, `DESIGN-version-conformance-pipeline.md`): the bound arm over the bound statements and
data (the constructs only a resolved fact identifies), the parse arm (each construct the grammar identifies, asked through
`ConstructRegistry.Check` with its `constructs/` id), and the word checks (§2023:8.9's reserved words; "A COBOL word is a
character-string of not more than 63 characters", §2023:8.3.2.1, through `CobolWordRule`).
*Types.* The parse arm is ONE tree walk per text, `ConformanceWalk`, which hands each context to the gate of the grammar fragment that
defines its rule: one `…ConstructGate` type per fragment of §8.4 that defines a gated construct (`IdentificationConstructGate`,
`EnvironmentConstructGate`, `DataConstructGate`, `ProcedureConstructGate`, `ControlFlowConstructGate`, `IoConstructGate`,
`ExpressionConstructGate`, `OoConstructGate`, `ReportWriterConstructGate`, `ScreenConstructGate`, `CommunicationConstructGate`,
`ValidationConstructGate`), and `CobolWordGate` for `CobolWords.g4`'s contexts. The bound arm is `VersionConformancePass`, whose `Run`
starts both arms. *Why one walk and not one per gate:* the diagnostic stream is reported IN ORDER and nothing sorts it
(`DiagnosticBag.Diagnostics` returns the insertion list), so gates that each walked the unit would report a program's diagnostics
grouped by gate instead of in tree order.
*Seam:* the `closed` class `ConstructGate`. A gate registers a check per context type in the walk's `ConstructGateMap`
(`map.On<CobolParserCore.XContext>(CheckX)`); the walk overrides `VisitChildren` alone, the method every generated `VisitX` calls, asks
the map, and visits the children. A check that decides the walk itself returns **`Descent`** (visit the children, or not):
`CheckDeclarativeSection` visits ONLY the USE statement of a USE FOR DEBUGGING section compiled without WITH DEBUGGING MODE, which keeps
the reserved-word check off the DEBUG-* register references inside it (DB103M is the corpus witness); a VALIDATE clause and, below 2002,
the SCREEN SECTION are refused whole. A context with no check is walked: most grammar rules have no edition edge, so the map lists the
checks and no rule that lacks one.
*State.* `ConformanceWalk` owns what every gate shares: the edition, the sink with its cursor at the node, and the once-per-statement rule of
a repeated format phrase (`Check`, `PhraseOwnerOf`). A gate owns what only its own checks carry from node to node (`CobolWordGate` the
words already reported, `DataConstructGate` the record being read), and is created with its walk, so nothing is carried from one text to
another. Whether a unit is in WITH DEBUGGING MODE is no walk state: `ProcedureConstructGate` asks `DebuggingModeUnits`, the parse's own
record, of the unit that contains the section. `ConstructRegistry.Check` (the one funnel) sits underneath.
**Which gate owns a context:** the gate of the fragment that DEFINES its rule; `GrammarRuleUniquenessDriftTests` holds both halves, that no
rule name is defined in two grammar files (ANTLR keeps the first and drops the other in silence) and that no gate checks another
fragment's rule. The core skeleton (`CobolParserCore.g4`) defines no gated construct and has no gate. Why this partition: a construct's
grammar rule (§8.4), its gate and its `constructs/` row share one name, so a §2023:14.9 GAP fix lands in the procedure gate's file only.
A screen two fragments' clauses share is a type of its own (`SegmentNumberScreen`: SEGMENT-LIMIT and the section headers).
The procedure-region rules — the SORT/MERGE/COMMIT/ROLLBACK
placement in a SORT or MERGE procedure, the COBOL-85 RELEASE/RETURN range with its CALL reach, and the COBOL-85 USE BEFORE REPORTING
PERFORM range — are their own type, `Validation/ProcedureRangeRules`, built once per group in `Run` and called by `WalkProgram` at one
point of the walk, which fixes the diagnostic order; the MERGE removal reports through
`ConstructRegistry.VerdictAt`. A program's sort-merge procedures are ONE enumeration (`Binding/Procedure/SortMergeProcedureRanges`,
read per statement, a refused SORT or MERGE's resolved procedures included) built once per program, which `ProcedureReach` reads for
its SORT/MERGE half too.

**(7) `WiseOwl.Cobol.Runtime.Exceptions.ExceptionEngine`** and its parts, one file per type.
*Responsibilities.* The engine keeps the checking state, the raise, the nonfatal outcome, the statement context and the deferral of
MOVE CORRESPONDING. Its parts: `LastExceptionStatus` (name, statement, location, file and I-O status, the exception object),
`ExceptionPropagation` (the condition or object an activation hands to its activator), `DeclarativeActivations` (the declaratives now
executing), `PerformFrameStack` (the exception-checking PERFORM statements now active) and `ArgumentExceptions` with `ArgumentSubstitute`
(§2023:15.3 rule 14 and the value returned). There is no type for the merge of an I-O status: one member, `SetIo`, is all of it.
*Seam:* the engine creates its parts, and an event that concerns several is one member of the engine. Everything is reached through
`RunUnit.Current.Exceptions`; there is no static type over it (`DESIGN-runtime-library.md` §2.1).
*Activation context.* The facts that belong to ONE activation are no engine state:
`ActivationContext` (`Runtime/Exceptions/ActivationContext.cs`: the nonfatal selector, the COBOL-85 edition answer, the
activator's EC-EXTERNAL mask and its EC-FLOW-APPLY-COMMIT checking) rides on the activation's `ModuleStack` frame, which the
engine reads through `IActivationIdentity.Running`. `ProgramTable.RunMain` and `CallProgram` push it with the frame, a method's
frame inherits it and its prologue installs its own selector (`ModuleStack.InstallSelector`), and the frame's pop restores
the activator's, so no boundary saves or restores a fact by hand. The one frameless writer is
`ExternalTable.DescribeAtMethodActivation` (§2023:14.9.23.4 GR7d precedes GR7e: the check runs before the method's frame
exists), and no other code writes the context.
*The values layer's raise.* A value kernel that raises asks `RunUnit.Current.Exceptions`, the route every other part of the runtime and
the generated code take. It is not passed the engine, and there is no raising interface in the values layer: operators, conversions
and indexers cannot take the argument, compile-time folding decides by the ambient read (`RunUnit.TryRunAmbientFree`), and the read is
cheap against the work it stands before (`DESIGN-runtime-library.md` §2.1 has the measurement). `RunUnit` is thus the one upward
reference a value kernel has. `LocaleCollation` reads the current locale by the same route.

**(8) The bound tree's files, `Binding/Bound/`.** Each of the nine `[BoundNode]` roots has one file: seven have a file named for the root (`BoundExpr.cs`,
`BoundOperand.cs`, `BoundBoolExpr.cs`, `BoundCondition.cs`, `BoundStatement.cs`, `BoundPerformControl.cs`, `BoundSetTarget.cs`), with the leaves of the six
small ones, and `InitializeAction` and `ValidateStep`, the parts of one statement each, are in `BoundInitialize.cs` and `BoundValidate.cs`.
`BoundFailure.cs` holds the error node's contract. The leaves of `BoundStatement` are in a file per verb family: `BoundArithmetic.cs`, `BoundMove.cs`,
`BoundControlFlow.cs`, `BoundFileIo.cs`, `BoundPointer.cs`, `BoundSet.cs`, `BoundSearch.cs`, `BoundReportWriter.cs`, `BoundDisplay.cs`, `BoundExceptions.cs` (the
exception-condition statements), `BoundOperandEvaluation.cs` (activation sites and receiver brackets), and `BoundCall.cs`, `BoundSort.cs` and their like. The program shell is
`BoundProgram.cs`, the debugging targets `BoundDebug.cs`. A new leaf goes to its family's file.
Also in `Bound/` and not nodes, and staying there: the bound-tree computations `BoundStores`, `BoundReferences`, `MoveClassifier` and `MoveOverlap`, which read
the tree and the model alone and which nodes, `DebugTriggerPlanner` and the emitters ask (§8.1). A rule table that names no node is the model's:
`ImplicitMovePhrase`, `IntoPhraseRules` and `EcFeatures` are in `Binding/Model/`.

**(9) The runtime catalogue: `RuntimeRefs` and `RuntimeMembers`.** No lowering spells a runtime member as text. `RuntimeMembersGenerator`
(`Compiler.SourceGen`) reads every `[GeneratedCodeCallable]` member of the runtime assembly from its compiled symbols, and
the base-library members `Lowering/Tree/base-library.members.txt` names, and writes one list twice: `RuntimeRefs` into the
Lowering (the `MethodRef`, `CtorRef`, `FieldRef`, `PropertyRef` and type a node names) and `RuntimeMembers` into
`Backend.Cil` (the canonical signatures the IL emitter imports references by). A runtime member that is renamed or
re-shaped stops the build of the code that names it (DESIGN-emit-tree.md section 4, "The runtime catalogue";
DESIGN-backend-abstraction.md section 2.3). A call whose arguments are compile-time constants is folded to its value by
`ConstantFold.Fold` over the call node. *Seam:* the generated catalogue. **One `RuntimeAbi`:** `RuntimeAbi` is the
runtime's version and call-ABI type (`RuntimeAbi.Skew`, read by the runtime's `ProgramCatalog`;
DESIGN-external-repository.md), and the compiler-side catalogue is `RuntimeMembers`, so no emitted program sees two
types of one name. A runtime extract that renames emitted entries moves the generated references with it.

**(10) `WiseOwl.Cobol.Compiler.Binding.NameTables.SymbolTable`** and the name tables beside it (`DESIGN-listing.md` section 6.7.1; kb/Work PB6476).
*Responsibilities.* `SymbolTable` is the composition of the name tables of one source element, the recording funnel
(`SymbolTable.Identify` and the typed data-name, condition-name, index-name, file and report questions beside it, which record the
occurrence and make the `IdentifiedName`), the candidate sets that join several classes, and the sweeps that run over several
tables. It is one file, not `partial`, with no nested type, no name-keyed field and no static member. Every other concern of a
name is a type of the namespace, below.

*The ownership unit is the namespace, and its name is `NameTables`.* Were "inside the one store" of ownership rules (1), (2)
and (5) (`DESIGN-listing.md` section 6.7.1) lexically inside the type, a table, a `CobolName` or a name comparison could only be
a member or a nested type of `SymbolTable`: the rule that keeps names in one place would also make the type grow. The unit is the
namespace `WiseOwl.Cobol.Compiler.Binding.NameTables`, folder `Binding/NameTables/` (§8.2 rule 1): a type of that namespace may
hold a name table, make a `CobolName` and compare names, and nothing outside it may. A type cannot be the unit, because every
sibling table would then need a second rule to admit it; a folder path cannot, because §8.2 rule 1 already makes the folder and
the namespace one fact. The folder is not named `SymbolTable`: a namespace `Binding.SymbolTable` beside the type `Binding.SymbolTable`
would make every `SymbolTable` in `Binding` bind to the namespace (CS0118). The type keeps its name, which every
caller and design document uses for the element's table; the folder takes the name of what it holds. `Symbols` is not
used: `WiseOwl.Cobol.Compiler.Symbols` is the snapshot's layer (`compiler.symbols`), and a second `Symbols` segment under
`Binding` would hide it from every partially qualified name there. The namespace joins `compiler.binding` (§8.1 row 9; the table
reads the binder and the binder reads the table, which one layer permits).
C# has no namespace-private access, so the ownership rules state by symbol what `private` states inside a type. Rule (1)
admits no name-keyed table outside the namespace and rule (5) no name comparison there. Rule (2) has two halves:
- *The key half.* Outside the namespace, no `CobolName` is constructed and no call takes a `string` and gives a `CobolName`
  (`NameKeys.Key`, below).
- *The lookup half is a CALL-SITE rule.* A rule on DECLARATIONS alone (no member that is not effectively private takes a
  `CobolName` and gives a binder type) cannot hold for `internal` top-level tables, whose lookups do exactly that. Exempting the
  declarations of the namespace and stopping there would be unsafe: code outside it can already hold a `CobolName`
  (`NameKeys.WordOf` answers one to `VersionConformancePass`), so it could call a table's `internal` lookup directly, skip the
  recording funnel, and the cross-reference listing would silently lose that reference. So the half governs CALLS: outside the
  namespace, no code invokes, indexes or converts to a method group a member that takes a `CobolName` and gives a binder type
  (returned or `out`), wherever the member is declared; a DECLARATION of such a member belongs inside the namespace or is
  effectively private, and a private one outside is never used. The recording funnel is then the only door, whatever
  accessibility C# lets the tables have.

*The types,* every one a top-level type of `Binding.NameTables` (§8.2 rules 2 to 5; the `…Names`
suffix is the house form, and each name is the name class the standard gives):
- *The keys.* `NameKeys` (static: `Key`, `WordOf`, the two `PositionOf`), the one maker of a `CobolName` from text.
- *The group tier*, one object per compilation group. `ObjectClassNames` (the object-class-names and interface-names; the SPECIAL-NAMES class-names are a different class, `NameClass.ClassName`,
  and the two do not share a word), `RepositoryScope` (the REPOSITORY scope of one source element, read from the parse tree), `ProcedureUnitNames` (the program and
  function units by word), `ExpansionNames` with
  `FormalSubstitution`, `EntryStore` with `NameEntry` and `NameDeclaration<T>` (the entries and the occurrence ledger, one store),
  `UserWordCensus` (per source element: "Within a source element, a given
  user-defined word may be used as only one type of user-defined word", §2023:8.3.2.2), and `DeclarationRefusals` (the declaration funnel's
  report-once sets). `NameEntry.Symbol` is an `object` *by decision*: it is the identity key of a heterogeneous store, no reference
  reads it as a symbol, and typing it would need a base type over every declaration class of the model, which no reader would switch over.
- *The comparisons.* `CorrespondingMembers<T>`, `NamesakeCounts`, `LinkageNames` (static), `EndMarkerNames`
  (static) and `PreBindConstants` (static: the constant reader that walks the parse tree before any table exists). A static
  comparison whose subject has a table is on that table's type.
- *No type of the namespace reports.* No member calls a diagnostic sink or hands an `EditionContext` to a callee: the store answers
  a closed fact and a reporter outside the namespace words it. `RepositoryPrototypeBinder` (`Binding/`, beside `RepositoryResolver`)
  resolves the program and function specifiers `PrototypeNames` declares, in declaration order, and writes each resolved prototype
  back; it has two entries, `ResolvePrograms` and `ResolveFunctions`, because every caller interleaves the two with other work.
  `RepositorySpecifierBinder` reports the §2023:12.3.8.3 SR1 difference ("all the specifications for that name
  shall be identical") that `PrototypeNames.RepeatOfRepositorySpecification` answers. `OoNameResolution` (`Oo/`) words what
  `ObjectClassNames.WhyUnresolved` answers, `ReportItemReferences.SumCounterOperand85` hands the counters
  `ReportNames.SumCounterOperand85` answers to the one §2023:8.4.2.2.3 SR1 verdict, and `ConstantEntryBinder` reports the constant
  that `ReenteredConstant` answers. *One thing is not a report:* a recording point records the USE of a word in the
  §2023:8.3.2.2 census of the element it is written in (`SourceElementScopes.RecordReferenceUse`,
  `UserWordDeclarations.RecordConfigurationNameUse`), and the census's owner, outside the namespace, reports a conflict.
- *The element's handle on the group's entries.* `ElementEntries`: enter a declaration, the entry of a symbol, join a later answer,
  record an occurrence. Every class table is constructed over it, so no table holds the `SymbolTable` to reach the entries.
- *The class tables.* `ConfigurationNames` (nine classes, each a `ConfigurationClassNames<T>`),
  `CommunicationNames`, `PropertyNames`, `DebugRegisterNames`, `ProcedureNames` (over `ProcedureDefinitions<T>`; `ProcedureSite`,
  `ParagraphDefinition` and `ProcedureCandidates` beside it; `WrittenProcedureNames` has the headers' words before the procedure
  division binds), `PrototypeNames` (program
  and function specifiers, prototypes and containing definitions), `FileNames` (with the record-key names), `ReportNames` (with
  `VaryingCounterNames`, `ReportSite` and `ReportCandidates<T>`), `ConstantNames` (over `ConstantTier`), `TypeNames` (with the lapsed
  members, `TypeMembers`), `IndexNames` (over `IndexNameTable`), `CapacityRegisterNames`, `ConditionNames`,
  `DataNames` (data-names, screen-names and the data entries) and `QualifierChains` (the one §2023:8.4.2.2.3 SR4 qualification walk the data-name,
  condition-name and index-name candidates share). A table takes the binder's facts it reads as the value slices of (1)
  (`ForestSlice`, the report, file and inherited slices) and the `Scope` as an argument; none takes the `DataBinder`.
- *An element's words before its entries bind.* `DeclaredWords` holds the words one element (a program, a method) declares, read off
  its divisions before anything binds, so a clause that reads a name while the tables fill does not meet a container's GLOBAL name
  that a later entry hides (§2023:8.4.6.2.1 GR3a).
- *The method tier.* The GR5 hide is a question ACROSS classes: a method's declaration of a word in any class hides the object's
  name of it in every class ("the use of that word in this method refers to the declaration in this method", §2023:11.7.4 GR5), so no
  one class table can answer it. Its owner is `MethodTier`, one method's own tables of EVERY class, the constant tier included, with the one
  `Declares(CobolName)`; `MethodTiers` holds an element's tiers by method scope and answers `Declares(method, word)`, which is
  what `OoDataBinder.ActiveMethodDeclares` asks. `TieredNames<T>` is the one lookup over them: a class's table in the
  method's `MethodTier` first, then `MethodTiers.Declares` (the hide), then the element's table. The class-specific parts stay with
  their class (the lapsed type members, the index-name's data-name-wins rule).
- *The name set.* `NameSet`: the one enumeration, one ordered array of rows, a `NameSetClass` flag and the arm
  that answers for it in both views (as declared, and as a reference in a scope can name it). `NearestInNameSet` walks the rows in
  order with the one tie rule (strictly nearer wins), so the arm order is written once. `Declarations` selects from it and
  answers only `DeclarationFact`.
- *What stays on the element's table* because it joins classes no one table holds: `DataNameCandidates` (which counts the report
  entries of the tier and, at COBOL-85, the rival condition-names), `NearestDeclaringData`, `NearestDeclaringConditions`,
  `ConditionNamesRivalingData`, `DataItemsRivalingCondition`, `InheritConfigurationNames`, `DuplicatesCapacityRegister` and
  `ReportSectionOnlyNames`. No member that takes a `string` gives a binder symbol.

*Typed identification is a token, not a union.* The class a position asks for fixes the answer's
type, so the request carries it: `NameClassOf<T>`, one `static readonly` token per identifiable class in `NameClasses`
(`NameClasses.Constant` is a `NameClassOf<ConstantDef>`, `NameClasses.File` a `NameClassOf<FileModel>`), and
`SymbolTable.Identify<T>(written, NameClassOf<T>, report, …)` answers `IdentifiedName<T>?`, whose `Symbol` is a `T`. A token holds
its `NameClass`, how its name is read (one word, or a reference rule's context) and its typed resolver, so an arm of the
wrong type does not compile, and a caller that asks one class has no other type to test. The enum is what
the snapshot and the listing read (`compiler.symbols` names no binder type), and the token is the binder's.
A union is the alternative the typed-identification design names. It is not taken, for three reasons. C# 15 unions are not adopted here: the owner
approved `closed` and left unions "a later candidate only" (kb/Work PB6168, §8.5), so a union is an owner decision this design
does not need. A union of every symbol kind would still be ONE answer type for every class, so the caller would still switch and
the mismatch the typed-identification design describes would still compile. And a union boxes its case, on a path the listing budget keeps
unboxed (`SymbolTable.IdentifyIndexName`). The one class whose answer IS a sum, the procedure-name (a paragraph, a section, or the
candidates of an ambiguous reference), is a `closed` record of three cases, `ProcedureIdentification` (§8.5), which its one
reader switches over with no default arm.

*Seams:* `NameClassOf<T>` and `IdentifiedName<T>` (what a reference asks and is answered); `ElementEntries` (what a table enters
and records through); `TieredNames<T>` over `MethodTiers` (the method tier and its one hide); `NameSet`'s row (what a class contributes to the cross-class ranking);
`RepositoryPrototypeBinder` over `PrototypeNames`' declare-and-answer members, and the closed facts the other reporters word. A
new name class is then one table type, one token
and one row.

**(11) `WiseOwl.Cobol.Frontend.Parsing.CobolErrorStrategy`**.
*Responsibilities.* What ANTLR's `DefaultErrorStrategy` leaves to a grammar: the report entry points, `Recover`, `Sync`, `ConsumeUntil` and
the single-token repairs, with the grammar facts in `ParserGrammarFacts`.
*The types:* `CobolErrorStrategy` keeps the overrides, the one report path (`Report`) and the per-fault verdict
the recovery reads (`ReportedFault`, one record); `RecoveryLedger` (the statements the recovery left, what is due to each);
`UnitTailDiscard` (the discard of a unit's tail); `ResimulationWalk` (the speculative ATN re-simulation, with `Admitted`,
`ResidueProbe`); `OffendingPosition` (the lazily computed facts about the fault); `ParseErrorDiagnoses` (the
`DiagnosticHint` record ranked by `HintRank`, the ordered `Arms` table whose runner applies the structural-hint rule once,
the sentence builders; the report is `ParseErrorReport`'s, (21)); `StatementNames` and `ParseTreeTail` (the statement naming and tree-tail walks the
others share); `ParseError` and `IParseErrorSink` (the typed report, `CobolParserCoreBase.NotifyParseError`), and
`SyntaxErrorCauseNotes` (the listener's three cause readers, one location mapping, one once-per-cause set).
*Seams:* `ParseErrorDiagnoses.GuessCobolIntent(Parser, OffendingPosition)` and `ParseErrorReport.BuildMessage`; `RecoveryLedger`'s
`NoteLeft`/`TakesTheTerminatorAhead`/`EndsAStatementTheRecoveryLeft`; `ResimulationWalk.To`/`After`/`AdmittedAt`;
`IParseErrorSink.ParseError`. The strategy nests no concern but its verdict, every arm is one row of the table, no arm
asks the structural rule itself, and every rank is a `HintRank`.

**(12) `WiseOwl.Cobol.Compiler.Binding.ReportSectionBinder`** and its parts in `Binding/ReportSection/`
(`docs/REPORT_WRITER_DESIGN.md` §3 describes what it binds).

*The unit is the folder `Binding/ReportSection/`, namespace `WiseOwl.Cobol.Compiler.Binding.ReportSection`* (§8.2 rule 1), in
`compiler.binding` (§8.1 row 9; the parts read the data binder and it reads them, which one layer permits). No type of the
compiler is named `ReportSection` (only `DataBinder.ReportSection`, a property, which member lookup finds before a namespace), so
the CS0118 trap of (10) does not arise. The model and the scope (`ReportModel`, `ReportScope`) are not here: they are
the facts the lowering reads, and are in compiler.bound (`Binding/Bound/Reports/`); `ReportGroupResolution` and
`ReportValueWalk` are read by the procedure phase and are not in the folder.
*Every instance part derives from one context, `ReportSectionPart`* (abstract, in the folder): the data binder `_d`, the report
scope `_scope`, `Edition`, and the edition words every concern shares (`Since2002`, `NotInCobol85`,
`ExceedsThreeSignificantDigits85`). The static parts are
imported with `using static`. A part takes the parts it calls as constructor arguments and holds each in a field whose name is the same
everywhere (`_controls`, `_nextGroup`, `_layout`, `_names`…).

*The types,* each a top-level type of `Binding.ReportSection` in a file of its own name (§8.2 rules 2 to 5):
- *Static and pure.* `ReportPageGeometry` (the vertical and horizontal geometry: the group limits, the nominal placements, and
  `RepetitionsApart`, which says whose rule a pair of placed lines or items is); `ReportPresence` (the combinations of present lines
  and items); `ReportEntryHierarchy` (which entry each entry is immediately subordinate to); `ReportGroupRules`
  (the static rule facts and words other phases ask, `GroupCombinationPermitted`, and the shape rule of a resolved CONTROL
  operand, `ControlOperandShapeViolation`).
- *The context.* `ReportSectionPart`, above.
- *The cross-phase reporter and answer.* `ReportItemReferences` (the §2023:13.8.6.2.3 and §2023:13.15.3 SR7 refusal, "The
  data-name shall not be referenced in any other way", with the COBOL-85 sum-counter arm and its entry-format rule words), held by
  `DataBinder` as `ReportReferences`, so no other phase names the report section binder. The count of the report entries that
  §2023:8.4.2.2.3 SR1 ("uniqueness shall be established through a sequence of qualifiers") counts with the data items is an answer, not
  a report, and is the element's table's, `SymbolTable.ReportEntriesInTier`: a sweep over two classes (data-names and report entries).
- *Bind phase.* `ReportControlOperands` (the CONTROL operand capture); `ReportDescriptionBinder` (PAGE, CODE, the
  CONTROL capture, GLOBAL); `ReportEntryScreens` (the flat screens, the run cut, `ScreenReportUsage`, `ScreenReportEntryPicture`), over
  `ReportEntryClauseTable`;
  `ReportNextGroupBinder` (the NEXT GROUP clause); `ReportGroupBuild` with `ReportRepetitionFrame` (the walk's working
  memory, and the one presence builder); `ReportOperandBinder` (the SOURCE, SUM and VALUE operands and their families,
  the operand-count screen); `ReportEntryBinder` (the walk).
- *Resolve phase.* `ReportOperandNames` (the post-build reading of the names an operand writes: `LookupQualified`, the
  report-section-only test, `ReportSectionNameIn`, the subscript readers and their screen); `ReportSumResolver` (addends, rolled
  totals, UPON, RESET); `ReportLayoutScreens` (the census and the group-lines and column-arrangement screens); `ReportResolver`
  (the phase's entry `ResolveReports` and the rest of its rules), held by `DataBinder` as `ReportResolution`, which
  `ResolveReportsPass` calls.
- *What `ReportSectionBinder` keeps.* The bind-phase driver: `BindReportSection`, `BindReportGroups`
  and the composition of the bind-phase parts (with `Screens`, the one part another binder asks: `DataBinder.ReportItemDescription`
  calls `ScreenReportUsage`); no nested type and no rule. It is `Binding/ReportSectionBinder.cs`, the owner beside the folder of
  its parts, the shape of `DataBinder` beside `Binding/Passes/`.

*Seams:* `ReportReferences.ReportItemOperandRefused`, `ReportEntryReferenceRefused` and `SumCounterOperand85` (what another
section's lookup asks); `SymbolTable.ReportEntriesInTier` (the SR1 count); `ReportGroupRules`' static facts (what
`ReportWriterBinder` and `DataBinder.SignClause` ask); `ReportGroupBuild.Present` over the model's `IReportPresence` (what makes a
line, a sum counter, a printable field and an item occurrence present); `ReportControlOperands.ControlOperandRef` (what three
clauses capture a control through); `ReportSectionBinder.BindReportSection` and `ReportResolver.ResolveReports` (the two phase
entries, one per pass). A bind-phase part never names a resolve-phase part, nor the other way round; what the two phases share is
the model, `ReportScope`, the context `ReportSectionPart`, the static parts (`ReportGroupRules`, `ReportPageGeometry`) and the
cross-phase reporter `ReportItemReferences`.

*Invariants* (the report-writer rules a change must not split or reorder):
- **Repetition is expressed once.** A repeating entry replays its subtree in `BindReportEntries` and nowhere else
  (§2023:13.18.38.4 GR10, "it causes the entry to define integer-2 distinct report items"; GR11, "have the same effect on each
  repetition as they would on a single data item"), so every clause of a repeated entry gets the repetition for free; and the
  flat screens are asked once per WRITTEN entry, before the walk, so a screen moved into a part the walk calls would report once
  per repetition. The run cut at constant entries is made once (`ReportEntryRuns`) and read by both.
- **One presence chain, in one order.** A line, a sum counter, a printable field and an item occurrence carry the ancestors'
  PRESENT WHEN conditions outermost first, then the entry's own (§2023:13.18.41.4 GR2b, "all its subordinate data items are also
  declared to" be absent), the counters those conditions name, and the DEPENDING guards of the enclosing repeating entries
  (§2023:13.18.38.4 GR13, "the value of data-name-1 is evaluated just before the processing for the first LINE clause"); the
  emitter ANDs the list in that order.
- **The SUM counter ids are the list's indexes.** An entry's id block is reserved at its first replay and `SealSumCounters` runs
  after the last run; an item occurrence a rolled total adds is recorded in the walk and resolved after the data division
  (§2023:13.18.54.4 GR6, "the value added is that of the corresponding sum counter").
- **The resolve phase's stream has one order.** `ResolveReports`' per-report loop (CONTROL operands, CONTROL distinctness, CODE,
  group control levels, SOURCE screens, census, lines, sums, PRESENT WHEN operands, subscripts, VARYING names, columns, line
  width) and the rolled-chain screen after it have that order, and every rule reports at its own `Edition.At` position.
- **One refusal of a report item, asked by every section.** §2023:13.8.6.2.3 and §2023:13.15.3 SR7 have one reporter; the COBOL-85
  arm (no section rule; the entry format's own rule) stays inside it; the SR1 count is an answer and reports nothing.
- **One classifier of a value-clause operand.** The SOURCE and SUM operand form (identifier-1 or arithmetic-expression-1) and the
  parenthesized test of §2023:13.18.53.3 SR7 ("each operand shall be enclosed in parentheses") are one descent, `SoleOperand`'s, and
  no other file of the compiler walks `additiveExpression` down to `unaryExpression` tier by tier.
- **The VARYING name rule is asked in two places by design**: the arms within an entry and its subordinates by the flat screen,
  the "elsewhere in the source element" arm (§2023:13.18.64.3 SR2, "Data-name-1 shall not be defined elsewhere in the source
  element") by the resolver once the element is complete. The answer is the element's own, `SymbolTable.DefinedElsewhere`, which the
  VALIDATE leg of the rule and the CAPACITY phrase's SR30 ask too.
- **Geometry is pure and reports nothing.** The page-limit and minimum-last-line arithmetic (§2023:13.18.37.3 SR1, "Integer-1 and
  integer-2 shall not exceed the page limit") and the nominal placements the column screen judges (§2023:13.18.14.3 SR8, "they
  shall each be subject to a different PRESENT WHEN clause") are static over the model; the screens that report read them.
- **`ReportScope` has one writer family**, the binder's parts.

**(13) `WiseOwl.Cobol.Compiler.Oo.OoClassTable`** — the pass-1 class symbol table of a compilation group.
*The types:* `OoClassTable` holds the group lists (`Classes`, `Interfaces`, the parameterized, imported and skeleton lists,
`StandardBase`, `Names`), the importer, `MethodDefinedBy` and the §2023:11.6.3 SR5 inherited-prototype choice
(`ResolveInheritedPrototypes`, `InheritedPrototypeConflicts`); `OoClassTableBuilder` owns the pass-1 `Build` and its §2023:11.3.3 /
§2023:11.6.3 / §2023:11.7.3 structural screens, and appends through `AddClass`, `AddInterface` and `AddParameterized`;
`OverrideResolver` owns the override marking, the §2023:13.18.42.3 SR4 property-name
screen and the C# member-slot naming; `SourceElementScopes` is the per-source-element state of EVERY source element, programs
included, so a program reaches it without the OO table;
`RepositorySpecifierAnswers` owns the §2023:12.3.8.3 SR6 / SR9 / SR16 REPOSITORY specifier answers; `ObjectReferenceFacts` owns the
§2023:14.9.39 object-reference facts (`SetOperand`, `DescribedOperand`, `SetOperands`, `ImplementsClosure`) that
`OoConformance` and `ItemDescriptions` read.
*Seams:* each extracted type is static over the built table, or constructed over it, as `OoConformance` already is
(`OoConformance.ValidateInterfaceInheritance(table, sources, edition)`); no member of `OoClassTable` forwards to one. The group
tier is the one type made BEFORE the table: `SourceUnitForest.Collect` makes `Binding/SourceElementScopes` (the
`EntryStore`, the memoized `RepositoryScopeFor`, the §2023:8.3.2.2 censuses `CensusOf` and the reference recorder
`RecordReferenceUse`) and hands it to `OoClassTableBuilder.Build`, whose name tier (`ObjectClassNames`) enters and resolves in it; the
table answers it the one OO question it has, which method symbol a method definition declares (`OoClassTable.MethodDefinedBy`,
registered once by the table's constructor through `SourceElementScopes.LocateMethodsBy`). The tier is in `Binding/`, beside
`BindSession`, not in `Binding/NameTables/`: it reports §2023:8.3.2.2's conflict at a reference (COBOL2692,
`RecordReferenceUse`), and no reporting member lives in that namespace. The bind session carries the tier
(`BindSession.Elements`) and seeds it into every binder (`DataBinder.Elements`), so `SymbolTable`'s entries and
`UserWordDeclarations.RecordConfigurationNameUse` reach it without the OO table. `RepositorySpecifierAnswers` is constructed over
the table and the tier, one per bind session (`BindSession.RepositoryAnswers`, seeded as `DataBinder.RepositoryAnswers`); its state
is the specifiers already asked and the PROPERTY specifiers deferred to SR16, which `CompilationGroupBinder.Bind` asks once every roster is
complete.
`OverrideResolver.ResolveOverrides(OoClassTable, SourceMap, EditionContext)` is called by `CompilationGroupBinder.Bind` once every class's
data has bound and before any body binds.

**(14)–(24): the types judged by size.** A measurement lists candidates by size, and this section is where a candidate is
judged. A verdict of *not a god class* or *not cut further* files no note.

**(14) `WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs.ControlFlowBinder`** and the binders beside it in
`Binding/Procedure/Verbs/` (`compiler.binding`). The statements that end or transfer control are three concerns that share no
member:
- `ControlFlowBinder` keeps STOP, CONTINUE, GO TO, EXIT and IF.
- `TerminationStatusBinder`: the termination status of STOP RUN and GOBACK, whose rules are two statements' ("If literal-1 is
  numeric, it shall be an integer", §2023:14.9.42.3 SR3; "Identifier-2
  shall reference an integer data item or a data item with usage display or usage national", §2023:14.9.18.3 SR6), with the GOBACK
  RETURNING extension's implicit status. `ControlFlowBinder` and `GobackBinder` ask it.
- `PerformBinder`: the PERFORM statement, its control-phrase resolver, the TIMES count and the inline head. It composes
  `PerformVaryingBinder`, the VARYING phrase: the induction levels, the operand positions with the brace group and the
  evaluation window of each ("Item identification for identifier-3, identifier-4, identifier-6, identifier-7, index-name-2, and
  index-name-4 is done each time", §2023:14.9.28.4 GR12) and the operand rules ("If an index-name is specified in the VARYING or
  AFTER phrase", §2023:14.9.28.3 SR4, and the two rules after it).

*Seams:* `PerformVaryingBinder.BindVarying(Core.PerformVaryingContext)` → `BoundPerformControl`;
`TerminationStatusBinder.BindTerminationStatus(Core.StatusPhraseContext?)` and `ReturningAsStatus(BoundOperand)`;
`PerformBinder.BindPerform(Core.PerformStatementContext)` → `BoundStatement`. Each is constructed over (`BinderContext`,
`StatementBindContext`) as every verb binder is; `StatementBindContext` composes them, and no member of `ControlFlowBinder`
forwards to one.

**(15) `WiseOwl.Cobol.Listing.Html.HtmlListingRenderer`**. `HtmlListingRenderer` is the page frame (`Write`,
`Identification`, `Navigation`, and the inline `Style` and `Script`) and the sections, one method per `ListingSection` on the
nested visitor `Sections` (`DESIGN-listing.md` section 7.2 describes the page). The text listing has the same shape:
`TextListingRenderer` beside one type per section (`Listing/Text/`). Beside it in `Listing/Html/` (`listing`, which reads no other
layer):
- `HtmlAnchors`: the link vocabulary, public because the tests address the page by it: the id of every record the page anchors, and
  `NameHref`, where a name's link leads. The three prefixes a writer prints itself are internal.
- `HtmlMarkup`: the primitives, static over a `TextWriter` (`Escape`, the table, definition, cell, note and link writers, the
  number and line-number writers), and the class-name tables (`SpanClass`, `KindClass`, `SeverityClass`).
- `HtmlSourceSection(document, page, items, methods, lines).Write()`: the source section, which has state no other section has (the
  open inclusion blocks, the link memo). It takes what it reads at construction and holds no reference to the renderer.
- `HtmlObjectCodeBlock`: a stretch's heading and instructions, which the object-code section and the source section both print.

**(16) `WiseOwl.Cobol.Runtime.Control.DialectBehavior`** (`Control/DialectBehavior.cs`, with `DialectBehaviors`). **Not a god class.**
The candidate is an `enum`: one member per behaviour change between editions, and its length is the members' documentation,
each stating the rule of both editions it is written against. `DialectBehaviors` beside it is the table the enum indexes (one
`Row` per member, checked at type initialization), its enumeration (`All`, `Of`, which the documentation generators read) and one predicate, `IsActive(behavior, editionYear)`. It has one responsibility and nothing to extract: a
split would cut a table by size. The hand-allocated member values and the `VERSION_CHANGE_REFERENCE.md` rows can collide between
branches.

**(17) `WiseOwl.Cobol.Lowering.PublishedRecordEmitter`** (`DESIGN-external-repository` §4.3 describes the record it
emits). The emitter of ONE emitted type, the record struct a host entry publishes for a group: the record's declaration and its
bodies. Beside it in `Lowering/` (`lowering`):
- `PublishedRecordShape`: the shape facts of a published group, static over the description (`Renders`, `HoldsComponents`,
  `HoldsSlots`, its members, their ordinals and bit positions, the DEPENDING ON item a table counts by, `HostTreeType`).
- `PublishedRecordMethods(ModuleType self)`: the emitted record's method surface, one statement of it for the declarer and the
  caller, with the emit-type constants it is built from. A new emitted member is a row of it and a method of the emitter.
- `HostNumericNodes`: a fixed-point item at the boundary, its host value landed as the record image and the image decoded, for an
  elementary formal and a record's member alike.

`HostEntryEmitter` and `PublishedRecordEmitter` both read the three, and none of the three reads an emitter: the host entry builds the
record's emitter, never the reverse.
*Not cut further.* The record crosses in three forms (its image, the variable-length carrier, the cell area), and the members
that emit them (`LandMethod`, `TryGetMethod`, `PutMember`, `GetMember`; `EmitVar`, `PutDyn`, `GetDyn`; `EmitArea`, `PutSlots`)
are methods of the one declaration over one member walk (`Member`, `Position`, `PutLeaf`, `GetLeaf`, `Loop`, `Each`): a type
per form would hand each the other's leaf codec. A new crossing form would be the reason to revisit that.

**(18) `WiseOwl.Cobol.Lowering.DispatchEmitter`**: the pc dispatcher of
a program class or an OO method (`EmitDispatcher`, `EmitDispatchMethod`). Three types stand beside it in `Lowering/` (`lowering`):
- `DeclarativeDispatchEmitter`: the USE machinery with the EC selectors (the `EmitUseMachinery` / `EmitMethodUseMachinery` pair;
  `LocalUse` is an OO method's body the machinery joins).
- `ProgramClassRefs`, over `DispatchState`: what the three concerns all build nodes with, the one
  statement of the `__Dispatch` signature (`DispatchMethod`) and of its bounded call (`BoundedDispatch`), and the node shorthand
  for a member of the program class (`This`, `Field`, `Param`, `Set`, and the primitive types), imported by `using static` where
  nodes are built. The instance form of `DispatchMethod` passes `DispatchState.SegmentEntry`; `DispatchState`'s own bounded call,
  the statement emitters', cannot hold the type built over it and calls the static form.
- `DebugRunnerEmitter`: the debugging members of a debug-active program class, the DEBUG-ITEM register, the DEBUG-SUB profiles and
  the trigger state as fields, and the three runners (`__RunDebug`, `__DebugReady`, `__RunDebugRef`). The runners' signatures are
  stated once, as references (`RunDebug`, `RunDebugRef`, `DebugReady`): `Runner` declares each method by its reference, and the
  callers call by the same references. A field name the statement emitters also write is `DispatchState`'s.

*Seams:* `ProgramClassRefs.DispatchMethod(ModuleType)` → `MethodRef` and `BoundedDispatch(EmitBuilder, ModuleType, start, end)`;
`DebugRunnerEmitter.Fields(BoundProgram, EmitBuilder)`, `Runner(EmitBuilder, ModuleType)` and `RunDebug(ModuleType)` →
`MethodRef`. `UnitEmitters` builds `ProgramClassRefs` over the `DispatchState` it holds, then `DebugRunnerEmitter` and
`DeclarativeDispatchEmitter` over it, then `DispatchEmitter` over all three (the codegen seam below): the runner calls the
dispatcher through `ProgramClassRefs`, never through `DispatchEmitter`.

**(19) `WiseOwl.Cobol.Lowering.Tree.EmitBodyChecker`** (the per-body half of `EmitTreeChecker`).
*Responsibilities.* The four visitors of one body (statements, expressions, places, member initializers), exhaustive by
construction: each arm states its node's rule. What the arms ask that is not a walk is three types beside it in `Lowering/Tree/`.
`EmitTypeRules` (static, pure): what a constant of a type may hold (`ConstantProblem`, which `EmitTreeChecker` asks for a
declaration's constants), which expressions C# folds, a params parameter's element, the integral and the operand primitives, a
runtime enum. `ModuleMemberChecks` (constructed over the module's declarations, the body's own type and method, whether the body is
a lambda's, and the report): a `Field`, `Method`, `Property` or `Ctor` reference names a declared member of that shape (B1), an
`Instance` is of the member's declaring type, and a readonly method writes and calls nothing mutating through `this` (D20).
`BodyFlow` (constructed over the body's parameters and whether it is a lambda's): the point the walk has reached, forked, resumed and
joined at a branch; the open scopes with their locals and labels; the forward flow into a label; the enclosing handlers. An
operation that can break a rule returns its message, and the arm reports it at its node. A lambda's body and a local function's
get a checker and a `BodyFlow` of their own; the closure environments, the local functions (B15) and the declaration spaces
(`DeclarationSpaces`, B22), which nested bodies share, stay with the visitor.
*A new rule* lands by its subject: a predicate over a type, a member reference, a flow fact, or an arm.
*The visitor is one type:* its size is one arm per node kind, and an expression's arms are what a statement's arms call, so a cut by
root would hand the whole of one visitor to the other. *Proof:* each refusal has a test by its text
(`EmitBodyRefusalTests`, `EmitTreeCheckerTests`, `EmitDeclarationRulesTests`).

**(20) `WiseOwl.Cobol.Backend.Cil.Emission.IlBodyEmitter`** (`DESIGN-emit-tree.md` section 2). One body of the emit
tree translated to IL through `IlBodyBuilder`, which owns the instruction-level choices (short forms, branch sizes, the
stack). The C# back end prints the same tree as source with two types at the same roots, `CSharpStmtPrinter` and
`CSharpExprPrinter`, the second implementing `IEmitPlaceVisitor`.
*Types,* in `Backend.Cil/Emission/` (`backend.cil`): `IlBodyFrame` (what one body's emitters share and none owns: the
references, the builder, whether the method is static, its parameters, the locals); `IlClosureScope` (the closure environments
in scope and the frame of the body's local functions, and how the instance of each is pushed: the places, the calls of local
functions, the lambdas and the statements that open an environment all ask it, so it belongs to none of them);
`IlPlaceEmitter` (load, address, store and increment, each an `IEmitPlaceVisitor`, so a place kind added to the tree fails to
compile here; a kind an operation does not translate keeps its refusal as an explicit arm); `IlExprEmitter` (the expression
visitor: constants, calls, creation, the conversions and their numeric table, the operators, string concatenation, lambdas,
method groups; it owns the place emitter); `IlPatternTest` (one pattern tested against a held value, an
`IEmitPatternVisitor`); `IlBodyEmitter`, the statement visitor (structured control as branches, labels and their regions,
`leave` and the one return block, the unreachable-statement rule, the sequence points).
*Seams:* `IlPlaceEmitter.Load(EmitPlace)`, `AddressOf(EmitPlace)`, `Store(EmitPlace, EmitExpr, bool keep)`;
`IlExprEmitter.Push(EmitExpr)` and `PushDiscarded(EmitExpr)`. The dependency runs one way, statements to expressions to
places; a place's operands (an array, an index, an instance) are expressions, so the place emitter is constructed by the
expression emitter over it, the one back edge, inside one owner. An arm lands in the type its root names, and a lowering
that is more than an arm is a type of its own.

**(21) `WiseOwl.Cobol.Frontend.Parsing.ParseErrorDiagnoses`**: the hint catalogue (`Fault`, the ordered `Arms` table, its runner
`GuessCobolIntent`, the arms and their sentence builders). Beside it in `Frontend/Parsing/` (`frontend.parse`), because
`CobolErrorStrategy`, `MissingPeriodStream`, `ResimulationWalk` and `RecoveryLedger` ask them as well: `DiagnosticHint`;
`ParseErrorReport` (`BuildMessage`, `HasStructuralHint`); `ClosedFormatResidues` (the closed-format residue); `ScopeTerminatorOwnership`;
`FaultTokenFacts` (`EditionOf`, `IsLiteral`,
`Truncate`, the helpers the catalogue, the report and the residue reader all call, so none of them calls back into the
catalogue); `ErrorKind` and `HintRank`.
*Seams:* `ParseErrorReport.BuildMessage(IToken, ErrorKind, List<DiagnosticHint>)` → `ParseError`;
`ClosedFormatResidues.ClosedFormatResidue(Parser, OffendingPosition, bool)` and `ResidueRefusal(…)`;
`ScopeTerminatorOwnership.UnownedScopeTerminator(int, string[]?)`; `ParseErrorDiagnoses.GuessCobolIntent(Parser,
OffendingPosition)`.
*The catalogue stays one type:* its arms are rows of one ordered table whose runner applies the structural-hint rule once,
and a type per arm family would split the order the table exists to state.

**(22) `WiseOwl.Cobol.Lowering.Verbs.ArithmeticEmitter`** and the types beside it in `Lowering/Verbs/` (`lowering`). The standard
draws the lines (§2023:14.7.5, the SIZE ERROR
phrase and the size error condition; §2023:14.7.7, the arithmetic statements; then one clause per statement):
- `ArithmeticEmitter`: the bodies of ADD, SUBTRACT, MULTIPLY, DIVIDE and COMPUTE ("The initial evaluation of the statement is done
  and the result of this operation is placed in an intermediate data item", §2023:14.7.7 GR4). It holds none of the scope's
  collaborators.
- `DivideRemainderEmitter`: DIVIDE REMAINDER with its subsidiary quotient (§2023:14.9.12.4 GR6), the one body with carrier lanes and
  an edition switch of its own.
- `SizeErrorScope`: the two-phase shape, the guarded receiver store, the unchecked PROHIBITED keep and the REMAINDER store gated on
  the statement's flag; it writes the statement scratch of `EcState`.
- `NumericStoreEmitter`: the numeric store, the landing of each receiver category; it reads the statement scratch
  `EcState.SizeScope` to choose the checked landing. `StoreArith` opens the arithmetic family's scope for a verb that is no
  arithmetic statement, and `StoreNodes` builds in the scope its caller has open, a receiver's object-property accessors included.
*Seams:* `NumericStoreEmitter.StoreArith(Place, NumX, CobolRounding)`, `StoreNodes` (same parameters) and the static `ScaleOf(Place)`; `SizeErrorScope.EmitArith(…)`,
`GuardedStore(…)`, `ReceiverStore(…)` and `KeepsOnProhibitedInexact(…)` (COMPUTE's one receiver that identifies at run time keeps both
its snapshot and its store, so it asks the two halves of `GuardedStore` apart), `GatedStore(…)`, `TakenBy(bool)` and the static
`ProhibitedInexactKeep(…)`, the scope taking each
store as a delegate and naming neither the store nor the statements' emitter;
`DivideRemainderEmitter.EmitDivideRemainder(BoundDivideRemainder)`, which asks `ArithmeticEmitter.FinalQuotient` and
`Snapshot` as `CorrespondingEmitter` asks `StoreInPlace`: one former of a quotient, one materialization, and no reference
from the statements' emitter back. ADD and SUBTRACT CORRESPONDING ask the scope for `EmitArith` and the statements' emitter for
`StoreInPlace`. `UnitEmitters` builds the store, then the scope, then the statements, then the REMAINDER emitter; `EmitFamilies`
assigns the bound statements to the Arithmetic family, and each entry of the four types opens that family's scope.
*Not cut further.* `EmitComputeBoolean` shares no member with the numeric bodies, but it is one format of COMPUTE, two
members with no state; a second statement that stores a boolean expression would be the reason to give them a type.

**(23) `WiseOwl.Cobol.Runtime.IO.KeyedConnector`** (one file; the abstract base of
`RelativeConnector` and `IndexedConnector`). *Responsibilities, from the members.* The access mode and the record rules
both organizations ask (`Access`, `RecordRulesFailure`, `AccessedRecordRefusal`, `MutationGate`, `HoldingsGate`,
`ReadHoldingsGate`, `TransactionFor`, `Failed`, `RecordWriteFailed`, `StartFail`, `FpiValid`); the connector's hold on its
file, which is its own handle, the handle a CLOSE under commit control kept, and the attachment to the store
(`TakeFileLock`, `ReleaseFileLock`, `Lock`, `HandleAccess`, `Attach`, `Recreate`, `Detach`, `RetakeKeptHandle`,
`CarryKeptHoldings`, `CarryKeptOver`, `ReleaseKept`, `RetireKept`, `InheritKept`, the nested `KeptGivenBack`, and the hooks
an organization fills); the OPEN and CLOSE arms that move the hold (`FixedAttributeConflict`, `OpenCore`, `AbandonOpen`,
`CloseCore`, `SettleDeadOwnersOfTheOpen`); the arms of the whole-file journal under commit control (`JournalCreation`,
`JournalCapture`, `LeaveTheRemovedFile`, `AdoptRestored`, `CommitTransaction`,
`RollbackTransaction`), whose state is `FileConnector`'s; and the coherent statement entry (`BeginStatement`, `Enter`,
`InStoreMutex`, `WaitOutsideStatement`).
*Verdict: not cut further.* The collaborators that had a seam are types already: `StoreHandle` (the handle and its share
mode), `DeadOwnerSettle`, `StoreStatementMutex` with `StoreStatement`, and `KeptFile`, the record of what a CLOSE kept,
with its own endings. What remains is the base the two organizations ask and one state machine, the hold, over five fields
(`_storeHandle`, `_attached`, `_kept`, `_givenBack`, `_unpublishedBySettle`) and the base's own state of an OPEN.
*The cut that was tested and refused:* the kept fields and their transitions as a type of their own. The kept state does
not stand apart from the hold. An adopted kept handle is the connector's own handle (`TakeFileLock`, `AbandonOpen`). A kept
state implies an attachment, and `ReleaseKept`, `RetireKept`, `InheritKept` and `Detach` keep the two together. The retake
of a handle the OPEN gave away takes a handle of the connector's and attaches it as an OPEN does (`RetakeKeptHandle`: "If
the execution of the OPEN statement is unsuccessful, the file is not affected", §2023:14.9.27.4 GR25). The two fields of an
OPEN in progress are reset with the base's. Such a type would hold one-line updates of a record while every rule stayed in
the connector, and the reset of an OPEN and the pairing with the attachment would each span two types.
*What would change the verdict:* a type for the whole hold needs the organization's hooks (`AttachStore`, `NewStore`,
`ForgetStore`, `InheritStore`, `AttachedStore`) and the connector's own facts (its path, share mode, open mode,
physical-file state and lock owner) as its context, which is the connector by another name. It becomes a seam when
`FileConnector` (the table below) gives the state of an OPEN in progress a type the hold can be built over, or when the
stores take the attach, which would grow `KeyedStore`. A third keyed organization would not change it: the hooks are that
seam.
*The runtime contract.* `KeyedConnector` is internal, so a cut would not change the surface compiled programs are built
against; the access mode an emitted registration names, `FileAccessMode`, is a public type of its own.

**(24) The external repository's three askers, `Binding/Repository/`** (`compiler.binding`; `DESIGN-external-repository` §8
describes the search), one type per file:
- `RepositoryIndexCache` is the search, which `RepositoryResolver` asks through `IRepositoryProvider`: the locations, the caches,
  the answers by name and by word with their refusals, the decode against the group's class table, and the findings.
- `ImportedOoSymbols` is the `IOoImporter`, which the class table asks ("there shall be information in the external repository
  for the class", §2023:12.3.8.3 SR6): it builds the symbols, rosters and method bindings of an imported class or interface over the
  records the search answers, and reads no file. The search never names it.
- `ExpansionFileInspector` holds what `ExpansionPlacementPass` alone asks (`ExpansionsNamed`, `ReferencersOf`,
  `StateOfExpansionFile`); it is built over the search, and only the placement pass makes and reads it.

`RepositorySearchSpace`, `RepositoryFamily` and `RepositoryEntryOrigin` are their companions; the search space carries
`OutputAssemblyName`, and `ModuleNamespace.OfRegistrar` is the one reading of a module's namespace from its registrar type.

**The codegen seam.** A renderer or emitter row below that names its seam as `Render(leaf, EmitContext)` or
`Emit(leaf, EmitContext)` means `Render(leaf, EmitContext, the declared collaborators)`: each collaborator is a primary-constructor
parameter that `UnitEmitters` builds before its consumer, and the graph's one cycle, nested statement emission, crosses one seam,
`IStatementSink` (`EmitStatement`, `EmitStatementList`, `EmitProcedureRange`), which `StatementEmitter` implements. `StatementEmitter`
is built first over the composition root and reads its own collaborators from it when it emits, so every other collaborator takes the
sink at construction. `KeyedIoEmitter` takes `SequentialIoEmitter` at construction, and the file registration sweep
(`FileRegistrationEmitter.FileRegistration`), which reaches the keyed registrations, takes `KeyedIoEmitter` as an argument of
the call, so neither holds a back-reference to the other. No emitter holds a settable collaborator; only `ProgramEmitter`, which
makes the emitters of each unit, sets its own fields when a compilation begins.

**The other types**, each with the types that share its concern:

| Type | The types and what each owns | Seam |
|---|---|---|
| `Binding.Procedure.Verbs.InvokeBinder` and the object binders | `InvokeBinder` (the INVOKE statement and `OoBindByReceiver`, the one receiver dispatch, which the inline form takes too); `InvokeOperandRules`; `MethodSearchBinder` (§2023:9.3.6; it alone sets `ResolvedByObject` and `Asking`); `MethodActivationBinder` (the arguments' correspondence, the returning item); `InvocationArgumentBinder` (one instance per argument: the passing mode, what the operand is, then one method per form); `InvocationArgumentVerdicts`; `UniversalInvokeBinder`; `PropertyAccessBinder` (GET before, SET after); `PredefinedObjectRules`; `SetObjectReferenceBinder`; `MethodReturnBinder`; `InlineInvocationBinder`; `InvokedMethodProbe` (which method an invocation names, asked without binding it); `ObjectViewBinder`; `OoIdentifierBinder`; `PropertyObjectBinder` | one accessor of `StatementBindContext` per class. The argument's is `new InvocationArgumentBinder(…, argument, formal, …).Bind()` → `BoundInvokeArg`, or null having reported |
| `Lowering.Verbs.ClassUnitEmitter` and the object emitters | `ClassUnitEmitter`; `InterfaceUnitEmitter`; `MethodEmitter`; `MethodSlotEmitter`; `InterfaceAdapterEmitter`; `InvokeEmitter`; `InvokeArgumentEmitter`; `UniversalObjectEmitter`; `UniversalDispatchEmitter`; `ObjectReferenceEmitter`; `ObjectCellEmitter`; `ExternalDescriptionEmitter`; and what several of them read, `MethodBoundary`, `MethodCallNodes`, `OtherModules`, `DerivationFrame` | which type of the derivation is being rendered is the immutable `DerivationFrame` on the half's `ElementEmissionScope`, never a field an emitter sets and restores. **The element seam:** what a class half, its class members and a method are, for the emitters below them (declaratives, handlers, debugging, EC facts, the formals of the GR1c recognition), is one immutable `ElementEmissionScope` made by its factories (`OfProgram`, `OfClassHalf`, `OfClassMembers`, `OfMethod`); a unit's is the root of its `EmitContext` (`ProgramEmitter.BeginUnit`), a method's is pushed over the half's by `EmitContext.EnterElement` and ends with the method, and every emitter reads `EmitContext.Element`. The facts stay off the run-unit `DispatchState` and `EcState`, and only the factories make the scope |
| `Runtime.IO.SequentialConnector` | the connector: record I-O, position and the §2023:9.1.13 status; `LinageControl` (the page model, LINAGE-COUNTER, the end-of-page condition and the page travel, reaching the medium only through the connector's `LinageControl.IDevice`); `RecordCodec` (`LineRecordCodec`, `FixedRecordCodec`, `VaryingRecordCodec`, the last two over `BlockRecordCodec`: the walk of one physical record, the read position, the anchors of the record a REWRITE replaces, where an ordinal's record starts and the record count, holding no reader and setting no status) | `RecordCodec`, one implementation per record form, chosen when the connector is made (the organization first, then RECORD VARYING) and started again by each OPEN; the write side's framing stays on the connector, because it shares the device-line state with the print stream |
| `Lowering.Emit.IntrinsicRenderer` | `IntrinsicRenderer` (the dispatch: the function's recipe and the carrier `FunctionCarrierLaw` chose); one renderer per kind of recipe: `ScaledFunctionRenderer`, `DecimalFunctionRenderer`, `Binary64FunctionRenderer`, `TextFunctionRenderer`; `FunctionRecipes` (the recipe table); the arguments: `FunctionNumericArguments`, `FunctionTextArguments`, `FunctionArgumentLists` (written arguments beside a table(ALL) enumeration), `FunctionIntegerIntake`; `FunctionSettings`; `FunctionNodes` | `FunctionRecipe`'s cases, and the named bodies with their intakes (DESIGN-intrinsic-functions.md §5.6) |
| `Runtime.IO.FileRegistry` | `FileRegistry` (the open-file table: a connector enters and leaves it by name, the run unit's implicit CLOSE, and the entry of every file statement, which makes the statement's object and executes it; it decides no rule of a statement); one type per statement, which holds the connector's name and the statement's phrases for its length: `OpenStatement` (the association, the arbitration under RETRY, the tape phrases, and the OPEN a ROLLBACK makes again), `CloseStatement` (the Table 14 dispatch and the LOCK phrase) and `DeleteFileStatement`; `FileRegistration` (the connectors a program's SELECTs make, the clauses that follow a registration, and the run unit's key check); `SharingPolicy` (the declared postures, the default sharing mode, what refuses an OPEN), over the Table 19 rows, which are data in `Table19` (`IO/Sharing/OpenTable19.cs`); `RetryDiscipline` (§2023:14.7.9.3 for every statement); `TransactionCoordinator` (which connectors are under commit control, the transactions, what a CLOSE under commit control kept, the owed rollbacks); `RecordLockTable` (the record locks of a physical file, their owner test, the two §2023:12.4.5.9.4 GR7 ceilings, the grant and the releases); `GovernedStatement` (the record-lock protocol of a governed statement, written once) | each record verb is one member of the connector that every organization overrides, so the registry switches on no organization for a verb all have; a verb of one organization reaches its connector through one typed lookup |
| `Binding.StatementRules` (the syntax rules the verb binders apply) | `FileOperandResolution` (the one file-name and record-name resolution), `StatementPhraseRules` (an operand or phrase the statement's format forbids or requires), `SortMergeRules`, `ReadRules`, `OpenRules` (with the row type `OpenTapePhraseRule`), `WriteRules`, `SearchRules` (beside `SearchAllFormat2Rules`), `InspectRules`, `InitializeRules`, `SetConditionRules`, `CorrespondingRules` (with the row type `CorrespondingOperandRule`), `IntoReceiverRules` (beside `RecordAreaRule`), `ArithmeticCompositeRule`, `RelationConditionRules`; in `Binding/Procedure/`: `ProcedureReferenceRules` | each an instance over what it reads: the `EditionContext` alone for most, the `DataBinder` for those that resolve names. The rules more than one verb binder asks are members of `BinderContext`; a rules type one binder asks is that binder's field. A static `Check(bound node)` cannot carry them: a file-name, a subscript as written and a procedure-name are parse contexts no bound node keeps |
| `Runtime.Values.Numeric.CobolNum` | `CobolNum` (the Int128 carrier arithmetic); `FixedPointStore` (the store in a receiver, by its capacity); `NumericImage` (the bytes of an item: zoned, binary, packed, IEEE); `ZonedImage` (the DISPLAY image and its decode); `NumericText` (the text of a value no item describes, the alphanumeric sending operand); `DeviceNumber` (what DISPLAY shows and ACCEPT reads) | static entries over CobolNum's carrier, reached by emitted code through `RuntimeRefs` and `RuntimeMembers`, which are generated from the runtime |
| `Binding.Procedure.Verbs.EcBinder` | `EcBinder` (the unit's EC configuration, RESUME and SET LAST EXCEPTION); `EcNameSetBinder` (exception-name sets, the per-statement `EcWrap` fold, the activator stamps and the one RV2 location string `EcLocation`); `RaisingBinder` (RAISE, the GOBACK / EXIT RAISING phrase, the header RAISING phrase); `ExceptionPerformBinder` (PERFORM Format 3); `OmittedArgumentBinder` (static); `Binding.StatementRaiseDeclarations` (the statement raise-declaration tables, a rule table every asker reads); `ExternalConditions` (the model's EC-EXTERNAL trio) | the bound exception-name set (`EcNameSetBinder`'s result) that the others consume; the group's EC state reaches them as `BinderContext.EcState`, which `EcBinder.ConfigureEc` loads per unit |
| `Binding.Procedure.Verbs.ConditionBinder` | `ConditionBinder` (the dispatch, and what every part shares: the sign and condition-name conditions, the bare-operand analysis and the non-condition refusals); `RelationConditionBinder`; `ClassConditionBinder`; `BooleanExpressionBinder`; `AbbreviatedConditionBinder` (with the subject §2023:8.8.4.12.4 GR1 inserts); `AbbrevCarry`, threaded by the dispatch | each returns a `BoundCondition` leaf (the `closed` root, §8.5); the parts are composed lazily by `ConditionBinder`, and a part reaches another only through it. The bound tree carries the relation as the `RelationalOperator` enum |
| `Binding.Procedure.Verbs.SetBinder` | `SetBinder` (the SET format dispatch, the only thing it declares); `SetContentBinder`; `SetLocaleBinder`; `SetPointerBinder`; `SetAddressBinder`; `SetIndexBinder`; `SetCapacityBinder`; `SetConditionBinder` | `SetFormatSelection` selects the `SetFormat`; `SetBinder` calls the family binder's entry for it. The family binders hold SET rules only: the three address-identifier formats (§2023:8.4.3.11, §2023:8.4.3.12, §2023:8.4.3.13) are bound by `AddressIdentifierBinder`, which the SET Format 7, 8 and 9 binders, CALL, INVOKE, the relation, EVALUATE and the function argument ask; the restriction verdict of one pointer store (§2023:14.9.39.3 SR19, SR20, SR22) is `PointerStoreScreen`, which the SET pointer binders and INITIALIZE … REPLACING's implicit SET ask; the Format 1/2 receiver that PERFORM VARYING shares is `OperandBinder.SetTargetOf`, beside `IndexTargetOf` |
| `Binding.Bound.Rules.IntrinsicArgumentRules` | the argument schema is the catalog row's ONE argument column (`IntrinsicSig.Arguments`, required), an `ArgClass` per written position; `IntrinsicArgumentRules` keeps the §2023:15.3 screens that read it (class, predicate, cross-argument); type 6, which is no class, is `IntegerArgumentRules` (does this operand satisfy an integer position), `IntegralExpression` (is this expression proven an integer from its form) and `TypeSixClassifier` (the polynomial decision); the class and category law every operand answers is `OperandClass`, and the usage law `OperandUsage`, which the screens, `OperandClassScreen` and every statement binder ask | `IntrinsicSig.Schema`; `OperandClass.CandidateClasses` |
| `Runtime.IO.CobolReport` (`ReportWriter.cs`) | `CobolReport` (the INITIATE / GENERATE / TERMINATE entries the emitted code calls); `ReportControlBreaks`; `PageAdvance`; `ReportGroupPresentation`; `SumCounters` | the four are `CobolReport`'s owned collaborators |
| `Oo.OoConformance` | the §2023:9.3.8 conformance of prototypes, returning items and interfaces; the description relations are in `Oo/ActivationDescriptions.cs`. *Not split* | every rule family is side-effect free: a resolution fact one of them decides, the §2023:11.6.3 SR5 presented prototype, is written by the class table's resolver (`OoClassTable.ResolveInheritedPrototypes`), which asks the pure comparison, and the validation only reports |
| `Binding.Procedure.SendingValueTemp` | `SendingValueTemp` (the intermediate that holds a sending value for a later read); `AlgebraicRanges` (the nominal returned-value item, whose extremes are its only reader's question); `CompilerTemps` (the run-time-length carriers) | the held steps are placed through `OperandEvaluationWindow.RegisterAt` |
| `Binding.PictureAnalyzer` | `PictureAnalyzer` (the category a character-string defines and the `PicInfo` it gives, one method per category arm); `PictureCharacterString` (the written string: length, case, repetition factors, size); `EditingPhraseAnalyzer` (SR8–SR12 and the render rules); `FloatEditedPicture`; `LocaleEditedPicture`; `UsagePictureScreen` (the USAGE a picture admits); `UsageKeywords` (the USAGE keyword map); `PictureComposition` (the order of the symbols). No symbol row is per edition: an edition's difference is a construct row or an `EditionInfo` fact each type asks | `PicInfo` (the result); each type is static functions over the string, the `EditionContext` and what the entry says |
| `Lowering.Verbs.CallSiteEmitter` and the activation boundary | `CallSiteEmitter`; `CallArgumentRenderer`; `ActivationReturnEmitter`; `ResultLengthNodes`; and what CALL, INVOKE, an activated element, the host entry and the registrar all read, `BoundaryFacts`, `BoundaryImages`, `ArgumentFacts`, `MoveSendingNodes`, `BoundaryItemNodes`; `ParameterRecord` (which statement fills the record of a known formal, §2023:14.2.3 GR9, and its value, for the CALL and the INVOKE lane) | `CallArgumentRenderer` gives the argument's `CobolArg` node, by the place's `CallCrossing` |
| `Lowering.ProgramEmitter` | `ProgramEmitter` (the orchestration: `Emit`, `BeginUnit`, `Current`); `ProgramClassEmitter` (the program class and its `ICobolProgram` surface); `ActivatedFormalEmitter` (the ACTIVATED half of the §2023:14.2.3 argument boundary, the twin of `CallArgumentRenderer`, both halves reading `ActivationCrossing`); `ModuleRegistrarEmitter` (the module registrar and Main) | `ProgramClassEmitter.EmitProgramClass` → the program's type; `BoundCompilation.MainUnit` decides the backend's output kind |
| `Runtime.Control.ActivationMatch` and the relations over a pair of `ActivationDescription`s | `ActivationMatch` (the §2023:9.3.6 MATCH); `ActivationSignature` (the §2023:9.3.8.2.3 pair-mode identity); `ArgumentConformance` (§2023:14.8.2; named so beside the compiler's bind-time `ParameterConformance`, which asks it); `ReturningConformance` (§2023:14.8.3); the helpers more than one reads in the internal `ActivationClauses` | `ActivationMatch.Matches`; `ActivationSignature.SignatureDifference`; `ArgumentConformance.ParameterViolation` and `CallArgumentViolation`; `ReturningConformance.ReturningViolation` and `CallReturningViolation` — each one relation read at two times |
| `Runtime.Control.ProgramTable` | `ProgramTable` (the activation boundary, CANCEL, the run-unit entries, the program and function pointer entries); `ProgramCatalog` (the registered units by path, the outermost ones by externalized name, the module-registration set); `ProgramNode` (the unit); `SiblingModuleProbe` (the memo, the one reader of `RuntimeFeatures.DynamicProbe`, the one reflection); `ActivationConformance` (§2023:14.9.4.4 GR3d's count, argument and RETURNING checks and GR9/GR10's landing); `CodeLoadFaults` | `Register` and `RegisterModule` are `ProgramTable`'s public entries (shipped surface; the catalog is internal) |
| `Runtime.Values.CobolVarGroup` | `CobolVarGroup` (the §2023:8.5.1.12 activation-boundary carrier record, its accessors, the component stores and the structural operations); `VarComponent` (one component whole, so the carrier is ONE list and a structural operation moves each component once); `VarGroupConversion` (the conversion between two compatible layouts); `VarGroupComparison` (§2023:8.8.4.2.17); `VarGroupRunCodec` (the cell-window run); the internal `VarGroupGeometry` (where an atom lies in a carrier, the pair-plan and geometry caches), which the conversion and the comparison read; the layout kinds are `GroupLayoutKind` beside `GroupCompatibility`; national-unit padding is `NationalImage`'s. The dependency runs one way: conversion and comparison, then geometry, then `GroupCompatibility`, then `GroupAtom` | the emitted code calls the conversion, the comparison and the run codec through their `RuntimeRefs` members |
| `Runtime.IO.Store.PagedFile` | `PagedFile` (the state, the changing statement and the reservation); `PageIo` (the medium, the cache, the counters, every refusal); `StoreMints` (the generation last seen and the three mints); `StorePromotion` (the entry and R5's restart rule, CHECKPOINT, CLOSE, COMMIT and the UNACKNOWLEDGED rollback: the one part that knows the transaction trees); `StoreOpening` (creation with its undo, the OPEN's adoption rule and the fence); `StoreStatus`, `WorkSlotClass`, `Adoption`, `IoCounters`, `BoundaryAt`, `PageOrigin`, `Reservation`, `StatementBound`, `PageStatement` and `RejectedDescendant` one file each | `PagedFile`'s public operations are the entries its callers use; the engines reach the store's state through its internal `Pages`, `Mints`, `Promotion`, `Meta` and `SetState` |
| `Compiler.CompilationGroupBinder` | `CompilationGroupBinder` (`compiler.pipeline`) keeps the phase order, the session and `GroupTail`; the work and the rules are in `compiler.binding`: `SourceUnitForest`, `SourceUnitExtent`, `ProgramIdParagraphBinder`, `UnitDataBinder`, `ProcedureBindPass`, `ProgramNameVisibility`, `PointerRestrictionResolver`, `CompilationGroupRules`, `FileConnectorKeys`. `ValidationSchedule` is in `compiler.validation`, the layer of the passes it orders: `Screen` (before the bind), `EditionGate` (the terminal pass of `GroupTail`) and `Run` (after it), so the diagnostic stream has one order | `CompilationGroupBinder.Bind` → `BoundCompilation`; `ValidationSchedule.Screen` and `Run` |
| `Lowering.Emit.NumericRenderer` | the numeric visitor, which spells the answer; the carrier law is `Binding.Bound.NumericLanes`: `Combine` and `Power` choose the lane and `Additive`, `Product`, `NestedQuotient` and `LiteralPower` the exact carrier with its scale, digit bound and precision, read by the bound lane walk and by the visitor | `NumericLanes` answers the `NumericLane`, which the closed carrier of a rendered value answers too (`NumCarrier.Lane`, §8.5). The windowed decode is one: `NumericRenderer.WindowedNode`, whose intent (`WindowedRead`) picks a float window's carrier |
| `Binding.Procedure.Verbs.OperandBinder` and the operand binders | `OperandContext` and `OperandContextRules`; `LiteralOperandBinder` (the literals, the figurative constants, the words that name a literal); `OperandBinder` (a data reference as a sending operand: `ClassifyBareReference`, `FieldOperand`, the index-name readings, the class screens); `ReceivingOperandBinder` (`ResolveReceiving`, the one place a receiving identifier resolves, and what bars one); `ArithmeticReceiverBinder` (the resultant-identifiers and ROUNDED); `ArithmeticExpressionBinder` (the operators and the descent); `ArithmeticOperandScreen` (what §2023:8.8.1.1 and §2023:13.18.38.3 SR7 refuse of the operand found) | one accessor of `StatementBindContext` per class. `ClassifyBareReference` is the one classifier of a bare data reference (`BareDataReference`), and `FieldOperand` and the arithmetic binder's `RefExpr` are its two projections |
| `Binding.Model.DataItem` | `DataItem` (the node of the record tree: what the entry says and what one of its own fields answers); `RecordTree` (the walks: descendants, leaves, the variable-length, OCCURS DEPENDING and refused-description questions); `DataItemLayout` (the sizes of one item; a group's size and every offset are `RecordLayout`'s); `ImageCapability` (which character image an item has); `ExternalItem` (the external record, its name and identity); the identifier of a COBOL word is `CsNames`'; category and class questions are `ItemCategory`'s | `DataItem`'s fields, which have setters: the pass order, not the type, keeps a later phase from writing one. The members of `DataItemLayout`, `ImageCapability` and `ExternalItem` are C# extension members of `DataItem` |
| `Binding.Model.FileModel` | `FileModel` (the file control entry's and the file description entry's clauses, the record area's width and size bounds, the SAME-area peers); the record geometry is `RecordLayout`'s: the variable-length extent law, the GR8 record sizes and the out-of-line predicate are declared there alone, and `RecordLayout` calls no `FileModel` member. The area-sharing queries (`AreaFiles`, `SameRecordAreaPeers`, `StorageSharingFiles`, `OutOfLineRecordsOfArea`) are the next concern to have a type of its own | `FileModel`'s per-file facts (`RecordWidth`, `VaryMin` / `VaryMax`, `RecordSizeRange`, `RecordMax`) ask `RecordLayout` for each record's geometry |
| `Frontend.Preprocessor.CopyProcessor` | `CopyProcessor` (the COPY statement and the nesting driver); `CopyTextLocator`; `ReplacingMatcher` (§2023:7.2.3; R36); `ReplacingOperandReader` (the one reader and screen of the operand pairs of COPY and REPLACE); `ReplaceStatementProcessor` (the REPLACE statement: its states, scope and line map); `StatementCursor` (the text-word cursor of both statements); `ReplacingResultScreen` (the result rule of the text `ReplacingMatcher` makes) | `CopyTextLocator.FindCopybook` and `ReadLibraryText`; `ReplacingMatcher.ApplyReplacements`; `ReplacingOperandReader.ParseReplacingOperands` |
| `Binding.Procedure.Verbs.CallBinder` | `CallBinder` (the statement: its order, RETURNING, the exception phrases and the identification of the aliasing operands, which a function's activation shares); `CallTargetResolver` (the program a CALL names, and the readings of a program-name operand CANCEL shares: literal-1, the program-prototype-name, the category of identifier-1); `CallArgumentSpellings` (which format prints an argument as written, and the refusal of one it does not); `CallArgumentBinder` (one instance per USING phrase, because the phrase's mode carries over; one method per phrase); `CallOperandScreens` (SR3, SR22, SR23 of a bound operand); `CallConformanceScreen` (the operands against the callee's signature); `CancelBinder`; `GobackBinder` | `CallTargetResolver.Resolve` → `CallTarget`, or null and the statement the refusal binds to; `CallArgumentBinder.Bind` → the refusal, or null and the arguments |
| `Lowering.Verbs.SequentialIoEmitter` | `SequentialIoEmitter` (the I-O services every verb shares: the USE hook, the FILE STATUS store, RETRY and lock renders, the record-area store, the format-3 floor length); `OpenCloseEmitter`; `ReadEmitter`; `WriteEmitter` (WRITE and REWRITE); `ReleasedRecordEmitter` (the released record of WRITE, REWRITE and RELEASE and its SAME RECORD AREA availability, §2023:14.9.51.4 GR4); `FileRegistrationEmitter` (the connector registration) | each verb's entry is in its part. `ReadEmitter` owns the ONE READ record-landing protocol (`EmitRecordLanding`: the area store, then §2023:9.1.13.6 GR4b's '34' verdict; `EmitSuccessfulLanding`: the DEPENDING length and §2023:14.9.30.4 GR25's RELATIVE KEY store), which the sequential READ, the keyed READ and WRITE, and the SORT/MERGE USING and GIVING transfers call |
| `Runtime.Values.Numeric.CobolEdit` | `CobolEdit` (§2023:13.18.40 editing, and the simple insertion both forms use); `FloatEdit` (the editor of a floating-point numeric-edited item, §2023:13.18.40.4 GR13b) | every entry takes the item's picture analyzed once (`EditMask`, `FloatEdit.FloatMask`), a field of the module's `__EditMasks` class |
| `Frontend.Preprocessor.LogicalLineConverter` | the static `LogicalLineConverter` (the §2023:6.5 logical conversion in one pass, the format segments and the comment-entry paragraph helpers); it hands each segment to its format's classifier, `FixedFormConverter` or `FreeFormConverter`, and both feed the one `LogicalLineBuilder`, which owns the resultant lines, the latest logical line, the literal state and the program-text scan; `TextSite`; `CommentEntryText` | `LogicalLineConverter.NormalizeToFreeFormMapped`: the text with its origins |
| `Runtime.Control.CobolArgAdapt` | one type per file: `CobolPassMode`, `CobolArg`, `BoundaryItem`, `CarrierLanding`, `MoveLanding`, `MoveSending`, `PredefinedNullArgument`, `ICobolProgram`; one adapter per class of formal: `NumericArgumentAdapter`, `CharacterArgumentAdapter`, `GroupArgumentAdapter`, `ReferenceArgumentAdapter`, `AreaArgumentAdapter`; `ArgumentAdoption` (the omitted carrier and the refusal of an unreadable argument), `NumericCell` (the native cells and their images), `NumericLanding` (the COMPUTE of §2023:14.2.3 GR9 and GR10), `ArgumentSending` (the sending operand of GR9's MOVE), `ReturningDelivery` (the RETURNING item) | `CobolArgAdapt` keeps the emitted entries, whose names the boundary hash of `RuntimeAbi.pin` reads. The compiler selects the adapter (`ActivationCrossing.Of`): the emitted call names the entry of the formal's class, so no run-time selection exists |
| `Lowering.Emit.ConditionRenderer` | `ConditionRenderer` (the generated visitor's dispatch, the relation and the sign condition); `MembershipRenderer` (the level-88 test and the through-range tests); `ClassConditionRenderer` (the class condition) | the parts are composed lazily by `ConditionRenderer`; the visitor is `ConditionRenderer`'s and each leaf's rendering is its part's |
| `Runtime.Values.Numeric.CobolDec` | `CobolDec` (standard-decimal arithmetic); `DecUnscaled` (the arithmetic over a raw significand and exponent: digit counts and drops, trailing zeros, the scaled quotient, the integer square root, the transfer of a 256-bit value); `DecPower` (the equivalent arithmetic expression of `**` with its logarithm and exponential series, written with CobolDec's own operations) | the emitted entries are `CobolDec`'s |
| `Frontend.Preprocessor.TextManipulationDriver` | `TextManipulationDriver` (the entries of the text-manipulation stage); `TextManipulationRun` (one run over a text: the walk, the directives with state of their own); `LineSelection` (the IF and EVALUATE frames); `DirectiveEvaluator`; `DirectiveFragmentScreen` (the fragment parses and their gates); `DefineDirective` with `CompilationVariableTable`; `DisplayDirective`; `DirectiveDiagnostics` | `DirectiveEvaluator` gives an operand's value over the compilation variables; `LineSelection` answers whether a line is compiled |
| `Frontend.Parsing.CobolParserCoreBase` | `CobolParserCoreBase` (the ANTLR superclass: what a parse is given, counts and reports, and the predicate types it holds); `LookaheadPredicates`; `LocalePredicates`; `WordPredicates` (the one word-text comparison); `DeclaredNames` (what the declaration actions record); `EditionWordPredicates` (every predicate that reads the compile edition); `ContextSensitiveWordScreen`; `SpeculativeReadings` (the interpreter over a copy of the tokens); `ProcedureNameReadings`; the follow walk in `ParserGrammarFacts`, the token extents in `TokenSpan` | the parser holds one instance of each, because a pass has state (the declared names, a memo), and the grammar's actions call it by name (`{Lookahead.boolExprAhead()}?`, `{EditionWords.reservedHere("CRT")}?`); the superclass forwards nothing |
| `Lowering.EcCheckingEmitter` and the exception emitters | `ConditionRaiseEmitter` (the processing of a condition set to exist, for every raise site and the selector call); `EcCheckingEmitter` (the guard of a statement under checking and its landings); `CheckingScopeEmitter` (the ONE save and restore of the run-time checking flags); `OperandEvaluationEmitter`; `DeclarativeDispatchEmitter` (the whole USE machinery, (18)); `RaiseStatementEmitter` (RAISE and RESUME) | they read the element's declaratives and EC facts from `EmitContext.Element` (the `ElementEmissionScope` seam), and `EcState` keeps what is run-unit lifetime and the statement's checking state with the questions of it |
| `Runtime.IO.FileConnector` | `FileConnector` (the base of the three organizations: the OPEN and CLOSE flow, the §2023:9.1.13 status register, the read-position guards, the file lock and sharing posture, the medium's coded character set); `OpenModeMachine` (whether the connector is open, the mode it is open in or an OPEN attempts, the USE-declarative statement mode, and the one §2023:9.1.13.7 logic-error table that every organization's READ, START, WRITE, REWRITE and DELETE guard, the base's OPEN and CLOSE and the registry's CLOSE, UNLOCK and DELETE FILE ask); `RecordArea` (the width, the RECORD VARYING bounds, the maximum size, the national category and the DEPENDING phrase, the current record, and the one fit, trim, fixed form and stored image) | the connector owns one of each (`Modes`, `Area`), and neither sets an I-O status nor reaches the medium |
| `Lowering.DataDivision.GroupImageCodec` | `GroupImageCodec` (the run-time AsImage / FromImage faces and the variable-length carrier); `BitImageCodec` (static: the USAGE BIT faces and a run's slice, and the one §2023:8.5.1.6.3 placement both the face and the seed compose over); `ImageInitializer` (the compile-time seed), reached through `FieldInitializer`, `GroupValueSlicer` and the `DataEmitter` facade | the carrier's rules are runtime operations both lanes call: the component stores of `CobolVarGroup` and the layout builder `CobolContiguousLayout.Of` |
| `Binding.Procedure.Verbs.EvaluateBinder` | `EvaluateBinder` (the statement); `EvaluateSubjectBinder`; `WhenPhraseBinder`; `EvaluateOperands` (the one bare-operand classification and operand bind both sides share) | `EvaluateOperandCombinations` pairs subjects and objects |
| `Lowering.Verbs.SortEmitter` | `SortEmitter` (SORT format 1 and MERGE, two phase lists over one frame, because they share the association, the FILE-OPEN tests and the statement body with its termination landing, and an INPUT or OUTPUT PROCEDURE is one bounded dispatch of it); `SortTransferEmitter` (the implicit USING and GIVING transfers); `ReleaseReturnEmitter`; `SortKeyEmitter` (keys and collations); `TableSortEmitter` (the table SORT) | `SortEmitter.EmitSort` and `EmitMerge` |
| `Validation.FlagConformancePass` | `FlagConformancePass` (the one walk, the source elements, FLAG-02 and the statement rules of FLAG-14); `ValueClauseFlagRules`; `FileStatusFlagRules`; `Flag85Rules`; `NativeArithmeticFlagRules` | `FlagContext`: the `FlagState` fold, `ResolvedOperands`, the element's procedure state and the one report |
| `Binding.Procedure.Verbs.SortBinder` | `SortBinder` (SORT, RELEASE, RETURN); `MergeBinder` (MERGE); `SortMergePhraseBinder` (the KEY, COLLATING, USING, GIVING and procedure phrases and the file screens both verbs state, once) | `SortKeyAdmission` |
| `Runtime.IO.IndexedConnector` | `IndexedConnector` (the access modes and the statements); `IndexedStore`, over the shared `KeyedStore` (the prime tree and one composite tree per alternate key) | the store's find, insert, remove and ordered scan by key |
| `Lowering.Verbs.ReportWriterEmitter` | `ReportWriterEmitter` (INITIATE, GENERATE, TERMINATE, SUPPRESS and the USE BEFORE REPORTING selectors); `ReportSectionEmitter` (declares and builds the engines and groups); one type per clause, `ReportLineEmitter`, `ReportPresenceEmitter`, `ReportVaryingEmitter`, `ReportControlEmitter`, `ReportSumEmitter`, over `ReportClauseEmitter` (the ONE rule of a clause operand's evaluation, which all five apply) | `ReportSectionEmitter.EmitReportMembers` and `EmitReportConstruction` |
| `Lowering.Verbs.MoveEmitter` | `MoveEmitter` (the MOVE statement: receivers, overlap stores, zero-length routing, the GR9 group move, element moves); `ElementaryMoveConverter` (the one elementary MOVE conversion that INITIALIZE, Report Writer, INVOKE and CALL share; the implicit COMPUTE's rounding and raising is an explicit option of `Convert`); `MovedRecordBuilder` (the §2023:14.2.3 GR9 record a MOVE fills at the activation boundary) | `ElementaryMoveConverter.Convert`; `MovedRecordBuilder` |
| `Binding.Procedure.Verbs.InitializeBinder` | `InitializeBinder`; `InitializeCategories` (the item and slice category rows, as data); `ReplacingPhraseBinder` (the REPLACING phrase and its SR3/SR4/SR6 screens) | `ReplacingPhraseBinder` gives the REPLACING phrase node |
| `Binding.Procedure.ProcedureTableBuilder` | `ProcedureTableBuilder` (the pc space, sections, declarative scopes and procedure-name resolution); `UseStatementBinder` (a USE statement's trigger scope with the SR7/SR8/SR9/SR14 repeat screens); `DebugDeclarativeResolver` (the USE FOR DEBUGGING subjects and targets) | the procedure table it returns (pc index → range) |
| `Runtime.Intrinsics.DateTimeFunctions` | `DateTimeFunctions` (calendar arithmetic and the emitted entries, (3)); the internal `DateTimeFormat`, `DateTimeFormatter`, `DateTimeParser` and `NumericTimeForm` | the emitted entries are on `DateTimeFunctions` |
| `Binding.Procedure.StatementBinder` | all in Binding/Procedure: `StatementBindContext` (the composition root: one instance of every binder, and the unit facts only they read); `StatementBinder` (`BindStatement`, its dispatch, nested blocks, implicit statements); `ProcedureDivisionBinder` (a program's and a method roster's one pc space); `StatementSite` (the one `IStatementSite`: the position temporary, the occurs-depending pin); `ClauseOccurrenceBinder`; `GatedMessageTagScreen` | `StatementBindContext`, passed to the verb binders beside `BinderContext`: `BinderContext` answers what is in scope and where binding stands, `StatementBindContext` who binds what. A binder that asks no other binder takes `BinderContext` alone |
| `Lowering.Emit.OperandCharacters` | `OperandCharacters` (the character text of an operand), over `FieldCharacters` (its field arm, which needs the unit's tree and nothing of the numeric renderer); `RecordAreaImage` (with `AreaUse`) beside the input-output, sort, messaging, communication and debug emitters; `StorageImage` (the storage bytes, the group-move sender, the representation-by-usage codec); `FunctionDeviceText` (the §2023:14.9.11.4 GR1 device form of a function's value) | `RecordAreaImage` over a Place and an `AreaUse`; `StorageImage.GroupMoveSender`; a non-zoned windowed leaf's text decodes through `NumericRenderer.WindowedNode`, the one windowed reader |
| `Frontend.Pipeline.FrontendDriver` | `FrontendDriver` (the composition); `ImplicitOpFixedPoint` (the §2023:14.9.28.4 GR14 implicit-op fixed point) with `EndPerformLocator` and `OpenStatements`; `TextStages` (the comment-entry fixed point and the text stages); `GroupParse` (the lex-and-parse stage with the post-lex screens); `DebuggingLineSyntax` (the §1985:VI.7.3 debugging-line both-ways rules); `FrontendOptions` (the one immutable options record); `FrontendResult` (tree or null, the line map, the directives, the areas, the copy names, the listed pass), returned from every exit of `Parse`, beside the one decision `DebuggingModeUnits` the tree carries | `FrontendDriver(FrontendOptions).Parse(path, diagnostics)` returns `FrontendResult` |

### 8.4 Grammar structure

**The files.** One lexer grammar, `Grammar/Core/CobolLexer.g4` (the modes `PICMODE` and
`COMMENT_MODE` beside the default, the channels `ABSENT_DEBUG_LINE` and `EMBEDDED_BLOCK_TEXT`); one parser grammar,
`Grammar/CobolParserCore.g4`, which holds the compilation-group skeleton (`compilationGroup`, `programUnit`, `nestedProgram`,
`endProgramHeader`) and the import list and nothing else; and its fragments under `Grammar/Core/`. **One fragment per division or
facility:** a grammar rule lives in the fragment of the clause or statement whose general format defines it, so the
`spec-grammar-conformance` audit's address space (clause → rule) equals the file layout (clause → fragment).
- `CobolIdentification` (§11), `CobolEnvironment` (§12, the SPECIAL-NAMES paragraph included, because §2023:12.3.1 lists it as a
  paragraph of the configuration section), `CobolData` (§13), and `CobolProcedure` (§14's division header, declaratives, sentences,
  the statement dispatcher, the shared arithmetic rules and the nucleus verbs).
- `CobolControlFlow`, `CobolIO`, `CobolOO`, `CobolReportWriter`, `CobolScreen`, `CobolValidation` and `CobolCommunication`: a facility each.
- `CobolExpressions`: the expressions and conditions, and the identifiers ("Additional forms of reference are identifiers and
  condition-names", §2023:8.4.1).
- `CobolWords`: generated from `tests/version-matrix/cobol-words.json` by `scripts/gen-cobol-words.ps1` and committed as a build
  INPUT, single-sourced with the lexer word set.

The parse arm of §8.3 (6) dispatches by the same fragments.

**Edition reads in the grammar: a rule over bodies, not a list of spellings.** Most semantic predicates are lookahead
disambiguation (`{Lookahead.boolExprAhead()}?` …). **The rule:** EDITION STATE is the
parser's `Edition` (`CobolParserCoreBase.Edition`, whose getter is `internal` so that nothing outside the
front end can read it, and which the front end sets to the
compile edition for the program and to whatever edition a fragment parse is given), any `EditionInfo` value (a
parameter, or a fixed one: `DirectiveExpressionFragment` parses every directive expression at
`EditionInfo.Latest` on purpose and gates the `>>` facility separately, so "the compile edition" is not what every
parse reads), and every lexer field the front end primes from one
(`_caseMappingEdition` and `_reservedNonNames`, set by `TokenRetypes.PrimeLexer` from `edition.Year` and from
`ReservedNonDataNames(edition, …)`). An EDITION READ is a member of `CobolParserCoreBase` or of a predicate type it holds (`EditionWordPredicates` above all), of a
committed `CobolParserCore` partial or a parser grammar's `@members`, of the lexer's hand-written superclass
`CobolLexerBase` (`Parsing/CobolLexerBase.cs`: the lexer has the parser's shape, `superClass` in
`CobolLexer.g4` and no `@members`), any lexer `@members` and its partials, or of the retype stage (`TokenRetypes`, which primes the lexer and decides the re-lex) — a member of a
type NESTED in one of these included, since a nested type reads its container's protected state through an instance,
and a member of a type in `src/` DERIVED from one of these (transitively, from the base lists), since a subclass reads
the protected `Edition` getter and calls the protected reads through `this` —
whose body reads edition state or calls another edition read, to a fixpoint; an edition-read SITE is any parser or
lexer predicate `{…}?` or action `{…}` body, any lexer override (`NextToken`, `Emit`), any parser listener, any
retype-stage member, or any front-end DRIVER member that hands edition state to a lexer or parser or decides a
re-lex from it, that calls one, names edition state itself (`{Edition.Has(2014)}?`, a primed lexer field) or passes
edition state on. Those drivers are ONE mechanism: `Parsing/CobolTokenStream.cs` is the one
preparation of a token stream and its parser — `CobolTokenStream.Lexer` primes every lexer (`PrimeLexer`),
`CobolTokenStream.Parser` hands every parser the edition, `CobolTokenStream.Prepare` runs the post-lex steps in their
one order (debugging lines, ZERO, the §2023:8.9 retype), `CobolTokenStream.ParsePass` is the one whole-group parse pass
(first under `BailErrorStrategy`, then the authoritative pass under `CobolErrorStrategy`, whose listeners are the
reading's and the gate's offender witness), run only by the gate loop `ReservationGateRewriter.ParseToFixpoint`,
and `CobolTokenStream.UntilLexStable` is the one re-lex loop (`LexesDifferentlyFrom`) — and the whole group's parse (`GroupParse`), the fragment
parser's entries (`FragmentParse.Parse`, `ParseTokens`, `ParseUnit`) and the keyword probe
(`CobolKeywordTokens.LexProbe`) each call it. Names play no part, so a read under a new name, in any of the three stages, is
an edition read the day it is written.

**What an edition read may decide: word status, and nothing else.** A word that is a user-defined word in an earlier edition must
still parse as one there, which the superset parse cannot avoid, so a read answers whether a word is reserved at this edition, how
it is spelled there, or which of two readings the words have there. A construct is never gated by the parse: the union grammar reads
it and `VersionConformancePass` names its edition (D7). The predicates of the parser that read the edition are the members of
`EditionWordPredicates` (`reservedHere`, `keywordContinuesHere`, `gatedWordFreeHere`, `bareVerbStatementHere`,
`screenPositionAhead`, `retryPhraseHere`, `performLocationPhraseHere`, `pointerOperandHere`, `conditionalPhraseAssociates`…, and the
action `gatedDeclaration`), each with its reason in its doc comment; no grammar file names `Edition` itself. The lexer's reads are
`CobolLexerBase`'s `ApplyEditionSpelling` (the Annex C spelling) and `PreviousTokenCouldBeDataName` (the subscript trigger), and the
retype stage's are `TokenRetypes.PrimeLexer` and `LexesDifferentlyFrom`.

**What ANTLR's import rules give and withhold, and the design's use of each:** a parser
grammar may import parser grammars, their rules merge, the importing grammar's rule wins over an imported one of the
same name, and imported fragments may reference each other's rules. When
two IMPORTED grammars define the same rule, ANTLR keeps the first one it finds, depth-first in import order, in silence. So
no rule name is defined in two grammar files, and a duplicate is never decided by file order
(`GrammarRuleUniquenessDriftTests`). A lexer grammar's import
appends the imported rules after the importing grammar's own, and the lexer's precedence among equal-length matches
follows rule order, so a split lexer would move token precedence with the import order; **the lexer stays one grammar**.

**Kept:** no left-edge semantic predicate in a lexer mode; a new edition read under any name (a new spelling, a new
`reservedHere` site, a new member, a new action or listener call) is a member of `EditionWordPredicates` with its word-status
reason; `Generated/` is a build output, never committed, regenerated by the csproj's
`EnsureGeneratedFiles` target whenever any generation input is newer; the generated `CobolWords.g4` is committed because
it is an input, single-sourced from its JSON. An argument of INVOKE is the CALL statement's own rules (`callByReference`,
`callByContent`, `callByValue`), which `CobolOO` references in `CobolProcedure`.

### 8.5 Closed hierarchies → C# 15 `closed`

**The roots.** Nine `[BoundNode]` roots have generated exhaustive visitors (`BoundVisitorGenerator`,
`WiseOwl.Cobol.Compiler.SourceGen`): `BoundExpr`, `BoundOperand`, `BoundBoolExpr`, `BoundCondition`,
`BoundStatement`, `BoundPerformControl`, `BoundSetTarget`, and the expansion steps `InitializeAction` and `ValidateStep`. Hand
dispatch over a leaf (`case Bound…`, `is Bound…`, `Bound… =>`) is used beside the visitors where a rule asks about one kind of
node. The other closed hierarchies of the model are listed below, and **the numeric carrier is one too**: `NumCarrier`
(`Lowering/Emit/NumCarrier.cs`), six sealed cases under a `closed` base, is what a rendered
value (`NumX(EmitExpr Node, NumCarrier Carrier, EmitExpr? WithPrecision)`) is held on.

**The generator's two outputs.** `BoundVisitorGenerator` emits two things from each
`[BoundNode]` root. (a) The **dispatch**: the `I{Root}Visitor<T>` interface and the `Accept<T>` switch. (b) The **structural walk**,
`BoundStatementTree`: `StatementChildren` (the statements nested in a statement) and `OwnValueParts` (every
`BoundExpr`, `BoundCondition`, `BoundOperand` and `BoundBoolExpr` a statement holds directly, read from EVERY property
of every case through the semantic model), which walks THROUGH the container roots
`BoundPerformControl`, `BoundSetTarget`, `InitializeAction` and `ValidateStep` by the generated `Parts_<root>` helpers,
a single one, a list of them or a helper record holding one. A container root holds no nested
statement, by decision: the one that holds a `BoundStatement`, `InitializeStore`'s implicit `BoundMove`, is the meaning of
the one INITIALIZE statement (§2023:14.9.20.4 GR4), whose validity is asked of its REPLACING phrase (§2023:14.9.20.3
SR4), so `StatementChildren` does not enter it and no walker gates an expanded receiver as a written MOVE. A derived answer over an
expansion is an abstract method every leaf overrides (`InitializeAction.Receivers`, `ValidateStep.Elements`), a method
so that no walk reads it as state. Beside them is `ValueChildren` (the value nodes a
value node holds directly, the same read of every property, through lists, helper records and value tuples), which
`BoundValueWalk.SelfAndDescendants` recurses over: the ONE walk the EC operand declarations ask. The report
description a GENERATE or TERMINATE holds by reference is a cyclic model the generator does not enter; `ReportValueWalk` walks it once per node
and `StatementRaiseDeclarations.OperandRaisableNames` reads it beside `OwnValueParts`.
A node that is a LAYER of one written statement (`BoundSequence`, `BoundImplicitSeries`, `BoundEcChecked`, `BoundActivationSite`, `BoundReceiverBrackets`, `BoundDebugTriggered`) says so
itself: it implements `IBoundStatementLayer` (`Layered()`, the statements it holds in the order they are executed, and `MapLayered`, its rebuild). A walk that asks something of the
written statement (`BoundReferences`, `DebugTriggerPlanner.Leaves`, `EcNameSetBinder`, `StatementRaiseDeclarations.DeclaredRaisableNames`) goes through that interface and names a layer
only for a policy of its own, so a new layer is covered by its declaration.
The third part of (b) is `BoundOperandWalk.Members`: the STATE of every node of the operand model (the
bound namespace's types and the kinds of the bases marked `[OperandModel]`: `Place`, `AccessPath`, `AccessSegment`,
`Position`, `WindowCoding`, `AllCount`, `OffsetTerm`), every instance field over the base chain, own type first, an
auto-property's backing field read through its property, handed one value at a time to a caller's policy (a struct
`IBoundMemberVisitor`) with the type its position declares, the policy asked before each held list is entered (an
implicit-operand node names a whole list, MOVE CORRESPONDING's pairs). Its shape rule is decided from the declared types, once: a value tuple's elements, a list's
elements (`TryListElement`, the one collection rule the three walks share), never a scalar or a value no model type can
stand in; a field the walk cannot read that can hold a model value, or a collection of another shape, is an `#error`.
`BoundReferences` (the USE FOR DEBUGGING, USE BEFORE REPORTING and listing reference reach) is the reference POLICY over it
and holds no walk of its own; it does not read the fields by reflection, which would enter shapes the generated walks do not.
Beside it, over the same members and the same shape rule, `BoundOperandRewrite.Members` rebuilds a node: each value is handed to a
policy (a struct `IBoundMemberRewriter`) that answers the value to hold in its place, and the node is rebuilt with `with` when one comes
back changed (a list rebuilt only from its first changed element, a tuple element by element). A node whose invariants a `with` cannot
keep (no record, a private constructor, a member derived from the others when the node is built, as `BoundMove.Stores` is) throws when a
member comes back changed, never keeps a stale one; the policy rebuilds such a node itself (a `BoundMove` through its constructor, as
`BoundMove.Retargeted` does) or refuses the rewrite. `ValidateDefaultReads` (§2023:13.18.17.4 GR1's default reads inside a VALIDATE
condition) is the policy that uses it, with `BoundReferences`'s notion of a reference.
The EC-ARGUMENT-FUNCTION facts of a statement (§2023:15.3 AR14) are read off (b) (`StatementRaiseDeclarations`). A switch is total
over CASES, not over a case's FIELDS: the day a
statement record gains an operand property, a hand switch misses it and `FUNCTION LOG10(0)` there raises nothing —
a rule corrected in one arm. So (b) is never hand-written: it is generated from the type structure for every root,
and `[BoundNode]` is the marker of the walk's roots, whatever mechanism dispatches over that root.

**The answer of a name identification is typed by its request, not by a hierarchy (§8.3 (10)).** The symbols a
written name can denote (`ConstantDef`, `FileModel`, `ReportModel`, `ProgramPrototype`, a configuration-section definition, a
candidate set, ...) share no base and are never dispatched over as one sum: a position asks ONE class and reads ONE type. So they
are neither a `closed` hierarchy nor a union; the class token `NameClassOf<T>` carries the answer's type and `Identify<T>` returns
it. The one sum among them is the procedure-name's answer (a paragraph, a section, or the candidates of an ambiguous reference),
which is the `closed` record `ProcedureIdentification` with three cases (`IdentifiedParagraph`, `IdentifiedSection`,
`AmbiguousProcedure`), answered by `SymbolTable.IdentifyProcedure` and switched over by its one reader
(`ProcedureTableBuilder.Identified`) with no default arm.

**The mechanism: C# 15 `closed`, not unions (owner decision, kb/Work PB6168).** C# 15 has two features for this:
the `closed` class modifier and union types. `closed` fits these hierarchies:
- A `closed` class is implicitly abstract, and its direct subclasses must be in its own assembly. A `switch` that names
  every direct subclass is exhaustive with no default arm, and one that misses a subclass draws CS8509, which this
  repository's `TreatWarningsAsErrors` makes an error.
- The emitted type stays abstract and gains `System.Runtime.CompilerServices.IsClosedTypeAttribute`. Roslyn's symbol
  API (5.12) reports it `IsAbstract` and `IsClosed`. So `BoundVisitorGenerator`'s root and case predicates, the walk
  (b) and the `IsDerivedFrom` classification all read a `closed` root exactly as they read an abstract one.
- A union is a wrapper struct that boxes its case and whose `default` holds null, and adopting one for a `[BoundNode]`
  root would change the generator. Unions stay a candidate only for a sum whose cases share
  no base type.
- `closed` covers DIRECT subclasses only, so an abstract intermediate level (`PlaceDecorator`, `CellWindowCoding`,
  `RootSegment`) is `closed` itself for a switch to be exhaustive through it.
- A `closed` type cannot be declared in a `netstandard2.0` project (the compiler-required attributes are missing there).
  `WiseOwl.Cobol.Compiler.SourceGen` only READS these symbols, and every hierarchy here is in a `net11.0` project.

**What is closed.** In the model: the nine bound roots and `BoundEoOperand`, `Place`, `PlaceDecorator`, `PlaceCursor`,
`WindowCoding`, `CellWindowCoding`, `AllCount`, `AccessSegment`, `RootSegment`, `ContainerAnchor`, `Position`, `StorageForm`,
`FormalCarrier`, `KeyNameReading`, `OmittedProbe`, `ReportFieldSource`, `ReportEntryFamily`, `TableSortStorage` and
`ReceiverBracketKey` among them; in the compiler `ConfigurationSource`, `ProcedureIdentification`, `BareDataReference`,
`ConstructGate`, `RepositoryOrigin`, `SymbolAttributes` and `CursorFollowingVisitor`; in the lowering `NumCarrier` and
`FunctionRecipe`; in the front end `CompileTimeArithmetic`, `CobolLexerBase` and `CobolParserCoreBase`; in the runtime the internal
`MessageEndpoint`, `PointerImage.ImagedEntry`, `KeptHandleGiveBack`, `KeyedStore`, `TransportEvent`, `PeerFrame`,
`ProtocolAction` and `ProtocolEvent`.

**What is left open on purpose:** `NameClassOf` (its case `NameClassOf<T>` is generic, and a
closed base must name the type parameter, CS9383); `MethodLocal` (the lowering derives its own kind, `CSharpLocal`, and a closed root
in compiler.model would name it, an edge the layers forbid); `RegionLocks` (the unit tests derive host seams from it, CS9382);
and every public runtime type (the runtime ABI: emitted programs derive from `CobolObject`, and the connectors and
collations are its surface).

**The rules of a dispatch over a closed root:**
- A `_ => throw` arm the compiler proves dead is not written, so a forgotten case is a compile error (CS8509). An arm that throws
  stays where the switch is over a partial function, an enum (whose unnamed values a switch
  cannot exclude) or a guarded arm, and so does the `default: throw` section of a switch statement, which C# never checks for
  exhaustiveness.
- A SILENT default over a `closed` root (`_ => place`, `_ => false`, `_ => null`) is the same defect with no throw to
  show it: a dispatch whose answer is a question about the run-time ADDRESS (what to freeze, what evaluates, which guard
  applies) names every kind, so `ItemIdentification.Freeze`, `ItemIdentification.EvaluatesBesidesItsAddress` and
  `PlaceFacts.RootGuard` name the decorators and the kinds with no run-time address (the special registers, the report
  counters, a level-66 alias) by name, and a new `Place` kind fails to compile in all three at once.
- The `[BoundNode]` visitors stay. Their dispatch (a) is exhaustive by generation, and converting the visitors
  to switches is a separate change that a measured need must justify.

**The numeric carrier is closed.** A rendered value (`NumX`) is a node and its `NumCarrier`: `ScaledCarrier`, `UnsignedWideCarrier`,
`WideCarrier`, `ExactCarrier`, `SdidiCarrier` or `Binary64Carrier`, each with the facts it has and no others (a scale and a digit bound on the first three, a precision
where the operands' differs or is known, `Approximate` on binary64 alone). A value on two carriers is not representable, and a dispatch over the carriers is a
total switch, so a missing arm is a compile error (the defect class of PB2: one rule corrected in one arm). ⛔ The cases ARE the bound layer's
`NumericLane` (`NumCarrier.Lane`: Int128, wide, run-time exact,
SDIDI, binary64, an engine's approximation, with the unsigned-wide form as the Int128 lane's unsigned container), never a
third carrier vocabulary. The bound layer has one: `FunctionValueLane` has no second walk and no
`CarrierKind` enum, so the walk of `NumericLanes.LaneOf` states every node's lanes and the carrier the intrinsic intake reads
it on (`NodeLane.Intake`, an `IntakeCarrier` over `NumericLane`). The two exact intermediates (`WideCarrier`, `ExactCarrier`) are the renderer's own: it settles them before a consumer
reads the value, and a consumer's switch refuses them by name (`NumCarrier.Unsettled`).

### 8.6 What is given

Not reopened by §8: the owner-approved `DESIGN-external-repository.md`; the text model (R51, R52, R53; `FILES_DESIGN`
D29); the subsystem designs whose seams §8.1 formalizes (`PIPELINE_DESIGN` D1 and D7; `DESIGN-codegen-backend` §2.2 and §2.3;
`DESIGN-backend-abstraction` §1 and §2.3, which §8.3 (9) implements with its catalogue named `RuntimeMembers`, because the
external-repository design owns the name `RuntimeAbi`; `DESIGN-binder-bound-tree` §3.1;
`DESIGN-runtime-library` §2; `DESIGN-edition-framework` §2.1; `DESIGN-version-conformance-pipeline` §1.1); every
owner decision R00–R69; the four-edition mission (D13) and
typed-native data (no byte substrate). The back ends stand behind the `CodeGenBackend` seam; §8.1's refusal of
`codegen → binding` and §8.3 (1), (4) and (9) are what make that true for
the backend's input and for the runtime surface.

### 8.7 The shape of a restructuring change

A restructuring change is one mechanism and one kind of change (§3), proven by §4. It runs between fix-lane changes (§2) unless its
note's `blocked_by` names a prerequisite. "Leaves first" is the ORDER to prefer, never a gate.

**The file-set partition.** A note names the files and members it edits (its structured sites). Two changes that edit the same
member of a file are ordered by git, and the change that lands second resolves the
conflict (§2). Two changes on different members of one file run side by side, and git's three-way merge combines them.

**The test-only judgment.** A product member only tests use is one of three things: (a) **a table's enumeration** (`All`, `Rows`,
`Catalog`, `Owners`…) is KEPT: a
STATIC read-only collection field or property, never a string, is a table's rows, and a get-only `*Count` whose whole
getter is the `Count`, `Length` or `*Count` of its own type's field or property is its size; an instance collection, a
counter field and a computed count are judged by (b) and (c); (b) **a seam that exists for observation**
(`ResetForTests`, `ClearCache`) moves to the test project as a helper over product state where the product allows it, and is otherwise
renamed to say it is a seam; (c) **the rest is dead product code a test keeps alive** and is deleted with the tests that
test only it.
