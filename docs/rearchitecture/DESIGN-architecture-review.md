# DESIGN — The comprehensive architecture review and restructuring (kb/Work PB1754)

> **Status: DESIGN. §8 is the approved target architecture and binds every restructuring change; §2–§4 say when a change
> runs, what kinds there are and how one is proven (kb/Work PB7241).** The owner asked for "a full, 100%, end-to-end, architectural review
> of the entire COBOL compiler codebase, grammar and C# lexer/parser/code generator. Everything", using the latest
> review techniques, to eliminate duplicate code, refactor god classes, and refactor the file-system layout, file
> names and classes as necessary, following proven architectural designs. All C# is to use the latest .NET and C#
> features, upgrading the SDK if necessary. This is the **comprehensive pass** that `PROMPT.md` §4 requires "once
> the design has settled". This document is the plan it follows (kb/Work PB1754).

## 1. Scope

**In scope: every source artifact of the greenfield compiler.** Measured at `47d200326`:

| Area | Where | Size |
|---|---|---|
| Compiler (binding, validation, lowering, code generation, OO) | `src/WiseOwl.Cobol.Compiler` | ~103,600 lines, 253 files |
| Runtime | `src/WiseOwl.Cobol.Runtime` | ~39,200 lines, 141 files |
| Front end (preprocessor, lexer/parser drivers) | `src/WiseOwl.Cobol.Frontend` | ~12,600 lines, 71 files |
| Editions and the diagnostic registry | `src/WiseOwl.Cobol.Editions` | ~7,900 lines, 21 files |
| Source generator, CLI | `src/WiseOwl.Cobol.Compiler.SourceGen`, `src/WiseOwl.Cobol.Cli` | ~700 lines |
| ANTLR grammars | `src/**/*.g4` | ~8,600 lines |
| Tests, scripts, hooks, CI | `tests/`, `scripts/`, `.github/` | layout and duplication only (§5.6) |

**Out of scope:**
- **The legacy engine** is deleted and never refactored.
- **Behavior.** No change to any compiled program's output, any diagnostic, or any conformance verdict. A defect the
  review finds becomes a `kb/Work` note and is fixed in the normal fix lane, never inside a refactor (§3, §4).

## 2. When restructuring runs

Restructuring runs between fix-lane changes, at any time. §8 is the approved target (R1, owner decision) and binds every
restructuring change. Two changes that edit the same member of a file are ordered by git: the second rebases on the
first and resolves the conflict. There is no quiet-lane hold and no phase gate before a change. Leaves
first (runtime values, then editions, the front end, binding and code generation) is the order to prefer, so each move
has a stable base and renames land before extractions in the same area; it is never a gate. An external-repository
slice whose RESULT a note needs is named in that note's `blocked_by`.

The plan's earlier phases are history: R0 measured the code and R1 produced §8. The findings already filed are the work
list, the `kb/Work` notes of the `PB1754` and `PB2119` clusters.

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
- **Today:** `net11.0`, C# 15 (`LangVersion` 15); `global.json` pins SDK 11.0.100 with `latestMinor` roll-forward.
- **Target: the latest STABLE .NET and its C# when the upgrade is made.** If .NET 11 is GA by then (its usual November
  release), that is `net11.0` with C# 15. Moving to a preview SDK is an owner decision (kb/Work PB1754), never a default.
- **The one named exception:** `WiseOwl.Cobol.Compiler.SourceGen` targets `netstandard2.0` because Roslyn hosts
  generators on it. That is a real consumer, and it stays.
- **Features applied analyzer-first** (`brent-tools:dotnet-engineering`, "Modernizing an existing codebase"):
  - primary constructors; collection expressions; the `field` keyword;
  - extension members (C# 14); `System.Threading.Lock`;
  - `params` spans; frozen collections for static tables;
  - `[GeneratedRegex]`; span-based parsing on hot paths;
  - `required` members; pattern matching over type tests.
  Each is one Modernize change (§3), proven by §4.

**.NET 11 and C# 15** (owner decision):
1. **C# 15 `closed` hierarchies: adopted** (owner decision, kb/Work PB6168; §8.5). The C# 15 features were evaluated
   against this codebase that day. `closed` gives the bound tree and the binding model's hierarchies compile-time
   exhaustive switches with no change to the generator. Union types are a candidate only for a sum whose cases share no
   base type. Collection-expression arguments, extension indexers, labeled `break`/`continue` and non-virtual static
   interface members were measured as giving this code nothing, and memory safety is preview only.
2. **.NET 11 JIT improvements**, for the compiler's own throughput and for the generated programs.
   - They are adopted only on a MEASURED gain in compile throughput, net11.0 against net10.0
     (`brent-tools:performance-diagnosis`).
   - A regression blocks the upgrade, however the release notes describe it.

**Analyzer rules decided once, with no wave:**
- **CA1062 (validate arguments of public methods) is off** in `src/.editorconfig` for every product assembly.
 `Nullable=enable` is the null contract: the compiler checks every caller of a non-nullable
  parameter, and a parameter that may really be null is annotated instead. A `ThrowIfNull` guard would be a second,
  run-time null mechanism on hot paths, so no change applies the rule's code fix. Whether a flagged member should be
  public at all is a separate visibility question.

**Considered and set aside** (measured):
- **Runtime-native async.** Only 2 files of the current compiler use `async`/`await`, so there is little to gain.
- **NativeAOT for the CLI.** The compiler runs Roslyn in-process and loads the assemblies it emits, and NativeAOT
  supports neither. AOT-publishing a compiled COBOL program would be a separate feature, not part of this review.
- **SIMD for packed and zoned decimal.** Those bytes exist only at the file boundary, so it is only a candidate if
  profiling shows that codec is hot.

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

## 7. Owner decisions (tracked in PB1754, never here)
When to start; whether a preview .NET SDK is acceptable; whether project and assembly names may change (the NuGet id
`WiseOwl.COBOL` is public); and whether the tests/ layout is in scope. **Decided:** restructuring runs between fix-lane
changes as §2 states; the SDK question trails zero GAP; names may change; tests/ is in scope; the legacy delete runs
now; Delete is a kind of change; and a restructuring change is proven as §4 states (kb/Work PB7241). Zero GAP stays
v1.0's conformance half.

## 8. Target architecture (R1)

> **Status: approved by the owner** ("Yes, approve and land"). It is the target every restructuring change executes
> against (§2, §3). Its numbers about the code are dated facts: unless another commit is named, they were measured by
> R0 at commit `79a4b6c58`, whose findings carry the `R0-nnnn` ids; a count marked *text scan, provisional*
> came from a text scan. Every claim about COBOL cites the standard (`cite.py --check`). **This section holds shapes
> only**: the work (each change's order, blockers and sites) is the `kb/Work` notes that cite it.

What R0 measured at `79a4b6c58`, in one line: 2,087 types (1,413 authored) in 6 product projects; 52 god-class
candidates; 206 namespace-to-namespace edges across 34 authored namespaces; 9 clone families; 219 unreachable members
in 71 families and 1 unreachable type; 266 test-only members in 64 families and 3 test-only types; 15 dead artifacts;
234 findings. They are filed as notes: the leaf findings as Delete, Move/rename and Unify notes, and the 52 god-class
findings as Extract notes (one per finding, from §8.3's shapes). Other notes name the later steps of the seven designed
extraction orders of §8.3 and the designed changes no R0 finding names (the removals of §8.1's tolerated rows and
the report models' parse-context extract they need, the bound tree's file split, the grammar regroup of §8.4, the NumX
re-model of §8.5, the four namespace-root flips of §8.2). The 67 test-only findings are judged by the rule of §8.7.

### 8.1 Layers and allowed edges

**The layers, as the code is.** The plan's list (Editions → Frontend → syntax tree → Binding → bound tree →
Validation → Lowering → CodeGen → Runtime) holds on main with three refinements. (1) **Lowering is a layer of its own,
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
| 0 | `runtime` | `WiseOwl.Cobol.Runtime` and every `WiseOwl.Cobol.Runtime.*` namespace (`.Collation` with `.Cache`, `.Cldr` and `.Locale`; `.Communication`, `.Exceptions`, `.Globalization`, `.Interop`, `.IO` with `.IO.Host` and `.IO.Store`, `.Mcs`, `.Messaging`, `.Repository`, `.Unicode` with `.Unicode.Segmentation`) | none: the standard defines no run-time library; its general rules assign duties to "the runtime system" (§2023:8.4.3.2.4 GR6b, "the runtime system attempts to locate the function being activated"), which this layer is part of. It is not a runtime module: "A runtime module results from compiling a compilation unit" (§2023:14.6.1), which is the emitted `Cobol.<S>` assembly |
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
| 11a | `lowering` | `WiseOwl.Cobol.Lowering`, `.DataDivision`, `.Emit`, `.Roslyn`, `.Tree`, `.Verbs` (the assembly `WiseOwl.Cobol.Lowering`) | the bound compilation lowered once to the emit tree (`Lowerer`, `EmitModule`; `.Tree` holds the node kinds, `EmitTreeChecker`, the family table `EmitFamilies` and `Admission`), the base of every tree-printing back end (`TreePrinterBackend`) and the default back end (`AutoBackend`); §2023:14.1's statements rendered |
| 11b | `backend.csharp` | `WiseOwl.Cobol.Backend.CSharp`, `.Printing` (the assembly `WiseOwl.Cobol.Backend.CSharp`) | the C# back end: `CSharpPrinter` prints the emit tree as C#, `RoslynBackend` compiles it |
| 11c | `backend.cil` | `WiseOwl.Cobol.Backend.Cil`, `.Catalog`, `.Emission`, `.Model` (the assembly `WiseOwl.Cobol.Backend.Cil`) | the CIL half the two writers share: `IlEmitter` prints the emit tree as the writer-neutral `IlModule`, `CilBackend` and the writer seam `IIlWriter`, the runtime member catalogue; references no writer library |
| 11d | `backend.cil.srm` | `WiseOwl.Cobol.Backend.Cil.Srm` | the System.Reflection.Metadata writer and its `CodeGenBackend` (`SrmBackend`); reads only `backend.cil`'s seam and the contract |
| 11e | `backend.cil.cecil` | `WiseOwl.Cobol.Backend.Cil.Cecil` | the Mono.Cecil writer and its `CodeGenBackend` (`CecilBackend`), the same shape; no edge to `backend.cil.srm` |
| 12 | `compiler.pipeline` | `WiseOwl.Cobol.Compiler` (root: `CompilerDriver`, `CompilationGroupBinder`, `ParseNodeReader`, `ExpansionAssemblies`, `OptionsSectionBuilder`) | the driver, a composition root; it is handed its back end and names none |
| 13 | `cli` | `WiseOwl.Cobol.Cli` | the command line, a composition root: it selects the back end (`BackendSelection`: `--backend`, else `WISEOWL_COBOL_BACKEND`, else `auto`) and constructs it (`Backends.Create`) |
| — | (tools) | `WiseOwl.Cobol.Compiler.SourceGen`, `WiseOwl.Cobol.Analyzers` | build-time generators and analyzers with no product reference; outside the graph by rule, not by omission |

Inside `runtime`, the file I/O namespaces have an order of their own: `.IO.Host` (the host adapter: `HostFile`,
`HostFaultClassifier`, the region locks, the seam `IHostMedium`) uses no type of the other I/O namespaces, `.IO.Store` (the
page store) uses `.IO.Host`, and `.IO` (the connectors, the sharing layer in `IO/Sharing/`, the registry) uses both. The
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
`allowed` as main measures it; `tolerated` is for a row a named note removes, and it is empty:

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
    { "assembly": "WiseOwl.Cobol.Analyzers", "reason": "build-time analyzers; reference no product assembly" }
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
    ["cli", "compiler.pipeline"], ["cli", "backend.cil.cecil"], ["cli", "backend.cil.srm"], ["cli", "backend.csharp"], ["cli", "lowering"], ["cli", "compiler.backend"], ["cli", "listing"], ["cli", "compiler.model"], ["cli", "frontend.preprocessor"], ["cli", "frontend.diagnostics"], ["cli", "editions"], ["cli", "runtime"]
  ],
  "tolerated": []
}
```

The `allowed` pairs are the cross-layer edges main has, read from the source with each type name resolved through its
file's namespace, enclosing namespaces and `using` directives; a pair that falls to zero is deleted, and a new edge
is added to this list in a reviewed change. No edge runs from the compiler to the lowering or to a back end, and none
runs between back ends: the project references forbid both. They forbid `lowering → compiler.binding` too, which keeps the
backend-neutrality contract (`DESIGN-backend-abstraction.md` §1): the lowering reads no type of the binders' layer. A rule or value both read is in `compiler.bound` or `compiler.model`.

**Where a moved type lands: its closure.** A Move changes no reference; it changes only the namespace a type is in. The
rule: a type moves to the lowest layer whose allowed list admits every type it names, and every type it names that is
not admitted moves with it in the same change (its closure); a reference no move can carry (a parse context, the binder
or resolver instance, a validation pass, a preprocessor type) is cut by an Extract note first, and that note is in the
move's `blocked_by`. A move that would add a pair the list neither allows nor tolerates is ordered after the Extract
that removes the cause, so no step adds a tolerated pair and none is left at the end. The closure rule applies to every
note that moves a member across a layer; `StatementBinder` is in `Binding/Procedure/` with the procedure binders (PB2347), so
no `compiler.bound → frontend.*` row remains; and `BoundUnit`, `OoClassUnit`, `BoundCompilation` and
`DataBindResult`, which hold bound nodes, are in `compiler.bound`, so no `compiler.model → compiler.bound` row remains.

**Cycles dissolved by placement.** `WiseOwl.Cobol.Compiler.Oo ↔ WiseOwl.Cobol.Compiler.Binding` is one layer, and the
generated parser and `CobolParserCoreBase` share `WiseOwl.Cobol.Frontend.Parsing`, for the reasons given above. The
runtime is one layer here because its root namespace is a bag (the files under `Values/`, `Intrinsics/` and `Verbs/`, and
all but three under `Control/`, declare `namespace WiseOwl.Cobol.Runtime`), and the cycles between that root and
`Runtime.IO`, `Runtime.Exceptions` and `Runtime.Globalization` cannot be read until the bag has namespaces; the Move
changes of §8.2 give it them, and the runtime's own layer table then joins the list (values ← exceptions ← control ←
I-O, verbs and intrinsics, the order `DESIGN-runtime-library.md` §2 already states), with its own tolerated rows. The
text subsystems' start-up hook is not one of those cycles: `CollationRuntime` (the per-run-unit initialization and the
eager warm-up over the collation engine, the CLDR loader, the key cache, the normalizer, the grapheme table and the run
unit's default locale) lives in `Control/` in `WiseOwl.Cobol.Runtime`, beside `RunUnit`. One edge remains to place:
`.Collation.Locale` reads the run unit's locale state (`LocaleManager` → `RunUnit.Current.Locale`), and the control
layer's warm-up resolves the default locale through `LocaleManager`, so `Runtime ↔ Runtime.Collation.Locale` is one
layer, control, by placement, until the Move waves give `Control/` its namespace. The locale resolution sits above the
table and collator core: `Collation.Locale.LocaleCollationResolver` turns a tag or an `ORDER TABLE` name into a
`ResolvedLocaleCollation` through the CLDR loader and builder and asks `CollationEngine.For` for its collator, and the key
cache is reached from above (`CollationKeyCache.For(collator)`). The `.tailor` lookup, which walks the CLDR inheritance
chain, is `Collation.Locale.TailoringSearch`, so the core reads the rules a file holds (`TailoringRules`) and no core
type names a CLDR or a locale type; `CollationLayerDriftTests` pins that direction.

### 8.2 Layout and naming rules

The rules, each listed with the measure that shows today's distance from it:
1. **Folder equals namespace**, the project's root namespace plus its folder path. Measured: 19 folder–namespace disagreements covering 187 authored files (*text scan,
   provisional*), of which 83 are the runtime's `Control/`, `Control/Signals/`, `Values/`, `Values/Numeric/`,
   `Values/Tables/`, `Values/Text/`, `Intrinsics/` and `Verbs/` folders declaring the root namespace, 74 are the
   compiler's `Binding/Procedure/Verbs/` (40), `Lowering/Verbs/` (20) and `Lowering/Roslyn/` and `Lowering/DataDivision/`
   (7 each) declaring their parent's namespace, 13 are `Oo/` declaring `WiseOwl.Cobol.Compiler.Oo` under a root of
   `WiseOwl.Cobol`, and the rest are the front end's `Common/` (2, in `WiseOwl.Cobol.Common`), `Parsing/` (3, in
   `WiseOwl.Cobol.Frontend.Generated`) and `Pipeline/` (2, in `WiseOwl.Cobol.Frontend`) and the runtime's `Collation/CLDR/`
   (4, `Cldr`), `IO/Sharing/` (3) and `Control/Signals/` (2, in `Runtime.Exceptions`) and `IO/` (1). The 19 notes are the first
   Move/rename waves. A folder whose name is not a namespace segment (`CLDR` versus `Cldr`) renames to the segment.
2. **One public type per file.** Measured at `ea506a02d2de`: 186 of 1,075 authored files
   declare a second public top-level type outside their family (the `multi-type-file` finding; the text scan
   it replaced had counted 178 of 553 with more than one top-level type). The exception, stated once: **a closed node
   family is one file** — a `[BoundNode]` root (`closed`, §8.5) and the leaves that name it as a direct base, in the
   root's own file, or in a family file of the leaves of a root declared elsewhere (`BoundCall.cs` holds
   `BoundCallProgram`, `BoundCancel`, `BoundGoback`…, leaves of `BoundStatement`), whose root is the
   one `closed` direct base most of the file's public types share, at least two; and a small enum or record that exists
   only as a member of the type beside it (`PassPhase` with `IBindPass`), which no compiler fact tells apart, so the
   measurement reported it and the Move change states it. `BoundCall.cs`'s `BoundCallArg` is that case.
3. **File name equals its type** (for a family file, its root; for a family file of a root declared elsewhere, the
   concern its leaves share, `BoundCall.cs`; for a partial, its type and the concern, rule 4). Measured
   at `ea506a02d2de`: 32 files are named for no type they declare (`CallAbi.cs` holds `CobolPassMode`,
   `CobolArg`, `BoundaryItem`…; `EmitCore.cs` holds `EmitContext`, `NumX`, `NumXCarrier`; `ReportWriter.cs` holds
   `CobolReport`; the text scan had counted 22).
4. **A partial type splits only along a named concern, and the partial is named for it.** Measured: 11 of the 52
   candidates are partial, with 45 named concerns between them (`DataBinder.Reports.cs`);
   `DESIGN-module-topology.md` §2.15 goes further ("partial files are allowed only for source-generated halves") and
   that is the end state for a hand-maintained type: a concern that deserves a partial deserves a type (§8.3), so a
   partial is a transitional seam, allowed while the concern it names is on its way out.
5. **Names say the responsibility** (§5.3): no `Helper`, `Utils`, `Manager`, `Core` or `State` without the noun that
   says what; `EmitCore.cs` is the measured offender among the 32 of rule 3 (`ExceptionState.cs` now declares a type of
   that name, beside `ExceptionEngine`: a rule-2 finding).
6. **A schema-owned vocabulary has no hand-kept copy in `scripts/`.** The inventory schema
   (`tests/version-matrix/inventory-schema.json`) owns the verdicts and their `resolves` flags, the test-ref forms, the
   list separators and the retired-witness mark; a script reads them through `inventory_schema.load_schema()`
   (`Schema.resolving`, `Schema.defective`, `Schema.test_ref_forms`, `Schema.test_ref_sep`, `Schema.code_location_sep`,
   `Schema.editions_sep`) and the module's constants (`RETIRED_WITNESS_MARK`), splits a list field with `Schema.split`,
   and takes the raw entries (to plant in a self-test, or a history commit's) from `inventory_schema.raw_schema(tree)`,
   the one parse of the file; never by retyping them, by a second parse of the JSON or by a hand split on a separator.
   Measured: 11 findings in 6 scripts (`rename_diagnostic_prefix.py`'s parse of the
   mark, `normalize_batch.py`'s two inline splits, the conformance generator's four editions splits, `session_probe.py`'s
   probe of the file, `inventory_view.py`'s and `audit_witness_loss.py`'s parses), plus 11 parses through the former
   `SCHEMA_PATH` constant (deleted) or `docchecks/register.py`'s alias of the path, which the scan, reading one call at a
   time, does not see (its named residue); 0 of either after it.

**Names: what changes, what does not, and the one owner question.**
- *The model keeps the compiler's namespace root.* `WiseOwl.Cobol.Model` has the root namespace `WiseOwl.Cobol.Compiler` and the
  folders `Binding/Model`, `Binding/Bound` and `Backend`, so rule 1 holds and a type keeps the name every layer calls it by.
- *Project and assembly names do not change.* `WiseOwl.Cobol.{Editions,Frontend,Compiler,Runtime,Cli}` and the
  `cobol` executable (`PROJECT_ORG_DESIGN.md` §1.1) stay: the host-entry and activation design
  (`DESIGN-external-repository.md` §4, §7.3) names `WiseOwl.Cobol.Runtime` as the assembly a host references, and the
  NuGet ids `WiseOwl.COBOL` and `WiseOwl.COBOL.Runtime` (`DESIGN-USER-DOCUMENTATION.md` §6, owner R50) are package
  ids, which NuGet keeps independent of assembly names. R64 #3 allows a change ("Project and assembly names may
  change in the review"); nothing is gained by one.
- *The namespace roots become the project names: **owner decision, answered YES***
  ("Yes to: May the namespace roots [of the compiler, the front end, the editions leaf and the CLI] become the project names ([WiseOwl.Cobol.Compiler, WiseOwl.Cobol.Frontend, WiseOwl.Cobol.Editions, WiseOwl.Cobol.Cli]), reversing PROJECT_ORG_DESIGN.md §1.1, which keeps the single token [root]?"; the bracketed names are the current ones). It was the owner's question because R64 #3 speaks of project and assembly
  names only. The record that spoke of namespaces was `PROJECT_ORG_DESIGN.md` §1.1 (root namespaces under one
  undotted token, with the owner named as the one who may prefer the dotted project names), and §8.2
  rule 1 does not force a flip: its rule is the project's `RootNamespace` plus its folders, and the
  compiler's `RootNamespace` is `WiseOwl.Cobol` (`WiseOwl.Cobol.Compiler.csproj:16`); Draft 2 had decided the flip from R64 #3,
  which was the owner's to decide. The owner chose shape A of the two Draft 3 put:
  - **Shape A — the roots become the project names (CHOSEN):** `WiseOwl.Cobol` → `WiseOwl.Cobol.Compiler`; the front end's,
    the editions leaf's, the CLI's and the test roots already ARE their project names since the product rename (kb/Work
    the product rename), the generated parser through the single-sourced `<AntlrNamespace>`; it reverses PROJECT_ORG §1.1 and
    resolves the `Oo/` folder-namespace disagreement by itself (`Oo/` under `WiseOwl.Cobol.Compiler` is `WiseOwl.Cobol.Compiler.Oo`). Files (*text scan,
    provisional*): the editions flip edits the `using` lines of 117 binding, code-generation, validation and OO files
    and 48 test files, the front-end flip 113 and 152, the compiler flip every compiler file (288) and about 650 test
    files. So every flip is a wide change, best run when the fix lane is quiet (§2). The four change no output: no
    emitted `.g.cs` and no diagnostic stream names a compiler namespace. Cut 3: the runtime root's
    flip to `WiseOwl.Cobol.Runtime` (given, v1.0) becomes the first of five flips to one spelling. The four waves:
    the editions, then the front end, then the CLI, then the compiler (last; it resolves the `Oo/` disagreement); `PROJECT_ORG_DESIGN.md` §1.1 and `DESIGN-module-topology.md` §2.2 record the
    reversal.
  - **Shape B — PROJECT_ORG §1.1 stands (not chosen):** the roots stay `WiseOwl.Cobol`, `WiseOwl.Cobol.Frontend`, `WiseOwl.Cobol.Editions`,
    `WiseOwl.Cobol.Cli`; rule 1 holds against each project's `RootNamespace` as already measured
    (`Oo/` declaring `WiseOwl.Cobol.Compiler.Oo` under the root `WiseOwl.Cobol`) is a 13-file Move like the other 18
    disagreements (the namespace follows the folder, `WiseOwl.Cobol.Oo`, or the folder follows the namespace); and
    `DESIGN-module-topology.md` §2.2's `WiseOwl.Cobol.Compiler` row is corrected to the csproj's `WiseOwl.Cobol`. Files: none
    beyond the 19 Move notes. Cut 3: still flips the runtime to `WiseOwl.Cobol.Runtime` (given), so
    after v1.0 the runtime is the one root spelled with dots, which PROJECT_ORG §1.1 then records as its exception.
- *Cut 3 is more than a `using` line.* The emitted bodies name runtime types fully qualified inline — the emitted C# R0
  captured carried `WiseOwl.Cobol.Runtime.Exceptions.ExceptionCatalog.IsFatalIoStatus` 6,249 times (from
  `Lowering/Verbs/IoStatusClass.cs`) and `WiseOwl.Cobol.Runtime.IO` 1,185 times — so Cut 3 changes the emitted text of
  every case that emits an I-O status check or a qualified runtime name, not one line per case. Every runtime
  reference is a node naming a generated catalogue member (`RuntimeRefs`, §8.3 (9)) and the C# printer spells each
  type once (`CSharpTypeText`), so the change is made once.
- *The emitted program's namespace is given*: `Cobol.<S>` per `DESIGN-external-repository.md` §4.5. The
  external-repository design's `WiseOwl.Cobol.Runtime.Repository` attribute family is spelled under the runtime root and
  follows Cut 3 mechanically; nothing in that design is reopened.
- *The binding layer's rule types are `WiseOwl.Cobol.Compiler.Binding.StatementRules`*, the statement rules a binder applies
  while binding; `Validation` names one layer only, the post-bind passes (`WiseOwl.Cobol.Compiler.Validation`).

**Tests.** R64 puts `tests/` in scope and kept today's test layout "until zero GAP"; the owner dropped R69 §2's hold on binding and code-generation restructuring ("Drop it"), so the re-home is a change like any other (§2). Measured: `WiseOwl.Cobol.Tests.Unit` holds 449 files, 435 of them in
the one flat namespace `WiseOwl.Cobol.Tests.Unit` (12 in `.Collation`, 2 in `.Unicode`); `WiseOwl.Cobol.Tests.Conformance` holds
200 files in one flat namespace. **The linked shared harness (`tests/_shared/`) has its own root**, because rule 1's
"project root plus folder" names a different namespace for each project that links one file and no declaration can
satisfy them all: `tests/Directory.Build.props` links the whole folder into every test project under its REPOSITORY
path (`_shared\%(RecursiveDir)`), and the folder is one namespace named for that path, `WiseOwl.Cobol.Tests.Shared`, each
subfolder extending it (the test framework, shard and retry hooks and orderer are
`tests/_shared/Gate/`, `WiseOwl.Cobol.Tests.Shared.Gate`). Rules 1-3 hold there: every file's namespace is the root
plus its folders, every file is named for a type it declares, and a file's second public type is allowed only as a
member of its closed family (it names the file's type as its base, as the slot ladder of `ITestPartitionSlot.cs` does).
Rule 1 applies: a test file lives in the folder of the subsystem it tests, mirroring `src/`
(`tests/WiseOwl.Cobol.Tests.Unit/Binding/…` → `WiseOwl.Cobol.Tests.Unit.Binding`).

**Scripts: an artifact the tooling reads has ONE Python reader** (findings at cd85e4901).
The rules above are written for C#; for `scripts/` the same "one rule in one place" reads: a script that needs a
fact about a shared artifact imports that artifact's reader and keeps no parser of its own. The ANTLR grammar under
`src/WiseOwl.Cobol.Frontend/Grammar` is read by `scripts/spec/grammar_source.py` (`read()` → `Rule(name, kind, file,
first_line, last_line, body, source, lead)`, comments and actions blanked, the population asserted), which replaced
three private readers that did not agree on which rules the grammar declares (the dossier's missed 78 of 1,205). The `docs/CONFORMANCE.md` register tables are read by
`conformance_source.Conformance.rows_at` (with each row's line, for a line-by-line reader such as the Phase-B
dossier), the rule catalog by `inventory_schema.Edition.rules` and the traceability inventory by
`inventory_view.inventory`.

### 8.3 Decomposition of each god class

**Method.** For each of the 52 candidates (R0's `godClasses`; the finding's `responsibilities` gives the partial
concerns and the member-name subjects, its `measure` the sizes and fan), the responsibilities are read from the
members and partials, the target types are named, and the seam each exposes is named. That is all this section holds.
The order of extraction and what blocks each one are register content: each candidate is one Extract note
(naming its R0 finding), and the note carries its sites, its measures, its order code and
its `blocked_by`. Where this section designs an extraction ORDER (the entries below), the candidate's note is
step 1 and every later step is its own note, blocked by the step before it, so a decomposition in eleven steps is
eleven notes. A note claims only its own step: a class note's target, seam and sites are step 1's, and it names the
later steps by note id only. This section names each entry's step notes and holds no blocker of its own: the notes
hold those. The order codes, defined once: **A** a change between fix-lane changes (§2), whatever its layer; **C**
after a named prerequisite (an external-repository slice of §8.6, or another Extract note), then the same. There is no
B: the order that held binding and code generation for GAP near zero is gone (the owner dropped R69 §2's hold on
binding and code-generation restructuring: "Drop it"). "Leaves first" stays the preferred order (§2).

**(1) `WiseOwl.Cobol.Binding.DataBinder`**.
*Responsibilities, from the partials and the pass list.* The data-description pipeline whose pass BODIES were its
methods (at R0, `BindPipeline.Build` registered its `BindPass` rows as lambdas over the binder,
`d => d.ExpandTypes()`). Steps 2-4 made each row one `IBindPass` class,
`Binding/Passes/<Name>Pass.cs`, from `SynthesizeImpliedPicturesPass` to `MarkFileRecordImageLeavesPass`, listed in order by
`BindPipeline.Build`; a pass class holds its name, its phase contract, its `PassViews` and the rule code only it asks (its
exclusive call closure on the binder moved with it; the rule code another asker shares stays on the binder until that asker's
concern binder lands). No row keeps its rule code on `DataBinder`: four rows schedule a concern binder's entry
(`ResolveFilesPass` calls `FileResolver.ResolveFiles`, the post-build half of the FILE concern, and the I-O-CONTROL binders' resolutions;
`ResolveReports`, `CallBindExternalAndGlobal` and `OoRouteMethodRedefinesBackings` call `ReportSectionBinder`,
`LinkageBinder` and `OoDataBinder`). The rows run under the
`PassPhase` watermark (`Passes/IBindPass.cs:23`: None, TypesExpanded, UsageResolved, SignResolved,
RedefinesClassified, StrongTypeChecked, CapacityRegistersMinted, OccursResolved, FilesResolved, FileRecordsScreened, ReportsResolved,
ExternalAndGlobalBound, StorageCellsClaimed, StaticStorageRouted, FileRecordImageLeavesMarked, ProcedureBound, UsageCollected,
StorageComputed, PlacesBuilt, EditionConformanceChecked); §2023:12.3's configuration facts ("The configuration section specifies aspects of the data
processing system that are dependent on the specific system", §2023:12.3.1) in `Switches` (now `SpecialNamesBinder`) and the I-O-CONTROL
paragraph's (§2023:12.4.6, the input-output section, not §2023:12.3) in `IoControl` (now `IoControlBinder` and `ApplyCommitBinder`); §2023:13.18's clauses
one partial each (`Aligned`, `SignClause`, `UsageDeclaration`, `ValuePlacement`, `TableValue`, `GroupValue`, `Odo`,
`RedefinesEntry`, `RenamesEntry`, `ConditionName`, `ConstantRecord`/`Constants`, `ImpliedPicture`, `PictureRequired`,
`Ptr`, `CodeSetRecords`, `Linkage`, `ClausePlacement`, `EntryOrder`); the report section (`Reports`); OO data (`Oo`);
and its fields, the blackboard every pass reads and writes (`DESIGN-binder-bound-tree.md` §1.2).
*Why a phase key cannot be the seam.* The watermark describes what a pass DECLARES, not what it writes:
`BindPipeline.ValidateDag` reads only each row's `Requires` and `Produces`; rows whose `Requires` equals their
`Produces` still write (`CheckClauseSubjects` and `CheckSignClauses` clear refused clauses). A row that reads what
another row of the prefix writes `Requires` the phase that row `Produces`, so the order between them is an edge the DAG check
sees: the rows after `ResolveFiles` once all ran at the ONE watermark FilesResolved → FilesResolved, and
`RouteStaticUnitStorage`, which reads the bridges and cells `PtrBindBasedAndAddressables` claims, could have been listed
ahead of it with `ValidateDag` still passing. Each now produces its own milestone: FileRecordsScreened
(`ResolveRecordFormat`, `GateFileRecordByteSurface`), ReportsResolved (`ResolveReports`), ExternalAndGlobalBound
(`CallBindExternalAndGlobal`, the EXTERNAL backings and GLOBAL roots the storage claims ask), StorageCellsClaimed
(`PtrBindBasedAndAddressables`, which `Requires` ExternalAndGlobalBound), StaticStorageRouted (`RouteStaticUnitStorage`,
which `Requires` StorageCellsClaimed) and FileRecordImageLeavesMarked (`MarkFileRecordImageLeaves`, the prefix's last, which
the group tail's `ProcedureBinding` `Requires`). And four facts ACCUMULATE across phases, which no single-producer slice holds:
- `WholeGroupReferenced` has two producers: `MarkFileRecordImageLeaves` adds the FILE record areas at FileRecordImageLeavesMarked
  (`DataBinder.cs:718`), and `UsageCollectionPass.Collect` adds the boundary formals and the whole-group operands at
  UsageCollected (`Passes/UsageCollectionPass.cs:73-110`); `StorageFormPass` reads the union (`StorageFormPass.cs:65`).
- `ImageForcedItems` is appended at resolve time (Tier-B REDEFINES leaves at RedefinesClassified, by
  `ClassifyRedefinesClassesPass`; CALL-cell REDEFINES leaves, FILE record leaves, report print faces and the pointer pass's
  claimed cells at ReportsResolved, ExternalAndGlobalBound, StorageCellsClaimed and FileRecordImageLeavesMarked: `DataBinder.cs:742,7567,7581`, `DataBinder.Ptr.cs` (`ForceStringCanonical`), `ReportSectionBinder.cs`) and during
  procedure binding (`MoveBinder`'s figurative-fill and ref-mod-store receivers, `Procedure/Verbs/MoveBinder.cs:458,551`),
  and it is read MID-BIND in statement order (`IsImageBackedEarly`, `ReferenceResolver.cs:651,1057`: "a fact recorded
  by an earlier statement's bind is visible to a later statement's; one recorded later is not", `DataBinder.cs:278-284`),
  where it decides the `NumericImagePlace` wrap and so the emitted C#: a slice frozen at its phase's end would hide the
  procedure-bind facts from later statements and change the `Place`.
- `CharacterChannelItems` is appended by `UsageCollectionPass` after procedure binding (`UsageCollectionPass.cs:69`).
- `ActivationSites` (`DataBinder.cs:458`) is appended during procedure binding (`IntrinsicBinder.cs:419`,
  `ReferenceResolver.cs:2569`, `ReferenceResolver.ObjectProperty.cs:256`) and read whole after it by
  `FlagConformancePass` (`FlagConformancePass.cs:173`).
- `ResolvedOperands` (`DataBindState.ResolvedOperands`) is appended during procedure binding at the binder's
  identification steps — the data item a written reference names (`ReferenceResolver.Identify`, the subscript renderer's name
  position), the level-88 a reference uniquely names (`ConditionBinder.ConditionOf`), an index-name receiver
  (`NameResolution.ResolveIndexName`), a constant-name subscript, the file a file-name or record-name operand names
  (`FileOperandResolution.ResolveFileWord` / `ResolveRecordName`) and the report a report-name names
  (`ReportWriterBinder.BindReportNameSeries`) — each keyed by the parse node, and by the procedure drivers with each source
  element's procedure state (its files, configuration, effective OPTIONS and own USE declaratives; `ProcedureBindPass.BindUnitProcedure`,
  `OoDriver.RecordMethodElements`). It is read whole after it by `FlagConformancePass`, which therefore resolves no name and enters
  no binder scope: it does not rebuild the unit and method scope maps, enter `ActiveMethodScope`, push the method's OPTIONS or
  resolve any operand a second time, which would make each scope rule it missed a defect of its own.
And procedure binding itself keeps state on the binder that is no fact at all, in three shapes the data pipeline has
no word for:
- a **scoped override**: `Options` is swapped, per METHOD, to the method's own OPTIONS model for that method's
  sentences and restored after (`ProcedureDivisionBinder.BindMethodRoster`; §2023:11.9.4 GR1), and read per
  statement (`ArithmeticReceiverBinder.RoundingOf`, the default rounding; `IntrinsicBinder.cs:2598`, the arithmetic mode). Frozen
  as a value slice, a method's bare ROUNDED would take the class's mode: different emitted C#, and a wrong answer;
- an **ordered drain queue**: `PendingPreOps` and `PropertyOps` (`Binding/OoPendingPropertyOp.cs`, the queue's entry type) are
  statement-scoped, mark-on-entry and drain-own-suffix: a statement marks the count when it starts binding and takes
  only the entries registered after its mark, removing them (`ReferenceResolver.ObjectProperty.cs:266`, `RemoveRange`),
  so a reference in an IF condition belongs to the IF, not to an arm that binds later; neither append-only nor frozen;
- a **scope cursor**: `OperandEvaluations` is saved, zeroed and restored around each statement
  (`StatementBinder.BindStatement`), and `ActiveMethodScope` is set per procedure-table entry (`Binding/Model/OoMethodDataScope.cs`, the scope it holds;
  `BinderContext.cs:150`).
And around a unit's data phases `UnitDataBinder` writes three more kinds of state, none of them an `IBindPass` (R1
Draft 6 re-modelled them from the code after the fifth refuter, G2):
- a **configuration seed** (`UnitDataBinder.cs` → `ConfigurationStep.Produce`, `Binding/ConfigurationStep.cs`, the one producer, over a `ConfigurationSource` of `Own | Contained | ClassHalf`):
  BEFORE a contained unit binds, the container's whole configuration-derived state (SPECIAL-NAMES: decimal point,
  currency signs, switches, classes, alphabets, order tables, structures, locales; the OBJECT-COMPUTER collating
  sequences and classification; DEBUGGING MODE; the REPOSITORY specifiers) is copied into the child's OWN
  configuration fields, and the container's OPTIONS become the child's baseline, which the child's own OPTIONS
  paragraph overrides clause by clause at `Bind`. The standard makes this one producer per unit, not a merge: a
  contained program has no configuration section of its own (§2023:12.3.3 SR1: "The configuration section shall not be
  specified in a program that is contained within another program"), the container's entries "apply to each directly
  or indirectly contained source unit" (§2023:12.3.4 GR1), and OPTIONS clauses apply to contained elements "unless
  overridden by a clause in an OPTIONS paragraph in a contained source element" (§2023:11.9.4 GR1). That rule (§2023:12.3.3 SR1)
  governs contained PROGRAMS only. A class definition's OBJECT and FACTORY halves are the second producer the seed must
  cover (the sixth refuter, H2): a half MAY carry its own configuration section, limited to SPECIAL-NAMES (§2023:12.3.3
  SR3: "The SOURCE-COMPUTER, OBJECT-COMPUTER, and REPOSITORY paragraphs shall not be specified in a factory definition
  or an instance definition"), and its own OPTIONS paragraph. `OoDriver.BindClassData` binds the class definition's
  own ENVIRONMENT DIVISION once, in a binder of the class's own source element (§2023:10.5), and seeds each half from it
  through the same `ConfigurationStep` (`ClassHalf`) before the half binds its own division (`OoDriver.OoReparent` hands a binder
  only its own element's divisions, which made the class's names inherited by the halves rather than
  declared in their §2023:8.3.2.2 censuses); it hands each binder its definition's skeleton OPTIONS paragraph
  (`ConfigurationSource.Own.SkeletonOptions`: the class definition and an INTERFACE; the OBJECT and FACTORY halves take
  `ConfigurationSource.ClassHalf` and its `HalfOptions`), and every binder binds
  that paragraph in `BindDeclarations`, over the `ConfigurationSlice.InheritedOptions` baseline only `ConfigurationStep` writes,
  after the element's constant entries are declared (the INITIALIZE clause's literal-1 may be a
  constant-name, §2023:13.10.3 SR2). A method declares no configuration section (§2023:12.3.3 SR2: "The configuration
  section shall not be specified in a method definition") and binds through its half's binder, so it reads the half's
  slice; its OPTIONS are the procedure-bind scoped override below. And `MnemonicRegistry.Of`
  (`Binding/Procedure/MnemonicRegistry.cs:35-60`) builds the device map by its OWN walk up the parse ancestors
  (program unit, OBJECT or FACTORY paragraph, class, interface; `TryAdd` keeps the nearest), a third reader of the
  same configuration entries;
- a **checking fold**, for EVERY unit and every class half and method, not only contained programs: five unit flags folded
  from the group's `TurnState` at the unit's own lines (`ExternalCheckMask`, `ArgMismatchChecking`, `ExternalDescribe`,
  `OdoReferenceChecking`, `AutomaticPropagation`; `UnitDataBinder.Bind` writes them after
  `data.Bind` for the outermost unit too; the class loop writes `ExternalDescribe` and `OdoReferenceChecking` on both
  halves and three flags on each method, `OoUniversalCheckingHere` (§2023:14.9.23.4 GR7c's method half, folded at the
  procedure division header), `ExternalCheckMaskHere` and `AutomaticPropagationHere`, `CompilationGroupBinder.BindClassData`; code
  generation reads them, `ProgramEmitter.cs:255,396,747,753` `ClassUnitEmitter` and `MethodEmitter`);
- for a contained program, the **GLOBAL merge** (§2023:13.18.27.4 GR1: "A constant-name, data-name, file-name, report-name,
  or screen-name described using a GLOBAL clause is a global name"; §2023:8.4.6.2), which writes the child's state after its
  data phases have frozen (`UnitDataBinder.Bind`): it adds the containers' GLOBAL files to `FilesByName` by
  `TryAdd` (a local declaration shadows) and their other files to `ContainerLocalFiles`; inherits their GLOBAL reports
  (`SymbolTable.InheritReport`, listing step 6b slice 5) and GLOBAL subtrees with their depth (`InheritGlobalSubtree`: `ByName`, `Conditions`,
  `IndexNames`, `_capacityRegisters`) and bridges; marks the formals' omitted-argument guards (`MarkFormals`);
  and drops the inherited constants a nearer name hides (`DropShadowedConstants`), nearest container first. Its seed
  half runs before `data.Bind` (`InheritGlobalConstants`, `InheritGlobalTypeDecls`, `ReserveInheritedMemberNames`,
  `UnitDataBinder.Bind`), because the child's first phase reads it.
*Target types.* Binder state takes the shapes the code already has. A **value slice** is a record of the facts ONE phase
produces (the type forest's derived tables, the usage facts, the sign facts, the REDEFINES classes, the OCCURS facts,
the file and storage-tier facts …): each field in exactly one slice, written through the slice's builder by the passes
of that phase, frozen when the phase ends, read only after it. A **fact set** is append-only with an ordered read:
`IAppends<TFacts>` admits only `Add`; `IReadsEarly<TFacts>` answers "recorded so far", the mid-bind read, whose
statement-order visibility is today's exactly because the binder appends and reads in the order it binds;
`IReads<TFacts>` answers the complete set and is legal only after the last phase that appends. The four accumulators
are the four fact sets, each with its declared appending phases (`WholeGroupReferenced`: FileRecordImageLeavesMarked and
UsageCollected; `ImageForcedItems`: RedefinesClassified, the four resolve milestones that force an image (ReportsResolved,
ExternalAndGlobalBound, StorageCellsClaimed, FileRecordImageLeavesMarked) and ProcedureBound, read early by the resolver;
`CharacterChannelItems`: UsageCollected; `ActivationSites`: ProcedureBound, read whole by the validation schedule). Two
more joined them as code found them: `NumericStores` (UsageCollected) and `RangeCollations`, the THROUGH
range carriers (appended in the entry walk by a level-88 `VALUE THROUGH … IN alphabet-name-1` and at
ProcedureBound by an EVALUATE WHEN range, through `SpecialNamesBinder.TryResolveRangeAlphabet`, and read whole by code
generation through `DataBindResult.RangeCollations`; it had sat among the SPECIAL-NAMES maps the configuration slice
freezes before the data phases, where neither append was declared). The
declaration is code: `FactSetKind` names them, `FactSetContract` holds each one's appending phases (the last of
them is the phase after which a whole read is legal), every pass states its `PassViews` (`IPassInfo.Views`: what it appends
to, reads early, reads whole), and `BindPipeline.ValidateDag` refuses an append in a phase the set does not admit and a
whole read that is not after the last appender. The declaration is checked against what a per-unit resolve pass does,
not only against the phase order: `DataBinder.BindResolve` opens `AppendGate` around each pass, and a `FactSet.Add` while
a pass that did not declare it runs throws (the binder code a pass calls is covered, which is why the rows whose code lives
with a concern binder declare their sets too). The group-tail rows declare theirs in `BindPipeline.GroupTail`, checked by
`ValidateDag` alone.
The procedure-bind state is NOT in `DataBindState`: it is `ProcedureBindState` (`Binding/ProcedureBindState.cs`), which
no data pass reads and which is never in `DataBindResult`, in its three shapes: a **scoped override** (`Scoped<T>`:
`Push(value)` returns the scope whose disposal restores the previous value, and `Over(root)` reads the innermost pushed
value, else the root its reader passes, so the override holds no reference to the state it overrides; it holds
`Options`, whose root is the unit's OPTIONS slice and whose pushed value is the method symbol's own `MethodOptions`, pushed by
`ProcedureDivisionBinder.BindMethodRoster`); an **ordered drain queue** (`DrainQueue<T>`: `Add`, `Mark()` and `DrainFrom(mark)`,
which returns and removes the entries after the mark in registration order, plus the two operations the binders
proved they need: `InsertAt(position, …)`, the evaluation-order placement a freeze makes ahead of a later operand's
entries (`OperandEvaluationWindow.RegisterAt`, `StatementSite.FreezeOdoExtentBeforeRefMod`; §2023:14.6.4), and `Since(mark)`,
the read of an operand's entries without taking them (the reference resolver's enclosing-occurrence capture); it holds
`PendingPreOps` and `PropertyOps`, the former `OoPendingPropertyOps`, and the window protocol over the two, mark on
entry, drain the suffix, stamp each step an operand evaluation, hoist it or attach it per evaluation, has ONE owner,
`OperandEvaluationWindow` (`StatementBindContext.Window`), never one of its four producers: every `DrainFrom` of
the two lists is the window's (`TakeOperandSteps`, `Capture`, `TakePropertyOps`, `PlacePropertyGetsAtArgument`), save two hand-offs that stamp nothing, the window's own `RegisterAt` (a held value's steps moved to the position of its operand, a `DrainFrom` put back with
`InsertAt`) and the property prelude (`ObjectPropertyResolver.ResolveObjectProperty` moves identifier-3's own pre-ops into the
`OoPendingPropertyOp` it registers, and they travel with that reference's GET)); and a **scope cursor** (`Cursor<T>`:
`Enter(value)` returns the restoring scope, and `Advance(value)` moves the cursor inside the open scope, which the
operand-evaluation count needs as the statement drains its steps; it holds `OperandEvaluations`, entered at zero per
statement, and `ActiveMethodScope`). It is held per unit binder (`DataBinder.Procedure`), not on `BindSession`: the
statement walk, the reference resolver and the binder's own name lookup reach it through the unit's binder (a class's
methods bind through their half's binder), and the method-scope cursor is also entered, for the one method whose
names it resolves, by the storage-claim resolution (`PtrBindBasedAndAddressablesPass.ResolveStorageClaimHead`, a data pass); the
migration-flag pass (`FlagConformancePass`, after binding) enters no binder scope, and reads the binder's `ResolvedOperands` instead.
The data phase has no scoped override: the method whose entries bind
is already the data binder's cursor (`OoDataBinder.BindingMethod`), and `OoDataBinder.EntryOptions` (that method's
`MethodOptions`, else the unit's slice) is the one answer for every OPTIONS fact an entry's description reads (the FLOAT-BINARY
endianness, `BindEntry`; §2023:11.9.4 GR1). Code generation has its own scoped override,
`EmitContext.Options`: `MethodEmitter.EmitMethod` pushes the method's OPTIONS model around the method's LOCAL-STORAGE
initializers, instead of assigning `DataBinder.Options` and restoring it. The three shapes hold no
binder type, so they live in compiler.model (`Binding/Model/RestoringScopes.cs`), below both of their users; so do
the checking slices' records (`UnitChecking`, `MethodChecking`, `Binding/Model/CheckingSlices.cs`) and the
visible-file view (`FileNameScope`), which code generation and the statement binder read. The three kinds `UnitDataBinder` writes around the data phases take
three shapes. The **configuration slice** is a value slice with ONE producer per bound unit, `ConfigurationStep`, at
the environment phase, before every data phase that reads it (today's literal and PICTURE reads), and its source is a
closed union with three arms, one per kind of unit the standard gives a configuration: **Own** — an outermost program,
function, class definition or interface binds its own CONFIGURATION SECTION; **Contained** — a contained program binds
none (§2023:12.3.3 SR1) and takes the container's slice, read through the container's binder (`BindSession.Binders`; the
container's `DataBindResult` is made only after the group tail) (§2023:12.3.4 GR1); **ClassHalf** — an OBJECT or
FACTORY half takes its class definition's configuration (§2023:12.3.4 GR1: the class contains the half) overlaid clause by
clause by the half's own SPECIAL-NAMES, the one configuration paragraph §2023:12.3.3 SR3 leaves it. The class definition
binds no data, so it has no `DataBindResult`: its arm's source is a `ClassConfiguration` value, bound once per class by
the same step from the class's own section and OPTIONS paragraph and handed to both halves (`ConfigurationStep.ForClass`
returns it, `ClassHalf` takes it; the halves hold the VALUE, never the class's binder). The class definition's own binder
still binds the class's section (`SpecialNamesBinder` declares into that binder's slice), so the class's `Own` arm
is that binder's slice. A method is not a configuration unit (§2023:12.3.3 SR2): it reads its
half's slice. The OPTIONS slice is produced by the same step and the same three arms from the baseline the arm names
(none for Own; the container's for Contained; the class definition's for ClassHalf: `ConfigurationSlice.InheritedOptions`)
overlaid by the unit's own OPTIONS paragraph clause by clause (§2023:11.9.4 GR1; the OO skeleton's paragraph is
`ConfigurationSlice.OptionsParagraph`, carried by the `Own` and `ClassHalf` arms), so `BindDeclarations`' overlay of the
unit's own paragraph (one bind point for every unit) is the slice's single write of `Options`; a
method's own OPTIONS stay the procedure-bind scoped override below, and the emitter's scoped override covers the method's
whole body, not only its LOCAL-STORAGE initializers. `MnemonicRegistry` reads the mnemonic-names from the symbol table
(`SymbolTable.Identify` with `NameClass.Mnemonic`: the unit's own mnemonic-names, then its container's, since listing step 6b slice 4,
docs/rearchitecture/DESIGN-listing.md section 6.7.1; the device map is a configuration entry like the switch map), and its parse-tree
ancestor walk is gone. `OoRepositoryScope.Build`
(`Oo/OoNameResolution.cs` then; since listing step 6b, `RepositoryScope.Build` in the symbol table's compilation-group
tier, `ObjectClassNames`, DESIGN-listing.md section 6.7.1), the fourth reader with its own ancestor walk over the REPOSITORY paragraphs (the seventh
refuter, J2), is NOT a reader of the binder-side slice, and the estimate above was wrong about it: the class table
resolves names in pass 1 (`SourceElementScopes.RepositoryScopeFor`: base classes, INHERITS and IMPLEMENTS), before any binder
exists, so its REPOSITORY class- and interface-specifiers (each word and its AS phrase) are a pre-bind product of the
source elements' parse trees, memoized per source element. They stay with `OoRepositoryScope` until the external-repository
design widens it into the per-source-element `IdentityScope` (its §8.7, slice 8): the slice owns the specifiers the binders
read (user functions, program and function specifiers, intrinsics, properties), `IdentityScope` owns the word ↔ identity
resolution (§2023:12.3.8.3 SR5: a specifier naming the containing class definition "is ignored"), and it replaces
`OoRepositoryScope` in slice 8, which the `DataBinder` Extract waits for. The **checking fold** is two value slices with ONE producer, `CheckingFold`, which asks `GroupChecking` what the group can enable: `UnitChecking`
(`ExternalCheckMask`, `ArgMismatchChecking`, `AutomaticPropagation` and the `CheckingReach` of its operands) for every program unit and every class half, after the unit's data phases (where `BindUnitData`
writes them today) and before ProcedureBound; and `MethodChecking` (`OoUniversalChecking`, `ExternalCheckMask`,
`AutomaticPropagation`) for every method, folded from the group's `TurnState` at the method's own lines as
`CompilationGroupBinder.BindClassData` does today, after `ResolveOverrides` and before any body binds, read through the method
symbol as today. `OoUniversalCheckingHere` is a binder-state kind of this shape, not a sixth one: a `TurnState` fold the
binder writes once and code generation reads (`MethodEmitter`). The
**inheritance merge** is `InheritStep` (`Binding/InheritStep.cs`), run for every program unit (an outermost one has no
container and inherits nothing), which receives the containers nearest first (a parent binds before its children) and reads each through its binder
(`ElementBinders`, `BindSession.Binders`: a container's `DataBindResult` does not exist yet while its children bind, because
the result is made after the group tail), and writes one slice of its own, never a data phase's:
`InheritedGlobals` (`DataBindState.Inherited`: the inherited GLOBAL files with their depth, their GLOBAL record areas,
the container-local files, the inherited type declarations, and the offers of the containers' GLOBAL reports and data
roots; a lookup reads the child's own declarations first and this slice after — `DataBindState.VisibleFiles`,
the symbol table's type-name lookup (`SymbolTable.TypeDeclarationNamed`) — which is `TryAdd`'s local-shadows rule made structural: the merge of the inherited files into
`FilesByName` is gone, and `FilesByName` holds the unit's own files only), carried into `DataBindResult`.
`InheritStep.Seed` writes the seed part at a phase before the first data phase, `GlobalsSeeded`; `InheritStep.Merge`
writes the rest at `GlobalsInherited`, after the last data phase and before ProcedureBound: the formals'
omitted-argument guards (`MarkFormals`, a write to the formals' items, ordered by the step as today), the GLOBAL
bridges and the drop of an inherited constant a nearer data-name hides. A container's GLOBAL reports and GLOBAL data
subtrees are made visible INSIDE the unit's declaration half (`ReportSectionBinder.InheritContainerReports`,
`InheritContainerGlobalData`), because the unit's own FILE STATUS, KEY, DEPENDING ON and ASSIGN
USING clauses name them, so the step offers them in its seed half rather than merging them after the data phases. The
inherited constant-names are the symbol table's (`SymbolTable.InheritConstants`, each with its container's depth, written by
the seed half from the container's table and read by `SymbolTable.Identify`'s constant arm after the unit's own entries, a
declared local entry hiding them structurally; listing step 6b slice 3, kb/Work PB5932), and `InheritStep.DropShadowed` (the merge half, and
`OoDriver` for a class half) drops those a nearer name hides and hides the inherited symbolic-characters; the inherited
subtrees join its own name indexes with their depth. `ConstantEntryBinder` (`DataBinder.Constants`) declares the unit's
constant entries, binds each in order or on demand and reports a cycle; one job per type: it constructs the
operand evaluators `ConstantOperandEvaluator` (AS literal-1, AS arithmetic-expression-1, FROM) and `ConstantLengthOperand`
(LENGTH OF, BYTE-LENGTH OF), and `IntegerOperandConstants` (`DataBinder.IntegerOperands`) reads an integer constant-name in an
`integer-n` position and a PICTURE repetition. The CONSTANT RECORD subtree walk is the data item's own
(`DataItem.IsWithinConstantRecord`, a parent-chain walk that reads no binder state) and its receiving prohibition is the
receiving chokepoint's (`ReceivingOperandBinder.ConstantStoreProhibition`), and `DeclaredNearerThan` lives with the name classes (`DataBinder.NonDataNames.cs`).
A pass declares its views on its `IBindPass` class, and `ValidateDag` checks
the declarations against the phase order at startup: a value slice is written only in its phase and read only after
it; a fact set is appended only in a phase that declares it, read early only by a pass that says so, and read whole
only after its last appender. **What `ValidateDag` and the type system enforce for each shape, and what they do
not:** a value slice and a fact set are checked by `ValidateDag` as above, and a pass receives only the views it
declares (constructor parameters, never the state object), so a write to an undeclared slice or fact set does not
compile. For the configuration slice and the checking fold, `ValidateDag` checks them as value slices: one producer
each (`ConfigurationStep`, `CheckingFold`; the source union's three arms are a `switch` the compiler checks for
exhaustiveness, so a unit kind with no arm does not compile), the configuration phase before every data phase that declares a read of it,
the fold after the data phases and before ProcedureBound, and every reader declaring it; that the producer runs for
EVERY unit (an outermost program and each class half included) is the driver's unit loop, and the tests of §4 prove
it, because an outermost unit missing its flags changes the emitted checks. For the inheritance merge, `ValidateDag` checks
that `GlobalsSeeded` precedes every data phase and `GlobalsInherited` follows them and precedes ProcedureBound, that only
`InheritStep` produces `InheritedGlobals`, and that every reader declares it and runs after the phase that writes it; the
step and `ConfigurationStep` read the containers' slices through the containers' binders, and each slice keeps its one
writer: *the estimate that they could receive the containers as `DataBindResult` was
wrong*, because a container's result is made after the group tail and its children bind before it. Neither checks the merge's order (nearest
container first, a local name shadowing), which stays the step's loop, as today, and the tests of §4 prove it.
`ValidateDag` checks nothing about the three procedure-bind shapes, because they live inside ONE phase
(ProcedureBound), where order is the statement walk's, not the pass list's; what holds them is the type: no
`IBindPass` declares `ProcedureBindState` among its views, a scoped override and a cursor change only through a
restoring scope (a cursor's `Advance` moves it inside the open scope only), and a drain queue admits no removal but
`DrainFrom` its own mark. The types cannot say who writes a value slice: the checking slices are written only with `CheckingFold`'s answer,
`InheritedGlobals` only by `InheritStep`. That a statement drains exactly its own suffix stays the statement
walk's duty, as today, and the tests of §4 prove it. Most of a data pass's output is mutation of the `DataItem` forest
(`UsageInheritancePass` writes `item.Pic`, `DataBinder.cs:6752,6775,6816`), which no slice declaration covers: those
writes stay ordered by the explicit pass list, exactly as today, and the tests of §4 prove the order; the type system takes
over where binding ends, because `DataBindResult` hands out the forest with `DataItem` immutable. One
class per pass implements `IBindPass` (`BindPipeline.Build` is the explicit ordered list of those
classes; no reflection; a pass still takes the binder in `Run` until step 11 gives it only its views); one binder per non-pass concern: `SpecialNamesBinder` (the former `Switches` partial: SPECIAL-NAMES and the
OBJECT-COMPUTER alphabets and classification, §2023:12.3.6–§2023:12.3.7), the file binders (FILE-CONTROL and I-O-CONTROL, §2023:12.4.5–§2023:12.4.6, with the FILE SECTION: the
former `IoControl` partial belongs to the input-output section with FILE-CONTROL, as `DESIGN-module-topology.md` §2 and §3 row 15 had it, not to the
configuration section), `ReportSectionBinder` (`Reports`), `ConstantEntryBinder`, `LinkageBinder`, `OoDataBinder`.
*`SpecialNamesBinder` as built.* One sealed class per unit, `DataBinder.SpecialNames` (made with the data binder, from the
binder and its `EditionContext`), over six partial files by clause family (the switches, ORDER TABLE and DYNAMIC LENGTH STRUCTURE and the
`Bind` walk in `SpecialNamesBinder.cs`; `.Alphabets`, `.Literals`, `.Classes` for CLASS and SYMBOLIC CHARACTERS, `.Currency`, `.Locales`). It
declares the NAMES into the unit's symbol table (`ConfigurationNames.cs`: the alphabet-, class-, symbolic-character-, ordering-,
dynamic-length-structure-, locale- and mnemonic-names and the switch-status condition-names, since listing step 6b slice 4,
docs/rearchitecture/DESIGN-listing.md section 6.7.1) and the other facts into its `ConfigurationSlice` (`DataBindState.Configuration`: the
program collating sequences and classification, the decimal point, the currency set), and holds none of them, and it asks the data
binder only for what is not SPECIAL-NAMES: the §2023:8.3.2.2 declaration funnel, the constant-name readings, the method tier of a name lookup.
Every reader of those facts (picture analysis, the literal binders, the procedure binders and the emitters) reads
`Data.State.Configuration`, or identifies a name through the symbol table; a contained unit's slice is seeded from its container's by
`ConfigurationStep` (the one producer, step 5 of the extract), which also hands the container's names down
(`SymbolTable.InheritConfigurationNames`), so the binder carries no `InheritFrom` and the data binder no `InheritConfiguration`. The REPOSITORY specifiers
are `RepositorySpecifierBinder` (`DataBinder.RepositorySpecifiers`) and the configuration-literal readings `DataBinder.Configuration.cs`. The emitters read no slice: they read
`ConfigurationFacts`, the value the slice makes for `DataBindResult` (`ConfigurationSlice.Facts`; the Extract removed the
emitters' pairs onto `ConfigurationSlice`).
*The file binders as built.* The FILE concern is eight types, each made once by the data binder, from the binder and its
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
shapes, all through `BindSession`; after the group
tail (StorageComputed), when every slice is frozen and every fact set complete, the output is `DataBindResult`, the
immutable record that replaces `DataBinder` on `BoundUnit.Data`, `BoundCompilation.InterfaceData` and
`EmitContext.Data` (§8.1's largest refusal). *As built:* `DataBindResult` (`Binding/Bound/DataBindResult.cs`) is
made once per element by `DataBinder.Result`, called by `ElementBinders.Freeze` after the group tail and the validation
passes (it refuses a binder whose watermark is not the tail's terminal phase, `EditionConformanceChecked`); it carries the
frozen `ForestSlice`, `FileSlice` and `StorageTierSlice` (moved to compiler.model, `Binding/Model/`, with them), the
`ReportScope` and `UnitChecking`, `ConfigurationFacts` (the six configuration facts the emitters read, made by
`ConfigurationSlice.Facts`), `LinkageFacts` (the linkage roots, formals, RETURNING item, suppressed root fields and EXTERNAL
backings), the range-collation carriers, APPLY COMMIT, the three edition facts, and the answers the emitters ask
the binder (`HasStaticStorage`, `DeclaredCapacityRegisterTables`, the cell lifetimes `LifetimeOfCell` / `CellFieldsOf`).
The binders and resolvers are binder-side state, `ElementBinders` on `BindSession.Binders` (each program unit, each class
half, each interface): `BoundUnit.Refs` and `OoClassUnit.Refs` / `FactoryRefs` are gone, every binding phase that needs an
element's binder asks the table, and `CompilationGroupBinder.Session` hands a binder-side reader (a test of a binder rule) the
session after the bind. The parts of the result name value types that the alphabet-family Move (`LinkageFormal`) and
the report-model Move (`ReportScope`, `RangeCollationCarrier`, `NumericDisplayForm`, `CellLifetime`, `CallExternalBacking`) move to
compiler.model; until then those pairs are tolerated rows of §8.1's list. `DataItem` is not yet immutable
after binding: that is the seam which `DataBindResult` is now the place to enforce. `DataBinder` keeps only the orchestration that builds the state, runs the
pipeline and returns the result (`DESIGN-module-topology.md` §2.5's "thin orchestrator + named passes", with the
slices and fact sets as the seam it lacked).
**The members the extract widened (as built).** Steps 1–10 widened members of `DataBinder` from `private` to
`internal` so the binders and passes carved from it could reach them. The C# type system says no more than "the
assembly", so the boundary is a rule: a member of `DataBinder`, of the binders carved from it (`ConstantEntryBinder`,
the file binders, `LinkageBinder`, `OoDataBinder`, `ReportSectionBinder`, `SpecialNamesBinder`) or of the services
carved from it since (`ValueLiteralScreen`, `TypeExpansion`, `DescriptionInheritance`, `UserWordDeclarations`, and the types of
`Binding/DataDescription/` with their four neighbours, below) that no
other type reads is private, and a new reader of a binder's member is a decision written in the change that adds it. The landing made
the fifteen members no other type read private (among them the constant binder's `ConstantScope`, `DeclaredConstant` and `ConstantBindState`, the
file binder's `SuppressWhenOperands`, and
`DataBinder.InheritGlobalSubtree`, `ValueOperandReader.SymbolicRaw` and `DataBinder.ImpliedReportPicture`) and moved one to its final owner: the
§2023:13.18.38.3 SR20 byte-range test `DependingInsideTableRange` is `DependingAdmission`'s, the one admission of an OCCURS
DEPENDING ON object and its only reader.
**The data binder's own value slices, as built.** *The estimate above was wrong about what is left:* the usage facts,
the sign facts, the REDEFINES classes and the OCCURS facts are fields of the `DataItem` forest (`item.Pic`, `item.OwnSign`,
`item.Class`, `item.OccursSpec`), which the ordered pass list writes and which no binder field holds (the paragraph above); the
tables the binder DID hold were the type forest's roots and name tables, the file tables, the storage-tier channels, the clause
memories the entry walk leaves for the screening passes, and the two implicit registers. They are five more slices of
`DataBindState`, each field in exactly one, each with `internal` mutators and read-only views, and every reader reads them
through `State` (`DataBinder` keeps no forwarder and declares no
public or internal collection of its own, and a slice's mutator is called only from its writer's file):
- `ForestSlice` (`State.Forest`): `Roots`, `WorkingStorageRoots`, `LocalStorageRoots`, the name tables `ByName` and
  `Conditions`, the element's own index declarations (`OwnIndexes`) and type declarations (`TypeDeclarations`) in order, and
  `ScreenNames` (the index-names, CAPACITY register names and type-names are the symbol table's since listing step 6b, kb/Work
  PB5932, the register read gated: a lookup before `CapacityRegistersMinted` throws), and the inheritance
  tier of a container's GLOBAL names (`DeclaringDepth`, `InheritsGlobalData`, `DeclaresOwnDataName`, which read the tier and
  so live beside it). Its writers are the declaration walk (`DataBinder.RegisterName`, `RegisterCondition`, `EntryRunWalk`,
  `InheritGlobalSubtree`, the post-build TYPE copies through the same funnel) and `DynamicResolvePass`, and one LATE door,
  `AddTemporaryRoot`, which `CompilerTemps` uses for the temporaries the PROCEDURE binders mint (see below); every
  insert takes the method scope that owns the record (§2023:11.7.4 GR5), so a name still joins the index of the
  source element that owns it.
- `FileSlice` (`State.Files`): `Declared` and `FilesByName`, written by `Declare(name, file)` from the SELECT entry
  (`FileControlBinder`) and, by `FileSectionBinder`, from an FD or SD that no SELECT specified (§2023:13.4.5.3 SR1, §2023:13.4.6.3 SR1); `DataBindState.VisibleFiles`
  reads it with `InheritedGlobals.Files`.
- `StorageTierSlice` (`State.StorageTier`): the four static channels and `IsStaticMember` (§2023:13.5.4 GR1), and the pointer pass's
  cell backings, BASED bridges and `AddressableCellOf` (§2023:13.18.5); written by `PtrBindBasedAndAddressablesPass` and
  `RouteStaticUnitStoragePass`, and through one LATE door, `ClaimTemporaryCell` (see below).
- **The two slices that are not frozen when the data phases end (review round 1; the estimate "the binders read the frozen
  value slices" was wrong for them).** The PROCEDURE binders mint compiler temporaries, and a temporary is a root of the forest:
  `CompilerTemps.Create` appends it to `ForestSlice.Roots` (`AddTemporaryRoot`; the subscript, sending-value, ACCEPT and
  function-result temporaries), and the function-result temporary of a user-defined function whose RETURNING group rides managed
  slots claims a cell (`DataBinder.ClaimTemporarySlotCarriedCell` from `UdfBinder`, §2023:8.4.3.2.4 GR1 → `StorageTierSlice.ClaimTemporaryCell`),
  both after `RouteStaticUnitStoragePass` read the claims. A temporary is per-activation, so neither reaches a static channel.
  A program's or function's class has one instance per activation, so its temporary is a field; a method's, and a clause operand's, is
  a local of the code that evaluates it (`ProcedureBindState.TemporaryOwner`), or a cell saved and restored around that code.
  These are the slices' two LATE doors, each a method of its own with its one caller
  (`AddTemporaryRoot` from `CompilerTemps` only,
  `ClaimTemporaryCell` from `DataBinder.Ptr.cs` only, `ClaimTemporarySlotCarriedCell` from `UdfBinder` only, and the data-phase
  `ClaimSlotCarriedCell` from `PtrBindBasedAndAddressablesPass` only), and `ForestSlice.Roots` / `StorageTierSlice.AddressableBackings`
  are complete only when the procedure binders are done. **As built (step 11):** `DataBindResult` is made after the group
  tail (`ElementBinders.Freeze`), so the two doors are shut when the forest roots and the cell backings are frozen into it.
- `ClauseFacts` (`State.Clauses`): the entries that WROTE a SIGN or a VALUE clause (§2023:13.18.52.3 SR1/SR2, §2023:13.16.3 SR10), the
  clause operands the capture already refused, the written level-88s in source order (§2023:13.16.3 SR24) and `LapsedTypeMembers`
  (§2023:8.4.2.2.1 SR4, written once by `ExpandTypesPass`).
- `ImplicitRegisters` (`State.Implicit`): the X3.23-1985 DEBUG-ITEM family and `EXCEPTION-OBJECT` (§2023:8.4.3.6.3 SR2).
And `DataBindState` now holds `Reports` (the `ReportScope` of step 7), `SumCounters` (the `FilesResolved`-gated view of it) and the
pass-completion watermark (`Watermark`, `MarkProduced`, `Require`, the P6 Step-6 gate), which the gated reads of the slices
consult. What stays private to the entry walk's types and `DataBinder` is the walk's WORKING MEMORY (the VALUE-operand caches of
`ValueOperandReader`, the report-description caches, the once-reported sets; the not-yet-bound and bound-ahead entry maps, the open descriptions and the description-completion memos
are `DescriptionDemand`'s, the binder the walk reports each entry to and a constant's length phrase demands of):
no other phase can read a private field, so none of it is a fact, and it stays the walk's (step 11,
the final step froze the slices into `DataBindResult` and left the walk's working memory private).
**The report section (step 7).** The `Reports` partial (5,341 lines, of which the first thousand were the report
model types) is three files and two classes. `ReportModel.cs` holds the model types. None of them holds a parse tree: a written
entry is a `ReportEntry` and a written condition a `ReportPresentWhen`, each one object for every replay of the entry, an operand
keeps its position and the words it writes (`WrittenWords`), and the tree a binder still reads in the procedure phase stands in
`ClauseSyntax` (`Binding/ClauseSyntax.cs`, one per compilation group), keyed by the model object. `ReportSectionBinder`
(`Binding/ReportSectionBinder.cs`, `DataBinder.ReportSection`) is the binder: it binds the RD entries
(`BindReportSection`), resolves them after the data division is built (`ResolveReports`, the `FilesResolved` pass of that
name), makes a container's GLOBAL reports visible (`InheritContainerReports`) and answers the report-item refusal
(`ReportEntryReferenceRefused`, §2023:13.8.6.2.3); it reaches the data binder's shared helpers (the clause-operand resolvers,
the picture screens, the unique-id counter) through the `DataBinder` it is built with, which the later steps that extract
those helpers replace one by one. `ReportScope` (`Binding/Bound/Reports/ReportScope.cs`, `DataBindState.Reports`) is the read side the binder
writes: `Declared`, `Visible`, `Depth` and `NearestInScope`; it holds no binder, so it is
what `DataBindResult` carries at step 11. (Listing step 6b, slice 5, kb/Work PB5932:) its names are the symbol table's: the
report-names, the sum counters (their reference arm keeps the `FilesResolved` watermark gate) and the lookups over the report
entries (`EntriesNamed`, which the one name-set resolver `SymbolTable.NearestInNameSet` reads ) moved into `SymbolTable.Reports.cs`, and every reference to them is
`SymbolTable.Identify` (docs/rearchitecture/DESIGN-listing.md section 6.7.1).
`ReportScope` is in `compiler.bound` (`Binding/Bound/Reports/`) with the report model types it holds, whose operands are bound nodes, so the
lowering reads it there; `StatementBinder`, in `Binding/Procedure/`, reads it from above. `ReportSectionBinder` replaces `DataBinder` as the owner of the `Validation` pair
(`VersionConformancePass`). The rules of an integer operand and of a level-number are binding's (`Binding/IntegerOperandRules.cs`,
`Binding/IntegerSlot.cs`, `Binding/LevelNumberRules.cs`): the binder reads them, and the two passes that screen the raw tree
(`IntegerOperandPass`, `LevelNumberPass`) read them from there.
*`LinkageBinder` (step 9).* `Binding/LinkageBinder.cs`, reached as `DataBinder.Linkage`, owns the LINKAGE /
EXTERNAL / GLOBAL facts (the linkage roots, the USING formals, the RETURNING item, the EXTERNAL backings, the GLOBAL roots,
the root fields the emitter must not declare, and the §2023:13.7.3 SR4/SR5 referenceability sets) and every writer of them; it
hands them out as read-only views and the emitter and the repository read them there. It binds over the forest its
`DataBinder` owns, so it takes that binder as `SymbolTable` does (the name tables, `BindEntries` and the unit-kind facts
stay the binder's). The old partial also held two concerns that were never the linkage binder's, and each went where its
neighbours are: the inherited-depth tier of the name tables (`DeclaringDepth`, `InheritsGlobalData`, `DeclaresOwnDataName`,
`InheritGlobalSubtree`) is in `DataBinder.cs` beside `ByName`, `Conditions` and the capacity registers it orders, and
the cell-backing forcer (`ForceStringCanonical`, `CellCanCarry`, `AssignCellComponents`) is in `DataBinder.Ptr.cs`
beside the BASED / ADDRESS OF claims that are its other callers. The views are read-only, and the data binder declares
no member of a linkage fact type.
*`ValueLiteralScreen` (as built).* `Binding/ValueLiteralScreen.cs`, reached as `DataBinder.ValueLiterals`,
owns the VALUE-clause literal screen (§2023:13.18.63.3): the one funnel every VALUE format's literal passes
(`ScreenValueLiteral`), its category and range halves (`ValidateValueCategory`, `ValidateNumericValue`,
`ScreenNumericEditedNumericLiteral`), the THROUGH pair's one-finding merge (`ScreenRangeLiterals`), the format-2 per-occurrence
screen (`ScreenTableValueLiterals`) and the PICTURE digit-capacity screen (`ScreenPictureDigitCapacity`). The fixed-point stored
shape it compares with is the picture's own (`PicInfo.StoredShape`, which the §2023:14.7.7 composite reads too). It reads only the `EditionContext`, so the
entry walk, the condition-name binder, `ReportSectionBinder` and the two VALUE passes share one instance and none of them
needs a `DataBinder` member for the rule. Reading a literal out of the parse tree (`RawValueOperandText`) is
`ValueOperandReader`'s and ordering a condition-name's values against the collating sequence (`ConditionValueOf`)
`ConditionValueRules`'s.
*`TypeExpansion` (as built).* `Binding/TypeExpansion.cs`, reached as `DataBinder.Expansion`, owns the
composition of a data description from another: the TYPE clause (§2023:13.18.57.1) and the SAME AS clause (§2023:13.18.49.1).
It completes each type declaration as a declaration (`ExpandTemplate`, with its in-progress map that detects the
§2023:13.18.58.3 SR2 recursion), clones the source's subordinates, condition-names and RENAMES aliases onto a subject
(`ExpandType`, `ExpandSameAs`, `CloneItem`, `CloneConditionOnto`, `CloneRenamesOnto`) and holds the composed subject to
the restrictions the two clauses share through one screen each (`CompositionClause`;
`ScreenComposedBased`, `ScreenExternalRecordTypes`). It composes over the forest its binder owns, so it takes the binder as
`LinkageBinder` does; the description copy itself (`DescriptionCopier`, which the compiler temporaries share), the
clause-copy wrapper and the late-binding entry points of the description completion stay with the binder, and
`InTypeDeclaration`, the model predicate a dozen readers ask, is a static of `DataForests`.
*`DescriptionInheritance` (as built).* `Binding/DescriptionInheritance.cs`, reached as `DataBinder.Inheritance`,
owns the inheritance of a data description's USAGE and SIGN clauses: the §2023:13.18.60.4 GR1 usage walk
(`UsageInheritanceWalk` and its group and elementary arms, with the §2023:13.18.29.3 GROUP-USAGE screens and the one
`.Muted` scope a copied fact takes), the §2023:13.18.52.4 GR1 sign walk (`InheritSignWalk`), the
derivations both read (`DeclaredUsageOf`, `InheritedUsageAt`, `InheritedSignAt`) and the two appliers a TYPE or SAME AS
composition also asks (`ApplyEffectiveUsage`, `ApplyEffectiveSign` through the one `WithInheritedSign`). `UsageInheritancePass`,
`InheritSignClausesPass` and the description completion ahead of the pipeline (`CompleteDescriptionAhead`, which keeps only its
memo, asked through `DataBinder.CompletedAhead`) drive it. It takes the binder as `TypeExpansion` does, reading its `Edition`
and `State`; the §2023:13.16.3 SR8 picture-less verdict (`Sr8PicturelessVerdict`) is `UsageClauseRules`'s, which the entry asks too.
*`UserWordDeclarations` (as built).* `Binding/UserWordDeclarations.cs`, reached as `DataBinder.Words`, is
the one declaration funnel of a user-defined word (§2023:8.3.2.2): `DeclareUserWord` and the rules it asks of a word as
declared (one type per word, at least one letter, a second unqualifiable declaration, a REPOSITORY intrinsic-function-name
used as a user-defined word), the recorder of a configuration name's use, the unit's own name, the COPY words below 2002,
and the REPOSITORY intrinsic membership (`IsRepositoryIntrinsic`, `TryIntrinsicOfThisCompilation`). Every binder, pass and
driver that declares a word calls `Words.DeclareUserWord`. The census itself (`OwnWords`, `WordCensus`) and the COPY words
the driver hands over (`CopyWords`) are init-time facts of the binder and stay there.
*The data description entry (`Binding/DataDescription/`, as built).* Binding one data description entry is three steps, each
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
*Seam:* `IBindPass` over its declared views (value slices and fact sets), `ProcedureBindState`'s three shapes, and
`DataBindResult`; step 1 carries every field named above.
*Step 10, `OoDataBinder`, as built.* `DataBinder.Oo.cs` is gone. `Binding/OoDataBinder.cs` holds a class unit's
OO half, one per binder (`DataBinder.Oo`, made from the init-only `DataBinder.OoRole` the driver sets): the method roster
(`BoundMethods`), the method-scoped roots, the root-to-method owner map (`RootOwner`), the method declaration context
(`BindingMethodScope`, `BindingMethod`, `EnterMethodDeclarations`), `BindMethodData` (a method's LINKAGE and
LOCAL-STORAGE, its header formals), `BindPropertyClauses`, `BindObjectRefDescriptor` and the class-member-name
reservation. It asks the binder for the entry binding every element kind shares (`DataEntryBinder.BindEntries`, and the binder's own `DeclareDataEntries`,
`BindRemainingConstants`, `CompleteDescriptionAhead`, `SealLinkageRules`). What the partial held that is
not OO went to its own home: `Binding/OoMethodDataScope.cs` (the per-method name scope; in `Binding/Model/`), `Binding/CompilerTemps.cs`
(`DataBinder.Temps`: THE ONE constructor of a compiler temporary, the object-reference families that go through it, and
the clone pairs `StorageFormPass` re-syncs), `Binding/OoPendingPropertyOp.cs` (the entry type of
`ProcedureBindState.PropertyOps`), `ProcedureBindState.ClaimInterleavedReceiver` and `MoveBinder.ReceiverOpensAtRunTime`
(the receiver claims, whose one asker is MOVE). The scope-aware resolver's four accessors (`Symbols`, `ActiveScope`,
`ScopeOf`, `NameScopeOf`), the four static-storage channels (`StaticRootFields` and its three siblings, with
`IsStaticMember`) and `IndexDeclarationsUnder` moved, text unchanged, into `DataBinder.cs`: the static channels are
written by `RouteStaticUnitStorage`, the StaticStorageRouted pass, which takes them with it.
The boundary: no `DataBinder.Oo*` partial or member beyond the door; one maker of
the OO binder; one constructor of a compiler temporary. `StatementBinder`'s reads of `OoDataBinder` and
`CompilerTemps` are inside its own layer since it moved to `Binding/Procedure/` (PB2347).

**(2) `WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog`**, with its twins `WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptors`
(the front end's descriptors, of a second record `(Code, MessageTemplate)`) and `WiseOwl.Cobol.Editions.EditionCodes` (the four codes of
the edition gate). *As built: data plus a generator, every identity kept.* A diagnostic is one JSON file,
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

**(3) The intrinsic functions of the runtime** (`Intrinsics/`; from `CobolIntrinsics` and `CobolDate`); their members are emitted text.
*Responsibilities.* A numeric function has one body per carrier (`…Scaled`, `…Real`, `…Dec`, `…Exact` and `…Wide`), and the partials of
`CobolIntrinsics` were those ARMS, the measured defect shape: a rule corrected in one arm. The families are those of §15 ("Each intrinsic
function definition specifies: the name…, the type…, the arguments…, the returned value", §2023:15.1).
*Target types, as built,* one `public static class` per family in the namespace of the runtime, each holding every carrier's body of a function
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

**(4) `WiseOwl.Cobol.Binding.ReferenceResolver`** (its partial and nested types). *Responsibilities, from the members.* Qualification ("Qualification is the specification of superordinate names from the
hierarchy to which a user-defined name belongs", §2023:8.4.2.2.1); subscripts ("Subscripts are used when reference is made to an
individual element within a table of like elements", §2023:8.4.2.3.1) including ALL and index-name subscripts; reference
modification ("Reference modification defines a unique data item by specifying an identifier, a leftmost position, and a
length", §2023:8.4.3.3.1); the item-to-`Place` construction (the ONE builder); the report
counters; object properties; and the closed answer `RefResolution`.
*Target types, as built* (each `internal sealed class X(ReferenceResolver refs, DataBinder data)`, composed lazily by the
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
builds at bind time so the backend reads finished `Place`s. *Estimate corrected:* the design text named LINAGE-COUNTER,
PAGE-COUNTER and LINE-COUNTER for `CounterResolver`, but the resolver holds no arm for those three (the identification step
stops at `SpecialRegister` and the statement binder routes them to `BoundLinageCounterRef` / `BoundReportCounterRef`); the code that
was a counter in the resolver is the REPORT SECTION SUM counter (§2023:13.18.54.4 GR5), which is what the type owns.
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
through `ReferenceResolver.ReportOnce`, which a probe is never granted — it replaced the resolver's `Diagnosed`, the three
index-name and LINKAGE-leg sets of `NameResolution` and the three condition-name sets of `ConditionBinder`. *Not built, by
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

**(5) `WiseOwl.Cobol.Binding.Procedure.IntrinsicBinder`** (one file; its hand `case Bound…` arms are counted
by its Extract note); with `IntrinsicArgumentRules` and `IntrinsicCatalog` (a table written as
code).
*Responsibilities.* FUNCTION-reference binding per §15 family: argument binding and the argument screens, result
typing (`IntrinsicResultType`), the catalog lookup, the keyword-omitted routing below 2002 (§2023:8.4.3.2.3 SR2, the
sanctioned behavioural read of `DESIGN-version-conformance-pipeline.md` §1.1 item 3), and the per-function windows
(TRIM's argument 2, the FORMATTED-* family, the NUMVAL family, RANDOM, LENGTH and BYTE-LENGTH, the EC-ARGUMENT
functions).
*Target types.* A family is not what decides how a function binds; its general format is, so the split is by format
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
*Amended:* the procedure-region rules the bound arm grew after R0 — the SORT/MERGE/COMMIT/ROLLBACK
placement in a SORT or MERGE procedure, the COBOL-85 RELEASE/RETURN range with its CALL reach, and the COBOL-85 USE BEFORE REPORTING
PERFORM range — are their own type, `Validation/ProcedureRangeRules`, built once per group in `Run` and called by `WalkProgram` at the
point it always called them, so the diagnostic order is unchanged by construction; the MERGE removal still reports through
`ConstructRegistry.VerdictAt`. A program's sort-merge procedures are ONE enumeration (`Binding/Procedure/SortMergeProcedureRanges`,
read per statement, a refused SORT or MERGE's resolved procedures included) built once per program, which `ProcedureReach` reads for
its SORT/MERGE half too. The bound arm that Extract takes out is then the registry gates alone.

**(7) `src/WiseOwl.Cobol.Runtime/Exceptions/ExceptionState.cs`** — one file, three types: `ExceptionEngine`,
`ArgumentSubstitute`, and the static `ExceptionState` the generated code calls, which is a forwarder today
(`ExceptionState.cs:1672-1691`: `private static ExceptionEngine E => RunUnit.Current.Exceptions; public static string?
LastName => E.LastName; …`).
*Responsibilities, by subject.* Raise and dispatch (`DispatchResult`; the PERFORM-frame and declarative interplay with
`PerformFrame`); the last-exception record and its readers (the EXCEPTION-STATUS, -STATEMENT, -LOCATION and -FILE
functions, kb/Work R04–R07 and R14 each fixed one arm here); propagation across activations (CALL, INVOKE and
function boundaries); the I-O merge (EC-I-O against the file status); argument incompatibility (the EC-ARGUMENT
family).
*Target types:* `ExceptionEngine` keeps raise, dispatch and the checking state; `LastExceptionRecord` (the
status–statement–location–file record and its readers), `ExceptionPropagation`, `IoExceptionMerge`,
`ArgumentExceptions` (with `ArgumentSubstitute`); one file per type (§8.2 rule 3). **The static `ExceptionState` is
deleted, not kept** (CLAUDE.md rule 4: no forwarders). The plan already decided its end: P15 Cut 3 item 4a
(owner-ratified, `DESIGN-runtime-library.md` §6 Q3) deletes the static runtime facades and has emitted code
reach the instances through the run-unit driver's one captured `RunUnit` local, routed through the runtime façade. So
the extraction is the same change as that one: this split and Cut 3 (which deletes the facade) land together, and
emitted calls name the owning type's member through its `RuntimeMembers` handle (9) (`ExceptionState.Set(…)` becomes
the engine's, `ExceptionState.LastName` the record's); every case that raises, propagates or reads an exception changes
its emitted call text once, with identical program output (§4). Split after Cut 3, the engine would rewrite the same
emitted calls a second time (the second rewrite item 4a was ratified to avoid), so neither lands alone. *Seam:* the engine and its parts, reached from the captured `RunUnit` through `RuntimeMembers` handles.
*Steps:* one, grouped with Cut 3.
*Activation context.* The facts that belong to ONE activation are no engine state:
`ActivationContext` (`Runtime/Exceptions/ActivationContext.cs`: the nonfatal selector, the COBOL-85 edition answer, the
activator's EC-EXTERNAL mask and its EC-FLOW-APPLY-COMMIT checking) rides on the activation's `ModuleStack` frame, which the
engine reads through `IActivationIdentity.Running`. `ProgramTable.RunMain` and `CallProgram` push it with the frame, a method's
frame inherits it and its prologue installs its own selector (`ModuleStack.InstallSelector`), and the frame's pop restores
the activator's, so no boundary saves or restores a fact by hand. The one frameless writer is
`ExternalStore.DescribeAtMethodActivation` (§2023:14.9.23.4 GR7d precedes GR7e: the check runs before the method's frame
exists), and no other code writes the context. This split leaves the context where it is.
*The values layer's raise contract (decided in kb/Work's adjudication).* Deleting the facade leaves the value
kernels with no route to the engine: 18 files of `Values/` (56 uses) raise through `ExceptionState.…`, and
`LocaleCollation` reads `RunUnit.Current.Locale`, a value kernel three frames below any emitted call reaching up through
control. Neither alternative is taken: `RunUnit.Current.Exceptions` at each site is 56 edges from values up into control (and
the per-access AsyncLocal read on a raise path), and an ad hoc engine argument per kernel is no contract. The route: the
values layer declares the ONE condition-raising contract it needs, an interface in its own namespace holding exactly the
members its kernels call (`IsChecked`, `RaiseIfEnabled`, `RefModViolation`, `ReturnedValueConversionError` and `EditionRule`,
with `CheckedCondition` naming the condition); `ExceptionEngine` implements it from above; a kernel that raises receives
it from its caller, and the emitted call passes the captured run unit's engine through its `RuntimeMembers` handle, the
handle Cut 3 introduces, which is why the threading lands with Cut 3 and not before it. `LocaleCollation` takes the current
LC_COLLATE locale from its caller (`Snapshot` and the current-locale resolve receive the `LocaleState`).

**(8) The bound tree's files, `Binding/Bound/`.** Each of the seven `[BoundNode]` roots has a file named for it (`BoundExpr.cs`,
`BoundOperand.cs`, `BoundBoolExpr.cs`, `BoundCondition.cs`, `BoundStatement.cs`, `BoundPerformControl.cs`, `BoundSetTarget.cs`), with the leaves of the six
small ones. `BoundFailure.cs` holds the error node's contract. The leaves of `BoundStatement` are in a file per verb family: `BoundArithmetic.cs`, `BoundMove.cs`,
`BoundControlFlow.cs`, `BoundFileIo.cs`, `BoundPointer.cs`, `BoundSet.cs`, `BoundSearch.cs`, `BoundReportWriter.cs`, `BoundDisplay.cs`, `BoundExceptions.cs` (the
exception-condition statements), `BoundOperandEvaluation.cs` (activation sites and receiver brackets), and `BoundCall.cs`, `BoundSort.cs` and their like. The program shell is
`BoundProgram.cs`, the debugging targets `BoundDebug.cs`. A new leaf goes to its family's file.
Also in `Bound/` and not nodes, and staying there: the bound-tree computations `BoundStores`, `BoundReferences`, `MoveClassifier` and `MoveOverlap`, which read
the tree and the model alone and which nodes, `DebugTriggerPlanner` and the emitters ask (§8.1; PB2391). A rule table that names no node is the model's:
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

**(10) `WiseOwl.Cobol.Compiler.Binding.NameTables.SymbolTable`** — no candidate of the R0 record: listing step 6b gathered every name table
into it after R1 was approved (`DESIGN-listing.md` section 6.7.1), and a later review found it. **Designed (kb/Work PB6476, the decision record); built: step 1 (the namespace and the call-site rule), step 2 (
`NameKeys`, `ObjectClassNames`, `RepositoryScope`, the key half's call arm), step 3 (typed
identification), step 4 (the method tier), step 5 (the rest of the group tier), step 6 (the comparisons), step 7 (every report leaves the namespace), step 8 (`ElementEntries` and the leaf tables), step 9 (`ProcedureNames`, `PrototypeNames`, `FileNames`), step 10 (`ReportNames`, `ConstantNames`), step 11 (`TypeNames`, `IndexNames`, `CapacityRegisterNames`), step 12 (`DataNames`, `ConditionNames`, `QualifierChains`) and step 13 (`NameSet`, `Declarations`, `SymbolTable` one file): the decomposition is built.**
*Responsibilities, from the partials and the members* (as the type stood before the decomposition; since step 13 it is one file, the composition of the tables below). One `partial class` in the files of `Binding/NameTables/`, which declare
`namespace WiseOwl.Cobol.Compiler.Binding.NameTables` (step 1). Seven things live in it:
- **The compilation group's tier**, one object per group and no member of an element's table: the object-class-names and
  interface-names with their import and their answers (`ObjectClassNames`), the REPOSITORY scope of one source element read
  from the parse tree (`RepositoryScope`), the program and function units by word (`ProcedureUnitNames`; these are top-level types of the namespace since step 5), the
  parameterized-definition tier (`ExpansionNames`, `FormalSubstitution`), the entries and the occurrence
  ledger (`EntryStore`, `NameEntry`), and the per-source-element census of "Within a source element, a given
  user-defined word may be used as only one type of user-defined word" (§2023:8.3.2.2; `UserWordCensus`).
- **Comparisons of written names that read no table**: CORRESPONDING pairing (`CorrespondingMembers`,
  `NamesakeCounts`), the LINKAGE helpers (`AddressedNames`, `LinkageNames.AddressedBy`,
  `LinkageNames.RedefinedAmong`, `LinkageNames.IsRedefinedAmong`, `LinkageNames.NeedsQualificationAmong`), the END-marker checks
  (`EndMarkerNames.Agrees`, `EndMarkerNames.NamesAny`) and the constant reader that walks the parse tree before any
  table exists (`PreBindConstants.Identify`). They were members only because the ownership rule admitted a name
  comparison nowhere else.
- **A pass that reports**: `SymbolTable.ResolveProgramPrototypes` and `SymbolTable.ResolveFunctionPrototypes` take the unit, the
  `RepositoryResolver` and the `ElementBinders`, resolve every specifier and report REPO-1 and COBOL2969;
  `SymbolTable.RepeatedRepositorySpecification` reports the §2023:12.3.8.3 SR1 difference ("all the specifications for that name
  shall be identical"). Three more members report: `ObjectClassNames.Resolve` words the not-declared refusals of an
  object-class-name or interface-name (two `EditionContext.Error` calls), `SymbolTable.SumCounterOperand85` reports the ambiguous
  sum-counter reference, and `SymbolTable.ClosesConstantCycle` asks the constant binder to report the cycle.
- **The element's tables, one name class per partial, each a set of fields on the one type**: configuration-section names (nine
  classes, `SymbolTable.Configuration.cs`), cd-names, property specifiers, DEBUG-ITEM registers, procedure-names, program and
  function specifiers with their prototypes, file-names with the record keys, report-names with the report section's entries, sum
  counters and VARYING counters, constant-names (own, per method, inherited), type-names with the lapsed members, index-names,
  CAPACITY registers, and the data-names, condition-names, screen-names and data entries with the qualification walk.
- **The rules across classes**: the method tier's precedence (`TieredNames<T>` with `MethodTiers.Declares`,
  "the use of that word in this method refers to the declaration in this method", §2023:11.7.4 GR5; written again per class),
  the nearest-declaring narrowing (`SymbolTable.NearestDeclaring`), the one enumeration of the name set
  (`SymbolTable.NearestInNameSet`, as built) and the inherit and hide sweeps a contained element runs.
- **The recording funnel**: `SymbolTable.Identify` (two overloads) and the typed data-name, condition-name, index-name, file and
  report questions beside it, which record the occurrence and make the `IdentifiedName`.
- **The declaration facts**: `Declarations` (its own type since step 13, the instance `SymbolTable.Declared`), which answers only `DeclarationFact`.

*The ownership unit is the namespace, and its name is `NameTables`.* Were "inside the one store" of ownership rules (1), (2)
and (5) (`DESIGN-listing.md` section 6.7.1) lexically inside the type, a table, a `CobolName` or a name comparison could only be
a member or a nested type of `SymbolTable`: the rule that keeps names in one place would also make the type grow. The unit is the
namespace `WiseOwl.Cobol.Compiler.Binding.NameTables`, folder `Binding/NameTables/` (§8.2 rule 1): a type of that namespace may
hold a name table, make a `CobolName` and compare names, and nothing outside it may. A type cannot be the unit, because every
sibling table would then need a second rule to admit it; a folder path cannot, because §8.2 rule 1 already makes the folder and
the namespace one fact. The folder cannot keep its name: a namespace `Binding.SymbolTable` beside the type `Binding.SymbolTable`
makes every `SymbolTable` in `Binding` bind to the namespace (CS0118). The type keeps its name, which every
caller and design document uses for the element's table; the folder takes the name of what it holds. `Symbols` is not
used: `WiseOwl.Cobol.Compiler.Symbols` is the snapshot's layer (`compiler.symbols`), and a second `Symbols` segment under
`Binding` would hide it from every partially qualified name there. The namespace joins `compiler.binding` (§8.1 row 9; the table
reads the binder and the binder reads the table, which one layer permits).
C# has no namespace-private access, so the ownership rules state by symbol what `private` states inside a type. Rule (1)
admits no name-keyed table outside the namespace and rule (5) no name comparison there. Rule (2) has two halves:
- *The key half.* Outside the namespace, no `CobolName` is constructed and no call takes a `string` and gives a `CobolName`
  (`NameKeys.Key`, below).
- *The lookup half is a CALL-SITE rule.* A rule on DECLARATIONS alone (no member that is not effectively private takes a
  `CobolName` and gives a binder type) holds only while the tables are nested: a nested table's lookups are effectively private
  because the nested type is, and lifted to an `internal` top-level type, each one breaks it (`ConfigurationNames<T>`'s and
  `ProcedureNames<T>`'s lookups, `IndexNameTable.Candidates`, `TieredNames<T>`, the resolvers `NameClasses` calls). Exempting the
  declarations of the namespace and stopping there would be unsafe: code outside it can already hold a `CobolName`
  (`NameKeys.WordOf` answers one to `VersionConformancePass`), so it could call a table's `internal` lookup directly, skip the
  recording funnel, and the cross-reference listing would silently lose that reference. So the half governs CALLS: outside the
  namespace, no code invokes, indexes or converts to a method group a member that takes a `CobolName` and gives a binder type
  (returned or `out`), wherever the member is declared; a DECLARATION of such a member belongs inside the namespace or is
  effectively private, and a private one outside is never used. The recording funnel is then the only door, whatever
  accessibility C# lets the tables have.

*Target types,* every one a top-level type of `Binding.NameTables` in a file of its own name (§8.2 rules 2 to 5; the `…Names`
suffix is the house form the nested tables already use, and each name is the name class the standard gives):
- *The keys.* `NameKeys` (static: `Key`, `WordOf`, the two `PositionOf`), the one maker of a `CobolName` from text.
- *The group tier.* `ObjectClassNames` (was `ClassNames`: the SPECIAL-NAMES class-names are a different class, `NameClass.ClassName`,
  and the two must not share a word), `RepositoryScope`, `ProcedureUnitNames` (was `UnitNames`), `ExpansionNames` with
  `FormalSubstitution`, `EntryStore` with `NameEntry` (was `Entry`) and `NameDeclaration<T>`, in one file (its `Occurrences`
  partial folds in: one store, under the size bar), `UserWordCensus`, and `DeclarationRefusals` (the declaration funnel's
  report-once sets, `FirstRefusal`, with the `DeclarationRefusal` enum). `UserWordCensus.Conflict` stays where it
  is: two reporters word one conflict through it.
- *The comparisons.* `CorrespondingMembers<T>`, `NamesakeCounts`, `LinkageNames` (static, with `AddressedNames`), `EndMarkerNames`
  (static) and `PreBindConstants` (static). A static comparison whose subject has a table goes to that table's type
  (`SymbolTable.DirectiveNamesFile` and `SymbolTable.DistinctFileNamesWritten` to `FileNames`, `SymbolTable.CdEntryNamesElsewhere` to
  `CommunicationNames`, `SymbolTable.RepeatedIndexNames` and `SymbolTable.SpellsIndexName` to `IndexNames`,
  `SymbolTable.NamesContainedProgramHolding` and `SymbolTable.IsRefusedFunctionReference` to `PrototypeNames`).
- *The pass.* `RepositoryPrototypeBinder` (`Binding/`, beside `RepositoryResolver` and outside the namespace: it holds no table) resolves the specifiers
  and reports; the store answers and never reports. It reads the specifiers the table declares, in declaration order, and hands
  back each resolved prototype by its written word, which the table keys and joins to the specifier's entry. The SR1 comparison
  stays a fact of the table (the first specification of a name); its report moves to the one member of the binder both callers ask.
  The other three reporters leave in the same step, each becoming a fact with its reporter outside the namespace:
  `ObjectClassNames.Resolve` becomes `OoNameResolution.Resolve` (`Oo/`), which asks `ObjectClassNames.Lookup` and, when it finds
  nothing, `ObjectClassNames.WhyUnresolved`, a closed answer (the standard class not declared in the REPOSITORY paragraph, a
  definition of the group not declared there, no definition) that it words with the caller's code and rule;
  `SymbolTable.SumCounterOperand85` answers the register, nothing, or the count of the counters the reference cannot tell apart,
  and its two callers (`ReportSectionBinder`, `OdoResolvePass`) report through one member of the report section binder;
  `SymbolTable.ClosesConstantCycle` answers the re-entered constant and `ConstantEntryBinder` reports it. After the step the
  namespace calls no diagnostic sink and hands no `EditionContext` to a callee, with no classified exception.
  *One thing is not a report and stays:* a recording point records the USE of a word in the §2023:8.3.2.2 census of the element
  it is written in (`ObjectClassNames.Lookup` through `SourceElementScopes.RecordReferenceUse`, `SymbolTable.Identify` through
  `UserWordDeclarations.RecordConfigurationNameUse`), and the census's owner, outside the namespace, reports a conflict. The table calls
  no sink there.
- *The element's handle on the group's entries.* `ElementEntries`: enter a declaration, the entry of a symbol, join a later answer,
  record an occurrence (the four `SymbolTable.Record` overloads, `SymbolTable.RecordData`, `SymbolTable.OccurrenceOf`,
  `SymbolTable.NoteRedefinesWritten`, `SymbolTable.RecordRedefinition`). Every class table is constructed over it, so no table
  holds the `SymbolTable` to reach the entries.
- *The class tables.* `ConfigurationNames` (the nine classes; today's private generic becomes `ConfigurationClassNames<T>`),
  `CommunicationNames`, `PropertyNames`, `DebugRegisterNames`, `ProcedureNames` (today's private generic becomes
  `ProcedureDefinitions<T>`; `ProcedureSite`, `ParagraphDefinition` and `ProcedureCandidates` beside it), `PrototypeNames` (program
  and function specifiers, prototypes and containing definitions), `FileNames` (with the record-key names), `ReportNames` (with
  `VaryingCounterNames`, `ReportSite` and `ReportCandidates<T>`), `ConstantNames` (the element's: today's private per-tier class
  becomes `ConstantTier`, and a method's is held by its `MethodTier`), `TypeNames` (with the lapsed members), `IndexNames`, `CapacityRegisterNames`, `ConditionNames`,
  `DataNames` (data-names, screen-names and the data entries) and `QualifierChains` (the one qualification walk the data-name,
  condition-name and index-name candidates share). A table takes the binder's facts it reads as the value slices of (1)
  (`ForestSlice`, the report, file and inherited slices) and the `Scope` as an argument; none takes the `DataBinder`.
- *The method tier.* The GR5 hide is a question ACROSS classes: a method's declaration of a word in any class hides the object's
  name of it in every class, so no one class table can answer it. Before step 4 `SymbolTable.MethodDeclaresWord` answered it
  from two places, the method's tables (the nested `MethodNames`) and the constant table's per-method tier, and
  `OoDataBinder.ActiveMethodDeclares` asked it from outside. Its owner is `MethodTier`, one method's own tables of EVERY class, the constant tier included, with the one
  `Declares(CobolName)`; `MethodTiers` holds an element's tiers by method scope and answers `Declares(method, word)`, which is
  what `OoDataBinder.ActiveMethodDeclares` asks. `TieredNames<T>` is the one lookup over them: a class's table in the
  method's `MethodTier` first, then `MethodTiers.Declares` (the hide), then the element's table. The data-name, condition-name,
  type-name, index-name, CAPACITY-register and constant tables are each a `TieredNames<T>` over the shared `MethodTiers`, so no
  class holds a method table of its own. The class-specific parts stay with their class (the lapsed type members, the
  index-name's data-name-wins rule).
- *The name set.* `NameSet`: the one enumeration, built as one ordered list of rows, a `NameSetClass` flag and the table
  that answers `DeclarationFact?` for it in both views (as declared, and as a reference in a scope can name it). The arm order is
  the list's order, written once. `Declarations` (top level, the same name) selects from it.
- *What `SymbolTable` keeps.* The composition of the tables of one element, the recording funnel, and the sweeps that run over
  several tables (`SymbolTable.InheritGlobalItem`, the inherit and hide-shadowed calls of a contained element). One file, no
  nested type, no name-keyed field, no static member.

*Typed identification is a token, not a union.* `IdentifiedName.Symbol` is `object`, and the type each `NameClass`
answers is a paragraph of its doc comment that every caller restates with `is` or `as`; an arm whose answer type changes still
compiles, and its callers silently take their not-declared branch. The class a position asks for already fixes the answer's
type, so the request carries it: `NameClassOf<T>`, one `static readonly` token per identifiable class in `NameClasses`
(`NameClasses.Constant` is a `NameClassOf<ConstantDef>`, `NameClasses.File` a `NameClassOf<FileModel>`), and
`SymbolTable.Identify<T>(written, NameClassOf<T>, report, …)` answers `IdentifiedName<T>?`, whose `Symbol` is a `T`. A token holds
its `NameClass`, how its name is read (one word, or a reference rule's context) and its typed resolver, so `SymbolTable.SymbolNamed`,
`SymbolTable.ReportSymbolNamed` and `SymbolTable.ConfigurationNamed`, the three `object`-returning switches, are gone: an arm of the
wrong type does not compile, and a caller that asks one class and tests another type has nothing to test. The enum stays what
the snapshot and the listing read (`compiler.symbols` names no binder type), and the token is the binder's.
A union is the alternative the typed-identification design names. It is not taken, for three reasons. C# 15 unions are not adopted here: the owner
approved `closed` and left unions "a later candidate only" (kb/Work PB6168, §8.5), so a union is an owner decision this design
does not need. A union of every symbol kind would still be ONE answer type for every class, so the caller would still switch and
the mismatch the typed-identification design describes would still compile. And a union boxes its case, on a path the listing budget already keeps
unboxed (`SymbolTable.IdentifyIndexName`). The one class whose answer IS a sum, the procedure-name (a paragraph, a section, or the
candidates of an ambiguous reference), gets a `closed` record of three cases, `ProcedureIdentification` (§8.5), which its one
reader switches over with no default arm.

*Seams:* `NameClassOf<T>` and `IdentifiedName<T>` (what a reference asks and is answered); `ElementEntries` (what a table enters
and records through); `TieredNames<T>` over `MethodTiers` (the method tier and its one hide); `NameSet`'s row (what a class contributes to the cross-class ranking);
`RepositoryPrototypeBinder` over `PrototypeNames`' declare-and-answer members, and the closed facts the other reporters word. A
new name class is then one table type, one token
and one row.

*Order,* leaves first, the rename before the extractions and the two unifications before the tables they simplify. Each step is one
note and one change, proven by §4: steps 1, 2, 5, 6 and 8 to 13 move code and change no expression that reaches a bound node or a
diagnostic; steps 3, 4 and 7 change how an answer is typed, found or reported, never which. A difference in output is a
`kind: defect` lead, never part of the change. Fix-lane branches that touch these files land first (two of the files they change are `DeclarationFact.cs` and
`SymbolTable.UserWordCensus.cs`), so each step is cut from the main of its day and its sites are re-read there.
1. the ownership unit (move and rename): the folder and the namespace, rule (2)'s lookup half becomes the call-site rule
   above, §8.1's list gains the namespace in `compiler.binding`.
2. `ObjectClassNames`, `RepositoryScope` and `NameKeys`, under rule (2)'s key half. `SymbolTable`'s nested types, name-keyed
   fields (a dictionary, lookup or set keyed by `CobolName` or `string`) and static members stood at 20, 36 and 30 at this
   step; the target is none of each. `RepositoryScope` reads `SymbolTable.IdentifyConstantBeforeBind` (an `internal static` member until step 6
   moves it to `PreBindConstants`).
3. typed identification. Every `NameClass` member is the class of exactly one token or is answered by a typed funnel, and no
   member of the namespace answers an `object` symbol. Built: `NameClassOf` (the untyped base a list of classes of several answer types holds, with
   `Declares` for the configuration-section question) and `NameClassOf<T>`, 23 tokens in `NameClasses`, `NameReading` (one word,
   a configuration-section word that records its §2023:8.3.2.2 use, a function word, a REPORT SECTION context), `IdentifiedName<T>`
   and `IdentifiedEntry.Require` (the one no-entry refusal), `IdentifyProcedure` with `ProcedureIdentification`. Each class's
   lookup is the same expression it was, behind its token, and the callers' 49 type tests and casts are reads; none tested a type
   its class never answers, so no defect lead came of it. The configuration tables do not carry a `UserWordKind`: the token
   does. Two members of the namespace answer an `object` and are no identification, owed to step 5: the entry store's `Entry.Symbol` (a declaration's identity) and `EntryStore.LinkedSince`.
4. `MethodTier`, `MethodTiers` and `TieredNames<T>`. `Declares` asks every table the tier holds, the constant tier among them;
   `MethodTiers.Declares` is the only member that answers whether a method declares a word, and
   no type of the namespace but `TieredNames<T>` reads or writes a table of a `MethodTier`. Built: `MethodTier` (was the nested
   `MethodNames`, now holding the method's `ConstantTier`, was the nested `ConstantNames`), `MethodTiers` (`Of`, `Find`, the two
   `Declares` overloads) and `TieredNames<T>` with `NameTier`; the six lookups (data-names and condition-names through
   `SymbolTable.Nearest`, which replaces `TryNearestTable`, type-names, index-names, CAPACITY registers and the constant-name
   tier choice) each build one. *Correction, as built:* the second half of that rule is narrowed to the HIDE: no file of
   the namespace but `TieredNames`'s (and `MethodTiers`') asks `MethodTiers.Declares`. The declaring members still write a
   method's tables through `MethodTiers.Of`, and the sweeps (the visible type declarations, the CAPACITY register lists, a register's
   duplicate) read them through `MethodTiers.Find`, because neither is a precedence question; each moves into its class's table in
   the step that extracts the class (10 to 12), and the rule can then grow to the whole table.
5. the rest of the group tier (`EntryStore`, `ProcedureUnitNames`, `ExpansionNames`, `UserWordCensus`,
   `DeclarationRefusals`). Built: `EntryStore.cs` holds `EntryStore` (its occurrence ledger folded in), `NameEntry`,
   `NameDeclaration<T>` and the store's ids `SymbolId`, `OccurrenceId` and `ICandidateEntries`; `ProcedureUnitNames.cs`,
   `ExpansionNames.cs` (with `FormalSubstitution`), `UserWordCensus.cs` and `DeclarationRefusals.cs` (the enum and the two report-once
   sets, held by the element's table as `SymbolTable.Refusals`). The element's own entry and occurrence members (`Enter`, `EntryOf`,
   `GroupEntries`, the `Record` overloads) stay in `SymbolTable.Entries.cs` and `SymbolTable.Occurrences.cs` until step 8 moves them to
   `ElementEntries`. Of the two store members that answered `object`, `EntryStore.LinkedSince` is gone: the pairing check takes the
   statement and reads the sites linked since its mark inside the store (`EntryStore.VerifyPairing`). `NameEntry.Symbol` stays
   `object` *by decision*: it is the identity key of a heterogeneous store (a `FileModel`, a `DataItem`, a `NameDeclaration<T>`, a
   fresh object for a program outside the group), no reference reads it as a symbol, and typing it would need a base type over every
   declaration class of the model, which no reader would switch over.
6. the comparisons (`CorrespondingMembers<T>`, `NamesakeCounts`, `LinkageNames`, `EndMarkerNames`, `PreBindConstants`).
   Built: `CorrespondingMembers.cs`, `NamesakeCounts.cs`, `LinkageNames.cs` (static `AddressedBy`, `RedefinedAmong`,
   `IsRedefinedAmong`, `NeedsQualificationAmong`, with `AddressedNames` beside it), `EndMarkerNames.cs` (static `Agrees`, `NamesAny`)
   and `PreBindConstants.cs` (static `Identify`, was `SymbolTable.IdentifyConstantBeforeBind`, with its private walk). The two
   files that kept their members' indentation (`PreBindConstants.cs`, `EndMarkerNames.cs`) keep git's rename record, so the two rows
   citing `PreBindConstants.cs#ValueOf` are re-spelled, not re-sited. `SymbolTable.IdentifyHeaderOperand` stays in
   `SymbolTable.Linkage.cs` until step 12.
7. every report leaves the namespace: `RepositoryPrototypeBinder`, `OoNameResolution.Resolve`, the sum-counter
   ambiguity and the constant cycle. No member of a type of the namespace calls a diagnostic sink or hands an `EditionContext`
   to a callee. Built:
   `RepositoryPrototypeBinder` (`Binding/`) with TWO entries, `ResolvePrograms` and `ResolveFunctions`, not the one `Resolve` of the
   seam: every caller interleaves the two with other work (`ProcedureBindPass.BindUnitProcedure` resolves the functions, makes the
   statement binder, then the programs), so one entry would reorder the stream. The table's half is `ProgramSpecifiersInScope`,
   `FunctionSpecifiersInScope` (each specifier with the word that keys it, in declaration order), `NamesContainingDefinition`
   (the SR11 / SR15 "ignored" test, read off the containing definitions the table declared) and the one write per resolution,
   `ProgramPrototypesResolved` and `FunctionPrototypesResolved` (a null signature removes a word no provider answers). The SR1
   fact is `SymbolTable.RepeatOfRepositorySpecification`, which answers the first specification's externalized name and, when the
   repeat differs, the first as written (a text, so the fact gives no binder symbol to a string-taking member, rule (3)); its one
   reporter is the private `RepositorySpecifierBinder.RepeatedRepositorySpecification`. `ObjectClassNames.WhyUnresolved` answers the closed
   `OoNameUnresolved` (`Oo/OoNameResult.cs`), which `OoNameResolution.Resolve` words. `ReportNames.SumCounterOperand85` answers
   the counters the reference names, the candidate set `ReportItemReferences.SumCounterOperand85` (which `OdoResolvePass` asks)
   hands to the one §2023:8.4.2.2.3 SR1 verdict, `ReferenceUniqueness.UniqueOrReportAmbiguous`. `SymbolTable.ReenteredConstant` answers the re-entered
   constant, and `ConstantEntryBinder`'s private `ClosesConstantCycle` reports it. *Two reporters the design did not list left too*,
   found while building it: `SymbolTable.IsRefusedProgramReference` and `IsRefusedFunctionReference` called
   the sink's refusal-ledger answer (which counts an error recorded); the table now answers the fact
   (`RefusedProgramSpecifier`, and `FunctionPrototypeReference.Specifier`, the declarations a reference answers through on
   the refusal ledger, DESIGN-data-model.md §2.7) and the four call sites in
   `CallBinder`, `SetAddressBinder` and `UdfBinder` ask the sink. And `PreBindConstants` folded a concatenation into an
   `EditionContext` of its own; `ConcatFolder.FoldOrNull` now makes that sink, outside the namespace. The rule is wider than
   the design's three members: no METHOD of `EditionContext` or `DiagnosticBag` is invoked (a property read is a fact), no sink is
   an argument, and none is made. 36 inventory rows (26 at 2023, 10 at 2002) re-sited their witnesses to the new members.
8. `ElementEntries` and the leaf tables (`ConfigurationNames`, `CommunicationNames`, `PropertyNames`,
   `DebugRegisterNames`). Built: `ElementEntries` (enter, the entry of a symbol, `Entered`, `OneEntry`, join a later answer, the external
   program's entry, the four `Record` overloads and a fifth by position for a clause operand the model keeps, the two
   `OccurrenceOf`); `SymbolTable.Entries` is the element's one handle, and `GroupEntries`, `Enter`, `EntryOf` and
   `SymbolTable.Entries.cs` are gone. *Correction:* `RecordData`, `NoteRedefinesWritten` and `RecordRedefinition` stay on the
   table until step 12: each asks the data-name table's `DataEntryOf`. The four leaf tables are each a type over `ElementEntries`
   (`ConfigurationNames` holds the nine `ConfigurationClassNames<T>` and the mnemonic container chain; `CommunicationNames` takes the
   `CommunicationSlice` it declares into and `DebugRegisterNames` the `ImplicitRegisters` and the uid source, value slices, never the
   `DataBinder`); the element's table composes them as `Configuration`, `Communication`, `Properties` and `DebugRegisters`, and
   `InheritConfigurationNames` and `DeclaresConfigurationName` (which hands the element's table to a token) stay on it. The four
   files kept their members' indentation, so git keeps the cd-name, PROPERTY and DEBUG-ITEM files' rename records against main; the
   configuration file's does not hold (its generic table moved out), and its 16 rows (8 at 2023, 5 at 2002, 3 at 1985) were re-sited
   with `record_verdicts`.
9. `ProcedureNames`, `PrototypeNames`, `FileNames`. Built: `ProcedureNames` (over `ElementEntries`: the program's, each
   method's and each section's definitions, `DeclareParagraph`, `DeclareSection` and the one resolution `ProcedureNamed`, which keeps
   its name and its rule order), `ProcedureDefinitions<T>` (was the nested generic `ProcedureNames<T>`), `ProcedureSite`,
   `ParagraphDefinition` and `ProcedureCandidates`, each in its own file; `PrototypeNames` (the program and function specifiers, the
   prototypes `RepositoryPrototypeBinder` writes, the containing definitions, the unit's own name and the §2023:12.3.8.3 SR1 memory,
   `RepeatOfRepositorySpecification`), with `FunctionPrototypeReference` in its own file; `FileNames` (over `ElementEntries`, the
   `FileSlice` and the `InheritedGlobals` slice: own, inherited, container and SELECTed files, the first-description index, the hide
   sweep and the record-key-names of `SymbolTable.RecordKeys.cs`, folded in). The element's table composes them as `Procedures`,
   `Prototypes` and `Files`; `InheritConfigurationNames` asks `PrototypeNames.InheritFrom` for both specifier kinds. *Correction:*
   three members stay on the element's table because they are its recording funnel, not a table: `IdentifyFile` and
   `IdentifyDataRecord` (each records an occurrence; `IdentifyDataRecord` asks `RecordData`, which step 12 moves) and the private
   `FunctionKey`, which reads the binder's `>>COBOL-WORDS` state for `Identify`. Members keep their names, so the inventory rows'
   prose still names what they cite; `SymbolTable.Files.cs` keeps git's rename record (9 rows re-spelled), and the rows citing the
   other four files (7 at 2023, 1 at 2002, 3 at 1985) were re-sited with `record_verdicts`.
10. `ReportNames`, `ConstantNames`. Built: `ReportNames` (over `ElementEntries` and the `ReportScope` slice, with the
    binder's watermark gate `DataBindState.Require` and the edition's dialect level as the two facts it reads: own and visible
    report-names with their hiding, the sum counters, the report group description entries, `SumCounterOperand85` with its closed
    answer, and the VARYING counters, whose walk is `VaryingCounterNames` with `VaryingCounterDeclaration` in a file of its own);
    `ReportSite` and `ReportCandidates<T>` in files of their own; `ConstantNames` (over `ElementEntries` and the shared `MethodTiers`,
    with the binder's current method scope and the on-demand bind `ConstantEntryBinder.BindDeclaredConstant` as two delegates, so it
    holds no binder: own, per method through `TieredNames<T>`, and inherited). The element's table composes them as `Reports` and
    `Constants`. The report entries leave the table as facts: `ReportNames.EntryDeclarations` (what `Declarations.ReportEntriesNamed`
    answers) and `NearestEntryDeclaration` (the name set's report-entry row), so the string-taking walk `EntriesNamed` stays private
    (rule (3)). *Correction:* `ReportSectionOnlyNames` and `ReportSubscriptCountersIn` stay on the element's table: each asks another
    class (the data-names, the declaration facts), so they are sweeps over several tables; `IdentifyReport` is the recording funnel's;
    `SymbolTable.QualifierWalk` becomes `internal` for the report walks until step 12 moves it to `QualifierChains`. Both files keep
    git's rename record (17 rows re-spelled).
11. `TypeNames`, `IndexNames`, `CapacityRegisterNames`. Built: `TypeNames` (over `ElementEntries`, `MethodTiers` and the
    `ForestSlice`, with the binder's `ScopeOf` and active scope as delegates: own, per method through `TieredNames<T>`, inherited, and
    the lapsed members `WithLapsedTypeMembers`, `WithLapsedTypeIndexes` and `WithLapsedTypeConditions` the data-name, index-name and
    condition-name lookups add); `IndexNames` (the element's depth-tiered table, the one resolution `IndexCandidates` with the
    data-name-wins rule, `Inherit` for `InheritGlobalItem`), with `IndexNameTable` (was nested) in its own file; `CapacityRegisterNames`
    (over `ElementEntries`, `MethodTiers` and the `ForestSlice`, with the active scope, the watermark gate and the bound methods' scopes
    as delegates). The element's table composes them as `Types`, `Indexes` and `CapacityRegisters`. *As built:* the two questions
    `IndexNames` asks that are not its own are handed to it once, at construction: the SR6 qualifier chain (`SymbolTable.IndexQualifierChainMatches`,
    until step 12's `QualifierChains`) and the cross-class hide (`NearerNameOfAnotherClassHides`, until step 13's `NameSet`), so no
    lookup allocates a delegate. `IndexCandidates` takes the reference's `CobolName` (its `Word` is the written spelling), and the
    name set's register row reads `NearestCapacityRegisterTable` as a depth and a line, so neither string-taking member gives a binder
    symbol (rule (3)). §2023:13.18.38.3 SR30's duplicate stays the element's (`DuplicatesCapacityRegister`): its name half is
    `SymbolTable.DefinedElsewhere`, its register half is `CapacityRegisterNames.DuplicatesRegister`. The three files keep git's rename record (11 rows re-spelled); the row citing the nested
    `IndexNameTable` was re-sited with `record_verdicts`.
12. `DataNames`, `ConditionNames`, `QualifierChains`. Built: `QualifierChains` (over `CommunicationNames` and `FileNames`,
    the outermost qualifier's two classes: the one §2023:8.4.2.2.3 SR4 walk `QualifierWalk`, static, and its three starts, a data
    item's, an index-name's and a condition-name's); `DataNames` (over `ElementEntries`, `MethodTiers`, the `ForestSlice` and
    `TypeNames`: the data-name multimap, the screen-names, the data entries of `SymbolTable.DataEntries.cs`, folded in with
    `DataEntryPlace`, the tiered lookup `TryResolve`, the multimap precedence `Nearest` and the §2023:8.4.6.2.1 GR3 narrowing
    `NearestDeclaring`); `ConditionNames` (the condition-name multimap, `TryResolveCondition`, the candidates the qualifiers reach,
    their nearest tier and the SELECT WHEN conditions). The element's table composes them as `QualifierChains`, `DataNames` and
    `ConditionNames`; `IndexNames` takes `QualifierChains.IndexQualifierChainMatches`. The lookups that take a name take its
    `CobolName` (rule (2), admitted inside the namespace), so no string-taking member gives a binder symbol (rule (3)).
    *Correction:* the candidate SETS stay the element's, beside its typed funnels, because each joins classes the tables do not
    hold: `DataNameCandidates` counts the report entries of the tier (the report section binder's) and, at COBOL-85, the rival
    condition-names; `NearestDeclaringData`, `NearestDeclaringConditions` and `NearerDataItemHidesConditions` ask
    the name set (step 13); `ConditionNamesRivalingData` and `DataItemsRivalingCondition` judge two classes together. So the seam is
    `DataNames.TryResolve` and `ConditionNames.ConditionsUnderQualifiers`, not a `Candidates` on each table. The step-4 rule is widened
    as designed: every reach of a method's table
    (`MethodTiers.Of`, `Find`, a `TieredNames<T>`) in the compiler is from the six class tables and the tier's own files. `SymbolTable.DataNames.cs`
    loses git's rename record, so 18 rows (9 at 2023, 5 at 2002, 4 at 1985) were re-sited with `record_verdicts`.
13. `NameSet`'s rows and `Declarations`. Every
    `NameSetClass` flag has exactly one row, under rule (4). Built: `NameSet` (`NameSet.cs`, with `NameSetClass`): one ordered array of
    rows, each a `NameSetClass` flag and a static arm that offers its class's declarations from that class's table in both views;
    `NearestInNameSet` walks the rows in order with the one tie rule (`Offer`, strictly nearer wins), and `DeclaredNearerInNameSet`
    and `ReferenceableOtherThanData` are its own. The arms are today's, in today's order (data item, report entry, sum counter,
    constant-name, index-name, file-name, report-name, cd-name, condition-name, CAPACITY register, record-key-name, type-name, procedure-name, the name
    the element's own identification division gives it); a row reads its table through the
    element's table it was made over and the forest, report and inheritance slices. `Declarations` (`Declarations.cs`) is top level,
    over the element's table and the binder it was nested beside. `SymbolTable` is one file, not `partial`: the composition, the
    recording funnel (`Identify<T>`, the typed funnels and the candidate sets they count), and the sweeps over several tables
    (`InheritGlobalItem`, `InheritConfigurationNames`, `DuplicatesCapacityRegister`, `ReportSectionOnlyNames`); the records the
    funnel answers (`IdentifiedName<T>`, `IdentifiedEntry`, `WrittenWord`, `WrittenQualifiedName`) are `IdentifiedName.cs`'s.
    *As built:* `Declarations` is a type of the namespace, under rule (4); `SymbolTable` has no nested type, no name-keyed
    field and no static member, and is one file, not partial. Every file
    of the partials changed, so the rows citing them (6 at 2023, 5 at 2002, 13 at 1985, and the two that cite the bare file) were
    re-sited with `record_verdicts`.
Step 13 keeps the one enumeration and its one tie rule.

**(11) `WiseOwl.Cobol.Frontend.Parsing.CobolErrorStrategy`** — no entry of the R0 record's nine; a later review found it, after its grammar facts were lifted into `ParserGrammarFacts`.
*Responsibilities, from the members* (as it stood: one file of about 3,500 lines and 12 nested types, one private state bag):
the ANTLR `DefaultErrorStrategy` overrides (the report entry points, `Recover`, `Sync`, `ConsumeUntil`, the single-token
repairs); the left-statement bookkeeping of the recovery (`LeftStatement`, the `Note*`/`TakenBy*`/`Ends*` methods); the
discard of a unit's tail (`UnitTailDiscard`); the speculative ATN re-simulation (`ResimulationWalk`, `ResidueProbe`,
`Admitted`); the lazily computed facts about the fault (`OffendingPosition`); the hint catalogue (`GuessCobolIntent`, about 27
numbered arms in one method ordered by line and by hand-typed priorities, and the GO TO, CORRESPONDING, SEARCH, mnemonic,
figurative and sign-condition sentence builders); the report's text, flattened into a `[COBOLnnnn] text` string the listener
parsed back.
*Target types, built:* `CobolErrorStrategy` keeps the overrides, the one report path (`Report`) and the per-fault verdict
the recovery reads (`ReportedFault`, one record); `RecoveryLedger` (the statements the recovery left, what is due to each);
`UnitTailDiscard`; `ResimulationWalk` (with `Admitted`, `ResidueProbe`); `OffendingPosition`; `ParseErrorDiagnoses` (its own file,
`ParseErrorDiagnoses.cs`, with `ErrorKind` and `HintRank`, since the 1985 code-read store was retired on 2026-12-16; the
`DiagnosticHint` record ranked by `HintRank`, the ordered `Arms` table whose runner applies the structural-hint rule once,
the sentence builders; the report is `ParseErrorReport`'s, (21)); `StatementNames` and `ParseTreeTail` (the statement naming and tree-tail walks the
others share); `ParseError` and `IParseErrorSink` (the typed report, `CobolParserCoreBase.NotifyParseError`), and
`SyntaxErrorCauseNotes` (the listener's three cause readers, one location mapping, one once-per-cause set).
*Seams:* `ParseErrorDiagnoses.GuessCobolIntent(Parser, OffendingPosition)` and `ParseErrorReport.BuildMessage`; `RecoveryLedger`'s
`NoteLeft`/`TakesTheTerminatorAhead`/`EndsAStatementTheRecoveryLeft`; `ResimulationWalk.To`/`After`/`AdmittedAt`;
`IParseErrorSink.ParseError`. The strategy nests no concern but its verdict, every arm is one row of the table, no arm
asks the structural rule itself, and every rank is a `HintRank`. The decomposition was one change.

**(12) `WiseOwl.Cobol.Compiler.Binding.ReportSectionBinder`** — the binder step 7 of (1) carved whole out of
`DataBinder`'s `Reports` partial; a later review found it.
*Responsibilities, from the members* (at main 53149179a4: one file of 5,071 lines, one class of about 120 members and two private
nested types; `docs/REPORT_WRITER_DESIGN.md` §3 describes what it binds). Thirteen things live in it:
- **The bind-phase driver**: `InheritContainerReports`, `BindReportSection` (one `ReportModel` per RD) and `BindReportGroups`
  (the order of the flat screens, the walk and the NEXT GROUP binding).
- **The RD clauses**: PAGE with its GR3 defaults (`BindReportDescriptionClauses`, `ScreenReportPageIntegers` with `MaxPageLimit`, the `PagePhrase`
  enum and its readers), CODE (`BindCodeClause`, `CodeFigurativeCharacters`, `Screen85CodeLiteral`, `CodeLiteralRule`) and the
  capture of the CONTROL operands.
- **The CONTROL operand rules three clauses share**: `ControlOperandRef` (the operand capture of the CONTROL clause, of TYPE CH/CF
  and of RESET ON) and `ControlOperandShapeViolation` (the resolved item's shape).
- **The flat screens of the written entries**, asked once per written entry over one run between constant entries:
  `ReportEntryRuns` (the one cut), `ScreenReportDescriptionHasGroup`, `ScreenReportLevelNumbers`, `ScreenReportLineNesting`,
  `ScreenReportLineClauses`, `ScreenReportColumnClauses`, `ScreenReportEntryClausePresence` with `ScreenReportEntryClauseTable`
  and `ScreenReportEntryFormats`, `ScreenReportVaryingClauses`, and the two screens the walk asks per item, `ScreenReportUsage`
  (also asked by `DataBinder.ReportItemDescription`) and `ScreenReportEntryPicture` with its once-per-entry set
  `_reportPicturesScreened`.
- **The vertical and horizontal geometry**, static and pure over the model: `MinimumLastLine`, `RelativeGroupLowerLimit`,
  `Cobol85FinalLineCounter`, `GroupLimits`, `RelativeFirstLineFloor`, `NominalPlacements` with `NominalPlacement`,
  `PresentWhenClausesOf`, `DifferentPresentWhen`, `EachDifferentPresentWhen`, and
  `RepetitionsApart`, which says whose rule a pair of placed lines or items is.
- **The NEXT GROUP binding and the layout screens over the bound groups**: `BindNextGroupClauses` (bind phase, after the walk),
  `ScreenReportGroupCensus`, `ScreenReportGroupLines` and `ScreenReportColumnArrangement` with `ColumnPresentWhenRule`
  (resolve phase).
- **The entry walk**: `BindReportSectionEntries`, `BindReportEntries` (the one replay of a repeating entry), `BindReportEntry`
  (495 lines), the repetition readers (`ReportRepetitionOf`, `ReportOccursOf`, `MultipleLineOperands`,
  `RepeatedLine` with `BareNextPageInterval`, `RepeatedPlacements`, and `ReportOccursDependingRule`, an
  instance property only `ReportOccursOf` asks), `VaryingCountersOf`, `BindGroupType`, `UnprintableItem`,
  `SealSumCounters`, and the walk's working memory `ReportGroupBuild` with `ReportRepetitionFrame`.
- **The SOURCE, SUM and VALUE operands and their families**: `SumFamilyOf`, `SourceFamilyOf`, `RecordSourceOccurrences`,
  `BindSourceOperand`, `BindSumClause`, `SumAddendRef`, `UponDetailRef`, `SumRoundedClause`, `SumCounterDigits`
  with `Cobol85AlphanumericSumCounterDigits`, `CharacterDigits`, the operand-form readers (`IdentifierOperandOf`, `SourceIdentifierOf`,
  `ScreenSourceOperandParens`) and the operand-count screen (`ScreenRepeatingOperandCount`, `EntryRepetitions`, `RepetitionChain`).
- **The presence chain**, written four times in the walk and the operand recorder, with its two readers
  `PresentCountersOf` and `VaryingUsesOf`.
- **The resolve phase**: `ResolveReports` (248 lines; the per-report loop whose order is the diagnostic stream's), the FD REPORT
  clause and CODE agreement screens, `ResolveReportCode`, `ScreenControlItemsDistinct`, `ScreenSourceControlData`,
  `ResolveReportOccursDepending`, `CheckConditionOperands`, `ControlLevelOf`; the post-build reading of the names an operand
  writes (`LookupQualified`, `IsReportSectionOnlyName`, `ReportSectionNameIn`, the subscript readers, `ScreenReportSubscripts`);
  and the SUM resolution (`ResolveSumAddend`, `IsRolledAddendName`, `ResolveRolledAddend` with its memo `_rolledAddendEntries`, `ScreenRolledAddend`,
  `RolledRepetitionFault`, `ScreenRolledChains`, `ResolveUponDetail`, `RecordUponTriggers`, `ScreenResetLevel`).
- **The report-item refusal other phases ask** (§2023:13.8.6.2.3, "Report items shall not be accessed or referred to by any
  clauses in any other section"): `ReportEntryReferenceRefused`, `ReportItemOperandRefused`, `SumCounterOperand85`,
  `EntryDataNameRule1985`, and an answer that reports nothing, `ReportEntriesInTierOf`. Six types outside the class reach them
  through `DataBinder.ReportSection` (`NameResolution`, `SymbolTable`, `ConditionBinder`, `OdoResolvePass`, `ApplyCommitBinder`,
  `DataBinder` itself), so the symbol table and a procedure-phase binder call up into the declaration binder.
- **Static rule facts and words other phases ask**: `HasWord`, `ReportGroupTypeWords`, `ControlDataReferenceOf`,
  `ControlDataRuleWords` (with `SourceControlRelation`, `IsAncestorOf`), `IsReportGroupEntry`, `GroupKindOf`, `WrittenGroupKind`,
  `WrittenGroupType`, `SubordinateToLineClause`, `AbsoluteLineClauseIn`, `AbsoluteColumnClauseIn`, `GroupCombinationPermitted`;
  `ReportWriterBinder` (procedure phase) and `DataBinder.SignClause` call them as `ReportSectionBinder.X`.
- **The edition words every concern shares**: `Since2002`, `NotInCobol85`, `ExceedsThreeSignificantDigits85`.

*The unit is the folder `Binding/ReportSection/`, namespace `WiseOwl.Cobol.Compiler.Binding.ReportSection`* (§8.2 rule 1), in
`compiler.binding` (§8.1 row 9; the parts read the data binder and it reads them, which one layer permits). No type of the
compiler is named `ReportSection` (only `DataBinder.ReportSection`, a property, which member lookup finds before a namespace), so
the CS0118 trap of (10) does not arise. The model and the scope (`ReportModel`, `ReportScope`) are not here: they are
the facts the lowering reads, and are in compiler.bound (`Binding/Bound/Reports/`); `ReportGroupResolution` and
`ReportValueWalk` stay where they are, read by the procedure phase. `ReportEntryClauseTable.cs`, read only by the flat screens,
joins the folder with them (step 6).
*Every instance part derives from one context, `ReportSectionPart`* (abstract, in the folder): the data binder `_d`, the report
scope `_scope`, `Edition`, and the three edition words. This is a decision, and it serves one rule every step keeps: **a member
either moves with its text unchanged or is edited where it stands, never both in one step**, which keeps each step small
enough to review. The context makes the first possible: a member moved into a part that has the same `_d`,
`_scope`, `Edition`, `Since2002`, `NotInCobol85` and `ExceedsThreeSignificantDigits85` keeps its text, where a composed context
object would turn each use into `_ctx.X`. The static parts are
imported with `using static`, so a call of a static member keeps its text. A call of an instance member another part took is
edited in its caller where the caller stands, in the step that moves the callee, through a field whose name is fixed once for the
whole design (`_controls`, `_description`, `_screens`, `_nextGroup`, `_layout`, `_operands`, `_entries`, `_names`, `_sums`; each
part takes the parts it calls as constructor arguments), so the caller's text is already final when a later step moves it.
*Two other records are keyed by this file's path, and each step that moves what they name keeps them* (rule 4: the move
changes every reference in the same change): the CITATIONS audit's debt baseline (`scripts/spec/data/cite-resolve-baseline/`, one file per source,
matched on file, citation and kind: 16 entries in members of steps 1, 6, 7, 12 and 13), whose entry is re-keyed to the new file
by hand, the count unchanged, because repairing the citation would change the moved member's text (that repair is a fix-lane
change of its own) and `--write-baseline` refuses to add an entry; and semgrep's list of files its parser cannot read
(`scripts/semgrep/verify.py`, `WHOLE_FILE_UNREADABLE`, today naming this file at `MultipleLineOperands`), which
`python scripts/semgrep/verify.py` holds exact, so a part that inherits the unreadable construct gains the entry and the driver's
goes when it reads clean. Each is named in the sites of the step that moves its subject.

*Target types,* each a top-level type of `Binding.ReportSection` in a file of its own name (§8.2 rules 2 to 5):
- *Static and pure.* `ReportPageGeometry` (the geometry above; `NominalPlacement` becomes its nested record); `ReportGroupRules`
  (the static rule facts and words other phases ask, and `GroupCombinationPermitted`).
- *The context.* `ReportSectionPart`, above.
- *The cross-phase reporter and answer.* `ReportItemReferences` (the §2023:13.8.6.2.3 and §2023:13.15.3 SR7 refusal, "The
  data-name shall not be referenced in any other way", with the COBOL-85 sum-counter arm and its entry-format rule words), held by
  `DataBinder` as `ReportReferences`, so no other phase names the report section binder. `ReportEntriesInTierOf` is an answer, not
  a report, and §2023:8.4.2.2.3 SR1 ("uniqueness shall be established through a sequence of qualifiers") counts the report
  entries with the data items, so it moves to the element's table beside its asker `DataNameCandidates`, as
  `SymbolTable.ReportEntriesInTier`: a sweep over two classes (data-names and report entries), the kind (10) step 12 left the
  element's; the table then does not call `_data.ReportSection`.
- *Bind phase.* `ReportControlOperands` (the CONTROL operand capture; the resolved item's shape rule,
  `ControlOperandShapeViolation`, is a static fact the resolve phase asks, so it joins the neutral `ReportGroupRules` in the same
  step); `ReportDescriptionBinder` (PAGE, CODE, the
  CONTROL capture, GLOBAL); `ReportEntryScreens` (the flat screens, the run cut, `ScreenReportUsage`, `ScreenReportEntryPicture`);
  `ReportNextGroupBinder` (the NEXT GROUP clause); `ReportGroupBuild` with `ReportRepetitionFrame` (top level: the walk's working
  memory, and the one presence builder); `ReportOperandBinder` (the SOURCE, SUM and VALUE operands and their families,
  the operand-count screen); `ReportEntryBinder` (the walk).
- *Resolve phase.* `ReportOperandNames` (the post-build reading of the names an operand writes: `LookupQualified`, the
  report-section-only test, `ReportSectionNameIn`, the subscript readers and their screen); `ReportSumResolver` (addends, rolled
  totals, UPON, RESET); `ReportLayoutScreens` (the census and the group-lines and column-arrangement screens); `ReportResolver`
  (the phase's entry `ResolveReports` and the rest of its rules), held by `DataBinder` as `ReportResolution`, which
  `ResolveReportsPass` calls.
- *What `ReportSectionBinder` keeps.* The bind-phase driver: `InheritContainerReports`, `BindReportSection`, `BindReportGroups`
  and the composition of the bind-phase parts (with `Screens`, the one part another binder asks: `DataBinder.ReportItemDescription`
  calls `ScreenReportUsage`); no nested type and no rule. It stays `Binding/ReportSectionBinder.cs`, the owner beside the folder of
  its parts, the shape of `DataBinder` beside `Binding/Passes/`; its path is the one R0 names, and keeping it keeps the
  stored reads of the members it keeps.

*Seams:* `ReportReferences.ReportItemOperandRefused`, `ReportEntryReferenceRefused` and `SumCounterOperand85` (what another
section's lookup asks); `SymbolTable.ReportEntriesInTier` (the SR1 count); `ReportGroupRules`' static facts (what
`ReportWriterBinder` and `DataBinder.SignClause` ask); `ReportGroupBuild.Present` over the model's `IReportPresence` (what makes a
line, a sum counter, a printable field and an item occurrence present); `ReportControlOperands.ControlOperandRef` (what three
clauses capture a control through); `ReportSectionBinder.BindReportSection` and `ReportResolver.ResolveReports` (the two phase
entries, one per pass). A bind-phase part never names a resolve-phase part, nor the other way round; what the two phases share is
the model, `ReportScope`, the context `ReportSectionPart`, the static parts (`ReportGroupRules`, `ReportPageGeometry`) and the
cross-phase reporter `ReportItemReferences`.

*Invariants each step keeps whole* (the report-writer rules a move must not split or reorder):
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
  width) and the rolled-chain screen after it keep their order, and every rule keeps its `Edition.At` position; moving a rule
  moves its body, never its place in the loop.
- **One refusal of a report item, asked by every section.** §2023:13.8.6.2.3 and §2023:13.15.3 SR7 have one reporter; the COBOL-85
  arm (no section rule; the entry format's own rule) stays inside it; the SR1 count is an answer and reports nothing.
- **One classifier of a value-clause operand.** The SOURCE and SUM operand form (identifier-1 or arithmetic-expression-1) and the
  parenthesized test of §2023:13.18.53.3 SR7 ("each operand shall be enclosed in parentheses") are one descent, `SoleOperand`'s,
  from step 3.
- **The VARYING name rule is asked in two places by design**: the arms within an entry and its subordinates by the flat screen,
  the "elsewhere in the source element" arm (§2023:13.18.64.3 SR2, "Data-name-1 shall not be defined elsewhere in the source
  element") by the resolver once the element is complete. The answer is the element's own, `SymbolTable.DefinedElsewhere`, which the
  VALIDATE leg of the rule and the CAPACITY phrase's SR30 ask too.
- **Geometry is pure and reports nothing.** The page-limit and minimum-last-line arithmetic (§2023:13.18.37.3 SR1, "Integer-1 and
  integer-2 shall not exceed the page limit") and the nominal placements the column screen judges (§2023:13.18.14.3 SR8, "they
  shall each be subject to a different PRESENT WHEN clause") are static over the model; the screens that report read them.
- **`ReportScope` has one writer family**, the binder's parts.

*Order,* leaves first: the unit and the pure static leaf, then the two things other phases ask, then the one unification that is a
leaf, then the bind-phase parts from the clause rules inward to the walk (the presence unification before the two parts it
spans), then the resolve-phase parts from the name readers outward to the phase entry. Each step is one note and one
change, proven by §4. Steps 1, 2, 4 to 7 and 9 to 13 move code; steps 3 and 8 change how an answer is found, never which.
A difference in output is a `kind: defect` lead, never part of the change. Each step re-sites the inventory rows that cite a member it moves (`record_verdicts`, as (10) did). The fix-lane branches that touch the file land first, so each step is cut from the main of its day and its sites are re-read there.
1. the unit, the context and the geometry: the folder and namespace (§8.1's list), `ReportSectionPart`
   with the driver deriving from it (its fields and three edition words move there, with their text), and `ReportPageGeometry`.
   Every type of the namespace is in a file of its name, `ReportPageGeometry` is static and names no `EditionContext`, and
   every later step lowers the count of the members `ReportSectionBinder` declares.
   *As built:* the context, the folder and the namespace as above. `ReportPageGeometry` holds `RelativeFirstLineFloor`,
   `NominalPlacement(s)`, `PresentWhenClausesOf`, `DifferentPresentWhen` and `EachDifferentPresentWhen`. The vertical-limit chain
   (`MinimumLastLine`, `RelativeGroupLowerLimit`, `Cobol85FinalLineCounter`, which calls `MinimumLastLine`, and `GroupLimits`) is
   in `ReportPageGeometry` too. A moved member widens its access where it must (a private
   member of the driver is `internal` in a static part, `private protected` in the context).
2. `ReportGroupRules`, `ReportItemReferences` and `SymbolTable.ReportEntriesInTier`, and the
   `SumCounterOperand85` row of `QualifiedNameClasses` follows its member. Outside the folder,
   the code (doc comments aside, which each step corrects with its members) that names `ReportSectionBinder` or a member of it is
   an explicit list, `DataBinder`, `QualifiedNameClasses` (its `ScreenRolledAddend` row, until step 12) and `ResolveReportsPass`
   (until step 13), and each later step deletes its entry.
   The reporters `ReportItemOperandRefused`, `SumCounterOperand85` and `ReportEntryReferenceRefused` are
   `ReportItemReferences` (`DataBinder.ReportReferences`), which their askers `DataBinder`, `NameResolution`, `ConditionBinder`,
   `OdoResolvePass` and `ApplyCommitBinder` ask.
3. *built.* It added `SoleOperand.Unary`, the descent stopped at the unary tier, which the SET amount
   and the 1985 subscript's one-term arm ask. — the sole-operand descent: `BareReferenceOf` and `IsParenthesized` become `SoleOperand.DataRef` and
   `SoleOperand.Primary(…)?.LPAREN()`, with the two tier-by-tier copies in `SetIndexBinder` and `SearchAllFormat2Rules`. The
   classifier is `SoleOperand`'s, and no file of the compiler but `SoleOperand.cs` walks `additiveExpression` down to
   `unaryExpression` tier by tier.
4. `ReportControlOperands`, and `ControlOperandShapeViolation` to `ReportGroupRules`.
   *As built:* `ReportControlOperands` (`ReportSection/ReportControlOperands.cs`) holds `ControlOperandRef`, and the driver holds it as `_controls`;
   `ControlOperandShapeViolation` is a static member of `ReportGroupRules`, which the driver imports with `using static`.
5. `ReportDescriptionBinder`.
   *As built:* `ReportDescriptionBinder` (`ReportSection/ReportDescriptionBinder.cs`) holds `BindReportDescriptionClauses`, the PAGE integers' screen and
   `MaxPageLimit`, CODE's capture (`BindCodeClause`, `CodeFigurativeCharacters`, `Screen85CodeLiteral`, `CodeLiteralRule`) and the PAGE phrase words; it takes the
   driver's `_controls`. A field initializer cannot read another field, so the driver builds it on first use (`Description => field ??= new(_d, _scope, _controls)`).
6. `ReportEntryScreens`, with `ReportEntryClauseTable.cs`.
   *As built:* `ReportEntryScreens` (`ReportSection/ReportEntryScreens.cs`) holds `ReportEntryRuns` (static), the ten per-run screens, `ScreenReportUsage`,
   `ScreenReportEntryPicture` and its `_reportPicturesScreened` set; `ReportEntryClauseTable.cs` joined the folder and its namespace. The driver exposes it as
   `Screens` (internal: `DataBinder.DescribeReportItem` asks `ReportSection.Screens.ScreenReportUsage`).
7. `ReportNextGroupBinder` and `ReportLayoutScreens` (the two readers of the geometry).
   *As built:* `ReportNextGroupBinder` holds `BindNextGroupClauses` (the driver's `_nextGroup`); `ReportLayoutScreens` holds `ScreenReportGroupCensus`,
   `ScreenReportGroupLines`, `ScreenReportColumnArrangement` and its rule words `ColumnPresentWhenRule` (the driver's `_layout`).
8. the presence chain: `ReportGroupBuild` and `ReportRepetitionFrame` become top-level types, and
   `ReportGroupBuild.Present` writes the chain, the counters and the guards of a target the four model types expose through
   `IReportPresence` (public, `Binding/`, beside `ReportModel.cs`); `PresentCountersOf` and `VaryingUsesOf` move with it. No file
   but `ReportGroupBuild.cs` adds to `PresentWhenCtxs` or `RepetitionGuards` or sets
   `PresentCounters`.
   *As built:* `ReportGroupBuild` and `ReportRepetitionFrame` are top-level in `ReportSection/ReportGroupBuild.cs`; `ReportGroupBuild.Present(target, ownCond, inScope,
   fromDepth)` is the one writer, with `PresentCountersOf` (private) and `VaryingUsesOf` (internal, which the walk also asks), and `GuardsHere` is private.
   `IReportPresence` (`Binding/Bound/Reports/IReportPresence.cs`) is implemented by `ReportLineModel`, `ReportSumModel`, `ReportFieldModel` and `ReportItemOccurrence`. The four
   recipes it replaced (kb/Work PB6674) differed only in the field's depth slice and its own condition (dropped when the field opened a line), which `fromDepth`
   and the caller's argument carry; the oracle is IDENTICAL over 26217 cases.
9. `ReportOperandBinder`.
   *As built:* `ReportOperandBinder` holds the seventeen members kb/Work PB6699 names; it takes the driver's `_controls` and `Screens`, and the driver builds it on
   first use as `Operands` (static members are reached through the type).
10. `ReportEntryBinder`.
    *As built:* `ReportEntryBinder` holds the sixteen members kb/Work PB6700 names, `BindReportSectionEntries` its one internal seam; it takes the driver's
    `_controls`, `Screens` and `Operands`, and the driver builds it on first use as `Entries`.
11. `ReportOperandNames`.
    *As built:* `ReportOperandNames` holds the eight members kb/Work PB6701 names (`LookupQualified`, `IsReportSectionOnlyName`, `ReportSectionNameIn` and
    `ScreenReportSubscripts` its internal seams); the driver holds it as `_names`.
12. `ReportSumResolver`; the `ScreenRolledAddend` row of `QualifiedNameClasses` follows it.
    *As built:* `ReportSumResolver` holds the ten members kb/Work PB6702 names; it takes the driver's `_names`, and the driver builds it on first use as
    `Sums` (`RecordUponTriggers`, static, through the type).
13. `ReportResolver`: `ResolveReports` leaves the driver, and `ResolveReportsPass` calls `DataBinder.ReportResolution`.
    *As built:* `ReportResolver` (`ReportSection/ReportResolver.cs`) holds `ResolveReports` and the nine members kb/Work PB6703
    names, and composes `_names`, `Sums` and `_layout`, which left the driver with it; `ReportItemReferences` holds the
    cross-phase reporters. No bind-phase part names a resolve-phase part, nor the other way round; outside the folder only
    `DataBinder` names `ReportSectionBinder`; the driver keeps its three members, its composition and `Screens`.

**(13) `WiseOwl.Cobol.Compiler.Oo.OoClassTable`** — the pass-1 class symbol table of a compilation group; a later review found it
(1,149 lines, 59 members, 18 fields). **Every step is built.**
*Responsibilities, from the members* (at main b841e50e51, one file of 1,153 lines). Five concerns, each with state of its own:
the pass-1 build and its §2023:11.3.3 / §2023:11.6.3 / §2023:11.7.3 structural screens (`Build` and its local functions,
`ScreenInheritsNames`); the override marking, the §2023:13.18.42.3 SR4 property-name screen and the C# member-slot naming
(`ResolveOverrides`, `MarkRoster`, `ScreenInheritedPropertyNames`, `NameMethodSlots`); the binder's per-source-element working
state for EVERY source element, programs included (the memoized REPOSITORY scopes, the §2023:8.3.2.2 user-word censuses, the
reference-use recorder, the group `EntryStore`); the §2023:12.3.8.3 SR6 / SR9 / SR16 REPOSITORY specifier answers
(`UnansweredClassSpecifier`, `UnansweredInterfaceSpecifier`, `CheckPropertySpecifiers`); and the §2023:14.9.39 object-reference
facts the SET table and the run-time descriptions read (`SetOperand`, `DescribedOperand`, `SetOperands`, `ImplementsClosure`).
*Target types:* `OoClassTable` keeps the group lists (`Classes`, `Interfaces`, the parameterized, imported and skeleton lists,
`StandardBase`, `Names`); `OoClassTableBuilder` owns `Build` and its screens; `OverrideResolver` owns the override marking, the SR4
screen and the slot naming; the per-source-element scopes, censuses and the `EntryStore` move to the symbol table's group tier
(`Binding/NameTables/`, beside `ClassNames` and `RepositoryScope`), so a program reaches them without the OO table;
`RepositorySpecifierAnswers` owns the SR6 / SR9 / SR16 questions; `ObjectReferenceFacts` owns the operand derivations
`OoConformance` and `ItemDescriptions` read.
*Seams:* each extracted type is static over the built table, or constructed over it, as `OoConformance` already is
(`OoConformance.ValidateInterfaceInheritance(table, sources, edition)`); no member of `OoClassTable` forwards to one. The group
tier is the one type made BEFORE the table: `SourceUnitForest.Collect` makes `Binding/SourceElementScopes` (the
`EntryStore`, the memoized `RepositoryScopeFor`, the §2023:8.3.2.2 censuses `CensusOf` and the reference recorder
`RecordReferenceUse`) and hands it to `OoClassTableBuilder.Build`, whose name tier (`ObjectClassNames`) enters and resolves in it; the
table answers it the one OO question it has, which method symbol a method definition declares (`OoClassTable.MethodDefinedBy`,
registered once by the table's constructor through `SourceElementScopes.LocateMethodsBy`). The tier lives in `Binding/`, beside
`BindSession`, not in `Binding/NameTables/` as first designed: it reports §2023:8.3.2.2's conflict at a reference (COBOL2692,
`RecordReferenceUse`), and no reporting member lives in that namespace. The bind session carries the tier
(`BindSession.Elements`) and seeds it into every binder (`DataBinder.Elements`), so `SymbolTable`'s entries and
`UserWordDeclarations.RecordConfigurationNameUse` reach it without the OO table. `RepositorySpecifierAnswers` is constructed over
the table and the tier, one per bind session (`BindSession.RepositoryAnswers`, seeded as `DataBinder.RepositoryAnswers`); its state
is the specifiers already asked and the PROPERTY specifiers deferred to SR16, which `CompilationGroupBinder.Bind` asks once every roster is
complete.
`OverrideResolver.ResolveOverrides(OoClassTable, SourceMap, EditionContext)` is called by `CompilationGroupBinder.Bind` once every class's
data has bound and before any body binds.
*Steps:* `OverrideResolver`; `ObjectReferenceFacts` (`ImplementsClosure`, `SetOperand`,
`DescribedOperand`, `SetOperands` and their one derivation `Facts`, static over the table; ); the group-tier
move, `SourceElementScopes`; `RepositorySpecifierAnswers`; `OoClassTableBuilder`
(`Build`, its local functions and `ScreenInheritsNames`, static). The table now holds the group lists, the
name tier, the importer, the BASE symbol, `MethodDefinedBy` and the §2023:11.6.3 SR5 inherited-prototype choice
(`ResolveInheritedPrototypes`, `InheritedPrototypeConflicts`), and the builder appends through `AddClass`, `AddInterface` and
`AddParameterized`.

**(14)–(21): later candidates.** A later measurement (at `ea506a02d`) listed god-class candidates the R0
record does not hold: types that grew, or were made, after it. Each entry below was read from the members at the tree its
notes name. A verdict of *not a god class* files no note: the measurement lists candidates by size, and this section is where a candidate is judged. The decision
record kb/Work PB7051 lists each entry's step notes.

**(14) `WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs.ControlFlowBinder`** (its partial: `PerformVarying`).
*Responsibilities, from the members.* Six statements behind one constructor (`BinderContext`, `StatementBindContext`), in three
concerns that share no member: the statements that end or transfer control, one short entry each (`BindStop` with
`BindStopWord` and `ScreenStopLiteral`, `BindContinue`, `BindGoTo`, `BindExit` with `BindExitFunction` and `ElementNoun`,
`BindIf`); the termination status of STOP RUN and GOBACK (`BindTerminationStatus`, `StatusOperand`, `ScreenStatusOperand`,
`AdmittedStatusItem`, `IsIntegerLiteralText`, `StatusError`, and `ReturningAsStatus`, the GOBACK RETURNING extension's implicit
status), whose rules are two statements' ("If literal-1 is numeric, it shall be an integer", §2023:14.9.42.3 SR3; "Identifier-2
shall reference an integer data item or a data item with usage display or usage national", §2023:14.9.18.3 SR6) and whose second
asker is `GobackBinder`; and the PERFORM statement (`BindPerform`, `PerformNameRule`,
`CheckUntilExitPlacement`, `BindPerformControl`, `CountOperand`, and `CheckInlineHeadCardinality` with `PhraseName`), with the
VARYING phrase as the partial: the induction levels, the operand positions (`VaryingSlot`) with the brace group and the
evaluation window of each ("Item identification for identifier-3, identifier-4, identifier-6, identifier-7, index-name-2, and
index-name-4 is done each time", §2023:14.9.28.4 GR12) and the operand rules ("If an index-name is specified in the VARYING or
AFTER phrase", §2023:14.9.28.3 SR4, and the two rules after it).
*Target types,* all in `Binding/Procedure/Verbs/` (`compiler.binding`): `PerformVaryingBinder` (the partial's VARYING half;
rule 4 of §8.2: a concern that deserves a partial deserves a type); `TerminationStatusBinder`; `PerformBinder` (the statement,
its control-phrase resolver, the TIMES count, the inline head; it composes `PerformVaryingBinder`); `ControlFlowBinder` keeps
STOP, CONTINUE, GO TO, EXIT and IF.
*Seams:* `PerformVaryingBinder.BindVarying(Core.PerformVaryingContext)` → `BoundPerformControl`;
`TerminationStatusBinder.BindTerminationStatus(Core.StatusPhraseContext?)` and `ReturningAsStatus(Place)`;
`PerformBinder.BindPerform(Core.PerformStatementContext)` → `BoundStatement`. Each is constructed over (`BinderContext`,
`StatementBindContext`) as every verb binder is, and no member of `ControlFlowBinder` forwards to one.
*Order:* the VARYING phrase, then the termination status, then the statement, the third after `StatementBinder`'s move out
of `Binding/Bound/` (PB2347), so its composition root names the new collaborators inside its own layer. Every moved member
keeps its name. The inventory code-locations that name a moved member are re-pointed with it. The termination-status members
read only `ctx`, `host` and each other.
*Extracted* (kb/Work PB7052, PB7053, PB7054): `StatementBindContext` composes `PerformBinder` (`Perform`, its PERFORM arm's
binder) and `TerminationStatusBinder` (`TerminationStatus`, which `ControlFlowBinder.BindStop` and `GobackBinder` ask);
`PerformBinder` composes `PerformVaryingBinder`; no caller reaches a binder through `ControlFlowBinder`, which keeps STOP,
CONTINUE, GO TO, EXIT and IF.

**(15) `WiseOwl.Cobol.Listing.Html.HtmlListingRenderer`** (landed). `HtmlListingRenderer` is the page frame (`Write`,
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

**(16) `WiseOwl.Cobol.Runtime.DialectBehavior`** (`Control/DialectBehavior.cs`, with `DialectBehaviors`). **Not a god class.**
The candidate is an `enum`: one member per behaviour change between editions, and its length is the members' documentation,
each stating the rule of both editions it is written against. `DialectBehaviors` beside it is the table the enum indexes (one
`Row` per member, checked at type initialization), its enumeration (`All`, `Of`, which the documentation generators read) and one predicate, `IsActive(behavior, editionYear)`. It has one responsibility and nothing to extract: a
split would cut a table by size. Two
things about it are work, and neither is an Extract of this section: the hand-allocated member values and
`VERSION_CHANGE_REFERENCE.md` rows that collide between branches are a Data-ize the work register holds, and the file's second public type is a §8.2 rule-2 finding for the Move change of its folder.

**(17) `WiseOwl.Cobol.Lowering.PublishedRecordEmitter`** (landed; `DESIGN-external-repository` §4.3 describes the record it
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

**(18) `WiseOwl.Cobol.Lowering.DispatchEmitter`** (one file). *Responsibilities, from the members.* Three before the extractions: the pc dispatcher of
a program class or an OO method (`EmitDispatcher` with `Dispatcher`, `EmitDispatchMethod` with `DispatchBody`, and the helpers
`DispatchMethod`, `BoundedDispatch`, `SegmentOf`, `LastElementPc`); the USE machinery (`EmitUseMachinery` with `UseMachinery`,
`UseProcedureExitFilter`); and the debugging members of a debug-active program class (`DebugFields`, `EmitDebugRunner`,
`RunDebugMethod` and the field names). The door records (`ProgramDoors`, `BodyDoors`, `UseDoors`; `LocalUse`, an OO method's body the machinery joins) are no
fourth: each is how a member takes what a producer still writes as text, and it goes when that producer is nodes.
*Target types:* `DeclarativeDispatchEmitter` (the `CodeGen.EcEmitter` row below) holds the USE machinery with the EC selectors.
`ProgramClassRefs` (`Lowering/`, `lowering`; over `DispatchState`) takes what the three concerns all build nodes with: the one
statement of the `__Dispatch` signature (`DispatchMethod`) and of its bounded call (`BoundedDispatch`), and the node shorthand
for a member of the program class (`This`, `Field`, `Param`, `Set`). `DebugRunnerEmitter` (`Lowering/`) takes the debugging
members: the DEBUG-ITEM register, the DEBUG-SUB profiles and the trigger state as fields, the `__RunDebug` runner and its
method reference; the field names the statement emitters also write stay `DispatchState`'s. `DispatchEmitter` keeps the pc
dispatch.
*Seams:* `ProgramClassRefs.DispatchMethod(ModuleType)` → `MethodRef` and `BoundedDispatch(EmitBuilder, ModuleType, start, end)`;
`DebugRunnerEmitter.Fields(BoundProgram, EmitBuilder)`, `Runner(EmitBuilder, ModuleType)` and `RunDebug(ModuleType)` →
`MethodRef`. `UnitEmitters` builds `ProgramClassRefs` over the `DispatchState` it holds, then `DebugRunnerEmitter` over it, then
`DispatchEmitter` over both (the codegen seam below): the runner calls the dispatcher through `ProgramClassRefs`, never through
`DispatchEmitter`. `EmitFamilies` names the moved members by file and changes with them.
*Order:* `ProgramClassRefs` first, because the debug runner and the USE machinery both call `BoundedDispatch`; then the debug
members and the USE machinery, in either order.
*In flight:* the emit-tree conversion of the dispatcher (kb/Work PB6906, PB6907). It closes doors and moves no responsibility
named here; if it lands the debug members' statement-level half (`DebugTriggerEmitter`) and this half in one family, the
target is that family's type and the note says so.
*As built (step 1, kb/Work PB7072):* `ProgramClassRefs` is a primary-constructor type over `DispatchState`, `UnitEmitters.ClassRefs`;
its shorthand and primitive types (`Int`, `Bool`, `Void`, `Str`) are static, imported by `using static` where nodes are built. The
signature is stated once, in the static `DispatchMethod(ModuleType, bool segmentEntry)`: the instance form passes
`DispatchState.SegmentEntry`, and `DispatchState.DispatchCallNodes`, the statement emitters' bounded call, which cannot hold the
type built over it, calls the static form.
*As built (step 2, kb/Work PB7058):* `DebugRunnerEmitter(EmitContext, ProgramClassRefs)` is `UnitEmitters.DebugRunner`, handed to
`DispatchEmitter`; `Runner` returns all three runners (`__RunDebug`, `__DebugReady`, `__RunDebugRef`), and its members are built in
the ProgramShell scope `EmitDispatcher` opens, so their origins are unchanged. Its own field names are two, `DebugItemField` (which
`PlaceTree.DebugRead` reads, no longer a literal of its own) and `DebugStartedField` (which the dispatcher's `__Activate` writes):
`__dbgRaisedInSection`, which `DispatchEmitter` had spelled a second time, is a name the statement emitters write and stays
`DispatchState.DebugRaisedInSectionField`. The three runners' signatures are stated once, as references (`RunDebug`, `RunDebugRef`,
`DebugReady`): `Runner` declares each method by its reference (every parameter's type, default and `params` mark taken from it),
and the callers, the dispatcher's subjects and `DebugTriggerEmitter`'s data-name, file-name and cd-name triggers, call by the same
references.

**(19) `WiseOwl.Cobol.Lowering.Tree.EmitBodyChecker`** (landed; the per-body half of `EmitTreeChecker`).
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

**(20) `WiseOwl.Cobol.Backend.Cil.Emission.IlBodyEmitter`** (landed; `DESIGN-emit-tree.md` section 2). One body of the emit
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

**(21) `WiseOwl.Cobol.Frontend.Parsing.ParseErrorDiagnoses`** (landed; a target type of (11) that had grown past the
line). *Responsibilities it held.* The hint catalogue (`Fault`, the ordered `Arms` table, its runner
`GuessCobolIntent`, the arms and their sentence builders); the report (`DiagnosticHint`, `HasStructuralHint`, `BuildMessage`),
which `CobolErrorStrategy` and `MissingPeriodStream` also make hints for; the closed-format residue (`ClosedFormatResidue`,
`ResidueRefusal`, `Residue`, `WrittenResidueItem`), a structural question the strategy's recovery and `ResimulationWalk` ask
as well as one arm; and `UnownedScopeTerminator`, which one arm, the strategy's reserved-word decision and `RecoveryLedger`
ask.
*Target types,* in `Frontend/Parsing/` (`frontend.parse`): `DiagnosticHint`, top-level; `ParseErrorReport` (`BuildMessage`,
`HasStructuralHint`); `ClosedFormatResidues`; `ScopeTerminatorOwnership`; `FaultTokenFacts` (`EditionOf`, `IsLiteral`,
`Truncate`, the helpers the catalogue, the report and the residue reader all call, so no new type calls back into the
catalogue); `ParseErrorDiagnoses` keeps the catalogue, with
`ErrorKind` and `HintRank` in files of their own.
*Seams:* `ParseErrorReport.BuildMessage(IToken, ErrorKind, List<DiagnosticHint>)` → `ParseError`;
`ClosedFormatResidues.ClosedFormatResidue(Parser, OffendingPosition, bool)` and `ResidueRefusal(…)`;
`ScopeTerminatorOwnership.UnownedScopeTerminator(int, string[]?)`; `ParseErrorDiagnoses.GuessCobolIntent(Parser,
OffendingPosition)`, unchanged.
*The catalogue stays one type:* its arms are rows of one ordered table whose runner applies the structural-hint rule once,
and a type per arm family would split the order the table exists to state.
*Proof:* §4, the diagnostic stream of every negative fixture.

**(22)–(24): types the review found.** A later review found three types of more than one responsibility that no entry
above designs: `ArithmeticEmitter` and `KeyedConnector`, which the measurement lists by size, and `MetadataRepositoryProvider`,
which is under its line. Each entry was read from the members at the tree its notes name. The decision record kb/Work PB7106 lists each entry's step notes.

**(22) `WiseOwl.Cobol.Lowering.Verbs.ArithmeticEmitter`** (a partial class over four files when the review read it).
*Responsibilities, from the members.* Four, layered, and the standard draws the same lines (§2023:14.7.5, the SIZE ERROR
phrase and the size error condition; §2023:14.7.7, the arithmetic statements; then one clause per statement): the
statements' bodies (`EmitInPlace`, `StoreInPlace`, `EmitGiving`, `EmitMultiplyGiving`, `EmitDivide`, `EmitCompute`,
`EmitComputeBoolean`, `EmitPositionValue`, over `FinalQuotient`, `MaterializesInitialEvaluation`,
`Snapshot`, `SetRcv` and `RcvFor`: "The initial evaluation of the statement is done and the result of this operation is
placed in an intermediate data item", §2023:14.7.7 GR4); DIVIDE REMAINDER with its subsidiary quotient
(`EmitDivideRemainder`, `SubsidiaryForm`, `SubsidiaryShape`, `SubsidiaryShapeOf`, `UnsignedSubsidiary`,
`NativeSubsidiaryQuotient`, `CarriedSubsidiaryQuotient`, `TakesExactSubsidiary`, `FixedPointSubsidiary`,
`FloatEditedSubsidiary`, `BinaryFloatSubsidiary`: §2023:14.9.12.4 GR6), the one body with carrier lanes and an edition
switch of its own; the size-error scope (`EmitArith`, `SizeCatches`, `GuardedStore`, `ReceiverStore`,
`KeepsOnProhibitedInexact`, `ProhibitedInexactKeep`, `TakenBy`), which writes the statement scratch of `EcState`; and
the numeric store (`StoreArith`, the landing of each receiver category, `ScaleOf`), which reads that scratch and
nothing else of the scope. Eight emitters that are no arithmetic statement take the whole type only to call `StoreArith`,
and the report writer calls the keep.
*Target types,* in `Lowering/Verbs/` (`lowering`): `NumericStoreEmitter` (the store and its facts; over `EmitContext`,
`NumericRenderer`, `EcState`; it reads the statement scratch `EcState.SizeScope`, the two-phase shape the statement being built stands in, to
choose the checked landing; `StoreArith` opens the arithmetic family's scope for a verb that is no arithmetic statement, and
`StoreNodes` builds in the scope its caller has open, a receiver's object-property accessors included); `SizeErrorScope` (the two-phase shape, the
guarded receiver store, the unchecked PROHIBITED keep and the REMAINDER store gated on the statement's flag; over
`EmitContext`, `EcState`, `ConditionRaiseEmitter`, `OperandEvaluationEmitter`, `ReceiverBracketEmitter`, `DebugTriggerEmitter`, `IStatementSink`);
`DivideRemainderEmitter` (the statement and the subsidiary family); `ArithmeticEmitter` keeps ADD, SUBTRACT, MULTIPLY,
DIVIDE and COMPUTE and holds none of the scope's collaborators.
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
*Order:* the store (a leaf: every other part calls it and it calls none), then the scope, then DIVIDE REMAINDER.
*Not cut further.* `EmitComputeBoolean` shares no member with the numeric bodies, but it is one format of COMPUTE, two
members with no state; a second statement that stores a boolean expression would be the reason to give them a type.
*Proof:* §4.

**(23) `WiseOwl.Cobol.Runtime.IO.KeyedConnector`** (one file, with the enum `KeyedAccess`; the abstract base of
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
*The runtime contract.* `KeyedConnector` is public: the type, `KeyedAccess`, the protected constructor, `Access` and five
protected overrides are lines of `PublicAPI.Shipped.txt` and `PublicAPI.Unshipped.txt`, the surface compiled programs are
built against. A cut that put a base class under `KeyedConnector` or moved an override off it would change that surface;
an internal collaborator does not.
*Proof:* none is owed, since no step is filed.

**(24) `WiseOwl.Cobol.Compiler.Binding.MetadataRepositoryProvider`** (one file in `Binding/`, with
`RepositorySearchSpace`, `RepositoryFamily` and `RepositoryEntryOrigin`; `DESIGN-external-repository` §8 describes the
search). *Responsibilities, from the members.* Three askers, two interfaces. The search, which `RepositoryResolver` asks
through `IRepositoryProvider`: the locations (`Location`, the REPO-10 probe of the constructor), the caches (`Loaded`,
`Hit`, `Answer`, `Load` with its re-locate), the answers by name and by word with their refusals (`Program`, `Function`,
`Declaring`, `ByName`, `Refused`, `Searched`, `OpenedRecords`), the decode against the group's class table
(`UseClassTable`, `Table`, `Decode`, `Unanswered`) and the findings (`ReportFileFault`, `KindWord`). The class and
interface import, which the class table asks through `IOoImporter` ("there shall be information in the external repository
for the class", §2023:12.3.8.3 SR6): `Class`, `Interface`, `Skeleton`, the interface's own `Refused` and `Searched`,
`Locate`, `NamespaceCollision`, the two `Complete` and `MethodOf`, which build symbols, rosters and method bindings and
read no file. And what `ExpansionPlacementPass` alone asks: two more questions of the search (`ExpansionsNamed`,
`ReferencersOf`) and the state of the output place (`StateOfExpansionFile`, `TargetFile`, `OutputDirectory`,
`OutputAssemblyName`), which reads the search space's input record and no state of the provider.
*Target types,* in `Binding/Repository/` (`compiler.binding`, which holds both namespaces): `MetadataRepositoryProvider`
with its three companions, one type per file (§8.2 rules 1 and 3); `ExpansionTargetFile` (static: `StateOf`, with the enum
`ExpansionTargetState`); `PublishedExpansion`, top-level; `RepositorySearchSpace` takes the full output path, resolved
once, with `OutputDirectory` and `OutputAssemblyName`; `RepositoryFamily`'s file takes the family's word in a finding;
`RepositoryOoImporter` (the `IOoImporter`, over the provider, the search space and the edition); `ModuleNamespace` takes
the one reading of a module's namespace from its registrar type, written twice in the provider. `MetadataRepositoryProvider`
keeps the search and implements `IRepositoryProvider` alone.
*Seams:* `ExpansionTargetFile.StateOf(RepositorySearchSpace, path, externalizedName)`; the placement pass takes the search
space beside the provider. The importer asks the provider for the hit a name answers (`ByName`, its `Hit` top-level as
`RepositoryHit`), to remember a refusal, to decode a record or report an identity nothing answers, and for the class table
of the bind: `UseClassTable` stays the provider's, the first table given stays the one, and the importer reads that table
and no argument's. The provider never names the importer.
*Order:* the files, the target probe and the two homes first, then the import, which is then born beside its family and
takes nothing of the provider's but the search. *Not cut further:* `ExpansionsNamed` and `ReferencersOf` are the search's
own kind of question, answered over its locations and its cache.
*Proof:* §4: every REPO finding's code, position and message, and what every program that imports a class does. The inventory code-locations that name a moved member are re-pointed with it.
*The types the code has:* the three askers are three types in `Binding/Repository/`, one per file, with the
same cut under other names. `RepositoryIndexCache` is the search and implements `IRepositoryProvider` alone.
`ImportedOoSymbols` is the `IOoImporter`, built over the search; the search never names it. `ExpansionFileInspector`
holds what `ExpansionPlacementPass` alone asks (`ExpansionsNamed`, `ReferencersOf`, `StateOfExpansionFile` with its
`TargetFile`, `OutputDirectory`, `PublishedExpansion`); it is built over the search, and only the placement pass makes
and reads it. `RepositorySearchSpace` carries `OutputAssemblyName`, and `ModuleNamespace.OfRegistrar` is the one
reading of a registrar's namespace. The placement pass's questions have one type of their own, where the target above
spread them over the provider, the search space and a static `ExpansionTargetFile`. That type is a later finding's cut,
and it leaves no step owed: the target's two steps are retired.

**The codegen seam, as wired.** A renderer or emitter row below that names its seam as `Render(leaf, EmitContext)` or
`Emit(leaf, EmitContext)` means `Render(leaf, EmitContext, the declared collaborators)`: each collaborator is a primary-constructor
parameter that `UnitEmitters` builds before its consumer, and the graph's one cycle, nested statement emission, crosses one seam,
`IStatementSink` (`EmitStatement`, `EmitStatementList`, `EmitProcedureRange`), which `StatementEmitter` implements. `StatementEmitter`
is built first over the composition root and reads its own collaborators from it when it emits, so every other collaborator takes the
sink at construction. `KeyedIoEmitter` takes `SequentialIoEmitter` at construction, and the file registration sweep
(`FileRegistrationEmitter.EmitFileRegistration`), which reaches the keyed registrations, takes `KeyedIoEmitter` as an argument of
the call, so neither holds a back-reference to the other. An extraction below (`MembershipRenderer` and `ClassConditionRenderer`, the
verb emitters') takes its siblings the same way. No settable `= null!` reference, nor any settable
collaborator, exists under `CodeGen`.

**The other 45**, from the same record (responsibilities from the finding's subjects and concerns; each row's note
carries its order and blockers):

| Type (R0 id) | Responsibilities today | Target types | Seam each exposes |
|---|---|---|---|
| `Binding.Procedure.Verbs.OoBinder` | INVOKE through every kind of receiver, the method search, the binding of an invocation to its method, one argument and its verdicts, object properties, the predefined objects, SET Format 5, the returns from a method; and in five partials the inline invocation, the object view, the OO identifier, the property object | landed, and OoBinder is gone: `InvokeBinder` (the statement and `OoBindByReceiver`, the one receiver dispatch, which the inline form takes too); `InvokeOperandRules`; `MethodSearchBinder` (§2023:9.3.6; it alone sets `ResolvedByObject` and `Asking`); `MethodActivationBinder` (the arguments' correspondence, the returning item); `InvocationArgumentBinder` (one instance per argument: the passing mode, what the operand is, then one method per form); `InvocationArgumentVerdicts`; `UniversalInvokeBinder`; `PropertyAccessBinder` (GET before, SET after); `PredefinedObjectRules`; `SetObjectReferenceBinder`; `MethodReturnBinder`; `InlineInvocationBinder`; `InvokedMethodProbe` (which method an invocation names, asked without binding it); `ObjectViewBinder`; `OoIdentifierBinder`; `PropertyObjectBinder`; `InvocationArg` and `InvocationSite` have files of their own. The estimate was the four partials; the file they left behind was 2,673 lines, with one method of 590 | one accessor of StatementBinder per class; an entry keeps its name and its answer. The argument's is `new InvocationArgumentBinder(…, argument, formal, …).Bind()` → `BoundInvokeArg`, or null having reported |
| `CodeGen.OoEmitter` (landed) | class units, methods, universal object references (`Univ`), object cells, external classes | `ClassUnitEmitter`; `InterfaceUnitEmitter`; `MethodEmitter`; `MethodSlotEmitter`; `InterfaceAdapterEmitter`; `InvokeEmitter`; `InvokeArgumentEmitter`; `UniversalObjectEmitter`; `UniversalDispatchEmitter`; `ObjectReferenceEmitter`; `ObjectCellEmitter`; `ExternalDescriptionEmitter`; and what several of them read, `MethodBoundary`, `MethodCallNodes`, `OtherModules`, `DerivationFrame` | ClassUnitEmitter.EmitClassUnit(OoClassUnit) → the class's types; MethodEmitter.EmitMethod(BoundProgram, OoMethodSymbol, …) → MethodDecl, one emitter per class half; which type of the derivation is being rendered is the immutable `DerivationFrame` on the half's `ElementEmissionScope`, never a field an emitter sets and restores. **The element seam (landed):** what a class half, its class members and a method are, for the emitters below them (declaratives, handlers, debugging, EC facts, the formals of the GR1c recognition), is one immutable `ElementEmissionScope` made by its factories (`OfProgram`, `OfClassHalf`, `OfClassMembers`, `OfMethod`); a unit's is the root of its `EmitContext` (`ProgramEmitter.BeginUnit`), a method's is pushed over the half's by `EmitContext.EnterElement` and ends with the method, and every emitter reads `EmitContext.Element`. The facts stay off the run-unit `DispatchState` and `EcState`, and only the factories make the scope |
| `Runtime.IO.SequentialConnector` | record I-O (`Record`), the §2023:9.1.13 status machine; LINAGE and page control moved to `LinageControl` (`IO/LinageControl.cs`: the page model, LINAGE-COUNTER, the end-of-page condition and the page travel, reaching the medium only through the connector's `LinageControl.IDevice`); the record forms on the read channel moved to `RecordCodec` (`IO/RecordCodec.cs`: the walk of one physical record, the read position, the anchors of the record a REWRITE replaces, where an ordinal's record starts and the record count, holding no reader and setting no status) | `LinageControl` (landed); `RecordCodec` (`LineRecordCodec`, `FixedRecordCodec`, `VaryingRecordCodec`, the last two over `BlockRecordCodec`) | RecordCodec, one implementation per record form, chosen when the connector is made (the organization first, then RECORD VARYING) and started again by each OPEN; the connector hands it its reader from `NextFrame` alone, after the coherence check; the write side's framing (`EmitRecord`, `EmitFrameHead`, `EmitRecordLine`) stays on the connector, because it shares the device-line state with the print stream; LinageControl exposes the LINAGE counters and the page advance; the connector keeps position and the §2023:9.1.13 status |
| `Runtime.IO.SequentialConnector` | record I-O (`Record`), LINAGE and page control (`Linage`), the §2023:9.1.13 status machine | `LinageControl`; RecordCodec (fixed, variable, line-sequential) | RecordCodec, one implementation per record form, chosen at open; LinageControl exposes the LINAGE counters and the page advance; the connector keeps position and the §2023:9.1.13 status |
| `CodeGen.Emit.IntrinsicRenderer` | the dispatch of a call to a renderer | `IntrinsicRenderer` (the dispatch: the function's recipe and the carrier `FunctionCarrierLaw` chose); one renderer per kind of recipe: `ScaledFunctionRenderer`, `DecimalFunctionRenderer`, `Binary64FunctionRenderer`, `TextFunctionRenderer`; `FunctionRecipes` (the recipe table); the arguments: `FunctionNumericArguments`, `FunctionTextArguments`, `FunctionArgumentLists` (written arguments beside a table(ALL) enumeration), `FunctionIntegerIntake`; `FunctionSettings`; `FunctionNodes` | FunctionRecipe.Scaled / StandardExpression / Value(renderer, call), and the named bodies with their intakes (DESIGN-intrinsic-functions.md §5.6) |
| `Runtime.IO.FileRegistry` | the open-file table, keyed and relative access, sharing (`Shared`), COMMIT/ROLLBACK coordination | FileRegistry (the open-file table: a connector enters and leaves it by name, the run unit's implicit CLOSE, and the entry of every file statement, which makes the statement's object and executes it; it decides no rule of a statement); one type per statement, which holds the connector's name and the statement's phrases for its length: OpenStatement (the association, the arbitration under RETRY, the tape phrases, and the OPEN a ROLLBACK makes again), CloseStatement (the Table 14 dispatch and the LOCK phrase) and DeleteFileStatement; FileRegistration (`IO/FileRegistration.cs`, the connectors a program's SELECTs make, the clauses that follow a registration, and the run unit's key check), reached as `Registration`; SharingPolicy (`IO/Sharing/SharingPolicy.cs`, the declared postures, the default sharing mode, what refuses an OPEN), reached as `Sharing`, over the Table 19 rows, which are data in `Table19` (`IO/Sharing/OpenTable19.cs`); RetryDiscipline (§2023:14.7.9.3 for every statement, the registry's and the connectors'); a verb of one organization reaches its connector through one typed lookup (`ConnectorOf<T>`), and each record verb is one member of the connector that every organization overrides (`WriteOperation`, `RewriteOperation`, `ReadStep`, `ReadRandomOperation`, `DeleteOperation`, `StartFirstLast`), so the registry switches on no organization for a verb all have; TransactionCoordinator (which connectors are under commit control, the transactions, what a CLOSE under commit control kept, the owed rollbacks: extracted); SharingPolicy holds no record lock: the record locks of a physical file, their owner test, the two §2023:12.4.5.9.4 GR7 ceilings, the grant and the releases are `RecordLockTable` (`IO/Sharing/RecordLockTable.cs`, `PhysicalFileTable.State.Locks`), and the record-lock protocol of a governed statement is written once in `GovernedStatement` (`IO/Sharing/GovernedStatement.cs`), which holds the connector, its lock metadata (`ConnectorShare`), the physical file's state and the RETRY phrase for the statement's length: the registry's five governed entries open one (`Begin`) and call its verb (`Read` for both READ formats, `Write`, `Rewrite`, `Delete`) | SharingPolicy.Refusal(name, connector, sharing mode, open mode, the physical file's state) → the I-O status that refuses the OPEN, null when it is admitted; FileRegistry.Transactions (Commit, Rollback, EndTransactions), reading the table through FileRegistry.Connectors |
| `Binding.Validation.StatementValidation` (landed; the type is gone) | the syntax rules the verb binders apply, for eleven families | in `Binding/StatementRules/`: `FileOperandResolution` (the one file-name and record-name resolution), `StatementPhraseRules` (an operand or phrase the statement's format forbids or requires), `SortMergeRules`, `ReadRules`, `OpenRules` (with the row type `OpenTapePhraseRule`), `WriteRules`, `SearchRules` (beside `SearchAllFormat2Rules`), `InspectRules`, `InitializeRules`, `SetConditionRules`, `CorrespondingRules` (with the row type `CorrespondingOperandRule`), `IntoReceiverRules` (beside `RecordAreaRule`), `ArithmeticCompositeRule`, `RelationConditionRules`; in `Binding/Procedure/`: `ProcedureReferenceRules` | each an instance over what it reads: the `EditionContext` alone for most, the `DataBinder` for the three that resolve names. The rules more than one verb binder asks are members of `BinderContext` (`FileOperands`, `ProcedureReferences`, `SortMerge`, `Composite`, `Phrases`, `Read`); a rules type one binder asks is that binder's field. A static `Check(bound node)` cannot carry them: a file-name, a subscript as written and a procedure-name are parse contexts no bound node keeps |
| `Runtime.CobolNum` (landed) | the Int128 carrier arithmetic; the images of a value; the checked store; the texts of a value; the device form | `CobolNum` (the Int128 carrier arithmetic); `FixedPointStore` (the store in a receiver, by its capacity); `NumericImage` (the bytes of an item: zoned, binary, packed, IEEE); `ZonedImage` (the DISPLAY image and its decode); `NumericText` (the text of a value no item describes, the alphanumeric sending operand); `DeviceNumber` (what DISPLAY shows and ACCEPT reads) | static entries over CobolNum's carrier, reached by emitted code through `RuntimeRefs` and `RuntimeMembers`, which are generated from the runtime |
| `Binding.Procedure.EcBinder` | exception-name sets and checking state, EXCEPTION PERFORM, omitted arguments (the partials); its hand arms. The statement raise-declaration tables, once a fourth partial, are their own static type, `Binding.StatementRaiseDeclarations` (a rule table every asker reads, `EcNameSetBinder.EcWrap` among them; the fifth target a later finding added), and the EC-EXTERNAL trio is the model's `ExternalConditions` | `EcNameSetBinder`; `ExceptionPerformBinder`; `OmittedArgumentBinder`; `RaisingBinder` | the bound exception-name set (EcNameSetBinder's result) that the other three consume; each Bind(ctx, BindSession) — **extracted:** `EcNameSetBinder` (the per-statement `EcWrap` fold, the activator stamps and the one RV2 location string `EcLocation`), `RaisingBinder` (RAISE, the GOBACK / EXIT RAISING phrase, the header RAISING phrase), `ExceptionPerformBinder` (PERFORM Format 3), `OmittedArgumentBinder` (static: `ElementKindOf`, `MarkFormals`); `EcBinder` keeps the unit's EC configuration, RESUME and SET LAST EXCEPTION. The binders take `(BinderContext, StatementBinder)` like every verb binder and `StatementBinder` composes them (`EcNames`, `Raising`, `ExceptionPerform`): the group's `BindSession` reaches them as `BinderContext.EcState`, which `EcBinder.ConfigureEc` loads per unit; each is one type in one file under the R0 line, the raise tables are in `StatementRaiseDeclarations` and the checked wrapper in `EcNameSetBinder` |
| `Binding.Procedure.ConditionBinder` | relation, class, boolean (`Bool`, `Boolean`) and abbreviated (`Partial`) conditions | `RelationConditionBinder`; `ClassConditionBinder`; `BooleanExpressionBinder`; `AbbreviatedConditionBinder` | each returns a BoundCondition leaf (the `closed` root, §8.5); ConditionBinder keeps the dispatch — **extracted:** the four parts are composed lazily by `ConditionBinder` (`Relation`, `Class`, `Boolean`, `Abbreviated`) and a part reaches another only through it; `AbbrevCarry` is top-level, threaded by the dispatch; the bound tree carries the relation as the `RelationalOperator` enum (the Roslyn backend spells it), and the subject §2023:8.8.4.12.4 GR1 inserts (`RecordInsertedSubject`, `BindObjectOfRelation`) the abbreviated part's. `ConditionBinder` also keeps what every part shares: the sign and condition-name conditions, the bare-operand analysis and the non-condition refusals; the sole-operand shape readers are the frontend's `SoleOperand` and the activation-argument reduction its `ActivationArguments`. `BindCondition` is `ConditionBinder`'s and each leaf's construction is its part's |
| `Binding.Procedure.SetBinder` | the SET format dispatch (the formats are in their family binders; the clone pair is one body) | `SetContentBinder`; `SetLocaleBinder`; `SetPointerBinder`; `SetAddressBinder`; `SetIndexBinder`; `SetCapacityBinder`; `SetConditionBinder` | SetFormatSelection selects the SetFormat; SetBinder calls the family binder's entry for it (the dispatch is the only thing SetBinder declares). The family binders hold SET rules only: the three address-identifier formats (§2023:8.4.3.11, §2023:8.4.3.12, §2023:8.4.3.13) are bound by `Binding.Procedure.Verbs.AddressIdentifierBinder` (`BindDataAddress`, `BindFunctionAddress`, `BindProgramAddress`, `BindAddressIdentifier`), which the SET Format 7, 8 and 9 binders, CALL, INVOKE, the relation, EVALUATE and the function argument ask through `StatementBinder.AddressId`; the restriction verdict of one pointer store (§2023:14.9.39.3 SR19, SR20, SR22) is `Binding.Procedure.Verbs.PointerStoreScreen`, which the SET pointer binders and INITIALIZE … REPLACING's implicit SET ask through `StatementBinder.PointerStore`; the Format 1/2 receiver that PERFORM VARYING shares is `OperandBinder.SetTargetOf`, beside `IndexTargetOf` |
| `Binding.IntrinsicArgumentRules` | the §2023:15.3 argument screens | the argument schema is the catalog row's ONE argument column (`IntrinsicSig.Arguments`, required), an `ArgClass` per written position; `IntrinsicArgumentRules` keeps the screens that read it (class, predicate, cross-argument); type 6, which is no class, is `IntegerArgumentRules` (does this operand satisfy an integer position), `IntegralExpression` (is this expression proven an integer from its form) and `TypeSixClassifier` (the polynomial decision); the class and category law every operand answers is `Binding.OperandClass`, and the usage law `Binding.OperandUsage`, which the screens, `OperandClassScreen` and every statement binder ask | `IntrinsicSig.Schema`; `OperandClass.CandidateClasses` |
| `Runtime.IO.CobolReport` (`ReportWriter.cs`) | control breaks (`Control`), page advance (`Page`), group presentation, SUM counters | `ReportControlBreaks`; `PageAdvance`; `ReportGroupPresentation`; `SumCounters` (one file each in `Runtime/IO/`) | CobolReport keeps the INITIATE / GENERATE / TERMINATE entries the emitted code calls; the four are its owned collaborators (no emitted name changes) |
| `Compiler.Oo.OoConformance` | §2023:9.3.8 conformance (`Mismatch`): prototypes, returning items, interfaces | `PrototypeConformance`; `ReturnConformance`; `InterfaceImplementationConformance` | one Conforms(left, right) → ConformanceResult per §2023:9.3.8 rule family; every family is side-effect free: a resolution fact one of them decides, the §2023:11.6.3 SR5 presented prototype, is written by the class table's resolver (`OoClassTable.ResolveInheritedPrototypes`), which asks the pure comparison, and the validation only reports — not split: the description relations are in `Oo/ActivationDescriptions.cs`, and `OoConformance.cs` is under the R0 line |
| `Binding.Procedure.SendingValueTemp` (landed) | the intermediate that holds a sending value for a later read; the nominal returned-value item; the run-time-length carriers | `SendingValueTemp` (`Hold`, `HoldSubject`, the Materialize family); `AlgebraicRanges` (the nominal item, whose extremes are its only reader's question); `CompilerTemps` (`CharacterCarrier`, `ForExaminedCharacters`) | the held steps are placed through `OperandEvaluationWindow.RegisterAt` |
| `Binding.PictureAnalyzer` (landed) | the category a character-string defines and the `PicInfo` it gives, one method per category arm | `PictureCharacterString` (the written string: length, case, repetition factors, size), `EditingPhraseAnalyzer` (SR8–SR12 and the render rules), `FloatEditedPicture`, `LocaleEditedPicture`, `UsagePictureScreen` (the USAGE a picture admits), `UsageKeywords` (the USAGE keyword map); the order of the symbols was already `PictureComposition`'s. No symbol row is per edition: an edition's difference is a construct row or an `EditionInfo` fact each type asks | `PicInfo` (the result); each type is static functions over the string, the `EditionContext` and what the entry says |
| `CodeGen.CallEmitter` (landed) | the one argument renderer, call crossings, call sites | `CallSiteEmitter`; `CallArgumentRenderer`; `ActivationReturnEmitter`; `ResultLengthNodes`; and what CALL, INVOKE, an activated element, the host entry and the registrar all read, `BoundaryFacts`, `BoundaryImages`, `ArgumentFacts`, `MoveSendingNodes`, `BoundaryItemNodes`; `ParameterRecord` (which statement fills the record of a known formal, §2023:14.2.3 GR9, and its value, for the CALL and the INVOKE lane) | CallArgumentRenderer.Arg(BoundCallArg, describe, landsAtRunTime) → the argument's `CobolArg` node, by the place's `CallCrossing` |
| `CodeGen.ProgramEmitter` | the run-unit module (preamble, usings, unit order, host entries, atom table), the program class and its ICobolProgram surface, the ACTIVATED half of the §2023:14.2.3 argument boundary, the module registrar and Main | ProgramEmitter keeps the orchestration (`Emit`, `BeginUnit`, `Current`); `ProgramClassEmitter` (EmitProgramClass, EmitRunGlobalUse, ChainHasGlobalUse); `ActivatedFormalEmitter` (FormalAdopt, FormalCarrierType, FormalTextCarrier, GroupFormalAtoms, UnboundFactory, EmitCallMethod, ReturningDelivery, FormalAtoms), the twin of CallArgumentRenderer, both halves reading ActivationCrossing; `ModuleRegistrarEmitter` (EmitEntryWrapper, EmitModuleRegistrar, EmitMain, MainUnit) | ProgramClassEmitter.EmitProgramClass(BoundUnit) → TypeDecl; ActivatedFormalEmitter.EmitCallMethod(unit, formals, seeds, EmitContext, self, activate, call) → MethodDecl; ModuleRegistrarEmitter.EmitEntryWrapper(units, mainUnit, anyFiles, ModuleNamespace, BoundaryItemNodes?) → the registrar's and Main's TypeDecls, and BoundCompilation.MainUnit, the backend's output kind |
| `Runtime.ActivationRelations` | four relations over a pair of `ActivationDescription`s: the §2023:9.3.6 MATCH, the §2023:9.3.8.2.3 pair-mode identity, the §2023:14.8.2 argument conformance and the §2023:14.8.3 returning conformance with the SET-class relation, all reaching one set of private helpers | `ActivationMatch` (Matches, MatchViolation, ReturningMatches); `ActivationSignature` (SignatureDifference, TurnsOnParameterName); `ArgumentConformance` (ParameterViolation, CallArgumentViolation, IsLengthRulePair, ActiveClassFormalViolation and the BY REFERENCE / BY CONTENT arms; named so beside the compiler's bind-time `ParameterConformance`, which asks it); `ReturningConformance` (CallReturningViolation, ReturningViolation, ActiveClassReturningViolation, PairViolation); the helpers more than one reads in the internal `ActivationClauses` (the clause and object-reference identities, SetClass / MaySet / MoveViolation, the §2023:8.5.1.12 walk) | ActivationMatch.Matches / MatchViolation / ReturningMatches; ActivationSignature.SignatureDifference; ArgumentConformance.ParameterViolation / CallArgumentViolation; ReturningConformance.ReturningViolation / CallReturningViolation — each one relation read at two times |
| `Runtime.ProgramTable` | the program catalog and module registration; the sibling-module probe; the §2023:14.9.4.4 GR3 activation with GR3d's argument admission; the run-unit entries; CANCEL; the program and function pointer entries | `ProgramCatalog` (the registered units by path, the outermost ones by externalized name, the module-registration set; `Register`, `RegisterModule`, `Stage`, `Commit`, `Outermost`, `Find`, `ParentOf`, `OutermostName`), `ProgramNode` (the unit, its own file), `SiblingModuleProbe` (the memo, the one reader of `RuntimeFeatures.DynamicProbe`, the one reflection, `ProbeFaultReason`, `NotLocatedReason`, `AddressNotLocated`), `ActivationConformance` (GR3d's count, argument and RETURNING checks and GR9/GR10's landing), `CodeLoadFaults`. ProgramTable keeps the activation boundary (`Activate`, `Create`, `EndInitialActivation`), CANCEL (`Cancel`, `CancelNode`, `CancelContained`, `InstanceForClose`), the run-unit entries (`RunMain`, `RunModule`, `RunOnThisThread`, `ActivateMain`, `CallFromHost`) and `ResolveVisible`: their extraction into ProgramActivation, RunUnitEntry and ProgramCancel is the next step | `Register` and `RegisterModule` stay ProgramTable's public entries (shipped surface; the catalog is internal); `ProbeSiblingModule` answers the unit the probe registered; `ActivationConformance.Admit(node, args, returning, …)` → the arguments the activation passes |
| `Runtime.CobolVarGroup` | the §2023:8.5.1.12 activation-boundary carrier record; the conversion between two compatible layouts; the §2023:8.8.4.2.17 comparison; the cell-window run codec; national-unit padding; the layout kind constants | `CobolVarGroup` keeps the carrier record (`Fixed`, `Components`), its accessors, the component stores and the structural operations (`Slice`, `Concat`, `SplitTail`, `JoinTail`, `OfImage`, `Occurrences`); `VarComponent` is one component whole (its content, a nested table's occurrence carriers, a table of storage's element creation), so the carrier is ONE list and a structural operation moves each component once (where three parallel arrays were rebuilt in lockstep); `VarGroupConversion` (`Reshape`, `Overlay`, `FromImage`, `ToImage`, `OverlayImage`, `OverlaidImage` and their helpers, `TableReferences`); `VarGroupComparison` (`Compare`); `VarGroupRunCodec` (`RunOf`, `WindowOf`); the internal `VarGroupGeometry` (where an atom lies in a carrier, the pair-plan and geometry caches, `Correspondence`, `IsNested`, `ElementShape`), which the conversion and the comparison read; the layout kinds are `GroupLayoutKind` beside `GroupCompatibility`; `SpacesFor` and `TrimTrailingSpaces` are `NationalImage`'s. The dependency runs one way: conversion and comparison, then geometry, then `GroupCompatibility`, then `GroupAtom` | the emitted code calls `VarGroupConversion`, `VarGroupComparison.Compare` and `VarGroupRunCodec` through their `RuntimeRefs` members, and composes a carrier as `new CobolVarGroup(fixed, [components])` |
| `Runtime.IO.Store.PagedFile` | page I/O and the cache; creation and the OPEN's adoption rule; the coherent entry, promotion, retirement, COMMIT and the UNACKNOWLEDGED rollback; the mints; the reservation and the changing statement | `PageIo` (the medium, the cache, the counters, every refusal), `StoreMints` (the generation last seen and the three mints), `StorePromotion` (the entry and R5's restart rule, `PromoteAt`, `Retire`, CHECKPOINT, CLOSE, `Commit`, `RollBackUnacknowledged`: the one part that knows the transaction trees), `StoreOpening` (`Create` with its undo, `Open` with the adoption rule and the fence); `StoreStatus`, `WorkSlotClass`, `Adoption`, `IoCounters`, `BoundaryAt`, `PageOrigin`, `Reservation`, `StatementBound`, `PageStatement` and `RejectedDescendant` one file each. PagedFile keeps the state (meta, ledger, active statement), the changing statement (`Begin`, `Complete`, `WriteBookkeeping`) and the reservation (`Reserve`, `TakeLowest`; a stored 1985 code read names `PagedFile.cs#Reserve`) | PagedFile's public operations are the entries its callers use, unchanged; the engines reach the store's state through its internal `Pages`, `Mints`, `Promotion`, `Meta` and `SetState` |
| `Binding.BinderDriver` (landed) | the unit forest and scopes, the PROGRAM-ID paragraph, the data and procedure halves of a unit's bind, the group's uniqueness and signature rules, the ordered pass schedule | `CompilationGroupBinder` (`compiler.pipeline`) keeps the phase order, the session and `GroupTail`; the work and the rules are in `compiler.binding`: `SourceUnitForest`, `SourceUnitExtent`, `ProgramIdParagraphBinder`, `UnitDataBinder`, `ProcedureBindPass`, `ProgramNameVisibility`, `PointerRestrictionResolver`, `CompilationGroupRules`, `FileConnectorKeys`. `ValidationSchedule` stays in `compiler.validation`, the layer of the passes it orders: `Screen` (before the bind), `EditionGate` (the terminal pass of `GroupTail`) and `Run` (after it), so the diagnostic stream keeps its order | CompilationGroupBinder.Bind(tree, edition, directives, repository, publishAs) → BoundCompilation; ValidationSchedule.Screen(tree, edition, directive sites, when-names); ValidationSchedule.Run(GroupBindContext, flag events) |
| `CodeGen.Emit.NumericRenderer` | the numeric visitor; the Dec/Real/Int128 arm choice (`Power` → `CobolDec.Pow` vs `Math.Pow`) | the carrier law lives in `Binding.Bound.NumericLanes`, not a CodeGen type: `Combine` and `Power` choose the lane and `Additive`, `Product`, `NestedQuotient` and `LiteralPower` the exact carrier with its scale, digit bound and precision, read by the bound lane walk and by the visitor, which only spells the answer; the visitor stays | NumericLanes.Combine / Power / Additive / Product / NestedQuotient / LiteralPower(…) → the NumericLane, which the closed carrier of a rendered value answers (`NumCarrier.Lane`, §8.5). The windowed decode is already one: `WindowedNum(image, item, pic, sending, WindowedRead)`, whose intent picks a float window's carrier, serves the arithmetic read, the SORT key, the float content copy and the operand text |
| `Binding.Procedure.ExpressionBinder` | sending operands, literal operands, receiving operands, the resultants of the arithmetic statements, arithmetic expressions and the screens of their operands, in one file of 1,935 lines | landed: `OperandContext` and `OperandContextRules` have files of their own; `LiteralOperandBinder` (the literals, the figurative constants, the words that name a literal); `OperandBinder` (a data reference as a sending operand: `ClassifyBareReference`, `FieldOperand`, the index-name readings, the class screens); `ReceivingOperandBinder` (`ResolveReceiving`, the one place a receiving identifier resolves, and what bars one); `ArithmeticReceiverBinder` (the resultant-identifiers and ROUNDED); `ArithmeticExpressionBinder` (the operators and the descent); `ArithmeticOperandScreen` (what §2023:8.8.1.1 and §2023:13.18.38.3 SR7 refuse of the operand found). The estimate was two types; receiving is another side of the statement than sending, and a literal has rules of its own | one accessor of StatementBinder per class (`Literal`, `Operand`, `Receiving`, `Resultant`, `Expr`, `ArithmeticOperand`). `ClassifyBareReference` is the one classifier of a bare data reference (`BareDataReference`), and `FieldOperand` and the arithmetic binder's `RefExpr` are its two projections |
| `Binding.Model.DataItem` (landed) | the node of the record tree: what the entry says and what one of its own fields answers (group, elementary, table, carrier, provenance of a copied description) | `RecordTree` (the walks: descendants, leaves, the variable-length, OCCURS DEPENDING and refused-description questions), `DataItemLayout` (the sizes of one item; a group's size and every offset stay `RecordLayout`'s), `ImageCapability` (which character image an item has), `ExternalItem` (the external record, its name and identity); the identifier of a COBOL word is `CsNames`'. Category and class questions were already `ItemCategory`'s, so no type of queries is made | `DataItem`'s fields, immutable after binding. The members of `DataItemLayout`, `ImageCapability` and `ExternalItem` are C# extension members of `DataItem` |
| `Binding.Model.FileModel` | the file control entry's and the file description entry's clauses (SELECT, ASSIGN, keys, collating, RECORD, LINAGE), the record area's width and size bounds, the SAME-area peers; it also held record geometry about one `DataItem` that reads no file state | the record geometry is `RecordLayout`'s: the variable-length extent law (`IsVariableLengthRecord`, `MaxDynamicExtent`, the dynamic-leaf walk, `StructureOf`, `LayoutCodeOf`, `StructureOverhead`, `CarriesStructure`), the GR8 record sizes (`MaxRecordSize`, `MinRecordSize` and its `MinExtent` walk) and the out-of-line predicate (`IsOutOfLineRecord`); they are declared there alone and `RecordLayout` calls no `FileModel` member. Next seam: the area-sharing queries (`AreaFiles`, `SameRecordAreaPeers`, `StorageSharingFiles`, `OutOfLineRecordsOfArea`) apart from the clause facts, and the nested key and clause types to files of their own | FileModel's per-file facts (`RecordWidth`, `VaryMin` / `VaryMax`, `RecordSizeRange`, `RecordMax`) ask `RecordLayout` for each record's geometry |
| `Frontend.Preprocessor.CopyProcessor` (landed) | text location and case probing, REPLACING matching (§2023:7.2.3; R36), nesting | `CopyTextLocator`; `ReplacingMatcher`; CopyProcessor keeps the COPY statement and the nesting driver. The estimate was three types; the type had grown to 1,874 lines by the wave (1,164 at R0), and the REPLACE statement and the operand reader it held were concerns of their own, so the wave made five: `ReplacingOperandReader` (the one reader and screen of both statements' operand pairs), `ReplaceStatementProcessor` (the REPLACE statement: its states, scope and line map) and `StatementCursor` (the text-word cursor of both statements, with `FindStatementKeyword` and `OpenStatementAt`); `ReplacingResultScreen` asks the result rule of the text `ReplacingMatcher` makes | CopyTextLocator.FindCopybook(text-name, library-name, out library available) → the library text's path, and CopyTextLocator.ReadLibraryText(path) → its text; ReplacingMatcher.ApplyReplacements(text, operand pairs, result rule, edition, …); ReplacingOperandReader.ParseReplacingOperands(cursor, into, screen, …) |
| `Binding.Procedure.Verbs.CallBinder` | arguments, the target, the statement; and CANCEL and GOBACK, two statements of their own | landed: `CallTargetResolver` (the program a CALL names, and the readings of a program-name operand CANCEL shares: literal-1, the program-prototype-name, the category of identifier-1); `CallArgumentSpellings` (which format prints an argument as written, and the refusal of one it does not); `CallArgumentBinder` (one instance per USING phrase, because the phrase's mode carries over; one method per phrase); `CallOperandScreens` (SR3, SR22, SR23 of a bound operand); `CallConformanceScreen` (the operands against the callee's signature); `CancelBinder`; `GobackBinder`; CallBinder keeps the statement: its order, RETURNING, the exception phrases and the identification of the aliasing operands, which a function's activation shares. The estimate was three types: the format narrowing, the operand rules and the conformance check are asked by more than one of them | CallTargetResolver.Resolve(call, out refusal) → `CallTarget`, or null and the statement the refusal binds to; CallArgumentBinder.Bind(arguments, those refused up front) → the refusal, or null and `Arguments` |
| `CodeGen.SequentialIoEmitter` | READ, WRITE, OPEN/CLOSE, RELEASE/RETURN (`Record`, `Read`, `Released`) | `ReadEmitter`; `WriteEmitter`; `OpenCloseEmitter`; `ReleaseReturnEmitter` | Emit(the statement's BoundStatement leaf, EmitContext), one emitter per leaf — **extracted:** `OpenCloseEmitter`, `ReadEmitter`, `WriteEmitter` (WRITE and REWRITE), and two corrections to the plan: the `Released` family is the released record of WRITE, REWRITE and RELEASE and its SAME RECORD AREA availability (§2023:14.9.51.4 GR4), not RELEASE/RETURN (those are `ReleaseReturnEmitter`'s), so it is `ReleasedRecordEmitter`; and the connector registration (~320 lines) is a fifth part, `FileRegistrationEmitter`, without which the base stays over the R0 line. `SequentialIoEmitter` (now in the Lowering assembly) keeps the I-O services every verb shares (the USE hook, the FILE STATUS store, RETRY and lock renders, the record-area store, the format-3 floor length); each verb's entry is in its part. `ReadEmitter` owns the ONE READ record-landing protocol (`EmitRecordLanding`: the area store, then §2023:9.1.13.6 GR4b's '34' verdict held the way the arm's `ReadVerdict` says; `EmitSuccessfulLanding`: the DEPENDING length and §2023:14.9.30.4 GR25's RELATIVE KEY store), which the sequential READ, the keyed READ and WRITE, and the SORT/MERGE USING and GIVING transfers call |
| `Runtime.CobolEdit` (landed) | §2023:13.18.40 editing; the floating-point form | `CobolEdit`; `FloatEdit` | FloatEdit is the editor of a floating-point numeric-edited item (§2023:13.18.40.4 GR13b), with the emitted entries of that form; CobolEdit keeps those of every other picture, and the simple insertion both forms use; every entry takes the item's picture analyzed once (`EditMask`, `FloatEdit.FloatMask`), a field of the module's `__EditMasks` class |
| `Frontend.Preprocessor.ReferenceFormatProcessor` | the §2023:6.5 logical conversion (one pass) and the line builder (the partials) | `LogicalLineConverter`; `LogicalLineBuilder` | LogicalLineConverter.Convert(source text, reference format) → logical lines (§2023:6.5, one pass). Landed: the static `LogicalLineConverter` is the entry (`NormalizeToFreeFormMapped`, the text with its origins), the format segments and the comment-entry paragraph helpers; it hands each segment to its format's classifier, `FixedFormConverter` or `FreeFormConverter`, each in its own file, and both feed the one `LogicalLineBuilder`, which owns the resultant lines, the latest logical line, the literal state and the program-text scan (`LiteralState`, `ScanProgramText`). `TextSite` and `CommentEntryText` are their own files |
| `Runtime.CobolArgAdapt` | the entries compiled code calls at the activation boundary | one type per file: `CobolPassMode`, `CobolArg`, `BoundaryItem`, `CarrierLanding`, `MoveLanding`, `MoveSending`, `PredefinedNullArgument`, `ICobolProgram`; one adapter per class of formal: `NumericArgumentAdapter`, `CharacterArgumentAdapter`, `GroupArgumentAdapter`, `ReferenceArgumentAdapter`, `AreaArgumentAdapter`; `ArgumentAdoption` (the omitted carrier and the refusal of an unreadable argument), `NumericCell` (the native cells and their images), `NumericLanding` (the COMPUTE of §2023:14.2.3 GR9 and GR10), `ArgumentSending` (the sending operand of GR9's MOVE), `ReturningDelivery` (the RETURNING item) | `CobolArgAdapt` keeps the emitted entries, whose names the boundary hash of `RuntimeAbi.pin` reads. The compiler selects the adapter (`ActivationCrossing.Of`): the emitted call names the entry of the formal's class, so no `IArgumentAdapter` and no run-time selection exists |
| `CodeGen.Emit.ConditionRenderer` | the condition visitor; range membership (`Membership` 4), class conditions | `MembershipRenderer`; `ClassConditionRenderer` | Render(a BoundCondition leaf, EmitContext), ConditionRenderer keeping the dispatch — **extracted:** `MembershipRenderer` (the level-88 test and the through-range tests) and `ClassConditionRenderer` (the class condition), composed lazily by `ConditionRenderer` (`Membership`, `Class`), which keeps the generated visitor dispatch, the relation and the sign condition; the visitor is `ConditionRenderer`'s and each leaf's rendering is its part's |
| `Runtime.CobolDec` (landed) | standard-decimal arithmetic; the unscaled helpers; the development of a power | `CobolDec`; `DecUnscaled`; `DecPower` | DecUnscaled, the arithmetic over a raw significand and exponent (digit counts and drops, trailing zeros, the scaled quotient, the integer square root, the transfer of a 256-bit value); DecPower, the equivalent arithmetic expression of `**` with its logarithm and exponential series, written with CobolDec's own operations; emitted names unchanged |
| `Frontend.Preprocessor.ConditionalCompilationProcessor` (landed: the type is gone) | the text-manipulation stage: the line walk, `>>IF`/`>>EVALUATE`, `>>DEFINE`, `>>DISPLAY`, operand evaluation, the fragment gates and the reports | `TextManipulationDriver` (the entries); `TextManipulationRun` (one run over a text: the walk, the directives with state of their own); `LineSelection` (the IF and EVALUATE frames); `DirectiveEvaluator`; `DirectiveFragmentScreen` (the fragment parses and their gates); `DefineDirective` with `CompilationVariableTable`; `DisplayDirective`; `DirectiveDiagnostics` | DirectiveEvaluator.EvaluateOperand(operand, compilation variables) → value; `LineSelection` answers whether a line is compiled |
| `Frontend.Parsing.CobolParserCoreBase` (landed: what a parse is given, counts and reports, and the predicate types it holds) | the ANTLR superclass: every predicate and declaration action of the grammar, the speculative readings, the grammar walks | `LookaheadPredicates`; `LocalePredicates`; `WordPredicates` (the one word-text comparison); `DeclaredNames` (what the declaration actions record); `EditionWordPredicates` (every predicate that reads the compile edition); `ContextSensitiveWordScreen`; `SpeculativeReadings` (the interpreter over a copy of the tokens); `ProcedureNameReadings`; the follow walk in `ParserGrammarFacts`, the token extents in `TokenSpan` | the parser holds one instance of each, because a pass has state (the declared names, a memo), and the grammar's actions call it by name (`{Lookahead.boolExprAhead()}?`, `{EditionWords.reservedHere("CRT")}?`); the superclass forwards nothing |
| `CodeGen.EcEmitter` | the checking of a statement, the raise sites, RAISE and RESUME, the operand-evaluation steps, the USE machinery's selectors | `ConditionRaiseEmitter`; `EcCheckingEmitter`; `CheckingScopeEmitter`; `OperandEvaluationEmitter`; `DeclarativeDispatchEmitter`; `Verbs/RaiseStatementEmitter` | **extracted**, into six types and not two, because the class held six rules with callers of their own: `ConditionRaiseEmitter.Select` (the processing of a condition set to exist, for every raise site and the selector call), `EcCheckingEmitter.EmitChecked` (the guard of a statement under checking and its landings), `CheckingScopeEmitter.GateScope` and `CheckingBaseline` (the ONE save and restore of the run-time checking flags), `OperandEvaluationEmitter.Step` and `Within`, `RaiseStatementEmitter.EmitRaise` and `EmitResume`, and `DeclarativeDispatchEmitter.EmitUseMachinery` / `EmitMethodUseMachinery` (the whole USE machinery, `DispatchEmitter`'s half included, over `ProgramClassRefs.BoundedDispatch`). They read the element's declaratives and EC facts from `EmitContext.Element` (the `ElementEmissionScope` seam), and `EcState` keeps what is run-unit lifetime and the statement's checking state with the questions of it (`Checks`, `EnabledSizeNames`, `IoChecksFor`) |
| `Runtime.IO.FileConnector` | the base of the three organizations: the OPEN and CLOSE flow, the §2023:9.1.13 status register, the read-position guards, the file lock and sharing posture, the medium's coded character set; the open mode moved to `OpenModeMachine` (`IO/OpenModeMachine.cs`: whether the connector is open, the mode it is open in or an OPEN attempts, the USE-declarative statement mode, and the one §2023:9.1.13.7 logic-error table that every organization's READ, START, WRITE, REWRITE and DELETE guard, the base's OPEN and CLOSE and the registry's CLOSE, UNLOCK and DELETE FILE ask); the record area moved to `RecordArea` (`IO/RecordArea.cs`: the width, the RECORD VARYING bounds, the maximum size, the national category and the DEPENDING phrase, the current record, and the one fit, trim, fixed form and stored image) | `OpenModeMachine` (landed); `RecordArea` (landed) | `OpenModeMachine.Transition(FileOperation)` → the I-O status the operation is unsuccessful with, or null (the open mode is the machine's own state; a permanent error in effect answers first, the connector's); the connector owns one of each (`Modes`, `Area`), and neither sets an I-O status nor reaches the medium |
| `CodeGen.GroupImageCodec` | AsImage/FromImage (`Image`), bit images, image initialization; the variable-length carrier (AsVarImage/FromVarImage, the record layout) | `GroupImageCodec`; `BitImageCodec`; `ImageInitializer`. The carrier's rules are runtime operations both lanes call (landed): the component stores `CobolVarGroup.ReceivedDyn` / `StoreTableComponent` / `StoreGroupTableComponent` and the layout builder `CobolContiguousLayout.Of`, which the emitted `FromVarImage` and layout field and the cell-backed `StorageCell.StoreVarGroupAt` and layout share | the AsImage / FromImage entries (existing). Landed: `GroupImageCodec` keeps the run-time faces and the variable-length carrier; `ImageInitializer` is the compile-time seed (`ImageInitOf`, `BackingSeedOver`, `CellDynSeeds`), reached through `FieldInitializer` (the layout holds no `Images` back-edge), `GroupValueSlicer` and the `DataEmitter` facade; the static `BitImageCodec` is the USAGE BIT faces (`EmitBitGroupFaces`, `EmitBitMethods`) and a run's slice (`PackedRunOf`, `EmitRunFromImage`), and `BitAreaOf` is the one §2023:8.5.1.6.3 placement both the face and the seed compose over |
| `Binding.Procedure.EvaluateBinder` | subjects and objects (`Subject`), WHEN phrases | `EvaluateSubjectBinder`; `WhenPhraseBinder` (`EvaluateBinder` keeps the statement, `EvaluateOperands` the one bare-operand classification and operand bind both sides share) | EvaluateOperandCombinations (existing) pairs subjects and objects |
| `CodeGen.SortEmitter` | the phases of SORT and MERGE, the implicit USING and GIVING transfers, RELEASE and RETURN, keys and collations, the table SORT | `SortEmitter`; `SortTransferEmitter`; `ReleaseReturnEmitter`; `SortKeyEmitter`; `TableSortEmitter` | **extracted**, with a correction to the plan: `MergeEmitter` and `SortProcedureEmitter` are no types, because SORT format 1 and MERGE share the whole frame (association, FILE-OPEN tests, `Init`, the statement body with its termination landing) and an INPUT or OUTPUT PROCEDURE is one bounded dispatch of it, so `SortEmitter.EmitSort` and `EmitMerge` are two phase lists over one frame; the size was in the transfers: `SortTransferEmitter.EmitInputFile`, `EmitInputClose`, `EmitGivingFile` and the disposition table `RuleFor`; `ReleaseReturnEmitter.EmitRelease`, `EmitReturn`; `SortKeyEmitter.Keys`, `Weights`; `TableSortEmitter.EmitTableSort` |
| `Validation.FlagConformancePass` | the directive-axis flags | `FlagConformancePass` (the one walk, the source elements, FLAG-02 and the statement rules of FLAG-14); `ValueClauseFlagRules`; `FileStatusFlagRules`; `Flag85Rules`; `NativeArithmeticFlagRules` | `FlagContext`: the `FlagState` fold, `ResolvedOperands`, the element's procedure state and the one report |
| `Binding.Procedure.SortBinder` | SORT and MERGE (`Sort`) | `SortBinder` (SORT, RELEASE, RETURN); `MergeBinder` (MERGE); `SortMergePhraseBinder` (the KEY, COLLATING, USING, GIVING and procedure phrases and the file screens both verbs state, once) — **landed** (PB2341, PB2347) | SortKeyAdmission (existing) |
| `Runtime.IO.IndexedConnector` | random and sequential access over an unindexed store  | KeyIndex; the connector keeps the access modes | KeyIndex: find, insert, remove and ordered scan by key |
| `CodeGen.ReportWriterEmitter` | the report section (engines, groups, clauses) and the statements that drive it | `ReportWriterEmitter`; `ReportSectionEmitter`; `ReportLineEmitter`; `ReportPresenceEmitter`; `ReportVaryingEmitter`; `ReportControlEmitter`; `ReportSumEmitter`; `ReportClauseEmitter` | **extracted**: `ReportWriterEmitter` keeps INITIATE, GENERATE, TERMINATE, SUPPRESS and the USE BEFORE REPORTING selectors; `ReportSectionEmitter.EmitReportMembers` and `EmitReportConstruction` declare and build the engines and groups; and, a correction to the plan, one type per clause in place of one `ReportGroupEmitter`: `ReportLineEmitter.Compose`, `ReportPresenceEmitter.PlanOf` and `PresenceProbe`, `ReportVaryingEmitter.VaryingCounters`, `ReportControlEmitter.Control`, `ReportSumEmitter.Sums` and `CrossEngineAdditions`, over `ReportClauseEmitter` (`Steps`, `WithoutValue`, `UnderPresentingChecking`: the ONE rule of a clause operand's evaluation, which all five apply) |
| `CodeGen.MoveEmitter` | the MOVE statement (receivers, overlap stores, zero-length routing, the GR9 group move, element moves); the one elementary MOVE conversion (`Convert`) that INITIALIZE, Report Writer, INVOKE and CALL share; the §2023:14.2.3 GR9 record a MOVE fills at the activation boundary | `MoveEmitter` (the statement; it takes the converter by constructor); `ElementaryMoveConverter` (Convert, CharacterStore, AllLiteralNumber, SendersSign, RaisingImage, SenderContext, GroupSenderImage, SendingCharacters, FillNumber, IsNumericOperand; its `ctx` and `NumericRenderer` the only collaborators, and the implicit COMPUTE's rounding and raising an explicit option of `Convert`); `MovedRecordBuilder` (RecordValue, MovedRecord, EditedValue) | ElementaryMoveConverter.Convert(source, receiver description, width, transfer options); MovedRecordBuilder.RecordValue / MovedRecord(record, sending) |
| `Binding.Procedure.InitializeBinder` | categories (`InitializeCategories` in `Bound/` is a rule table), REPLACING | the INITIALIZE category rows as data; `ReplacingPhraseBinder` (`InitializeCategories` holds the item and slice category rows, `ReplacingPhraseBinder` the REPLACING phrase and its SR3/SR4/SR6 screens) | InitializeCategories (existing rows) and ReplacingPhraseBinder.Bind(ctx) → the REPLACING phrase node |
| `Binding.Procedure.ProcedureTableBuilder` | pc indices and ranges; the procedure-name scope | `ProcedureTableBuilder`; `ProcedureScopeRecorder` (landed, as two named by what they record: `UseStatementBinder`, a USE statement's trigger scope with the SR7/SR8/SR9/SR14 repeat screens, and `DebugDeclarativeResolver`, the USE FOR DEBUGGING subjects and targets; the table keeps the pc space, sections, declarative scopes and procedure-name resolution) | the procedure table it returns (pc index → range), unchanged |
| `Runtime.CobolDate` | calendar arithmetic, FORMATTED-* rendering, parsing | `DateTimeFunctions`; `DateTimeFormat`; `DateTimeFormatter`; `DateTimeParser`; `NumericTimeForm` | the emitted entries are on `DateTimeFunctions` (3); the others are internal |
| `Binding.Procedure.StatementBinder` | composition root; the statement funnel and its dispatch; the pc space of a procedure division; the statement site; the clause operands' subscripts; the message-tag gate question | **landed** (PB2347), all in Binding/Procedure: `StatementBindContext` (the composition root: one instance of every binder, and the unit facts only they read); `StatementBinder` (`BindStatement`, its dispatch, nested blocks, implicit statements); `ProcedureDivisionBinder` (a program's and a method roster's one pc space); `StatementSite` (the one `IStatementSite`: the position temporary, the occurs-depending pin); `ClauseOccurrenceBinder`; `GatedMessageTagScreen` | `StatementBindContext`, passed to the verb binders beside `BinderContext`: `BinderContext` answers what is in scope and where binding stands, `StatementBindContext` who binds what. A binder that asks no other binder takes `BinderContext` alone |
| `CodeGen.Emit.OperandText` | the operand character text (`AsString` and its two visitors, `AsTransferString`, the 1985 comparison temporaries); the record-area channel; the storage-representation codec; DISPLAY's device form | `OperandText` (the character text); `RecordAreaImage` (with `AreaUse`) beside the input-output, sort, messaging, communication and debug emitters; `StorageImage` (the storage bytes, the group-move sender, the representation-by-usage codec); `DisplayDeviceText` beside `FunctionDeviceText`, the one home of DISPLAY's §2023:14.9.11.4 GR1 device form | RecordAreaImage.Of / Extents / SendImage / SendExtents / CurrentRecord (a Place or the bound current record, an `AreaUse`); StorageImage.Of(Place, context, transfer) and StorageImage.GroupMoveSender(BoundOperand, NumericRenderer, context); DisplayDeviceText.Of(operand, renderer, form, context), which reaches the field text through the one entry `OperandText.FieldDeviceImage`. Landed; a non-zoned windowed leaf's text decodes through NumericRenderer.WindowedNum, the one windowed reader |
| `Frontend.Pipeline.FrontendDriver` (landed: `FrontendResult`, `FrontendOptions`, `ImplicitOpFixedPoint`, `TextStages`, `GroupParse`, `DebuggingLineSyntax`) | six concerns, each now its own type: the §2023:14.9.28.4 GR14 implicit-op fixed point (`ImplicitOpFixedPoint`: `Run`, `SpeculationBound`; `EndPerformLocator`: `Read`; `OpenStatements`: `Follow`), the comment-entry fixed point and the text stages (`TextStages`: `Run`, `Normalize`, `Preprocess`, `LeftDirectives`), the lex-and-parse stage with the post-lex screens (`GroupParse`: `LexAndParse`, `LexAndParseOnce`, `NewParser`, `ParseCopyOf`, `ReportTokenScreens`), the §1985:VI.7.3 debugging-line both-ways rules (`DebuggingLineSyntax`: `ReportMisplaced`, `ReportBreakingTheProgram`, `ReportBreakingTheProgramAsSource`), the options (`FrontendOptions`) and the listing capture; its output was eleven mutable last-parsed-source properties set unevenly on three exit arms | step 1 (landed): `FrontendResult` (Tree or null, `LineMap`, `Directives`, `Areas`, `CopyNames`, `ListedPass`) returned from every exit of `Parse`, beside the one decision `DebuggingModeUnits` the tree carries (`DebuggingLineRewriter` decides WITH DEBUGGING MODE once, the binder's slice and `ProcedureTableBuilder.DeclCollectSection` read it); step 2 (landed, one extraction per commit): `FrontendOptions` (the one immutable options record: the six former init properties and `CopySearchPaths`, replacing `AddCopySearchPath`), then `DebuggingLineSyntax`, `GroupParse`, `TextStages`, `ImplicitOpFixedPoint` (in dependency order, so no forwarder stood between them); `FrontendDriver` keeps only the composition | `FrontendDriver(FrontendOptions).Parse(path, diagnostics)` returns `FrontendResult`; `ImplicitOpFixedPoint` is constructed over the options, a `TextStages` and a `GroupParse` and called by `Parse`, with no member of `FrontendDriver` forwarding to any of them |

### 8.4 Grammar structure

**Measured.** One lexer grammar, `Grammar/Core/CobolLexer.g4` (1,301 lines, 548 token rules, the modes `PICMODE` and
`COMMENT_MODE` beside the default, the channel `ABSENT_DEBUG_LINE`); one parser grammar, `Grammar/CobolParserCore.g4`
(2,001 lines, 185 rules), importing ten fragments under `Grammar/Core/`: `CobolExpressions` (81 rules), `CobolData`
(87), `CobolSpecialNames` (32), `CobolReportWriter` (36), `CobolIO` (115), `CobolControlFlow` (41), `CobolOO` (23),
`CobolScreen` (31), `CobolDeclined` (13) and `CobolWords` (2, generated from `tests/version-matrix/cobol-words.json`
by `scripts/gen-cobol-words.ps1` and committed as a build INPUT, single-sourced with the lexer word set). The core's own sections, by its headers: the identification division (lines 85–428), the
environment division and configuration section (429–635), the procedure division header, declaratives, body and
statement dispatcher (636–1026), the shared arithmetic rules and ADD, SUBTRACT, MULTIPLY, DIVIDE, COMPUTE
(1027–1200), MOVE, CALL, ENTRY, ENTER, CANCEL, SET (1201–1843), ACCEPT, DISPLAY, GOBACK, RAISE/RESUME and the reusable
exception phrases (1844–2001).

**Landed.** The regroup the target below describes is the tree: `CobolParserCore.g4` is
69 lines and five rules, the compilation-group skeleton (`compilationUnit`, `compilationGroup`, `programUnit`, `nestedProgram`,
`endProgramHeader`) and the import list; `CobolIdentification` (34 rules), `CobolEnvironment` (51: the
division, the configuration section and the SPECIAL-NAMES fragment folded in, so `CobolSpecialNames.g4` is gone) and
`CobolProcedure` (92) are new; `CobolExpressions` gained the 24 identifier rules ("Additional forms of reference are identifiers and condition-names", §2023:8.4.1) that the core
held among its statements (`dataReference` and its suffixes, the subscripts and reference modifier, the three
address-identifiers, `receivingIdentifier` and its forms, `objectReference` with its view and `selfAndSuper`), beside
the function-identifier (`functionCall`) it already held — the target's rule placing each in the fragment
of the clause that defines it, which the list of `CobolProcedure`'s contents below did not name. The cut moved each
rule whole with its comments and changed no body.

**Edition reads in the grammar: a rule over bodies, not a list of spellings.** Most semantic predicates are lookahead
disambiguation (`{boolExprAhead()}?`, `{!numericExpressionAhead()}?` …). **The rule:** EDITION STATE is the
parser's `Edition` (`CobolParserCoreBase.Edition`, whose getter is `internal` so that nothing outside the
front end can read it, and which the front end sets, `Pipeline/GroupParse.cs` (`NewParser`), to the
compile edition for the program and to whatever edition a fragment parse is given), any `EditionInfo` value (a
parameter, or a fixed one: `DirectiveExpressionFragment.cs:45` parses every directive expression at
`EditionInfo.Latest` on purpose and gates the `>>` facility separately, so "the compile edition" is not what every
parse reads), and every lexer field the front end primes from one
(`_caseMappingEdition` and `_reservedNonNames`, set by `TokenRetypes.PrimeLexer` from `edition.Year` and from
`ReservedNonDataNames(edition, …)`, `TokenRetypes.cs:47-51`). An EDITION READ is a member of `CobolParserCoreBase` or of a predicate type it holds (`EditionWordPredicates` above all), of a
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
(SLL under `BailErrorStrategy`, then the authoritative LL pass under `CobolErrorStrategy`, whose listeners are the
reading's and the gate's offender witness), run only by the gate loop `ReservationGateRewriter.ParseToFixpoint`,
and `CobolTokenStream.UntilLexStable` is the one re-lex loop (`LexesDifferentlyFrom`) — and the whole group's parse (`GroupParse.LexAndParse`, `GroupParse.NewParser`), the fragment
parser's three entries (`FragmentParse.Parse`, `ParseTokens`, `ParseUnit`) and the keyword probe
(`CobolKeywordTokens.LexProbe`) each call it. Names play no part, so a read under a new name, in any of the three stages, is
an edition read the day it is written. Applied to the parser at `3d44e5f22` (*text scan, provisional*: the third refuter's
transitive scan), the rule finds these members: `is85`, `is2002`, `is2014`, `is2023` (`:59-62`);
`setLocaleAhead` (`:190`, the `LC_` escape of SET LOCALE); `reservedHere` (`:344-345`, `IsReservedAt(Edition.Year)`);
`facilityWord` (`:557-563`) and `screenPositionAhead` (`:288-298`, COL, COLS and COLUMNS), both through `reservedHere`;
`keywordContinuesHere` (`:437`) through `IsKeywordReadingHere` (`:467`); `userWordHere` (`:371-375`); the action
`gatedDeclaration` (`:389-392`, through `userWordHere`) and `NoteGatedOffender` (`:401-404`, called by the
authoritative pass's syntax-error listener), both now through their one helper `FreeGatedWord`, which records which
words the pass declared; and `ReservedUserWordViolation` (`:545-554`, the COBOL0901 message, not
a predicate); the `DialectLevel` setter shim is deleted (the front end sets `Edition`, both axes). And these sites: five spelled `{isXXXX()}?` —
`| {is2023()}? LOCATION` (`CobolControlFlow.g4:66`), `| {is2002()}? validationClause` (`CobolData.g4:379`),
`({is2002()}? validateValidPhrase)?` (`CobolData.g4:828`; these two construct gates were deleted by kb/Work and
the union grammar plus VersionConformancePass replaced them), `| {is2023()}? applyCommitClause` (`CobolIO.g4:334`;
deleted the same way) and
OPEN's `{is2002() || retryPhraseAhead()}?` (`CobolIO.g4#openClause`); `{reservedHere("CRT")}?` and `{reservedHere("CURSOR")}?`
(`CobolEnvironment.g4#specialNameEntry`); the two `{facilityWord(…)}?` statement arms (`CobolProcedure.g4#statement`);
`{setLocaleAhead()}?` (`CobolProcedure.g4#setLocaleStatement`); DISPLAY's operand loop `{!screenPositionAhead()}?`
(`CobolProcedure.g4#displayStatement`: at `--std=85` `DISPLAY A COLS` takes COLS as a second operand, from 2002 it ends the loop); the `reservedGatedWord` action `{ gatedDeclaration(…); }` (`CobolWords.g4:218`, which decides the
words the re-parse retypes); the 71 `{!keywordContinuesHere()}?` alternatives of the generated `CobolWords.g4` — 86
grammar sites — and the one listener. Applied to the lexer and the retype stage at `d4eb89eac` (the fourth refuter's
F6), it adds the lexer members `ApplyEditionSpelling` (`CobolLexer.g4:136-150`, the Annex C spelling, reading
`_caseMappingEdition`) and `PreviousTokenCouldBeDataName` (`:63-64`, the subscript trigger, reading `_reservedNonNames`)
at the sites `NextToken` (`:318`) and the reference-paren action (`:222`), and the retype stage's `ReservedNonDataNames`
(`TokenRetypes.cs:66`), `PrimeLexer` (`:47-52`) and `LexesDifferentlyFrom` (`:58-59`). All but the five spellings read
word status (is this word reserved at this edition, and how is it spelled there) — `setLocaleAhead` included, whose own
comment calls LOCALE and USER-DEFAULT 1985 user words (`CobolParserCoreBase.cs:186-187`) — which the superset parse
cannot avoid: a
word that is a user-defined word in an earlier edition must still parse as one there. The grammar's comments give the
same reason for four of the five spellings (LOCATION, VALID, APPLY and COMMIT, RETRY), and the edition-read verdict
holds two of those four: LOCATION and RETRY are word status, while APPLY COMMIT has no other reading below
2023 and the VALID phrase's INVALID arm none below 2002, so they and the fifth, `validationClause` (whose CLASS,
DESTINATION, INVALID and VARYING arms are reserved at every edition), gate constructs by edition. D7's statement in
`DESIGN.md` ("There is no parse-time `{isXXXX()}?` edition predicate") was not what the code does; that
document now states the verdict (word status sanctioned, the three construct gates recorded as D7 defects).
Draft 1's "zero" and its correction stay withdrawn.

**Target: one fragment per division or facility; the core is the compilation group.** The rule: a grammar rule
lives in the fragment of the clause or statement whose general format defines it, so the `spec-grammar-conformance`
audit's address space (clause → rule) equals the file layout (clause → fragment). New fragments: `CobolIdentification`
(§11), `CobolEnvironment` (§12; `CobolSpecialNames` folds in, because §2023:12.3.1 lists SPECIAL-NAMES as a paragraph of
the configuration section), `CobolProcedure` (§14's division header, declaratives, sentences, the statement
dispatcher, the shared arithmetic rules, and the nucleus verbs the core holds today). `CobolData` (§13),
`CobolControlFlow`, `CobolIO`, `CobolOO`, `CobolReportWriter`, `CobolScreen`, `CobolDeclined` and `CobolExpressions`
keep their families. The core keeps the §10 compilation-group skeleton (`compilationUnit`, `compilationGroup`, the
program, class and interface shells and end markers) and the import list, and nothing else. The parse arm of §8.3 (6)
dispatches by the same fragments; the regroup is described above. What ANTLR's import rules give and withhold, and the design's use of each: a parser
grammar may import parser grammars, their rules merge, the importing grammar's rule wins over an imported one of the
same name, and imported fragments may reference each other's rules — that is how the ten fragments already work. When
two IMPORTED grammars define the same rule, ANTLR keeps the first one it finds, depth-first in import order, so the
import list is load-bearing for a duplicate: `className` was defined in `CobolExpressions.g4` (the class-condition
keywords and `cobolWord`) and in `CobolOO.g4` (`cobolWord`), and the Expressions definition won, so CLASS-ID, END CLASS,
INHERITS and OBJECT REFERENCE accepted the class-condition keyword set (the class-condition
operand is now `classConditionName`). Regrouping changes the import list, so the regroup runs after the duplicate `className` is unified, and
no rule name is defined in two grammar files, so a duplicate is never decided by file order. A lexer grammar's import
appends the imported rules after the importing grammar's own, and the lexer's precedence among equal-length matches
follows rule order, so a split lexer would move token precedence with the import order; **the lexer stays one grammar**.

**Kept:** no left-edge semantic predicate in a lexer mode; the edition reads are what the rule above computes, each
site with its verdict (§2023:8.9 word status, or a construct gate), so a new read under any name (a new spelling, a new
`reservedHere` site, a new member, a new action or listener call) is adjudicated and recorded with its verdict (those
members are one set and live in one type, `EditionWordPredicates`). The verdict: every read is word status except three
construct gates on the declined A.4 surface (`validationClause`, `validateValidPhrase`'s INVALID arm,
`applyCommitClause`), recorded as D7 defects and since removed (the union grammar, VersionConformancePass naming the
edition), so the recorded set holds none; `Generated/` is a build output, never committed, regenerated by the csproj's
`EnsureGeneratedFiles` target whenever any generation input is newer; the generated `CobolWords.g4` is committed because
it is an input, single-sourced from its JSON. **The grammar leads, placed:** the DISPLAY inline sending set (blocked by
differing error trees); the arithmetic Format-2 shape error, diagnosed two ways, is a Unify inside the shared arithmetic
rules (owner decision), proven by §4 and the four verbs' error-form goldens; the `invokeArgument` lead (`invokeArgument` copies the `callBy*` bodies) makes `CobolOO` reference `CobolProcedure`'s
one argument rule; the identifier-only sending shape (written three times) is one rule in `CobolExpressions`;
the removed-spelling sweep against the corpus becomes a step of each grammar change; the D10 second half is a binding wave, the prerequisite of §8.3 (4), not a
grammar change; the duplicate `className` unification precedes the regroup.

### 8.5 Closed hierarchies → C# 15 `closed`

**Measured.** Seven `[BoundNode]` roots with generated exhaustive visitors (`BoundVisitorGenerator`,
`WiseOwl.Cobol.Compiler.SourceGen`): `BoundExpr` 13 leaves, `BoundOperand` 11, `BoundBoolExpr` 8, `BoundCondition` 14,
`BoundStatement` 97, `BoundPerformControl` 5, `BoundSetTarget` 2. Nine visitor implementations over five roots
(`BoundStatement` ×3, `BoundOperand` ×3, `BoundBoolExpr`, `BoundCondition`, `BoundExpr`), none over
`BoundPerformControl` or `BoundSetTarget`. Two more roots carry `[BoundNode]`, the expansion steps
`InitializeAction` (7 leaves) and `ValidateStep` (2), dispatched by three visitors (`InitializeEmitter`,
`UsageCollectionPass.Visitor`, `ValidateEmitter.FormatStage`) in place of four hand switches with silent defaults. Hand dispatch still in place (*text scan, provisional*, and regex-dependent:
two scans give 469 arms in 60 files and 519 in 65): `case Bound…`, `is Bound…` and `Bound… =>` arms, densest in
`EcBinder` (76 by both scans), `IntrinsicBinder`, `ConditionBinder`, `IntrinsicArgumentRules`, `ConditionRenderer` and
`VersionConformancePass`; and between 48 and 74 `_ => throw` or `default: throw` arms by the same two scans. Other closed hierarchies: `Place` (18 sealed kinds and three abstract decorators),
`RefResolution` with `RefOutcome` and
`DeferredShape`, `AccessSegment` (fixed, dynamic, cell), `WindowCoding` and
`CellWindowCoding`, `AllCount`, `BoundEoOperand` (2), `MoveKind` and `MoveStore`, `SetFormat` and `IntrinsicDomain`.
**The numeric carrier is one too**: `NumCarrier` (`Lowering/Emit/NumCarrier.cs`), six sealed cases under a `closed` base, is what a rendered
value (`NumX(EmitExpr Node, NumCarrier Carrier, EmitExpr? WithPrecision)`) is held on.

**The generator's two outputs.** `BoundVisitorGenerator` emits two things from each
`[BoundNode]` root. (a) The **dispatch**: the `I{Root}Visitor<T>` interface and the `Accept<T>` switch
(`BoundVisitorGenerator.cs:96-120`). (b) The **structural walk**,
`BoundStatementTree`: `StatementChildren` (the statements nested in a statement) and `OwnValueParts` (every
`BoundExpr`, `BoundCondition`, `BoundOperand` and `BoundBoolExpr` a statement holds directly, read from EVERY property
of every case through the semantic model, `:126-244`), which walks THROUGH the container roots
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
`EcBinder` builds the ambient
EC-ARGUMENT-FUNCTION gate on it (`EcBinder.cs:1000,1034`; §2023:15.3 AR14), and it is generated because of kb/Work 
a landed wrong-answer, silent defect: the gate was a hand-maintained switch over statement kinds, so the same FUNCTION
reference raised in COMPUTE and was silent in STRING. A switch is total over CASES, not over a case's FIELDS: the day a
statement record gains an operand property, a hand switch misses it and `FUNCTION LOG10(0)` there raises nothing —
a rule corrected in one arm again. So (b) is never hand-written: it stays generated from the type structure for every root,
and `[BoundNode]` stays as the marker of the walk's roots, whatever mechanism dispatches over that root.

**The answer of a name identification is typed by its request, not by a hierarchy (§8.3 (10)).** The symbols a
written name can denote (`ConstantDef`, `FileModel`, `ReportModel`, `ProgramPrototype`, a configuration-section definition, a
candidate set, ...) share no base and are never dispatched over as one sum: a position asks ONE class and reads ONE type. So they
are neither a `closed` hierarchy nor a union; the class token `NameClassOf<T>` carries the answer's type and `Identify<T>` returns
it. The one sum among them is the procedure-name's answer (a paragraph, a section, or the candidates of an ambiguous reference),
which is the `closed` record `ProcedureIdentification` with three cases (`IdentifiedParagraph`, `IdentifiedSection`,
`AmbiguousProcedure`), answered by `SymbolTable.IdentifyProcedure` and switched over by its one reader
(`ProcedureTableBuilder.Identified`) with no default arm. Built (step 3).

**The mechanism: C# 15 `closed`, not unions (owner decision, kb/Work PB6168).** C# 15 shipped two features for this:
the `closed` class modifier and union types. `closed` fits these hierarchies, and the owner approved it after a
measured check (kb/Work PB6168):
- A `closed` class is implicitly abstract, and its direct subclasses must be in its own assembly. A `switch` that names
  every direct subclass is exhaustive with no default arm, and one that misses a subclass draws CS8509, which this
  repository's `TreatWarningsAsErrors` makes an error.
- The emitted type stays abstract and gains `System.Runtime.CompilerServices.IsClosedTypeAttribute`. Roslyn's symbol
  API (5.12) reports it `IsAbstract` and `IsClosed`. So `BoundVisitorGenerator`'s root and case predicates, the walk
  (b) and the `IsDerivedFrom` classification all read a `closed` root exactly as they read an abstract one. Measured: closing the 20 abstract records below left all 95 generated files
  byte-identical, and the unit suite passed (43,099 tests).
- A union is a wrapper struct that boxes its case and whose `default` holds null, and adopting one for a `[BoundNode]`
  root would have changed the generator. Unions stay a candidate only for a sum whose cases share
  no base type.
- `closed` covers DIRECT subclasses only, so an abstract intermediate level (`PlaceDecorator`, `CellWindowCoding`,
  `RootSegment`) is `closed` itself for a switch to be exhaustive through it.
- A `closed` type cannot be declared in a `netstandard2.0` project (the compiler-required attributes are missing there).
  `WiseOwl.Cobol.Compiler.SourceGen` only READS these symbols, and every hierarchy here is in `WiseOwl.Cobol.Compiler`
  (`net11.0`).

**The waves, each behavior-neutral under §4:**
1. **Done (kb/Work PB6168):** `closed` on the 20 abstract records of `Binding/Bound/` and `Binding/Model/Place.cs` and
   `AccessPath.cs`: the eight bound roots (`BoundExpr`, `BoundOperand`, `BoundBoolExpr`, `BoundCondition`,
   `BoundStatement`, `BoundPerformControl`, `BoundSetTarget`, `BoundEoOperand`), `Place`, `PlaceDecorator`,
   `WindowCoding`, `CellWindowCoding`, `AllCount`, `AccessSegment`, `RootSegment`, `ContainerAnchor`,
   `InitializeAction`, `TableSortStorage`, `ValidateStep` and `ReceiverBracketKey`. The repository's C# modifier
   vocabularies learned the keyword in the same change.
2. **Done:** every `_ => throw` arm the compiler proves dead was removed: each discard arm whose expression is a
   `throw` (single- and multi-line, 169 in the compiler and front end) was deleted, the tree built, and the arm went
   back wherever the build then reported CS8509, CS8524, CS8655 or CS8846, so a forgotten case where an arm stayed
   out is a compile error. The rest are over a partial function, an enum (whose unnamed values a switch
   cannot exclude) or a guarded arm, and a `default: throw` section of a switch statement, which C# never checks for
   exhaustiveness, stays. Closed in the same change, each measured by the build: in the compiler `ConfigurationSource`,
   `FormalCarrier`, `KeyNameReading`, `OmittedProbe`, `Position`, `StorageForm`, `PlaceCursor`,
   `ReportFieldSource`, `ReportEntryFamily`, `RepositoryOrigin`, `SymbolAttributes` and `CursorFollowingVisitor`; in the
   front end `CompileTimeArithmetic`, `CobolLexerBase` and `CobolParserCoreBase`; in the runtime the internal
   `MessageEndpoint`, `PointerImage.ImagedEntry`, `KeptHandleGiveBack`, `KeyedStore`, `TransportEvent`, `PeerFrame`,
   `ProtocolAction` and `ProtocolEvent`. Left open on purpose: `NameClassOf` (its case `NameClassOf<T>` is generic, and a
   closed base must name the type parameter, CS9383), `MethodLocal` (a backend derives its own kind, `CSharpLocal` in
   compiler.codegen, and a closed root in compiler.model would name it, an edge the layers forbid, so `LocalNames` keeps
   its arm), `RegionLocks` (the unit tests derive host seams from it, CS9382),
   and every public runtime type (the runtime ABI: emitted programs derive from `CobolObject`, and the connectors and
   collations are its surface).
   A SILENT default over a `closed` root (`_ => place`, `_ => false`, `_ => null`) is the same defect with no throw to
   show it: a dispatch whose answer is a question about the run-time ADDRESS (what to freeze, what evaluates, which guard
   applies) names every kind, so `ItemIdentification.Freeze`, `ItemIdentification.EvaluatesBesidesItsAddress` and
   `PlaceFacts.RootGuard` name the decorators and the kinds with no run-time address (the special registers, the report
   counters, a level-66 alias) by name, and a new `Place` kind fails to compile in all three at once.
3. The `[BoundNode]` visitors stay. Their dispatch (a) is already exhaustive by generation, and converting the visitors
   to switches is a separate change that a measured need must justify.

**The numeric carrier is closed (kb/Work PB2411).** A rendered value (`NumX`) is a node and its `NumCarrier`: `ScaledCarrier`, `UnsignedWideCarrier`,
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

Not reopened by §8 or by any wave: the owner-approved `DESIGN-external-repository.md` — its slices
and the legacy delete have all landed, so the file set below is released; its §12 table (all three columns: the type changed, the change, and the callers updated
in the same change) is the in-flight file set a wave never touches until the slice lands (`ProgramEmitter`, `ProgramTable`, `ProgramRegistry`, `DataBinder.Unique` and `CsNames.Sanitize`,
`CallArgumentRenderer.Arg`, `RecordStructEmitter`, `GroupImageCodec`, `BindSession.Repository`, `CompilationGroupBinder.Bind` and
`BindUnitData`, the program and function tables, `PrototypeSignatures`, `ObjectRefDescriptor`,
`PicInfo.RestrictedPrototypeName`, `OoClassTable`, `OoClassSymbol`, `OoRepositoryScope`, `OoExpansion`,
`OoNameResolution`, `RoslynBackend.Compile`, `BackendOptions`, `CompilerDriver.Options`, `Directory.Build.props`,
`WiseOwl.Cobol.Runtime.csproj`, the 14 characterization snapshots); the text model (R51, R52, R53; `FILES_DESIGN`
D29); P15 Cut 3 (the runtime namespace flip, done by the product rename, kb/Work PB3837, and its item 4a: the static runtime facades deleted, emitted code
reaching the instances through the captured `RunUnit`, one reviewed change); the §0.5 deep dives as the subsystem
SSOTs whose seams §8.1 formalizes (`PIPELINE_DESIGN` D1 and D7; `DESIGN-codegen-backend` §2.2 and §2.3;
`DESIGN-backend-abstraction` §1 and §2.3 — §8.3 (9) implements §2.3 with its catalogue named `RuntimeMembers`, and
§1.3's table gains the L6 row (the leak), the two amendments §8 makes to a given; the first because the owner-approved external-repository design, the later decision, owns
`RuntimeAbi`; `DESIGN-binder-bound-tree` §3.1;
`DESIGN-runtime-library` §2; `DESIGN-edition-framework` §2.1; `DESIGN-version-conformance-pipeline` §1.1); every
landed owner decision R00–R69; the four-edition mission (D13) and
typed-native data (no byte substrate). The `CodeGenBackend` seam stays (`Compiler/Backend/CodeGenBackend.cs:54`), so a CIL
backend drops in behind it; §8.1's refusal of `codegen → binding` and §8.3 (1), (4) and (9) are what make that true for
the backend's input and for the runtime surface.

### 8.7 The wave plan's shape

**Shape** (a wave is one mechanism, one kind of change (§3), proven by §4). **The orders collapse** (owner decision,
"Drop it"): every change runs between fix-lane changes (§2) unless a NAMED prerequisite holds it, and the named
prerequisites are the only ones there are: the approval of §8 (satisfied); an external-repository slice whose RESULT a
note needs (by note: the note names the slice in `blocked_by`; a slice that only edits a file the change shares is no
prerequisite); the subscript binding wave and the indexed-connector measure where a note's sites need them; and v1.0 for
Cut 3 (with the `ExceptionEngine` split; R69 §1). "Leaves first" stays as the ORDER to prefer, never a gate:
1. **Delete** — the R0-measured items already filed (the test-only judgment below).
2. **Move and rename** — the runtime's folder-equals-namespace changes (after them the runtime's layer table is written
   into §8.1's list), the front end's three folders, the editions' multi-type files, the CLI root flip, the runtime
   control and I-O folder moves, the binding and code-generation folder renames, and the editions, front-end and compiler
   root flips.
3. **Extract, Unify and data-ize** — the leaves' (`CobolDec`, `CobolEdit`, `DateTimeFunctions`; `DebugLineCarrier`;
   `DiagnosticCatalog`, the frontend catalog and `EditionCodes` as one data file; the runtime I-O, control and
   report-writer extracts; the preprocessor and parser-superclass extracts), then binding's and code generation's by
   the notes' `blocked_by` order: the moves out of `Bound/` and its family split, the parse-arm split of
   §8.3 (6) after the grammar regroup, the `ReferenceResolver` → `DataBinder` hand-off that removes §8.1's largest
   refusal, the runtime extracts that rename emitted entries (the intrinsic functions, `CobolNum`), Cut 3 with the
   `ExceptionEngine` split at v1.0, the rest. The tests re-home is a change of this kind too.
4. **Modernize** — the SDK decision, then §8.5's order, then §5.5's analyzer changes, one rule each.

Two changes that edit the same member of a file are ordered by git, and the change that lands second resolves the
conflict (§2). Two changes on different members of one file run side by side, and git's three-way merge combines them.

**The test-only judgment.** A product member only tests use is one of three things, and the Delete changes decide each
family by this rule: (a) **a table's enumeration** (`All`, `Rows`, `Catalog`, `Owners`, `Level3Rows`, `StandardModes`,
`LiteralOnlySlots`, `MixedRules`, `TableCount`, `RangeCount`, `MappingCount`, about twenty of the 67 by name) KEEPS: a
STATIC read-only collection field or property, never a string, is a table's rows, and a get-only `*Count` whose whole
getter is the `Count`, `Length` or `*Count` of its own type's field or property is its size; an instance collection, a
counter field and a computed count are judged by (b) and (c); (b) **a seam that exists for observation**
(`ResetForTests`, `ClearCache`; `RunUnit.HostConfiguration`, once one, is today a static table of member names and so
item (a)) moves to the test project as a helper over product state where the product allows it, and is otherwise
renamed to say it is a seam; (c) **the rest is dead product code a test keeps alive** and is deleted with the tests that
test only it, as the findings' own target says.

**The calendar is the prerequisites, not the chains.** A note's successors follow it, and only a blocker in another
chain costs time (`BoundCompilation`'s move waits for the OO, rule-family and `DataBinder` chains); the calendar is
therefore set by the named prerequisites: the approval, the external-repository slices (2, 3, 7 and 8 gate `DataBinder`;
8 gates the OO symbols), the subscript binding wave (the subscript step and `StatementBinder`) and v1.0 (Cut 3 with the
`ExceptionEngine` split).

What this section does not contain, by design: the review's findings, which are the `kb/Work` notes; the Modernize
changes (§8.5's `closed` changes plus §5.5's analyzer rules); and any wave list.
