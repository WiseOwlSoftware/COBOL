# Wise Owl COBOL — Architecture (greenfield COBOL → .NET compiler)

> **Status: LIVE — brief overview (companion to the SSOT `docs/DESIGN.md`).** Where this page conflicts with
> `DESIGN.md`, `DESIGN.md` wins. The compiler is typed-native: there is no byte-substrate engine
> (`docs/rearchitecture/LEGACY-ARCHIVE.md` says where the deleted one is archived).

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
idiomatic C# source — the default) or one of two **CIL** back ends, selected by `--backend srm|cecil`, which compile
every program too (typed-native IL written with System.Reflection.Metadata or Mono.Cecil — no C#-compile step /
no Roslyn dependency, for AOT/direct-IL). See
`DESIGN.md` §1.1/§18.

**Four compilers in one executable (the mission).** `cobol` targets ISO COBOL **1985 / 2002 / 2014 / 2023**, selected
by `--std` (default COBOL-2023; `--nist` without an explicit `--std` targets 85). Every edition-varying construct
carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the
correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they
never SCOPE. Framework: `docs/VERSION_CHANGE_REFERENCE.md` (the edition-change checklist) + `docs/VERSION_TEST_MATRIX_DESIGN.md` (the (construct × edition)
matrix). All of it at commercial, decades-sustainable quality — no backward-compatibility constraints;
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
  → one back end, chosen by --backend, else WISEOWL_COBOL_BACKEND, else the default, csharp (which auto also names):
      csharp   PrintCSharp    CSharpPrinter → C# text (WiseOwl.Cobol.Backend.CSharp)
               RoslynCompile  RoslynBackend → Roslyn CSharpCompilation
               RoslynEmit     → assembly + PDB
      cecil    PrintIl        IlEmitter (WiseOwl.Cobol.Backend.Cil.Emission) → IlModule, the IL model
      srm                     (WiseOwl.Cobol.Backend.Cil.Model); the structured-control → branch lowering
                              is private to it (IlBodyEmitter and IlExprEmitter, finished by IlBodyBuilder)
               WriteIl        the Mono.Cecil writer (Backend.Cil.Cecil) or the System.Reflection.Metadata
                              writer (Backend.Cil.Srm) → PE + portable PDB
  → Write        the .g.cs (csharp) and the runtime packaged beside the assembly (AssemblyPackager)
  → Listing      the source listing, when asked for (WiseOwl.Cobol.Compiler.Listing, WiseOwl.Cobol.Listing)
Runtime: WiseOwl.Cobol.Runtime — CobolNum (numeric), CobolString (character), ManagedPointer, format/file helpers
         (NO byte substrate)
```

The driver (`WiseOwl.Cobol.Compiler.CompilerDriver`) runs Preprocess through Validate and hands the bound compilation
to the back end the host composed (`WiseOwl.Cobol.Cli.Backends.Create`); it references no back end. Every back end
prints the same emit tree, so every code-generation decision is the lowering's, made once, and the C# and IL back ends
cannot disagree about one. The emit tree keeps structured control (`PIPELINE_DESIGN.md` D1: no shared branch-level
IR); only the IL emitter lowers it to branches.

The conformance corpora (`tests/nist/`, `conformance-suite/`) and `specs/ISO_COBOL_2023.md` are the target + oracle.

## 3. Data model (COBOL → .NET types)

| COBOL | .NET |
|---|---|
| `PIC X(n)` / `A` / `PIC N` (national) | `string` (UTF-16) |
| `PIC 9(n)` / `S9(n)` unsigned/signed **integer** | `long` (PIC-truncated via `CobolNum`) |
| signed/scaled `S9(n)V9(m)`, packed `COMP-3` | native `long` (≤18 digits) / `Int128` (19–38) holding the **unscaled** value; scale is compile-time metadata (NO `decimal`) |
| `COMP-1` / `COMP-2` | `float` / `double` |
| `PIC 1(n)` / `USAGE BIT` | `string` of `0` and `1` |
| `01`/group | nested `record struct` |
| fixed `OCCURS n` | `T[]` |
| `OCCURS DEPENDING ON` | `T[]` of the maximum size; the DEPENDING ON item holds the number in use |
| `USAGE POINTER` / `BASED` / `ADDRESS OF` | `ManagedPointer` (managed ref; no native heap) |
| `USAGE OBJECT REFERENCE` / OO class | a .NET class reference / class |

Numeric correctness backbone: PIC metadata (digits / scale / sign / usage) is threaded into every `CobolNum`
operation, which applies COBOL truncation, the eight `ROUNDED` modes, and `ON SIZE ERROR` on
native `long`/`Int128` unscaled values.

**Unbounded cases** (designed to need no persistent byte State): `REDEFINES`/`RENAMES`
storage overlay, whole-group-as-alphanumeric (materialize struct → fresh scratch at the byte-API boundary), and
file-record serialization (typed record ↔ bytes only on the external medium).

## 4. Control flow (COBOL → C#)

COBOL control flow (`PERFORM`/`PERFORM THRU`/`VARYING`/`TIMES`/`UNTIL`, `GO TO`, `ALTER`, paragraph/section
fall-through, `GOBACK`/`STOP RUN`, DECLARATIVES) runs on a program-counter dispatcher: each paragraph is a `case` of one
`switch` in the unit's `__Dispatch(entry, last)`, a transfer sets the program counter, and `PERFORM a THRU b` is a call
of the dispatcher bounded by the range's exit. **Correctness over idiomatic**: arbitrary COBOL control flow is not
always structured C#. The design is `docs/CONTROL_FLOW_DESIGN.md`.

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
  `EmitTreeChecker`, `EmitFamilies`, `Admission`) and `TreePrinterBackend`.
- `src/WiseOwl.Cobol.Backend.CSharp/` — `CSharpPrinter`, `CSharpDirectiveWriter`, `RoslynBackend`.
- `src/WiseOwl.Cobol.Backend.Cil/` — `IlEmitter` (`Emission/`), the IL model and the writer seam (`Model/`), the runtime
  member catalogue (`Catalog/`), `CilBackend`; `src/WiseOwl.Cobol.Backend.Cil.Cecil/` and `src/WiseOwl.Cobol.Backend.Cil.Srm/`
  — the two writers.
- `src/WiseOwl.Cobol.Listing/` — the listing document and its text, HTML and JSON writers.
- `src/WiseOwl.Cobol.Runtime/` — the runtime the generated program calls (`CobolNum`, string ops, file connectors).
- `src/WiseOwl.Cobol.Cli/` — the CLI shell (exe `cobol`; `--std`, default COBOL-2023; `--backend`); it selects and
  composes the back end (`BackendSelection`, `Backends`).

## 6. Conventions

- Latest .NET 11 / C# 15 — or later (a later .NET upgrade is pre-authorized when its features advance the goals) —
  idioms where they aid clarity (records, primary constructors, collection expressions,
  pattern matching, `using` scopes). Full XML doc comments on public surface + inline rationale on non-obvious code.
- The generated C# is written to `<name>.g.cs` next to the assembly — always inspectable.
- Conformance is the oracle: every feature is driven by (and proven against) `tests/nist/valid/*.txt` or
  the conformance suite's `.out` (`conformance-suite/`).
