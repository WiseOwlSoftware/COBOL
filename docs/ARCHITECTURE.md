# WiseOwl COBOL — Architecture (greenfield COBOL → .NET compiler)

> ⛔ **SUPERSEDED FOR DEPTH by `docs/DESIGN.md`** (the decision-complete SSOT — pipeline/bound-tree, data
> model, numeric, control-flow PC-dispatcher, REDEFINES, strings, files, interprogram, OO, conditions/exceptions,
> intrinsics, project reorg/rename, no-god-class structure, C# 15 usage, the §18 settled decisions, and the G0–G8
> build order). This file remains the brief overview; where it conflicts, `DESIGN.md` wins — notably the
> §3 numeric table below, which uses native `long`/`Int128`-unscaled (NO `decimal`).

> **Status: LIVE — brief overview (companion to the SSOT `docs/DESIGN.md`).** The overview of the compiler the owner
> directed: *"Move entirely to .NET representations for COBOL objects … totally
> rewrite it … the best possible COBOL to .NET implementation."* The compiler is typed-native from the start: there is
> no byte-substrate engine and no data-model migration (the deleted legacy engine is archived, see
> `docs/rearchitecture/LEGACY-ARCHIVE.md`). See memory `feedback_typed_native_only`.

## 1. North Star

The best **native** .NET implementation of COBOL. A COBOL record **is** a .NET `record struct`; a COBOL
elementary item **is** a native .NET field (`string` / `long` / `Int128` / `bool` / `float` / `double` / typed array). A
COBOL program is a .NET class; COBOL OO classes are .NET classes. **There is no byte-array storage substrate** —
no `ProgramState`, no `byte[]`-at-offset model, no `(byte[],offset,length)` operations. A byte image exists only
*transiently* at an unavoidable boundary (file I/O / `CODE-SET`, a runtime-API call that needs bytes), built into
a fresh scratch buffer, never persisted.

The compiler translates COBOL to **idiomatic, readable C# source** and compiles it with **Roslyn**. Readable
output is a feature: it is inspectable, debuggable, trustworthy, and optimized by the C# compiler + JIT. Codegen is
behind a `CodeGenBackend` (three back ends, each its own assembly; DESIGN-backend-abstraction §3): the bound tree is lowered
once to the back-end-neutral emit tree (`EmitModule`, §2), which feeds the **Roslyn** back end (`WiseOwl.Cobol.Backend.CSharp`,
idiomatic C# source — the v1 deliverable) or one of two **CIL** back ends, selected by `--backend srm|cecil` and refusing by
name what they do not print yet (typed-native IL written with System.Reflection.Metadata or Mono.Cecil — no C#-compile step /
no Roslyn dependency, for AOT/direct-IL). See
`DESIGN.md` §1.1/§18.

**Four compilers in one executable (the mission).** `cobol` targets ISO COBOL **1985 / 2002 / 2014 / 2023**, selected
by `--std` (default COBOL-2023; `--nist` without an explicit `--std` targets 85). Every edition-varying construct
carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the
correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they
never SCOPE. Framework: `docs/VERSION_CHANGE_REFERENCE.md` (the 130-row edition-change checklist; 2002→2023 deltas
ONLY — derive 85↔2002 gating from the 2002 standard) + `docs/VERSION_TEST_MATRIX_DESIGN.md` (the (construct × edition)
matrix; Phase 0 done). All of it at commercial, decades-sustainable quality — no backward-compatibility constraints;
rewrite anything necessary.

## 2. Pipeline

The compile phases are `CompilePhase` (`src/WiseOwl.Cobol.Frontend/Diagnostics/PhaseTimings.cs`), in the order the
driver runs them; `cobol --timings` reports each one.

```
source.cob
  → Preprocess   reference format, >>directives, COPY/REPLACE, conditional compilation
                 (src/WiseOwl.Cobol.Frontend; entry WiseOwl.Cobol.Frontend.Pipeline.FrontendDriver)
  → LexParse     ANTLR lexer and parser → parse tree (WiseOwl.Cobol.Frontend.Parsing)
  → Bind         bound tree: every name resolved, every data item typed (no byte offsets)
                 (WiseOwl.Cobol.Compiler; CompilationGroupBinder over WiseOwl.Cobol.Compiler.Binding)
  → Validate     the edition gate: VersionConformancePass (WiseOwl.Cobol.Compiler.Validation)
  → Lower        WiseOwl.Cobol.Lowering.Lowerer → EmitModule, the one back-end-neutral emit tree
                 (run once per compile by TreePrinterBackend; docs/rearchitecture/DESIGN-emit-tree.md)
  → one back end, chosen by --backend, else WISEOWL_COBOL_BACKEND, else auto (csharp | cecil | srm | auto):
      csharp   PrintCSharp    CSharpPrinter → C# text (WiseOwl.Cobol.Backend.CSharp)
               RoslynCompile  RoslynBackend → Roslyn CSharpCompilation
               RoslynEmit     → assembly + PDB
      cecil    PrintIl        IlEmitter (WiseOwl.Cobol.Backend.Cil.Emission) → IlModule, the IL model
      srm                     (WiseOwl.Cobol.Backend.Cil.Model); the structured-control → branch lowering
                              is private to it (IlBodyEmitter and IlExprEmitter, finished by IlBodyBuilder)
               WriteIl        the Mono.Cecil writer (Backend.Cil.Cecil) or the System.Reflection.Metadata
                              writer (Backend.Cil.Srm) → PE + portable PDB
      auto     AutoBackend: equals csharp while no construct family is Lowered (EmitFamilies); once one
               is, it lowers once and hands the tree to the IL emitter when Admission takes it, else to C#
  → Write        the .g.cs (csharp) and the runtime packaged beside the assembly (AssemblyPackager)
  → Listing      the source listing, when asked for (WiseOwl.Cobol.Compiler.Listing, WiseOwl.Cobol.Listing)
Runtime: WiseOwl.Cobol.Runtime — CobolNum (numeric), CobolString (character), ManagedPointer, format/file helpers
         (reused from the clean, oracle-verified typed substrates; NO byte substrate)
```

The driver (`WiseOwl.Cobol.Compiler.CompilerDriver`) runs Preprocess through Validate and hands the bound compilation
to the back end the host composed (`WiseOwl.Cobol.Cli.Backends.Create`); it references no back end. Every back end
prints the same emit tree, so every code-generation decision is the lowering's, made once, and the C# and IL back ends
cannot disagree about one. The emit tree keeps structured control (`PIPELINE_DESIGN.md` D1: no shared branch-level
IR); only the IL emitter lowers it to branches.

**Reuse line (deliberate, audited):** only the ANTLR grammar + lexer/parser/preprocessor (a declarative,
ISO-derived *spec* artifact) and the clean typed runtime substrates were carried over — owned by the greenfield
`src/WiseOwl.Cobol.Frontend` / `src/WiseOwl.Cobol.Runtime` projects. Nothing from the legacy byte
engine — `ProgramState`, `StorageHelpers`, `StorageLayoutComputer`, `PicRuntime`'s byte-window APIs, the byte
`IrLocation`/emit spine — is used. The conformance corpora (`tests/nist/`, `conformance-suite/`) and
`specs/ISO_COBOL_2023.md` are the target + oracle.

## 3. Data model (COBOL → .NET types)

| COBOL | .NET |
|---|---|
| `PIC X(n)` / `A` / `PIC N` (national) | `string` (UTF-16) |
| `PIC 9(n)` / `S9(n)` unsigned/signed **integer** | `long` (PIC-truncated via `CobolNum`) |
| signed/scaled `S9(n)V9(m)`, packed `COMP-3` | native `long` (≤18 digits) / `Int128` (19–38) holding the **unscaled** value; scale is compile-time metadata (NO `decimal`) |
| `COMP-1` / `COMP-2` | `float` / `double` |
| `PIC 1` / `USAGE BIT` | `bool` |
| `01`/group | nested `record struct` |
| fixed `OCCURS n` | `T[]` |
| `OCCURS DEPENDING ON` | `T[]` + a length field |
| `USAGE POINTER` / `BASED` / `ADDRESS OF` | `ManagedPointer` (managed ref; no native heap) |
| `USAGE OBJECT REFERENCE` / OO class | a .NET class reference / class |

Numeric correctness backbone: PIC metadata (digits / scale / sign / usage) is threaded into every `CobolNum`
operation, which applies COBOL truncation, the eight `ROUNDED` modes, and `ON SIZE ERROR` on native
native `long`/`Int128` unscaled values. (`CobolNum`/`CobolString` are oracle-verified against the legacy codec.)

**Unbounded cases** (designed to need no persistent byte State): `REDEFINES`/`RENAMES`
storage overlay, whole-group-as-alphanumeric (materialize struct → fresh scratch at the byte-API boundary), and
file-record serialization (typed record ↔ bytes only on the external medium).

## 4. Control flow (COBOL → C#)

The make-or-break design. COBOL control flow (`PERFORM`/`PERFORM THRU`/`VARYING`/`TIMES`/`UNTIL`, `GO TO`,
`ALTER`, paragraph/section fall-through, `GOBACK`/`STOP RUN`, DECLARATIVES) is **ported from the legacy
compiler's proven PC/dispatch design** (return-address `PERFORM…THRU`, symbol-based control
transfer, exit-bounded `Dispatch(entry,last)`, DECLARATIVES handling) — a design that is *orthogonal* to the byte
data model. Paragraphs/sections become labeled regions driven by a program-counter loop (C# `goto`/labels handle
arbitrary transfers); `PERFORM` ranges use the exit-bounded dispatch. **Correctness over idiomatic for v1**:
arbitrary COBOL control flow is not always structured C#; "pretty" is a later optimization for well-behaved
subsets. (Task G4.)

## 5. Project layout

- `src/WiseOwl.Cobol.Frontend/` — preprocessor + ANTLR lexer/parser + parse tree + diagnostics (entry type
  `WiseOwl.Cobol.Frontend.Pipeline.FrontendDriver`; internal namespaces are `WiseOwl.Cobol.Frontend.*`).
- `src/WiseOwl.Cobol.Editions/` — the editions' word lists, construct registry and edition diagnostics.
- `src/WiseOwl.Cobol.Model/` — what the binder hands to a back end: the model of the data and environment divisions
  (`Binding/Model/`), the bound tree (`Binding/Bound/`) and the back-end contract (`Backend/`: `CodeGenBackend`, `BackendId`,
  `AssemblyPackager`); the lowering and the back ends reference it and not the compiler.
- `src/WiseOwl.Cobol.Compiler/` — the driver (`CompilerDriver`), binding (`Binding/`), validation and the edition gate
  (`Validation/`) and the listing's builder (`Listing/`); it references no back end.
- `src/WiseOwl.Cobol.Lowering/` — `Lowerer`, the emitters, the emit tree (`Tree/`: the node kinds, `EmitBuilder`,
  `EmitTreeChecker`, `EmitFamilies`, `Admission`), `TreePrinterBackend` and `AutoBackend`.
- `src/WiseOwl.Cobol.Backend.CSharp/` — `CSharpPrinter`, `CSharpDirectiveWriter`, `RoslynBackend`.
- `src/WiseOwl.Cobol.Backend.Cil/` — `IlEmitter` (`Emission/`), the IL model and the writer seam (`Model/`), the runtime
  member catalogue (`Catalog/`), `CilBackend`; `src/WiseOwl.Cobol.Backend.Cil.Cecil/` and `src/WiseOwl.Cobol.Backend.Cil.Srm/`
  — the two writers.
- `src/WiseOwl.Cobol.Listing/` — the listing document and its text, HTML and JSON writers.
- `src/WiseOwl.Cobol.Runtime/` — the runtime the generated program calls (`CobolNum`, string ops, file connectors).
- `src/WiseOwl.Cobol.Cli/` — the CLI shell (exe `cobol`; `--std`, default COBOL-2023; `--backend`); it selects and
  composes the back end (`BackendSelection`, `Backends`).
- The legacy engine is deleted from `main` (P15 Cut 2; the tag is named in `docs/rearchitecture/LEGACY-ARCHIVE.md`). It was
  reference ONLY, never authority (the ISO spec is), and never a substrate to fall back to.

## 6. Roadmap (tasks)

- **G1 ✅** Bootstrap + HELLO end-to-end (preprocess→parse→emit C#→Roslyn→run). `DISPLAY` of literals, `STOP RUN`.
- **G0 ✅** Project reorg (SSOT §17): split into `src/WiseOwl.Cobol.{Frontend,Compiler,Runtime,Cli}` (exe `cobol`);
  no-god-class emitter decomposition.
- **G2 ✅** Data division → typed C# (elementary fields, groups→record struct, tables→arrays; VALUE init).
- **G3 ✅ (core)** Core verbs (`MOVE`, arithmetic, `IF`/`EVALUATE`, `DISPLAY`/`ACCEPT`, `PERFORM` inline) on typed values.
- **G4 ✅** Control-flow engine (port the PC/dispatch design) — `PERFORM THRU`, `GO TO`, `ALTER`, fall-through.
- **G5 ✅** The NIST corpus drive is COMPLETE: every golden-bearing program locked
  byte-exact (318 across NC/ST/RL/IX/IC/SQ/IF/SM/RW/OBSQ — incl. the full §15 intrinsic catalog, COPY/SM,
  LINAGE, Report Writer, EXTERNAL/GLOBAL FDs, cross-assembly CALL); final census 357/403 GREEN, zero diffs.
- **G6 ✅** Deferred data cases: the full `REDEFINES`/`RENAMES` tier model — Tier C resolved as the zoned
  digit-image codec (§2023:13.18.60.4 GR4); whole-group `AsImage`/`FromImage` incl. fixed-point BINARY/PACKED leaves;
  variable-length records (§2023:13.18.43) end-to-end.
- **G7 (next)** Post-85 features (OO→.NET classes, UDF, pointers, national/boolean,
  JSON/XML, post-85 intrinsics) gated per `--std` — each with BOTH the per-edition spec behavior AND the
  correct rejection diagnostic in every edition that lacks it
  (`docs/VERSION_CHANGE_REFERENCE.md`, `docs/VERSION_TEST_MATRIX_DESIGN.md`).
- **G8** Cut over: delete the legacy `src/Legacy.*` oracle, final
  architecture/doc pass. (Projects already live as `WiseOwl.Cobol.*`; internal namespaces are already `WiseOwl.Cobol.*`;
  the exe is already `cobol`.)

## 7. Conventions

- Latest .NET 11 / C# 15 — or later (a later .NET upgrade is pre-authorized when its features advance the goals) —
  idioms where they aid clarity (records, primary constructors, collection expressions,
  pattern matching, `using` scopes). Full XML doc comments on public surface + inline rationale on non-obvious code.
- The generated C# is written to `<name>.g.cs` next to the assembly — always inspectable.
- Conformance is the oracle: every feature is driven by (and proven against) `tests/nist/valid/*.txt` or a
  the conformance suite's `.out` (`conformance-suite/`).
