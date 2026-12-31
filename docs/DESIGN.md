# Wise Owl COBOL — Consolidated Design (SSOT)

> **Status: LIVE / authoritative.** This is the single, internally-consistent source of truth that the Wise Owl COBOL
> implementation follows. It synthesizes the 11 subsystem designs (pipeline, data-model, numeric, control-flow,
> redefines/renames, string-ops, files, interprogram, OO, conditions/exceptions, intrinsics/registers) into one
> coherent design, reconciling every cross-subsystem conflict. Where two subsystem designs disagreed, the loser is
> named explicitly (see §14, Cross-Cutting Consistency). It refines `docs/ARCHITECTURE.md` (the thin
> overview) and supersedes any contradicting statement in it (notably the §3 `decimal` rows — see §3.1 below).
>
> **Project:** Wise Owl COBOL — a greenfield compiler translating COBOL → idiomatic, typed-native **C# source**, compiled
> by **Roslyn**. New compiler in `src/WiseOwl.Cobol.Compiler` + the model, the bound tree and the back-end contract in `src/WiseOwl.Cobol.Model` + the lowering of the bound tree to emit text in `src/WiseOwl.Cobol.Lowering` + the C# back end in `src/WiseOwl.Cobol.Backend.CSharp` + `src/WiseOwl.Cobol.Cli` (exe `cobol`) + `src/WiseOwl.Cobol.Runtime`;
> the front end (ANTLR lexer/parser/preprocessor) is `src/WiseOwl.Cobol.Frontend` (§17;
> namespaces `WiseOwl.Cobol.Frontend.*`).

---

## 0. Reading guide

- **§1** Architecture overview + the locked invariants.
- **§2–§13** One section per subsystem: key decisions (with rationale + rejected alternative), the C# mapping, the
  hard problems/edge cases. Condensed — but every real decision survives.
- **§14** The CROSS-CUTTING CONSISTENCY pass: the unified lvalue model, control-flow/declaratives/EXIT interaction,
  REDEFINES × numeric × files, the runtime class roster, and every named conflict resolution.
- **§15** The owner-level questions by number, each with the answer in force.
- **§16** The stage labels (G0–G8) other documents use.
- **§17** Project organization and structural discipline.
- **§18** Settled decisions.

---

## 0.5 Subsystem deep-dive docs

Each subsystem section in THIS document is a **condensed** view kept consistent across subsystems. The full,
decision-complete **deep dive** for each lives in its own doc (decisions + rationale + rejected alternatives + the
C# mapping with worked examples + hard problems + edge cases + ISO citations):

| § | Subsystem | Deep-dive doc |
|---|---|---|
| §2  | Pipeline & emitter architecture | `docs/PIPELINE_DESIGN.md` |
| §1.1/§2 | The EMIT TREE: the one back-end-neutral tree the lowering produces, which the C# printer prints as source and the IL emitter translates to an IL module (node set, family attribution, `EmitBuilder`, the checker, the canonical dump, the migration hatch, admission; kb/Work PB6838, PB6848) | `docs/rearchitecture/DESIGN-emit-tree.md` |
| §3  | Data model (records/tables/refs) | `docs/DATA_MODEL_DESIGN.md` |
| §4  | REDEFINES / RENAMES | `docs/REDEFINES_DESIGN.md` |
| §5  | Control flow (PC dispatcher) | `docs/CONTROL_FLOW_DESIGN.md` |
| §6  | Numeric model (scaled-integer) | `docs/NUMERIC_DESIGN.md` |
| §7  | String operations | `docs/STRING_OPS_DESIGN.md` |
| §8  | Files | `docs/FILES_DESIGN.md` |
| §9  | Interprogram (CALL/cross-program) | `docs/INTERPROGRAM_DESIGN.md` |
| §10 | OO → .NET classes | `docs/OO_DESIGN.md` |
| §11 | Conditions & exceptions | `docs/CONDITIONS_EXCEPTIONS_DESIGN.md` |
| §12 | Intrinsics, registers & misc | `docs/INTRINSICS_DESIGN.md` |
| §14 | Report Writer (RWCS) | `docs/REPORT_WRITER_DESIGN.md` |
| §12/§7 | The LOCALE facility (Annex A.4.9 — locale state, collation, classification, monetary editing, the locale intrinsics, STANDARD-COMPARE) | `docs/rearchitecture/DESIGN-locale-facility.md` (implemented whole, the A.4.9 claim included; owner decisions Q1–Q4 in its header) |
| §7/§12 | The collation ENGINE (the derived CLDR/UCA table, keys, streaming compare, tailoring — the substrate the locale facility's `CobolCollation` carrier and STANDARD-COMPARE run on), the CLDR LOCALE LOADER (every CLDR locale's rules → its table + settings), the KEY CACHE, and the runtime's text-processing overview | `src/WiseOwl.Cobol.Runtime/README.md` (the overview: the six subsystems and their pipelines); `src/WiseOwl.Cobol.Runtime/Collation/README.md` (generator `scripts/collation/`, data provenance `data/unicode/SOURCES.md`); `Collation/Cldr/README.md`; `Collation/Cache/README.md`; `Unicode/README.md` (normalization); `Unicode/Segmentation/README.md` (grapheme clusters) |
| §9/§10 | The §2023:8.13 EXTERNAL REPOSITORY — the compiled assembly's metadata + the `WiseOwl.Cobol.Runtime.Repository` attribute family as the repository; the ONE `RepositoryResolver` (group provider, then metadata provider, documented search order) every REPOSITORY specifier kind resolves through; name-scoped facts recorded as externalized identities; `--repository-update` / `--repository-check` / `--repository DIR` / `--reference`; cross-assembly classes, interfaces, parameterized definitions and expansions; the locator shared with the run-time probe and the deployment contract; the activation boundary (a COBOL CALL goes through `ICobolProgram.Call`), the generated typed .NET host entry of every program and function, per-assembly namespaces, and the .NET-platform evaluation the owner requested | `docs/rearchitecture/DESIGN-external-repository.md` (owner decision kb/Work PB1099 Q3; built, OO across assemblies included) |
| §8/§9 | The communication facility of COBOL-85 and 2002 (ISO/IEC 1989:2002 Annex A): the COMMUNICATION SECTION, its statements and Wise Owl COBOL's message control system, a paged store with a socket bell | `docs/rearchitecture/DESIGN-communication-facility.md` |
| §8/§9 | The asynchronous messaging facility of COBOL 2023 (§2023:14.9.38 SEND, §2023:14.9.31 RECEIVE, USAGE MESSAGE-TAG): the language, the message-tag type, binding, code generation and its peer transport over AF_UNIX sockets | `docs/rearchitecture/DESIGN-message-control.md` |
| §8/§9 | The VALIDATE facility of COBOL 2002 and later (§2002:14.8.46 and the validation clauses): bind-time expansion into a per-element plan, the five stages, the internal indicator, VALIDATE-STATUS | `docs/rearchitecture/DESIGN-validate-facility.md` |
| §2 | The SOURCE LISTING (required at `--std 85`, §1985:IV.7.1; implementor-defined later): ONE listing model in the `WiseOwl.Cobol.Listing` assembly, built from two inputs, the source with its provenance and the one symbol table (`SymbolTable`: every name, its attributes and its occurrences), with diagnostics and the PDB's object-code map placed by source position; backend-neutral (no generated-source reference); paginated text, hyperlinked HTML and versioned JSON with a generated schema; the one compilation timestamp shared with DATE-COMPILED and WHEN-COMPILED (kb/Work PB5925). Built: the text listing and `--listing`, the 1985 minimum; the JSON listing, `--listing-format` and the generated `listing-v1.schema.json`; diagnostics placed on their lines and summarised, as records with their citations as data, with the summary's table of flagged constructs by edition (each edition flag a fact on its diagnostic, `EditionFlag`); the directive hooks (`>>LISTING` with PUSH / POP, `>>PAGE`, COPY SUPPRESS, `>>DISPLAY` into the listing and the lines REPLACE changed) witnessed at 2002, 2014 and 2023 by their own texts; the options section, the program map, the statistics and verb counts, and `--listing-sections`; the symbol table (`WiseOwl.Cobol.Symbols`), the data map and file map, the program attributes and the margin; a classifying label on every name slot of the grammar (`ref`, `qual`, `def`, `nn`, `name`), computed from the parser's ATN; one sequence point per COBOL statement and a portable PDB beside the assembly (a .NET debugger steps through COBOL source), the object-code map and the object code read back from the assembly and its PDB, each method's exception-handling clauses printed among the instructions as ILDASM prints them (`.try`, `catch <Type>`, `filter`, `finally`, `fault`, nested and indented); every class of name owned by `SymbolTable` in the binder layer and identified through it from its written words (`Identify`, `IdentifyDataName`, `IdentifyConditionName`), each entry made where its name is declared (`EntryStore`, a `SymbolId` handed back with every identification); every reference the program writes recorded as an occurrence of its entry, classified read, written or modified through `BoundStores.StorePositionsAmong`, the cross-reference section (`xref`) with the PERFORM and CALL graphs, each source line's names and a statement line's margin; the hyperlinked HTML page (`--listing-format html`, `BASE.lst.html`: one self-contained file, every line present with the lines the text listing omits folded and greyed, each inclusion a folding block, each diagnostic under its line with its column marked and linked from the summary, each statement's object code under its line, the records and names linked to each other, the source coloured from the compiler's own reading at the edition in force) and the section visitor `IListingSectionVisitor<T>` both renderers walk; every format streamed to its file. What the design leaves is DESIGN-listing.md section 11, "What is not built") | `docs/rearchitecture/DESIGN-listing.md` |
| §17 | Project organization & rename | `docs/PROJECT_ORG_DESIGN.md` |

This SSOT stays authoritative for the **locked invariants (§1)**, the **cross-cutting consistency (§14)**, the
**settled decisions (§18)**; the deep-dives are authoritative for their subsystem's
internal detail. Where a deep-dive conflicts with §1/§14/§18, the SSOT wins.

---

## 1. Architecture overview + locked invariants

### 1.1 Pipeline (6 phases; edition gating is its OWN pass; a backend-neutral emit tree feeds a back end the host composes)

```
source.cob
  → Frontend  (REUSED ANTLR, SUPERSET grammar: Preprocess[reference-format, >>directives, COPY, NIST placeholders]
               → Lex → Parse; construct introduction is gated post-bind, so the constructs parse at every --std
               except where a parse-time edition read decides (§2023:8.9 word-status reads; defined by rule in
               DESIGN-architecture-review §8.4))
       → parse tree
  → Bind      (edition-AGNOSTIC (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1): resolve symbols + build a typed/categorized BOUND TREE that PRESERVES COBOL structure;
               ZERO edition Check calls)
       → BoundProgram
  → VersionConformancePass  (the ONE edition gate: a parse-tree arm recognizes the syntactic constructs, a bound-tree arm
               the semantic ones, each Checked vs --std; reject strict / accept-inert permissive)  → HALT if errors — no codegen on a bad tree
  → Lower     (WiseOwl.Cobol.Lowering: `Lowerer.Lower`, the decomposed emitters, bound tree → `EmitModule`, the ONE
               back-end-neutral emit tree; structured control kept, no branch-level IR; run once per compile by
               `TreePrinterBackend`)
       → EmitModule
  → Backend   (CodeGenBackend, handed to CompilerDriver.Compile by the host; reached ONLY on a clean tree; chosen by
               --backend, else WISEOWL_COBOL_BACKEND, else the default, csharp, which auto also names):
       ├─ csharp (WiseOwl.Cobol.Backend.CSharp): `CSharpPrinter` (idiomatic C#, .g.cs) → CSharpCompilation → assembly + PDB
       ├─ srm    (Backend.Cil.Srm)   ┐ ONE IL emitter for both writers (Backend.Cil: `IlEmitter` → the `IlModule` IL model,
       ├─ cecil  (Backend.Cil.Cecil) ┘ structured control lowered to branches privately) → the System.Reflection.Metadata
       │                               or Mono.Cecil writer → assembly + portable PDB
```

**Edition conformance is a single dedicated pass** (`docs/rearchitecture/DESIGN-version-conformance-pipeline.md`).
Edition gating is ONE mechanism: the pass itself recovers construct *identity*, from the parse tree or from a resolved bound fact
(the grammar carries no annotation; version *numbers* live only in `constructs/`), the binder is edition-agnostic (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1), and the
`VersionConformancePass` is the sole gate — rejecting strict / accepting-inert permissive, and
HALTING before emit so codegen never runs on an errored tree. Construct introduction is gated there, post-bind, but parser-grammar
predicates still read the compile edition, under several names. **The sanctioned read is §2023:8.9 WORD STATUS** — whether a
word that is a user-defined word in an earlier edition is reserved here, which no post-bind gate can decide because the
parse itself depends on it: `reservedHere`, `bareVerbStatementHere`, `screenPositionAhead`, `entryNameHere`, `procedureHeaderHere`, `setLocaleAhead`
(LOCALE and USER-DEFAULT are 1985 user words), the `gatedDeclaration` action, the `NoteGatedOffender` listener call and the error strategy's
`ReservedUserWordViolation` report, the `keywordContinuesHere` loop-body predicates of the grammar, and
the predicates `performLocationPhraseHere` (bare LOCATION in PERFORM) and `retryPhraseHere` (OPEN's RETRY phrase). The lexer and the retype stage read it
too, as word status: the Annex C spelling a word has at the edition (`ApplyEditionSpelling`) and whether the edition
reserves a subscript trigger (`PreviousTokenCouldBeDataName`, primed by `TokenRetypes.ReservedNonDataNames`). **A
CONSTRUCT GATE at parse time is a D7 defect**, and none remains: a
construct that has no other reading below its introduction is spelled at every edition and this pass names the edition
(COBOL0900).
DESIGN-architecture-review §8.4 defines the reads by a rule (a
parser-superclass, lexer or retype-stage member whose body reaches edition state — the parser's `Edition`, an
`EditionInfo`, or a lexer field primed from one — and every predicate, action, listener or other front-end member that
calls one). There is no post-hoc reverse-signature recognizer,
and no edition checks scattered through the binder.

**Backend-neutral bound tree, one emit tree, three back ends, each its own assembly (owner-confirmed; assemblies owner decision,
kb/Work PB6832; the emit tree owner decision, kb/Work PB6838).** The bound semantic tree is the single model the LOWERING consumes
(`WiseOwl.Cobol.Lowering`); the lowering produces ONE back-end-neutral **emit tree** (`docs/rearchitecture/DESIGN-emit-tree.md`), and every back
end consumes it and reads no bound statement: the C# printer prints it as the source Roslyn compiles, and the IL emitter (`IlEmitter`,
`Backend.Cil/Emission/`) translates it to the `IlModule` the Cecil or SRM writer writes as an assembly. Codegen is behind the
**`CodeGenBackend`** abstract class (`src/WiseOwl.Cobol.Model/Backend/CodeGenBackend.cs`). The compiler references no back
end and no Roslyn, Cecil or writer package. The host composes the one a compilation uses and passes it in:
`CompilerDriver.Compile(Options, CodeGenBackend)`, with `WiseOwl.Cobol.Cli.Backends.Create(BackendId)` the host's one factory
(a direct `switch`, no reflection). `BackendId` is `CSharp`, `CilSrm`, `CilCecil`, and the command line selects one with
`--backend auto|csharp|srm|cecil`, else the variable `WISEOWL_COBOL_BACKEND`, else the default (`BackendSelection`; kb/Work PB6855). The
default is `csharp`, which `auto` also names, and loads no CIL assembly; `srm` and `cecil` are supported choices that compile every
program (`DESIGN-backend-abstraction.md` §3.6). Each back end
is a DLL of its own, separate from the compiler and from the others:
- **RoslynBackend (built, primary; `WiseOwl.Cobol.Backend.CSharp`, over the emitters of `WiseOwl.Cobol.Lowering`, kb/Work PB6839):** lowers the bound tree once (`Lowerer.Lower`), prints the emit tree as idiomatic, readable **C# source** (`CSharpPrinter`), the bound tree's COBOL structure mapped ~1:1
  (`IF`→`if/else`, `EVALUATE`→if-chain, inline `PERFORM`→loops, the PC-dispatcher→`while(true)switch`), then compiles
  it with Roslyn. This is the "best native .NET implementation" output.
- **The CIL back ends (built; each compiles every program the C# back end compiles):** emit **typed-native CIL** directly — for callers who want no C#-compile step / no
  Roslyn dependency / direct IL (AOT, faster compile). Two writers share one IL emitter: `WiseOwl.Cobol.Backend.Cil` translates
  the emit tree to a writer-neutral IL vocabulary, lowering the structured constructs to branches once, and `WiseOwl.Cobol.Backend.Cil.Srm`
  (System.Reflection.Metadata) and `WiseOwl.Cobol.Backend.Cil.Cecil` (Mono.Cecil) are the two writers, each a `CodeGenBackend`.
  The IL emitter hands a writer one `IlModule` (a data model, not a call protocol). Design: `docs/rearchitecture/DESIGN-backend-abstraction.md` §3.

**There is NO branch-level IR shared with the C# back end, and there IS one shared emit tree (kb/Work PB6838).** The
emit tree is not CIL-shaped. It states .NET semantics (typed values, storage locations, exact member identity, explicit conversions, evaluation order,
structured control, exception regions, closure environments), so the C# printer keeps structure and readable output, and the IL emitter
lowers the structured control to branches privately
(`docs/rearchitecture/DESIGN-emit-tree.md` §1-§3). Every code-generation decision lives once, in the
lowering, so the back ends cannot disagree about one. Every emitter returns nodes; the node set has no text node.
*(Rejected: a direct
parse-tree walk — resolving only unqualified refs, conditions falling back to `"false"`, scale/category re-derived per call-site; a shared branch
IR — it would re-impose the CIL-shaped lowering on the C# path and destroy its readable output; and a second emitter per back end — two copies of
every decision, which is the divergence the emit tree removes.)* What that costs: because both back ends consume one tree, the C#-against-IL
differential checks the C# printer and the IL emitter, not the semantics (a wrong decision in the lowering reaches both identically); the suites, the NIST
goldens, the spec adjudications and the GnuCOBOL differential fuzzer check the semantics (kb/Work PB6838, "What is lost").

### 1.2 The four OWNER-LOCKED invariants (design *within* these; never relitigate)

1. **No byte-array storage substrate.** A COBOL record IS a .NET `record struct`; an elementary item IS a native
   .NET field. No `ProgramState`, no `byte[]`-at-offset, no `(byte[],offset,length)`. A byte image exists only
   *transiently* at an unavoidable boundary (file I/O / `CODE-SET`, a runtime API that needs bytes, a genuine
   REDEFINES byte-pun), built into a fresh scratch buffer, never persisted as program data.
2. **Numerics are native.** Fixed-point → a native integer holding the **unscaled** value (all digits; the decimal
   point is compile-time scale metadata). ≤18 digits → `long`; 19–38 digits → `Int128`; `COMP-1`/`COMP-2` →
   `float`/`double`; `COMP-5` → native int by width (binary-wrap), and since the item owns its FULL container
   range the carrier is unsigned where a signed one cannot hold it: unsigned 8-byte container → `ulong`,
   unsigned 16-byte → `UInt128` (kb/Work R10; CONFORMANCE.md item 208). **No `decimal`, no `BigInteger`** — with ONE owner-decided
   exception ("Exact, lift the ban"): the exact native intermediate that leaves the 256-bit form
   (`CobolWide`, 77 digits) is an arbitrary-precision integer at a scale, `CobolBig`, reached only through `CobolExact` and only where
   the first two forms fail (GnuCOBOL's `cob_decimal` is exact at every size, CLAUDE.md rule 1). It lives in the ONE file
   `src/WiseOwl.Cobol.Runtime/Values/Numeric/CobolBig.cs`, the only runtime file that uses `BigInteger`; its published bound is the SDIDI's range on the VALUE, `|value| < 10^6145` (EC-SIZE-OVERFLOW, ISO §2023:14.7.5 5)); a value of more than 2^17 bits is
   held to its first 6 200 digits by round-to-odd, never refused for its length.
3. **Control flow is a single program-counter dispatcher.** Paragraphs/sections are LABELS (PC cases) in one flow,
   NOT separate methods. `GO TO` sets the PC; fall-through is PC++; a `PERFORM` range is a recursive bounded
   dispatch.
4. **Output is idiomatic, readable C# where the construct allows.** Correctness wins over prettiness for irregular
   control flow (the dispatcher backbone is deliberately a state machine; "idiomatic" applies to the *case
   contents* — `IF`→`if/else`, `EVALUATE`→if/else-if chain, inline `PERFORM`→real loops, typed field ops).

### 1.3 Two universal abstractions (the spine of internal consistency — see §14.1, §14.2)

- **`Place`** — the ONE typed-lvalue model: a backend-neutral structural resolution (item + access path + typed subscript
  and ref-mod positions). The structure, not C# text, is the bound-tree contract; the lowering's `PlaceTree` builds the
  emit-tree nodes of its read (`Read(place)`) and its write (`Write(place, value)`). Built once by
  `ReferenceResolver`. Consumed identically by MOVE, arithmetic, INSPECT/STRING/
  UNSTRING, file READ INTO / WRITE FROM, and CALL-by-reference. There is no second lvalue type.
- **The PC dispatcher** — one `__Dispatch(int __startPc, int __exitPc, …)` method per program unit. A transfer is
  integer-pc; the exceptions are the signals of `Control/Signals/`, for a transfer that must leave frames an integer
  cannot: STOP RUN, a GOBACK or EXIT PROGRAM below a frame that does not return it directly, RESUME, the end of a SORT/MERGE
  procedure, and the exit of an exception-checking PERFORM's handler.

### 1.4 Loud-failure invariant

(1) An unbound/unsupported construct emits a **tracked deferral diagnostic** + a runtime guard
(`throw new NotImplementedCobolFeatureException(...)`), never a silent `// TODO` no-op. ⛔ The deferral is for LEGAL
source only. A statement the SOURCE got wrong — a shape no general format prints, an operand its syntax rules
exclude — binds to `BoundRejected`, whose factories record the error before they return (`BoundRejected.Report`)
or put the refusal on the ledger for a callee that reported it (`BoundRejected.Reported`), or, for a statement whose
meaning rests on a file control entry clause refused and reported where that clause is written, stand for it without a
second verdict (`BoundRejected.OnRefusedClause`: a refused operand is never judged again by its users;
the compile-wide backstop fails a compile that recorded no error), so a refusal can be
neither silent nor compiled (`StatementEmitter` throws if one arrives). ⛔ **THE REFUSAL LEDGER.**
Every node that stands for something the binder could not give a meaning to is obtainable only through a factory
that records itself on `EditionContext`: `BoundRejected`, and the value-channel `BoundExprError` /
`BoundOperandError` / `BoundBoolError` / `BoundConditionError`, each wrapping the one failure payload `BoundFailure` and made
only by its generic factories: `Refused<T>` (the source is wrong; the site reported the rule —
`Report<T>(edition, rule, message, feature)` does both), `Unbuilt<T>` (a legal shape Wise Owl COBOL has not built) or `Carry<T>`
(the same failure moved to another value channel, or a deferred reference already on the unbuilt ledger). The ONE funnel every statement passes, `StatementBinder.BindStatement`, reads the ledger:
a statement that bound a refusal and drew no error fails the compile with the internal COBOL2362 (a refused
condition keeps COBOL2319), and a statement that drew no error announces its `BoundUnsupported` or its first
unbuilt operand as the COBOL1756 warning, and a statement whose operand is unbuilt then BECOMES the `BoundUnsupported`
deferral of that operand, so no verb emitter meets an unbuilt operand's error node (a reached INSPECT
over one crashed lowering). ⛔ **THE RESOLVER'S ANSWER IS CLOSED.**
`ReferenceResolver.Resolve` / `ResolveForItem` (and `OperandBinder.ResolveSending`) return a `RefResolution` —
exactly one of `Place`, `Reported` (the resolver reported the rule: an undefined name, a subscript screen, something in
a subscript position that is not a subscript — COBOL2363; a reference to a declaration refused at its entry reports
nothing more and answers through the refusal ledger, `EditionContext.NoteCauseReportedAtEntry`) or
`Deferred` (a legal shape not built, named by one `DeferredShape` census member). The resolver puts every deferral on
the unbuilt ledger before any caller sees it, so a caller that drops the answer cannot make it silent, and a caller
builds its node FROM the answer (`Refusal` / `OperandError` / `ExprError` / `BoolError`; `PlaceOrReported` where the
caller cannot carry a deferral, which reports it as recognized-not-implemented, COBOL0899). The receiving
chokepoint `ResolveReceiving` consumes the answer itself and still returns `Place?`, null meaning reported. A data
reference is IDENTIFIED in one place, `ReferenceResolver.Identify`: the registers and implicit names,
the §2023:8.4.2.2 lookup with its one report, the §2023:13.7.3 SR4 LINKAGE screen and the written subscripts; `Resolve` builds the
item's place after it and `ResolveForAddressOf` the ADDRESS OF operand, so a screen added to the step reaches both. Every
receiving grammar slot is a `receivingIdentifier` (`setReceivingIdentifier` in SET, which lacks the data-address
alternative so Format 7 keeps its own `ADDRESS OF data-name-1` receiver), and so is the BY REFERENCE argument of CALL and
INVOKE (§2023:14.9.4.3 SR5, §2023:14.9.23.3 SR20; an address-identifier there is a sending operand and keeps its own arm; a
keyword-less SELF, SUPER or view whose BY REFERENCE is implied reaches the same table): a data reference, or one of the identifier
formats that are never a receiving operand (an object-view, SELF, SUPER, NULL, an address-identifier) parsed only so
`ResolveReceiving` can refuse it by the row of `ReceivingOperandForms` that names its §2023:8.4.3 rule — the same table the
data-reference screens (LINAGE-COUNTER, LINE-COUNTER, EXCEPTION-OBJECT, the view of a qualified item) report from. The computed formats (function-identifier, inline invocation) stay
out of the purely receiving rules by construction. Its twin is the SENDING identifier: every position that only reads
`identifier-n` parses the one `sendingIdentifier`, `SendingIdentifierBinder` resolves the format, and the statement's own rule
judges the bound operand (DESIGN-frontend-grammar.md §3.15).
A deferral's message states no violated rule; the refusal
constructors are private, and the binder returns no `BoundNop` after a report or on a failure-guarded arm (a genuine
no-op on a guarded arm is marked `// no-op:`). (2) **Bind success ⇒ emit MUST
produce compilable C#** — any Roslyn error on generated code is an ICE (surfaced with the `.g.cs` path), never a user
error. This is the structural enforcement of the project's "fail LOUD" culture.

---

## 2. Pipeline & emitter architecture

**Decisions.**

- **Bound tree, not IR** (§1.1). The bound tree resolves qualified names (OF/IN), subscripts, ref-mod, and
  condition-names ONCE and stores them on the node — the single place to hang semantic diagnostics.
- **Single PC dispatcher per program unit** (§5 has the full design).
- **Decomposed emitter over one `EmitContext` per unit** (the unit's `EmitBuilder` + bound model + `NameAllocator` + the element's
  `ElementEmissionScope`; the receiver travels via a `ReceiverContext` parameter, not mutable `Target*` fields):
  `ProgramEmitter` (run-unit) → the `UnitEmitters` per-unit composition root → `DispatchEmitter`/`StatementEmitter`
  (the generated exhaustive `IBoundStatementVisitor<Lowered>`, each arm returning its statements) + the `Verbs/*Emitter` set + the exception emitters (`ConditionRaiseEmitter`, `EcCheckingEmitter`, `DeclarativeDispatchEmitter`) + the `DataDivision/`
  emitters behind `DataEmitter`, plus the `Emit/` renderers (`NumericRenderer`/`ConditionRenderer`/`BooleanRenderer`/
  `IntrinsicRenderer` [the one dispatch of a FUNCTION call to the renderer of its recipe; arguments render via the
  ONE `NumericRenderer`]/`OperandText`/`EmitCore`); all of it lives in the `WiseOwl.Cobol.Lowering`
  assembly (`Lowerer.Lower` answers an `EmitModule`; no emitter names Roslyn, and literals go through `CSharpLiteral`), and the
  `CSharpPrinter` of `WiseOwl.Cobol.Backend.CSharp` prints the module into the directive-writing
  `CSharpDirectiveWriter` that places each statement's sequence point (kb/Work PB6838).
  *(Rejected: one growing emitter god class.)*
- **One owner for each kind of generated name.** `CsNames` (`Binding/Model/CsNames.cs`) names what a COBOL word names, at bind
  time, once, stored on the symbol (`ClrName`): an injective mapping of the word's characters, allocated in a `CsNameScope`
  seeded with the C# keywords, the imported types and the members the emitter writes itself, with a deterministic `_2`/`_3`
  when the name is taken; both back ends therefore expose the same names. `NameAllocator` numbers the names the lowering
  repeats or nests (`__i0`, `__sizeErr0`), and checker rule B22 proves every body's names distinct. **Paragraphs get no
  identifier — they are pc indices**, so an entire identifier-collision class vanishes.
  *(Rejected: a per-call `Sanitize` with no allocation — no dedup against another word or a generated member; hash-suffixing —
  destroys readability.)*
- **Binder scope tree** for multiple/nested/contained programs (GLOBAL/COMMON/EXTERNAL are lexical-nesting
  questions). The emitter walks ALL program units, not `FirstOrDefault()`.
- **Differential conformance harness:** `WiseOwlCobolCompiler` compiles and runs each case; `NistDifferentialTests`
  asserts `WiseOwl.Cobol stdout == tests/nist/valid/*.txt` and the `*DifferentialTests` compare with the committed goldens under
  `tests/differential/`. Each program runs in an ISOLATED working dir (file producer/consumer chains).
- **One `EditionInfo`** (`Cobol85/2002/2014/2023`) threaded CLI → driver. The grammar parses the SUPERSET of all
  editions; the binder is edition-AGNOSTIC (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1); the
  **`VersionConformancePass`** is the sole edition gate — reject strict / accept-inert permissive,
  HALT before emit (§1.1; `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`). The two-axis
  (version × strictness) model applies throughout.
  Default `--std` = COBOL-2023; `--nist` without an explicit `--std` targets 85. ⛔ Per-edition gating is a co-equal
  obligation: each construct must compile + behave per the spec in every edition that HAS it AND draw the correct
  diagnostic in every edition that LACKS it (not-yet-introduced or removed) — driven by
  `docs/VERSION_CHANGE_REFERENCE.md` (the edition-change checklist) and validated by
  `docs/VERSION_TEST_MATRIX_DESIGN.md` (the construct × edition matrix).
- **Deploy:** the compiler and the runtime have one fixed TFM, `net11.0` in `Directory.Build.props`, with a **later .NET upgrade
  pre-authorized** when its features make the goals easier/more productive (owner decision); a compiled program's
  `runtimeconfig.json` names the shared framework the compiler runs on (`AssemblyPackager.WriteRuntimeConfig`); one assembly
  per compilation, a console application, or a library where the compilation asks for one; a portable PDB that maps to the COBOL
  source; the `.g.cs` beside the assembly under the C# back end.

**Hard problems** are all control-flow/data and live in §5/§3. Pipeline-level: the generated C# is compiled with nullable off
and only its errors are surfaced, so a warning never rejects valid generated code; the
preprocessor (`>>IF`/`>>DEFINE`, COPY REPLACING, NIST placeholders) runs BEFORE binding.

---

## 3. Data model

### 3.1 The substrate (LOCKED)

`PicInfo.Carrier` maps fixed-point → `long`-unscaled (no `decimal`): scaled and
`COMP-3` items are `long`-unscaled (scale is compile-time metadata), and an item of more than 18 digits is `Int128`.

### 3.2 Shape mapping

| COBOL | .NET |
|---|---|
| `PIC X(n)` / `A(n)` / `PIC N(n)` (national) | `string` (UTF-16) |
| `PIC 9(n)` / `S9(n)` (≤18 digits, any scale) | `long` (unscaled; scale = metadata) |
| `PIC 9(n)`…(19–38 digits) | `Int128` |
| a numeric item whose characters a statement uses as such (`DataItem.StoreAsImage`: a DISPLAY leaf of a group used whole, a REDEFINES window, a file record's or a report's print face) | `string`, its character image, parsed and formatted at each numeric use |
| `COMP-1` / `COMP-2` | `float` / `double` |
| `COMP-5` / `BINARY-*` | the narrowest of `long`/`ulong`/`Int128`/`UInt128` holding the FULL container range (unsigned 8-byte → `ulong`, unsigned 16-byte → `UInt128`; kb/Work R10), binary-wrap. Value paths (store/DISPLAY/relations) carry the whole range via the runtime's U-lane; arithmetic funnels through `CobolNum.Widen` into the `Int128` intermediate (CONFORMANCE.md items 123/179) |
| numeric-edited (`Z * $ + - CR DB B 0 /`) | `string` (the formatted display image) |
| `PIC 1(n)`, `USAGE BIT` included | `string`, one `'0'`/`'1'` per boolean position (packed only in a byte image) |
| `01`/group | nested `record struct` named `_T_<uid>` |
| fixed `OCCURS n` | `T[]` (length n) |
| `OCCURS m TO n DEPENDING ON d` | `T[]` allocated at MAX (n) + the length field `d` bounds the live range |
| `USAGE POINTER` / `BASED` / `ADDRESS OF` | `ManagedPointer` (managed ref — see §14.2 / §9) |
| `USAGE OBJECT REFERENCE [class]` / OO class | the class's type (typed) or `CobolObject?` (universal) / a .NET class |

Member access falls straight out: `VAL OF ITEMS(2) OF WS-REC` → `CobolTable.At(WS_REC.ITEMS, (Occurrence)2).VAL`
(`CobolTable.At` takes the 1-based occurrence number and makes the subscript check).

### 3.3 The `Place` abstraction (the universal lvalue — §14.1)

`Place` (`Binding/Model/Place.cs`) is a closed record: the item, its access path and its typed positions. It holds no C# text and
no rendering; `PlaceTree` in the lowering gives each kind its read and its write as emit-tree nodes. The kinds include:

```csharp
// MemberPlace              a field reached through records and table elements
// RedefViewPlace           a (offset, width) window of a character area (§4)
// RefModPlace(inner,s,l)   read = CobolString.RefMod(inner, s, l)
//                          write = CobolString.SpliceInto(inner, s, l, rhs), or CharacterArea.StoreSlice in place
// OdoGroupPlace, RenamesPlace, GroupImagePlace, NumericImagePlace, BitImagePlace, …   the composed views
```

One resolver — `ReferenceResolver.Resolve`, whose answer is a `RefResolution` (§1.4) — is the single entry point for every operand.

### 3.4 The two-phase resolver

The grammar gives `dataReference : cobolWord dataReferenceSuffix*`, and a parenthesized suffix is a `subscriptPart` or a
`refModPart`: `(I J)` and `(3:2)` are told apart by the colon alone. So:

- **Phase A (syntactic):** the parse tree already separates qualifiers, subscripts and the reference modifier.
- **Phase B (semantic resolve):** `ReferenceResolver.Identify` resolves base + qualifiers, then the place is built with the
  subscripts attached to its OCCURS levels (outer→inner, `SubscriptBinder`) and wrapped in the ref-mod if
  present (`RefModBinder`). Subscripts/positions evaluated ONCE (ISO single-evaluation).

### 3.5 Key data decisions

- **Multi-dimensional OCCURS → array-of-struct-containing-array**, one C# index per COBOL
  subscript (`CobolTable.At`, §3.2). NO flattened 1-D buffer, NO step multipliers. *(Rejected: the
  flattened-1-D-with-multipliers model — it IS the byte-offset arithmetic the owner abolished.)*
- **Index-names (`INDEXED BY`) → a C# `long` holding a 1-based OCCURRENCE NUMBER**, not a byte displacement. `SET TO`
  → the guarded store; `SET UP/DOWN BY k` → the guarded augment; subscript use → an `Occurrence`; SEARCH/SEARCH ALL →
  integer loops. That carrier IS the implementor's index range (ISO §2023:13.18.38.4 GR2; `docs/CONFORMANCE.md` §7 row
  `DOC-A.1-128`), so every value that reaches an index goes through `CobolIndex` — the ONE place §2023:14.9.39.4's
  integrality, sign and range guards are written (D3 deep dive). *(Rejected: the legacy byte-displacement index —
  leaks table-element width into a program-visible value.)*
  **Each INDEXED BY DECLARATION owns its cell** — an `IndexDeclaration(name, table, cell)` minted when the table is
  registered (`DataBinder.RegisterIndexes`; cell `_IX_<table uid>[_k]`), held by the scope's index-name table in the symbol table (`IndexNames.cs`)
  (the unit, a method's §2023:11.7.4 GR5 overlay, and — by §2023:8.4.6.2.3 — a containing program's GLOBAL tables, tagged
  with their nesting depth for §2023:8.4.6.2.1 GR3). A WRITTEN index-name, bare or qualified through its table
  (§2023:8.4.2.2.2 Format 3; §2023:8.4.2.2.3 SR6 — `IX OF T`), resolves through ONE resolution
  (`NameResolution.ResolveIndexName` over `SymbolTable.Identify(WrittenQualifiedName, NameClass.Index, report)`) whose candidate count meets the same
  §2023:8.4.2.2.3 SR1 verdict as a data-name (`ReferenceUniqueness.UniqueOrReportAmbiguous<T>` over `NameCandidates<T>`,
  COBOL1639). The report section's names meet the same verdict: a report group, a sum counter and a SUM clause's
  data-name-1 each build their set and pass only their words (`AmbiguityWording`: their own code, noun, homonyms and
  qualifier), so the `--permissive` disposition and the edition's citation are the verdict's for every class
  (`QualifiedNameClasses`' verdict sites). A table's OWN index (SEARCH's first index-name) is read off `DataItem.Indexes` — a declaration,
  not a reference. *(Rejected: a `name → cell` map de-duplicated on insert — two tables' `INDEXED BY IX` silently
  shared one cell and the qualified form was "not defined".)*
- **Level-88 → a test of the parent Place at each use** (`BoundCondition88`: `((ST >= 1L) && (ST <= 3L)) || (ST == 7L)`), over the
  full multi-literal + THRU value list; SET cond TO TRUE moves the 88's first
  VALUE (low bound of a THRU range) into the parent (ISO §2023:14.9.34/§2023:14.9.39). *(Rejected: stored bools kept in sync on
  every parent write — redundant state, sync bugs.)*
- **Level-66 RENAMES** folds into the REDEFINES/RENAMES tiers (§4) as a COMPOSED view over existing fields (adds no
  storage).
- **VALUE init** is one recursive object-initializer composed from the leaves, emitted in the declaration of the record's
  field. It covers group VALUE, OCCURS VALUE, figurative constants (§11), and the
  **Format 2 (table) VALUE** (§2023:13.18.63.2 — literals keyed to occurrence ranges by a mandatory `FROM (subscript)`
  phrase). Its resolution (GR12's odometer over the whole subscript tuple, GR13 cyclic reuse under TO, GR14 no-TO =
  fill to the maximum, GR15 later-FROM-wins, GR16's dynamic initial capacity) is done in the BINDER —
  `ResolveTableValuesPass`, a post-forest pass that also enforces §2023:13.18.63.3 SR18–SR23 — and stored as a
  `TableValuePlan` on the entry: its well-formed PHRASES, never an element map.
  **⛔ A table's initial state is emitted from its OCCURRENCE RUNS, never element by element**:
  `TableValueRuns.Of` answers which occurrences of a level initialize alike (one uniform run without a table VALUE
  in the subtree; with one, the phrases' breaks and each run's GR13 period), and `OccurrenceRunEmit` composes one
  element per run period — a fixed table as `CobolTable.Fill<T>(n, o => …)` built at run time, an image as
  `CobolString.Repeat` of the period, a dynamic table's seed switch as one arm per run. A group VALUE's area
  (`GroupArea`) is its literal head plus a repeated unit, never a full-width string, and INITIALIZE … TO VALUE
  tests rank ranges (`TableValuePlan.RankForm`, `CobolTable.InSpan`). So the emitted C# is proportional to the
  DESCRIPTION: a `10000 x 10000` table compiles to a fill, never an array literal of a hundred million initializers.
  **`DataItem.ValueAt(subs)` is THE reader and EVERY storage lane takes it**: `ValueInitializer.InitializerFor` builds
  the record-struct elements and `ImageInitializer.ImageInitOf` composes the per-occurrence character images (never
  `item.RawValue` alone, which is null for a table VALUE: a format-2 VALUE reaches every image-stored leaf). Both lanes thread the OCCURRENCE CONTEXT — the subscripts of
  the OCCURS levels already entered — so the VALUE may sit on an entry SUBORDINATE to the OCCURS (§2023:13.18.63.3 SR18)
  or span several dimensions, and a GROUP entry's table VALUE deposits §2023:13.18.63.4 GR5's area per occurrence
  (all three are conforming source and compile).
  **Its literals ride the same screen as a format-1 one**: §2023:13.18.63.3 SR2 is an ALL FORMATS rule and SR16 carries
  SRs 10–15 into format 2, so `ValueLiteralScreen.ScreenTableValueLiterals` calls `ValueLiteralScreen.ScreenValueLiteral` per
  occurrence-literal at ENTRY BIND — beside the format-1 call site — and stores the text it returns (the
  `--permissive` numeric rewrite therefore reaches the emitter's per-occurrence override exactly as it reaches
  `item.RawValue`). A data-item VALUE with more than one operand and no FROM is rejected
  (COBOL1585); 88s bind through `BindCondition`'s own per-operand loop (never `ValueClauseReader.ExtractValue`).
- **A GROUP-level VALUE initializes the AREA, and there is ONE rule that says what the area contains.**
  ISO §2023:13.18.63.4 GR5 — "the group area is initialized without consideration for the individual elementary or group
  items contained within this group" — so the operand's characters are deposited positionally across the group's
  storage (GR7 aligns them per §2023:14.6.8: left-justified, space fill, no editing, JUSTIFIED inert) and each
  subordinate is then whatever its own description makes of the characters under it. That rule is
  **`GroupArea.Of`**, and it covers all three operand forms — a quoted literal, `ALL "literal"`,
  and a **figurative constant word** — under ONE rule, **§2023:8.3.3.6.4 GR2**: it is the branch for the case "the
  length of the string is specified in the rules for the context", it names the VALUE clause explicitly, and it
  carries both the repeat-to-width and the truncate-from-the-right. (GR3 is the complementary branch — the length
  *not* specified — and its sub-rule a is scoped to a concatenation expression, which is `ConcatFolder`'s rule and
  not this one. §2023:13.18.63.4 GR5 makes the group area the receiving field, so the length is always specified here.
  The fill CHARACTER is GR1's, with the per-format GR4–GR8 identities.)
  TWO lanes consume it and neither may re-derive it: `FieldInitializer.ComposedInit` distributes the area into
  the typed-native record-struct fields, and **`ImageInitializer.ImageInitOf`** — THE seeder for every
  character-image backing (Tier-B REDEFINES, EXTERNAL run-unit cells, BASED/ADDRESS-OF cells, OO backings) —
  emits it as the backing's initial image.
- **The area has TWO UNITS, and the rule reports which one** (`GroupArea(Text, Bits)`). A
  **BIT GROUP**'s area is not made of characters: §2023:13.18.29.4 GR1a makes a `GROUP-USAGE BIT` group "a bit group
  and also a bit data item; its class and category are boolean", and GR1b describes it "as though it were an
  elementary data item of usage bit … described with PICTURE 1(m), where m is the bit length of the group" — so
  GR5 deposits **m boolean positions** laid out by the §2023:8.5.1.6.3 walk, where `DataItem.ImageWidth` reports the
  `ceil(m/8)` characters it OCCUPIES. The two are different numbers and the members do not tile the character
  count (two `PIC 1(2)` members are one character between them and `ceil(2/8)` = one character *each*), which is
  why a positional character slice over such a group crashed the slicer. GR7's §2023:14.6.8 arm follows the unit:
  §2023:14.6.8.6 for a boolean area — "with **zero fill** or truncation to the right" — and §2023:14.6.8.5's space fill for
  every other category. The record-struct lane takes `SliceBitInit` (members placed by
  `BitLayout.StartBitWithin`) and the image lane packs the same area through `CobolBits.Pack`. A group that is
  NOT a bit group but has a `USAGE BIT` descendant returns no area at all: it is never conforming source
  (§2023:13.18.63.3 SR14 requires usage DISPLAY of every item subordinate to an alphanumeric group item carrying a
  VALUE — COBOL1702; §2023:13.18.29.3 SR3 requires usage national under a national group), and both lanes stay
  total over that residue.
- **A bit group's IMAGE is its packed area, never its members' images concatenated**
  (`BitImageCodec.BitAreaOf` — ONE composition, ridden by the generated `AsBits()`/`FromBits`, by the
  compile-time image seed, and by the GR5 arm above). Each member sits where `BitLayout.StartBitWithin` puts it,
  with §2023:8.5.1.6.3's implicit-filler zeros between and after; the width is `BitLayout.ExtentBits`, never a sum of
  the members' widths — a member whose LEVEL NUMBER differs from its predecessor's is not "of the same level" and
  starts at the next byte.
- **The group-level VALUE SYNTAX rules are screened at bind time, in one place**
  (`CheckGroupValueDeclarationsPass` → COBOL1702 / COBOL1703; ISO §2023:13.18.63.3 SR1 + SR13/SR14, and
  SR16 extends SR13/SR14 to the format 2 table VALUE). SR1 bars a strongly-typed group item or a variable-length
  group from BEING the subject; SR14 forbids a JUSTIFIED or SYNCHRONIZED subordinate **and** requires every data
  item subordinate to an *alphanumeric* group item carrying a VALUE to be explicitly or implicitly usage DISPLAY;
  SR13 sentence 2 forbids a VALUE at subordinate levels within that group. "Alphanumeric group item" is
  §2023:13.18.29.4 GR3's, in FULL — no GROUP-USAGE clause specified or implied, **and** not strongly typed, **and** not
  a variable-length group; dropping the last two qualifiers made SR1's own population answer the SR14 usage arm.
  ⛔ **SR14 is why the area rule needs no character-vs-byte width question**: for the whole conforming population
  every subordinate is usage DISPLAY, so the character image IS the byte image. A COMP/COMP-3/COMP-5/float/INDEX/
  NATIONAL-usage leaf under a group VALUE is NOT conforming source and is rejected — it is not a distribution case.
  The pass runs after `UsageInheritancePass` so
  "implicitly" sees an inherited group USAGE.
- ⛔ **The group-level VALUE's LITERAL is screened by the SAME method every elementary subject uses —
  `ValueLiteralScreen.ValidateValueCategory` — because the rules are the same rules**. SR4, SR5 and SR10
  say "the item" / "the subject of the entry", never "the elementary item", and §2023:8.5.2.1 gives a group a class and
  category of its own ("an alphanumeric group item has class and category alphanumeric"; "a bit group item …
  boolean"; "a national group item … national"); §2023:13.18.63.3 SR13 sentence 1 — "literal-1 shall be of the same
  category as the group item or shall be a figurative constant that is permitted in a MOVE statement to a
  receiving item of that category" — is those rules restated for a group subject. So the screen takes the
  subject's category PICTURE (`GroupSubjectPic` — §2023:13.18.29.4 GR1b/GR2b's as-if picture for a bit / national
  group, GR3's alphanumeric residue at `ImageWidth` otherwise) and asks the one method. It is NOT
  `DataItem.OperandPic`, which is deliberately null for an alphanumeric group because §2023:14.9.25.4 GR4 makes such a
  group a conversion-free character copy Table 16 does not describe; as the SUBJECT OF A VALUE CLAUSE the group
  has a category outright.
  **Three structural consequences:**
  1. `ValidateValueCategory` takes the SUBJECT as a `ValueSubject` descriptor, never `pic.Length` and never a
     size a caller computed. SR4/SR5/SR10 each carry the size sentence TWICE — once for an elementary item ("the
     size indicated by an **explicit** PICTURE clause") and once for a group ("the size of the group item") — and
     a **DYNAMIC LENGTH** (or ANY LENGTH) subject indicates NO size at all:
     its picture is "one instance of the picture symbol 'N', or 'X'" (§2023:13.18.19.3 SR1)
     and "the picture symbol determines the class" (§2023:13.18.19.4 GR1).
     Passing `pic.Length` there would reject legal source such as `01 UN PIC N DYNAMIC LENGTH VALUE
     N"SEED".` (covered by
     `conformance:cases/13.18.63-VALUE/pb206_value_size_categories`).
  2. **The size belongs to the subject KIND, and there are THREE kinds, not two**. Those size
     sentences name an elementary item and a group item; the third subject §2023:13.18.63.3 addresses is a
     CONDITION-NAME (SR33 — "Formats 3 and 5 may be specified only when the level-number of the subject of the
     entry is 88"), and it has no size sentence at all: a Format-3 entry is `88 condition-name-1 value-clause .`
     (§2023:13.16.2), which admits no PICTURE clause, so nothing EXPLICIT indicates a size, and §2023:13.18.63.4 GR19 gives
     a condition-name its conditional variable's characteristics only IMPLICITLY, so `01 XV PIC X. 88 XC VALUE "cd".` is
     legal source. `ValueSubject` (`Binding/ValueSubject.cs`) is a descriptor built only by
     `ForElementary` / `ForGroup` / `ForConditionName`, each stating its size rule with its citation: a fourth
     subject kind must add a factory and cannot inherit a size by accident. The CLASS half of SR4/SR5/SR10 is
     unaffected and still binds a condition-name.
  3. The ALPHANUMERIC size arm covers BOTH of SR4's size sentences (`PIC X(2) VALUE "ABCD"`; a 6-character literal on
     a 4-character group): **COBOL1740**, error at every edition; the same sentence on a
     NUMERIC-EDITED item is its sibling arm **COBOL1570**, also at every edition (the sentence is
     in the 2002 text too, so Annex E.2 item 27 is no size change). A FIGURATIVE operand is exempt by
     rule, not omission: §2023:8.3.3.6.4 GR2 repeats it to the subject's size and truncates from the right.
  The one asymmetry is deliberate: the SR4-sentence-1 vendor leniency that stores a numeric literal's digits on an
  alphanumeric subject under `--permissive` is withheld from a group subject, because GR5's area deposit is
  defined over the operand's CHARACTERS and a numeric literal has none (measured: the group seeded SPACES). The
  group ARM is format 1 only, but the SCREEN is not: SR16 carries SR13 to the format 2 table VALUE and
  `ValidateTableValues` puts every per-occurrence literal through this same funnel with a
  `ValueSubject.ForElementary` describing the ELEMENT, so the two formats cannot disagree
  about a category or a size.
- ⛔ **The screen walks `DataForests.CompositionForest`, and that distinction is a design commitment, not a
  detail.** There are TWO forests over the bound data, and a pass picks by what its rule is ABOUT.
  `ConformanceForest` is the WRITTEN-ENTRY forest — the once-per-source-entry set the per-entry data-attribute
  gates fire over — and it excludes TYPE/SAME AS clone subtrees because the template carried the same clauses and
  was gated once. `CompositionForest` adds them back. A rule whose subject is a property of the **composed** entry
  has no counterpart on the template: `01 R TYPE T VALUE "ABCD".` composes an SR14 violation out of a VALUE the
  reference site wrote and a usage the template wrote, and neither entry carries it alone. Provenance keeps the
  verdict count honest: `DataItem.ValueCopiedFrom` names the entry a VALUE this entry only ASSUMED was copied from
  (§2023:13.18.57.4 GR1 / §2023:13.18.49.4 GR1), so SR13/SR14 answer once per WRITTEN VALUE clause rather than once per reference
  site. SR1 is the exception that proves why it names the entry and not a flag: a TYPEDEF STRONG
  template's group is not a typed item (§2023:8.5.3.1), so SR1 is false there and becomes true only when a TYPE reference
  composes it; `ScreenAssumedGroupValueSubject` asks SR1 of every assumed group VALUE and stays silent only when the
  source entry was already in the same shape (a chained declaration, a SAME AS of an already-reported entry).
- **A staged loud beats a silent wrong answer, and a crash is neither — and a refusal is retired the moment the
  rule is expressible.** A staged loud (COBOL0899) is a debt with a name, not a resting
  state: it is removed in the change set that implements the rule, never left standing beside it.
- **The data-name table is a MULTIMAP** (`NameTables/DataNames.cs`) — COBOL permits duplicate names disambiguated
  only by qualification, so a name answers with every item that bears it.
- **SYNCHRONIZED is a no-op for an item of whole bytes** (every byte is a natural boundary); a usage bit item it describes
  has its bytes to itself (`BitLayout`, docs/conformance DOC-A.1-195). **JUSTIFIED RIGHT** and **BLANK WHEN ZERO** are
  store-time rules, facts of the item (`DataItem.Justified`, `DataItem.BlankWhenZero`).

### 3.6 Hard problems / edge cases

- **REDEFINES** is a byte-overlay with no clean typed form — resolved by the 3-tier model in §4 (this section just
  captures the clauses; §4 owns the semantics).
- **Ref-mod as a RECEIVER:** C# strings are immutable → `CobolString.SpliceInto(field, s, l, value)` rebuilds the
  string; an item held in a character area is stored into in place (§4.2). (§7 owns the string runtime.)
- **OCCURS DEPENDING ON:** array at MAX; the length var bounds the live range; whole-group sending uses `[0..N)`,
  receiving uses MAX (ISO OCCURS GR7 — the ST146A lesson).
- **Whole-group-as-alphanumeric:** a group has no scalar field — its image is the concatenation of leaf display
  images via a generated `string AsImage()` per struct (THE single whole-group image facility — see §14.4).
- **FILLER:** a synthetic `_fillerN` member, which the group's image includes.

---

## 4. REDEFINES / RENAMES (the storage-overlay subsystem)

> The model is the 3-tier **one-canonical-backing** model below. *(Rejected: independent typed fields per view, where a write
> to one is not visible in the other — a silent stale read. See §14.3.)*

### 4.1 The spine

Two differently-typed C# reps over one storage stay coherent with NO shared `byte[]` only if **they do not both
exist**: a "redefines class" (all entries sharing a storage area) has exactly ONE stored backing — the *canonical* —
and EVERY other view is a **computed read and write of that backing**, formed at each use. Never two stored fields per storage area.

### 4.2 The 3 tiers (priority cascade D > B > A; lattice A ⊑ B ⊑ D, join = max tier)

- **A — Alias** (identical PIC+USAGE, or RENAMES without THRU): one typed field; every other name is a place over
  that field, with its own numeric profile.
- **B — StringCanonical** (the whole class has a byte image): canonical = ONE `CharacterArea` of class-max width under the
  char==byte convention, and each view is a typed `(offset, width)` accessor over it. ⛔ **A view's window holds the
  leaf's PINNED `NumericByteForm` BYTES, not its digits** (V59 — *bytes are not text*): zoned characters for
  DISPLAY, radix-2 two's complement for BINARY/COMP-5/BINARY-*, BCD for PACKED-DECIMAL, the big-endian IEEE
  interchange encoding for the float family, and the 8-byte big-endian occurrence number for USAGE INDEX. ISO
  §2023:13.18.60.4 GR4/GR11/GR13–GR15 leave each representation, including its sign, to the implementor; ours is pinned
  once in `NumericByteForm` and documented in CONFORMANCE.md items 205–215. A read decodes that window and
  re-renders the item's DISPLAY image, so a windowed leaf prints exactly what its natively-carried twin prints
  (§2023:13.18.44.4 GR1 gives them one storage). **This is the dominant real case and covers the ENTIRE NIST path**
  (incl. SAME RECORD AREA / multi-01 FD classes with COMP leaves), and
  covers every MIXED-USAGE pun — float, COMP-5 and INDEX included.
  <br>⛔ **ONE FORM OF STORAGE FOR EVERY CLASS: `CharacterArea`**, whatever the class's size and wherever
  it stands: a program's field, a method's local, a static, or a member of a record struct. A view's read copies its own
  positions and its store writes them in place, so a loop over a redefined table is linear in the table; the area's image
  as one string is composed when a statement takes the whole area and is kept until the next store; a store of the whole
  area keeps the string it is given. `StorageCell` wraps the same struct, so every window rule is written once.
  The struct holds a reference to its characters, so ⛔ **an area is never copied as a value**: a record's content crosses by
  its image or its leaves, and the tree checker refuses a load of an area (rule B24, `DESIGN-emit-tree.md`).
  <br>**A long item that statements treat part by part has an area of its own.** `PartwiseAreas` makes the one member of a
  class of each item of `LeastPositions` (100) or more bytes that a statement stores a slice of or strings into, and of each group
  that a statement slices, strings into or unstrings: elementary items that are characters or bits, tables, occurs-depending ones
  included, and groups, whatever numbers they hold. An occurs-depending group that a statement sends whole has one too, since what
  is sent is its current extent (§2023:13.18.38.4 GR8), part of its storage. What stands beside the item keeps its own form. A `RENAMES ... THRU` is a
  window of the smallest group that holds what it renames, so that group has the area; the occurrences of a bit table are packed
  in the bytes of the group they stand in, so that group has it. A part is then read and stored where it stands
  (§2023:8.4.3.3.4 GR5: the slice is a subset of the item; §2023:14.9.43.4 GR7), by the kernels `PlaceTree.ViewInPlace` picks for
  the view's coding (characters, national positions, bits). The
  statements are read before they bind (`StorageClaimScan`), as for ADDRESS OF, because the storage form is settled before a
  place is built.
  <br>**A sending operand is examined where its characters stand.** The rest of an item, `A(P:)`, its first part, `A(1:L)`, a view
  of an area, a formal and the extent of an occurs-depending group are read as an `ExaminedText`: the storage with the start and
  the length, evaluated once and tested as for any read. A MOVE takes the characters its receiver has room for, a comparison
  goes to the first difference, STRING and UNSTRING to the delimiter, INSPECT to the last cycle in which an operand can match, and
  FUNCTION LENGTH reads none. No statement chooses this: `InPlaceText`, which `EmitBuilder.Call` applies, gives the read of an
  operand to the runtime member that examines it (a member named as the one that takes a string, with `Text` behind), so a new
  member is entered in its tables once. A member that has no such twin is given the string. The view is valid while nothing stores
  into the storage, so a statement that stores into an item it reads takes the operand again after the store, as it does with a
  string, or holds a copy: `SendingValueTemp` holds the place of a selection subject or of the sender of several receivers
  (`DataItem.HeldInPlace`) only where no store and no program code can run before the last use, and otherwise copies no more
  than the receivers take. INSPECT REPLACING and CONVERTING examine identifier-1 in the same way and give back the part from the
  first position they changed to the last (`ChangedPart`), which `PlaceTree.WriteChanged` stores where it stands; when nothing
  changed nothing is stored. Only an item that has no storage by parts, a whole item held as a string or as its leaves and a signed
  number, is changed as an image and stored whole.
  <br>**A content of varying length stands in a cell.** Three items are held in place by a `StorageCell` alone, and
  `PartwiseAreas` gives their record one under the same condition: a dynamic-length item, whose content is a component of the cell
  that doubles its room when it grows (a STRING into it, SET SIZE, a slice and FUNCTION LENGTH cost their positions, and a LIMIT
  or its absence costs nothing); an element of a dynamic-capacity table; a long member of a strongly-typed group that holds a
  pointer or an object reference. A slice of a dynamic-length item that is passed BY REFERENCE keeps its storage when the item
  gets shorter (§2023:8.5.1.10.3).
  <br>**A formal reaches the argument's characters through its carrier** (`TextViews`, `HeldCharacters`): those of the argument's
  area or cell BY REFERENCE, and those of the activation's own record BY CONTENT (`TextRecord`). A formal that is passed on is the
  carrier it came in.
  <br>**What the area costs is measured.** Below 100 positions, copying the item costs no more than keeping the area. A number in an
  area is its bytes, so an ADD to it takes 1.1 to 1.7 times as long as to one held as its value, some 40 ns more; a store of
  three characters into the same group composed from its items takes 250 ns more at 200 positions and 700 ns more at 1,000, so the
  one store pays for several ADDs at any length above the limit. A national item in an area is its bytes, so a move of the whole item
  decodes them; a bit item stored by one bit and then moved whole costs what it costs as a string. The guard is
  `PartwiseItemCostTests`: the bytes one execution allocates are the same at a length and at eight times that length.

- **D — Reject loud** (spec-forbidden/unmodelable: object/pointer/message-tag/strongly-typed SR12/14; OCCURS
  DEPENDING ON / variable-length / dynamic-length SR5/17): a diagnostic — conformant, since these are already illegal.

*(Rejected: a tier C with a class-scoped `byte[]` canonical for float, COMP-5 and INDEX puns. Every numeric usage has a pinned
`NumericByteForm`, so those puns are ordinary tier-B byte windows.)*

Tier selection is `ClassifyRedefinesClassesPass`: a verdict per class, the join of its members' (monotone; terminating).

### 4.3 Critical sub-decisions

- **Init only from the original** (REDEFINES SR9): a view emits NO stored value field and NO initializer; only the
  canonical original initializes the backing.
- **Class width = MAX storage width across all views** (SR8 exception: a level-01 non-EXTERNAL original may be
  redefined larger).
- **A numeric view still emits its `NumProfile`** (`_P_<uid>`) and carries its PICTURE's natural surface type even
  though its stored VALUE field is suppressed — because a store into the view, and a read of it, take that profile.
- **RENAMES THRU over a heterogeneous span** composes via each leaf's EXISTING read/write: get = concat each leaf's
  storage image (`NumericImage.FormatImage` for a numeric leaf); set = distribute the value left-to-right by width via
  each leaf's own store. Not raw `+` on a long.
- **`[FieldOffset]`/`StructLayout(Explicit)` overlay is rejected outright** — cannot overlay a `string` on a `long`;
  the dominant pun is alphanumeric↔numeric which it cannot express; even long-over-long overlays VALUES not the byte
  REINTERPRETATION COBOL means.

### 4.4 Edge cases

REDEFINES inside an OCCURS element (overlay is per element); nested REDEFINES chains (follow `RedefinesTarget`
transitively to the true anchor); signed-DISPLAY overpunch in a numeric view (§6.4); lossless 8-bit carrier = the **storage-byte law** (`StorageByte`: byte 0xFF ↔ U+FFFF, the native HIGH-VALUE; every other byte k ↔ U+00kk;
kb/Work R51/R52, FILES_DESIGN D29) — a CROSS-SUBSYSTEM constant shared with whole-group-image and files (§14.4). RENAMES must immediately follow the record's last entry
(SR2) and is attached to the owning record as a sibling, not into the storage tree.

---

## 5. Control flow

### 5.1 The dispatcher shape (authoritative; `goto case` is rejected — §14.6)

One C# method per program unit (statements of a body too large for one method move to further methods, `docs/CONTROL_FLOW_DESIGN.md` D21).
The shape, with the generated names' `__` prefix left out here and in the table below:

```csharp
private const int N = /* paragraph count */;
private int Dispatch(int startPc, int exitPc, bool direct = false) {
  int pc = startPc;
  while ((uint)pc < (uint)N) {
    bool atExit = pc == exitPc;                 // captured BEFORE the body (the body overwrites pc)
    switch (pc) {
      case 0: /* para 0 body */ pc = 1; break;  // fall-through = pc = i+1
      case 1: if (cond) { pc = 3; atExit = false; goto xfer; }   // GO TO sets pc and leaves the paragraph
              pc = 2; break;
      // …
      default: pc = N; break;
    }
    xfer: ;
    if (atExit && pc == exitPc + 1) return pc;   // named THRU exit paragraph fell off its end
    if (pc == LAST + 1) { if (direct) return ElementReturn.Returned; throw new ProgramReturn(); } // past the element's last paragraph: the implicit GOBACK (§2023:14.6.3)
  }
  return pc;
}
// The activation's own call is bounded at the LAST paragraph, so its fall-off is the at-exit return. It passes direct: true, so a
// GOBACK reached through frames that all test the result (DispatchCall) returns ElementReturn.Returned instead of throwing.
public void __Activate() { try { Dispatch(/*EntryPc*/0, /*LAST*/N - 1, direct: true); } catch (ProgramReturn) { } }
```

This is **return-address / exit-bounded** dispatch in idiomatic C#.
Control is followed by **pc value, never by physical block extent** — which is why inverted THRU ranges and
GO-TO-out-of-and-back-into a PERFORM range are correct *for free*. A nested call (out-of-line PERFORM, SORT/MERGE
procedure, `__RunUse`) whose range a GO TO left, or whose inverted THRU exit is never reached, can run past the
source element's last paragraph without completing its range; that is the implicit GOBACK of §2023:14.6.3, so it takes
the element's return (`MethodReturn` in a method's `__MDispatch` where it throws) instead of returning `pc`, which the
performer would read as its range completing (`LAST` is below a unit's appended Format-3 handler
pcs, docs/CONFORMANCE.md D-PTHRU for the inverted THRU).

### 5.2 Statement → emission table

| COBOL | C# |
|---|---|
| sequential fall-through | `pc = i+1; break;` (the last stmt of each non-terminating case) |
| `GO TO p` | `pc = idxP; atExit = false; goto xfer;` |
| `GO TO p1 p2 … DEPENDING ON sel` | `switch (sel) { case 1: pc=idx1; break; … }`, then the transfer when `sel` is in range; out of range → fall-through |
| `ALTER g TO PROCEED TO t` | `_alter_g = idxT;` (a mutable instance field, `internal int _alter_g = <defaultTarget>;`); the alterable GO TO transfers to `_alter_g` |
| out-of-line `PERFORM p [THRU q]` | `if (Dispatch(idxP, idxQ, direct) == ElementReturn.Returned) return ElementReturn.Returned; pc=i+1; break;` (recursive bounded dispatch; idxQ=idxP if no THRU) |
| out-of-line `PERFORM` of an EMPTY range | the control-phrase loop with an EMPTY body and NO `Dispatch` call — a zero-paragraph section (§2023:14.4.2) makes GR4's specified set empty, and GR4's "function identically" makes that the inline emission minus the body |
| `PERFORM p n TIMES` | `for (long i=0;i<n;i++) Dispatch(idxP, idxQ);` |
| inline `PERFORM … END-PERFORM` | a REAL C# loop INSIDE the case (`for`/`while`/`do…while`), never a Dispatch call |
| `EXIT PERFORM` / `EXIT PERFORM CYCLE` | `goto __pexit…;` / `goto __pcont…;` of the nearest inline PERFORM (a bare `break`/`continue` would leave only the innermost loop of a multi-level VARYING) |
| `EXIT PARAGRAPH` | `pc = myIdx+1;` and the transfer |
| `EXIT SECTION` | `pc = sectionEndParagraph; __atExit = false; goto __xfer;` (the unnamed empty paragraph, the section's last pc) |
| `EXIT` (bare) / `CONTINUE` | no-op (no statement) |
| `NEXT SENTENCE` | forward `goto __sent<pc>_<n>;` to a sentence-boundary label in the same case |
| `STOP RUN` | `throw new StopRun();` (caught only at run-unit `Main`) |
| `GOBACK` / `EXIT PROGRAM` | `if (direct) return ElementReturn.Returned; throw new ProgramReturn();` (the direct return up frames that test for it, else the signal caught at the current program's activation entry); EXIT PROGRAM only where the program was called (`__asCalled`) |

### 5.3 Key decisions

- **STOP RUN vs GOBACK are DISTINCT exceptions** (the authoritative resolution — see §14.5). `StopRun` unwinds ALL
  Dispatch frames in ALL programs (caught at run-unit `Main`); `ProgramReturn` unwinds only THIS program's PERFORM
  frames and returns to the CALL site (caught at the program's activation entry, `__Activate`), and is thrown only below a
  frame that does not return `ElementReturn.Returned` directly. Integer
  pc is used ONLY for in-program transfers. *(Rejected: "GOBACK → `return;` from the current Dispatch
  level" — a C# `return` exits only the innermost recursive Dispatch, so a GOBACK nested inside a PERFORM would
  wrongly resume the PERFORM caller instead of returning to the program's caller. Also rejected: a
  `pc = -1` return code that unwinds only one frame.)*
- **ALTER → a mutable `int` field** per altered GO TO. The pc-variable model makes this trivial —
  the decisive reason for switch-on-pc over pure labels.
- **DECLARATIVES/USE:** ONE pc index space over ALL paragraphs INCLUDING declaratives (so every pc value agrees), but
  the activation starts at the entry pc (`EntryPc`: the first paragraph after END DECLARATIVES, ISO §14.4). A declarative is
  reached ONLY via a `Dispatch(declStart, declEnd)` call from the runtime I/O/error path, never main fall-through.
  The declaratives' STRUCTURAL syntax rules live at three funnels, never per verb: §2023:14.9.49.3
  SR1's USE placement — the legal first sentence is consumed by `DeclCollectSection`, so any `useStatement` that
  reaches `BindStatementCore` is misplaced (COBOL2377); SR3/SR4's reference boundary — asked of section identity
  in `ResolveProcedureOperand`, the one procedure-name funnel, with only PERFORM (SR4) and RESUME (SR3) exempt
  (COBOL2376 error / COBOL2375 warning, determination D-DECLREF); SR10/SR11's USE BEFORE REPORTING
  restrictions — `ctx.Enclosing.InBeforeReportingProcedure`, read by GENERATE/INITIATE/TERMINATE and by
  `BindStatement`'s store check over `BoundStores.StoresInto` (COBOL2378).
- **EVALUATE → a chained if/else-if/else, NOT a C# switch** (ISO §2023:14.9.13.4 GR4: process each WHEN left-to-right,
  first match). WHEN arms are ranges/conditions/multiple-ALSO/ANY/partial-expressions — not constant case labels.
  Selection subjects hoisted into locals (evaluated once, GR3).
- **PERFORM VARYING…AFTER:** each outer increment RESETS all inner (AFTER) identifiers to their FROM values before
  re-testing the outer UNTIL (ISO §2023:14.9.28 + Annex D.26 figs D.11–D.14 — the #1 VARYING gotcha).
- **Dead-code suppression:** track a `terminated` flag; once an unconditional transfer is emitted (GO TO/STOP/GOBACK/
  EXIT *), stop emitting the rest of that case, which nothing can reach.

### 5.4 Hard problems

GO TO that exits/re-enters a PERFORM range (free — return-address model); inverted THRU `B` before `A` (free — never
iterate `[min,max]`; NC102A); **an EMPTY procedure range is NOT free and is not derivable from the pc pair** — a
zero-paragraph section and an ADJACENT inverted THRU range are the same `(s, s-1)`, so emptiness is a CARRIED bit on
`PcRange` and the dispatcher is never handed an empty range (control-flow deep-dive D5a);
overlapping/recursive PERFORM (the C# call stack IS the return-address stack); duplicate
paragraph names across SECTIONs (resolved by paragraph SYMBOL to a distinct pc at bind time, never by name);
NEXT SENTENCE goes to the next *period*, NOT past a scope delimiter (ISO Annex F.1 — the common misconception).

---

## 6. Numeric model

### 6.1 The substrate + the value engine

Storage is the narrow native type (`long`/`Int128`/native-int/`float`/`double`). The **value engine is
Int128-monomorphic**: an intermediate is an `Int128`-typed expression whose scale the renderer holds at compile time
(`NumX`), and the kernels (`CobolNum.Rescale`, `CobolNum.Divide`, `FixedPointStore.TryStore`) take the value and its scale.

Every operand widens `long`→`Int128` at op entry, scales-align, computes in `Int128`, and a single
`FixedPointStore.TryStore` rescales/rounds/truncates/bounds-checks back into the receiver's storage type. `Int128` (38 digits)
covers every legal fixed-point picture (`c = a * b` on two `PIC 9(18)` has 36 digits); an intermediate whose digit bound may
pass 38 is formed exactly on `CobolWide` (77 digits), and past that on `CobolExact` (§1.2 item 2). *(Rejected:
long-only — silently wrong; a `decimal` intermediate — owner-locked out; generic
`INumber<T>` monomorphized per width — JIT-bloat + reintroduces width-typed overflow.)*

### 6.2 Intermediate precision (ISO §2023:8.8.1)

- ADD/SUBTRACT result scale = `max(scales)`; MULTIPLY = `sum(scales)`.
- **A nested quotient** is truncated at `max(receiver scale, the operands' precision) + 14` guard digits
  (`CobolNum.NestedQuotientScale`, `CobolNum.NestedQuotientGuardDigits`; about 28 significant digits), and the outermost
  quotient is formed at the receiver's scale; the final per-receiver store rounds
  ONCE to the receiver scale per the ROUNDED mode (the numeric deep-dive's D2).
- EXPONENTIATION by an integer is exact (the numeric deep-dive's D19).
- **Statement arithmetic** (ADD/SUB/MUL/DIV with GIVING) enforces the composite-of-operands limit at COMPILE
  time (`ArithmeticCompositeRule`; it fits `Int128`); **COMPUTE expressions have NO composite limit** (§2023:8.8.1.2 GR7) — an
  intermediate past `Int128` takes the wider forms of §6.1.
- **The default arithmetic mode is NATIVE** (§2023:8.8.1.3, implementor-defined: the engine of §6.1).
  STANDARD-DECIMAL and the 2002 STANDARD run on `CobolDec` (the standard intermediate data item); STANDARD-BINARY
  (processor-dependent, Annex A.3) is not supported and is refused by name (COBOL0806).

### 6.3 Usages & store

- **A usage decides THREE orthogonal facts, and no one of them stands in for another.** ① the CAPACITY
  discipline (`NumProfile.Truncation` — where SIZE ERROR bites), ② the BYTE REPRESENTATION
  (`NumProfile.ByteForm` — what the item occupies in a record image, a file record, a SORT key window and a
  REDEFINES backing), ③ the SIGN PRESENTATION (`SignKind`). DISPLAY and BINARY share ONE capacity discipline and
  occupy entirely different bytes, so the discipline can never stand in for the representation.
- **The pinned representation table (`NumericByteForm`) — implementor-defined by §2023:13.18.60.4 GR4/GR7/GR11/GR12
  and therefore ours to state, with the §2023:4.2.16 / Annex A.1 items 205 and 215 documentation obligation attached:**
  `Zoned` = USAGE DISPLAY, one byte per digit position, sign per `SignKind` · `Binary` = BINARY/COMP/COMP-5/
  BINARY-CHAR..DOUBLE, two's complement, BIG-ENDIAN, `StorageLength` bytes (1-2-4-8 by digit count; the survey is
  unanimous — IBM, Micro Focus and GnuCOBOL all write big-endian for USAGE BINARY) · `Packed` = PACKED-DECIMAL,
  BCD two digits per byte with a trailing sign nibble (`0xC` positive, `0xD` negative, `0xF` for an unsigned
  item) · `PackedNoSign` = the 2023 WITH NO SIGN form, digit nibbles only · `None` = no byte representation, the value of
  every usage without a profile (a codec handed one rejects it LOUDLY, never invents bytes); USAGE INDEX takes `Binary`, an
  8-byte occurrence number. The width each
  implies IS `PicInfo.StorageWidth`, which is the same width `FUNCTION BYTE-LENGTH` reports (§2023:15.14.4 RV1) and
  the same width the item occupies in a group image (§2023:15.50.4 RV3). **One width, one representation, everywhere**
  (§14.4). A new usage gets its own row in the table; it never inherits a representation nobody chose.
- DISPLAY/COMP/COMP-4/BINARY → DigitCount discipline; COMP-3/PACKED → 2n−1; COMP-5/BINARY-* → native
  two's-complement width (binary-WRAP, not digit truncation — `PIC S9(4) COMP-5` = −32768..32767, `PIC 9(4) COMP-5`
  = 0..65535, an unsigned 8-byte needs `ulong`); COMP-1/COMP-2 → IEEE, bypass the scaled engine.
- The 8 ROUNDED modes are the `CobolRounding` enum. **`FixedPointStore.TryStore`** returns `bool` (the
  receiver UNCHANGED on overflow; ROUNDED MODE PROHIBITED → SIZE ERROR on an inexact result). `FixedPointStore.Store`
  (low-order truncation) is only the no-ON-SIZE-ERROR branch, and under PROHIBITED it stores what
  `TryStore` stores or raises rule 7's condition, never low-order digits (§14.7).

### 6.4 Signed-DISPLAY overpunch (`NumProfile.SignKind` = the POSITION, `NumProfile.SignEncoding` = the CHARACTERS)

`NumProfile` carries `SignKind ∈ {TrailingOverpunch[default], LeadingOverpunch, LeadingSeparate, TrailingSeparate,
BinaryMinus}` — WHERE the sign sits — and `SignEncoding ∈ {Ibm[default], Ascii}` — WHICH characters a fused sign
uses. The two are orthogonal, and both tables of both conventions live in ONE place, `ZonedSign`, which the encoder,
the decoder and the NUMERIC class condition all consult (kb/Work PB803; the numeric deep-dive D5 is the full
determination, and `docs/CONFORMANCE.md` DOC-A.1-177 / DOC-A.1-178 are the Annex A.1 rows). Under the `ibm` default: positive `0→'{',1→'A'…9→'I'`; negative `0→'}',1→'J'…9→'R'`.
`PIC S9(3)` +42→`"04B"`, −42→`"04K"`, −150→`"0015}"`, SIGN LEADING −37→`"}37"`. The default with no SIGN
clause is TRAILING overpunch. Under `ascii` (the compile option `--sign-encoding=ascii`) a positive digit is left
alone and a negative digit is digit+0x40: `PIC S9(4)` −1234→`"123t"`, SIGN LEADING→`"q234"`. `--compat gnucobol` makes `ascii` the default
(`CompilerDriver.Options.SignEncodingInForce`).
**The digit image above is not what DISPLAY shows by default** (owner decision PB3467): DISPLAY of a
fixed-point numeric item is ISO §2023:14.9.11.4 GR1's implementor-defined conversion, and the compile option
`--numeric-display decimal|digits` (default `decimal`, at every `--std`) selects it per compiled program, as
`--sign-encoding` selects the overpunch. `decimal` is GnuCOBOL 3.2.0's default form — `PIC 9(5)V99` holding 12.5 shows
`00012.50`, `PIC S9(5)V99` holding −12.5 `-00012.50`, a P scaling's zeros written, the program's decimal separator, a
BINARY-CAPACITY item's container digits — and `digits` is the image of this section. ONE composition
(`DeviceNumber.DisplayDecimal`, `DeviceNumber.cs`) serves the native carriers and the character image;
`OperandCharacters.DeviceImage` is the one entry the DISPLAY emitter asks (every other character use of a numeric item,
MOVE's included, keeps the digit image, §2023:14.9.25.4 GR6). ACCEPT of a
numeric item reads the same form back (`DeviceNumber.ParseDeviceDecimal`, through `AcceptSource.DeviceNumeric`;
docs/CONFORMANCE.md DOC-A.1-1): under `digits` it keeps the digit window of this section. The
survey table and the divergences are `docs/CONFORMANCE.md` item 56.

### 6.5 Numeric-edited formatting

One two-pass formatter,
`CobolEdit.Format(Int128 value, int scale, EditMask mask) → string` (the field's CLR storage is `string`). Covers
`Z * $ + - CR DB B 0 / . ,` fixed+floating insertion, asterisk check-protect, BLANK WHEN ZERO, full-field-blank,
DECIMAL-POINT IS COMMA, CURRENCY SIGN. *(Rejected: .NET format strings — can't express floating
insertion/check-protect/overpunch.)*

### 6.6 Hard problems / edge cases

- MOVE rescale is value-preserving with TRUNCATION rounding (never ROUNDED); a scaled→integer MOVE drops the
  fraction; an unsigned receiver stores the magnitude (§2023:14.9.25.4 GR6d.2 b.; watch `long.MinValue`).
- Comparisons align scales then compare the `Int128` unscaled values; `+0 == −0`.
- IS NUMERIC on a typed numeric field folds to `true` (it can't hold non-digits) UNLESS the field aliases external
  bytes (REDEFINES/file/ACCEPT) — then validate the char image (`NumericImage.IsNumericImage(image, profile)`).
- ON SIZE ERROR is two-phase (ISO §2023:14.7.5 rule 4): (a) intermediate-evaluation error → no receiver changes; (b) per-
  receiver store error → only THAT receiver unchanged; the phrase fires if ANY failed (generated C# accumulates a
  `bool __sizeErr`). A COBOL-85 statement without the phrase continues past a size error (§1985:VI.6.4.2 p3) and nothing reads its outcome, so it emits no flag: each receiver's own try with two empty catches, and an outer try only when the statement evaluates something outside a receiver's try (a materialized initial evaluation: the outer `Try` opens at the first statement that is not a receiver's own guarded store, `Verbs/SizeErrorScope.cs`). The flag is declared where a store reads it: a SIZE ERROR phrase, EC-SIZE checking, a REMAINDER store, an object-property accessor's SET, a debugging section for a receiver's item.
- P-scaling (leading adds to the scale; trailing rounds to the 10^P grid); divide-by-zero → SIZE ERROR
  (`CobolSizeError.ZeroDivide`, never a .NET `DivideByZeroException`).

---

## 7. String operations

### 7.1 Representation + the runtime class

Alphanumeric/national elementary items are `string` at rest; every mutating op takes the value in and returns the new
value; the emitter assigns ONCE: `FIELD = CobolInspect.Replace(FIELD, …);`. **`CobolInspect`
and `CobolStringOps`** (`WiseOwl.Cobol.Runtime.Verbs`) hold the INSPECT/STRING/UNSTRING algorithms.
*(Rejected: `Span<char>` mutable view — `System.String` is immutable; a byte[] scratch — reintroduces the
banned substrate.)* See §14.8 for the `CobolString` and `CobolInspect`/`CobolStringOps` roster split.

### 7.2 The C# mappings

- **Reference modification read:** `CobolString.RefMod(s, leftmost, length)` (1-based; length omitted → to end as
  `-1`); raises EC-BOUND-REF-MOD on out-of-range/zero (unless REF-MOD-ZERO-LENGTH on → `""`).
- **Ref-mod write:** `RESULT = CobolString.SpliceInto(dst, leftmost, length, newSlice)` rebuilds the string, and
  `CharacterArea.StoreSlice` stores in place where the item is held in a character area (§4.2);
  positions evaluated once. Editing is NOT re-applied (spec NOTE 21209).
- **INSPECT** marshals operands into parallel arrays and calls ONE method per statement (per comparison cycle —
  TALLYING/REPLACING share a single left-to-right cycle, ISO §2023:14.9.22.4 GR8). Counters/COUNT route through
  `CobolNum` + `NumProfile` (a counter is NOT initialized, GR11). BACKWARD is a direction of the scan only:
  the patterns still match left to right (§2023:14.9.22.4 GR8 NOTE 2).
- **STRING** writes into the receiver where its characters stand in an area, a cell or a formal's record (§4.2), and otherwise into a working
  buffer seeded from the receiver's current value (GR7: only written positions change); pointer is
  a C# `int` round-tripped via `CobolNum`; overflow when pointer<1 or >len before a char move (GR8). Overlapping
  operands (§2023:14.9.43.4 GR10, Annex A.2 item 60) run IN PLACE, as libcob does (CONFORMANCE.md D-STR1 to D-STR3):
  `StringEmitter` stores the working image into identifier-3 and reads a sender or an identifier delimiter
  again when its transfer begins (a function-identifier is a temporary item, evaluated once up front, D-STR4), but only where `StorageOverlap.MayShareStorage` cannot prove it disjoint
  from identifier-3 and only for a sending after the first; the POINTER is read once and stored last.
  The content of a sending operand is checked (§2023:14.6.13.2) at its own turn and only when a character of it can be moved
  (`CobolStringOps.StringAccepts`, GR8); its identification stays at the start of the statement (§2023:14.6.4 GR7).
- **UNSTRING** uses a per-INTO `UnstringExtract` (earliest delimiter wins, tie→first-listed, one occurrence consumed,
  the matched delimiter's list position returned; two contiguous delimiters → empty extract → space/zero fill via
  `CobolString.Store`/`FixedPointStore.Store`) and, for an ALL delimiter, a `UnstringSkipRun` after that INTO store that
  consumes the contiguous repeats (GR7) over the delimiter and sender as the store left them.
  Overlapping operands (§2023:14.9.48.4 GR18, Annex A.2 item 61) run IN PLACE, as libcob does (CONFORMANCE.md D-UNS1 to
  D-UNS4): `StringEmitter` re-reads the sender and each identifier delimiter before every receiving area after the
  first, but only where `StorageOverlap.MayShareStorage` says a store (INTO, DELIMITER IN, COUNT IN) can reach it; the TALLYING
  item receives its content at the end plus the count, stored before the POINTER item.
- **National (PIC N)** uses the IDENTICAL string helpers with NO surrogate-aware handling — one COBOL char = one
  UTF-16 code unit (ISO §2023:8.5.1.4: "each two-octet code element of UTF-16 is treated as though it were itself a
  character"). C# string indexing IS per-code-unit, so .NET `string` is the exact COBOL national model.

### 7.3 Key decisions

- **Short-circuit `&&`/`||`** for AND/OR.
- **Figurative constants** map: SPACE→`' '`, ZERO→`'0'`/`0L` (by receiver category), QUOTE→`'"'`, **HIGH-VALUE →
  U+FFFF, LOW-VALUE → U+0000, in both classes** (the cross-subsystem settlement — §14.9; owner decision kb/Work R52), ALL "x"
  repeat-to-width.
- **The predefined NULL is an IDENTIFIER, never a figurative constant**. §2023:8.4.3.1.2 lists it as
  identifier Format 8 (predefined-address) and the NULL arm of Format 6 (predefined-object); §2023:8.3.3.6.2's seven
  figurative formats do not include it. The grammar gives it its own rule, `predefinedNull`, carried by
  `nonNumericLiteral` (every operand slot that parsed it while it was a `figurativeConstant` arm still parses it —
  superset parse) and by the SET senders, `callByReference` and `invokeArgument`'s BY REFERENCE arm. It binds to
  ONE node, `BoundPredefinedNull`, produced ONLY by `LiteralOperandBinder.NullAdmittingOperand` in a §2023:8.4.3.10.3 SR1
  context (INITIALIZE REPLACING, a program-prototype CALL / function-prototype activation / method-invocation
  argument, a relation or EVALUATE operand); every other slot binds through `NonNumericLiteralOperand`, which refuses
  it — **COBOL2576**, the one SR1 screen — so a slot nobody thought about is refused by construction instead of
  running NULL as LOW-VALUE. Admission is not acceptance: each context then decides NULL against its other operand
  or formal (the Format-3 relation band, §2023:14.8.2 conformance, INITIALIZE's SET-form category agreement). The
  renderers throw on it outside those contexts. The positions that decode a literal WITHOUT the operand model — a
  constant entry's AS operand, every VALUE clause operand (data item, condition-name, report group; the one
  `ValueOperandReader.IsLiteralValueOperand` predicate, which does not count NULL a literal), a concatenation operand, an
  externalized name — refuse it with the same code and the same text, `PredefinedNullRule.Report`; §2023:13.16.3 SR10's
  class-pointer VALUE screen (COBOL2168) keys on the clause being WRITTEN, so `USAGE POINTER VALUE NULL` draws
  both rules.
- **A string receiver IS a `Place`** (§14.1) — there is no second lvalue abstraction.

### 7.4 Hard problems

Non-alphanumeric/group operands "treated as if redefined alphanumeric of same size" → the materialize/writeback path
(§14.4 whole-group image); numeric source → unsigned digit string (GR4d de-signing). The subscript/ref-mod
discrimination is §3.4's. Overlap (spec-undefined) → deterministic-and-safe via read-once /
single-write-back.

---

## 8. Files

### 8.1 The model

The FD/SD record IS a `record struct` (the record area is a typed field, not a byte buffer). **Every FD has one**,
including the entry §2023:13.4.5.3 SR3 lets you write with NO record description entries: §2023:14.9.30.4 GR6's implied
"alphanumeric group item of the maximum size established by the RECORD clause" is synthesized at bind time
(`FILES_DESIGN` D18), so `FileModel.AreaRecord` is null only for a REPORT file and an FD-less SELECT. The
only bytes are at
the on-disk edge: the generated per-layout image pair (`AsImage()`/`FromImage()`, §8.2) runs only at READ
and WRITE, and the connector writes and reads the image. **CODE-SET is one `CodeSetConversion` applied where the characters cross to or from the
medium.** The control logic (open-mode tables, ISO §2023:9.1.13 status codes, the file-position-indicator +
key-of-reference + duplicate-ordering state machines) is in the connectors, one class per organization over the abstract
`FileConnector` (`SequentialConnector`, `RelativeConnector`, `IndexedConnector`).

```
FD CUST-REC { CUST-ID PIC 9(5); CUST-NAME PIC X(20); CUST-BAL PIC S9(7)V99 COMP-3 }
  → a record struct with a CUST_ID, a CUST_NAME and a CUST_BAL member (§3.2)
    (CUST_BAL is the UNSCALED value; scale 2 = metadata)
```

Generated code reaches a connector only through the static facade `CobolFile` (register, OPEN, CLOSE, READ, WRITE, REWRITE, DELETE, START, status
and end-of-page), by the file's registry key. The key of an indexed access is the RECORD KEY's window in the record sent with the
statement, and of a relative one the RELATIVE KEY item's value.

### 8.2 Key decisions

- **The order of a key is a rule of its description, never the raw order of its stored image.** A SORT/MERGE key is decoded once
  (`SortKeyColumns`: numeric by algebraic value, national by position, alphanumeric by its characters under the key's
  sequence with shorter-operand space-extension); a record key of an indexed file is ordered by its `IKeyOrder`
  (`IndexedKeyOrders`: the bytes where they are in the native order, else `WeightedKeyOrder`). *(Rejected: ordering every key by its
  image's bytes — silently mis-orders COMP/COMP-3/signed keys, whose image is not order-preserving.)*
- **Stores:** line sequential = lines of text; record sequential = a 4-byte little-endian length
  prefix per record (`RecordFraming`) — a variable-length group record's frame also carries its extent table, FILES_DESIGN
  D27 / CONFORMANCE.md §3 D-FRA (v); relative and indexed = one paged store file (`IO/Store/`: B+ trees over fixed-size pages, a page
  cache, a ledger) whose record is the same frame: a relative file is one tree by record number, an indexed file a prime tree and
  one tree per alternate key, whose entry ends in the record's PER-KEY release ordinal for
  duplicate ordering. Nothing is loaded at OPEN or persisted at CLOSE: a statement reads the pages it touches and writes the pages it
  changes. The image is deserialized to the typed record only on hand-back (§15 item 3).
- **The indexed duplicate order is per KEY OF REFERENCE, and the file position indicator is a KEY VALUE.** ISO
  §2023:14.9.30.4 GR26 scopes the release order to "an alternate record key that is the key of reference" and
  §2023:14.9.35.4 GR24a freezes an untouched key's order across a REWRITE, so the release ordinal is a VECTOR — one
  slot per key, slot 0 the prime (assigned at release, never re-stamped, so it doubles as the record's physical
  release order). §2023:14.9.41.4 GR17e.1 puts only a KEY VALUE in the file position indicator, so a START-seeded
  walk enters a duplicate set at the end GR26 names for its direction; the duplicate-set position of a prior READ
  is separate connector state, which is what §2023:14.9.30.4 GR21 rules e)/f) name instead of the FPI. The store
  PERSISTS each record's ordinal vector with the record, and the release mint in its meta page, so the next OPEN and another run
  unit's change keep every key's
  order and every connector's position within a duplicate set.
- **Multiple 01s under one FD (and SAME RECORD AREA) = a discriminated record-area wrapper:** READ deserializes the
  raw bytes into EVERY 01 view; WRITE serializes the named view. This is the file-edge analogue of REDEFINES (ISO
  §2023:9.1.2 NOTE / §2023:13.18.33.4 GR3).
- **SORT/MERGE:** SD record is a typed struct; the sort store holds serialized images; key offsets AND WIDTHS are BYTE windows into the deterministic serialized image, computed at compile time
  (a national position is two of those bytes — §2023:13.18.60.4 GR8, D-N1). Format-2 in-place table SORT operates on the
  typed array directly (the one place the two SORT forms diverge — a typed comparer), over the table's CURRENT
  occurrences only (§2023:14.9.40.4 GR20): `CobolTable.SortInPlace` receives the span the one
  `PlaceBuilder.CurrentOccurrenceCount` model names — an OCCURS DEPENDING data-name-1's count, a
  dynamic-capacity table's `CurrentOccurrences`, a fixed table's whole array. **The subject's
  STORAGE FORM is decided once, by the binder, as `BoundTableSort.Storage`**: a table with
  its own element array is `TableSortStorage.TypedArray` (the structural whole-table path `BuildTablePath(table,
  outer)`, one index for each ENCLOSING table — §2023:14.9.40.3 SR13 with §2023:8.4.2.3.3 SR3, SR5 e), SR6: the subject writes
  the enclosing tables' subscripts, a rightmost ALL standing for its own level; `ReadTableSubjectSubscripts`), and a
  table whose storage is a shared byte area — a REDEFINES class, a record area shared by several 01s, a BASED or
  EXTERNAL record — is `TableSortStorage.SharedArea`: it has no array, so the statement sorts the element NUMBERS
  with the same key comparison (every key read through its own window) and places
  the element images back through the class's windows, every image read before the first write (§2023:14.9.40.4 GR24;
  §2023:13.18.44.4 GR1) — and the managed SLOTS of the element's pointer-class members (a pointer's value is not in the
  bytes, `SlotWindow.MembersOf`) are read with each element and written back by the same permutation,
  one slot per occurrence of every OCCURS level between the element and the member (`SlotWindow.InnerLevelsOf`; a
  dynamic-capacity level at the source element's current capacity). An element holding a
  variable-length component in a cell-backed class (an EXTERNAL element with a dynamic-length item or a
  dynamic-capacity table — `VarGroupWindow`) moves as its §2023:8.5.1.12 component CARRIER rather than its contiguous image,
  which cannot be cut back into components: the element placed back is the element that was read.
  A typed-array table whose KEY has no stored field on the element struct (a member of a REDEFINES view of the
  element) is `TypedArray` with `KeyWindowOuter` set: every key is then read through its window at an element number,
  the NUMBERS are sorted and the elements permuted — one comparer, the member-path form kept for the
  common case. **The record sizes of the files of one SORT or MERGE are ONE screen**, `SortMergePhraseBinder.ScreenTransferRecordSizes`
  over `FileModel.RecordSizeRange` (§2023:14.9.40.3 SR5 / SR11, §2023:14.9.24.3 SR3 / SR12: a variable-length file bounds both ends
  of the other's records, a fixed-length file only the upper one; USING bounded by the SD, the SD bounded by GIVING). **A fixed-length SD's record is the largest record description's** (the implied Format 1,
  §2023:13.18.43.4 GR5a), so a RELEASE of a shorter record description sends the record area's image like WRITE does
  (D-WRT1; `ReleasedRecordEmitter.SentRecord`). **WHICH items may be a key is ONE predicate** — `SortKeyAdmission.Violation(key, rules)`,
 asked of the data description by all three key-naming statements (SORT Format 1 §2023:14.9.40.3
  SR6, Format 2 SR14, MERGE §2023:14.9.24.3 SR4): a key subject to OCCURS (file verbs; Format 2's own is SR14 e) over the walk
  to data-name-2), of class boolean / object / pointer / message-tag, a dynamic-length
  elementary item, a variable-length group or an occurs-depending group item is refused BY NAME, COBOL1757, before
  the record's image or the key's window is asked about. The file verbs read SR6 d)'s "occurs-depending-on data item" as
  including the occurs-depending GROUP (§2023:13.18.38.4 GR8): a key whose length varies cannot be "the same byte positions"
  of SR6 e). The refusal quotes the copy of the rule printed for ITS statement, verbatim (MERGE SR4 d) has a comma before
  "or an item subordinate" that SORT SR6 d) lacks; `cite.py` ignores punctuation, so the goldens `pb1173-merge-key-odo-group`
  and `pb1173-sort-file-key-variable-group` pin each form), and the occurs-depending arm is not edition-gated: it also refuses
  at `--std 85` (CONFORMANCE.md D-SKE). `RecordLayout.OffsetInRecord` tests OCCURS ahead of its REDEFINES-class branch, so a multi-01 SD never
  places a table key at its first occurrence. **The USING and GIVING files are of ANY organization**:
 the as-if OPEN / READ NEXT / WRITE / CLOSE of §2023:14.9.40.4 GR12 / GR15 and §2023:14.9.24.4 GR7 / GR12 run
  through the one runtime file facade, which dispatches to the sequential, relative and indexed connectors, so
  `SortMapIoFiles` admits a relative or indexed file unless its access mode is RANDOM (§2023:12.4.5.5.2 SR1, §2023:14.9.40.3 SR12 /
  §2023:14.9.24.3 SR13). A relative GIVING file's records are relative records 1..n and its RELATIVE KEY item indicates the last
  one returned (GR15 b); an indexed GIVING file is written in the sort's order, which `ScreenIndexedGivingKey` makes the
  prime-key order (§2023:14.9.40.3 SR9 / §2023:14.9.24.3 SR10: first key ASCENDING, on the prime key's bytes). **A key's COMPARATOR is
  selected by the key's CLASS, never by the statement** (§2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 resolve TWO sequences and
  each key takes the one its class names): the bound key carries a `CollatingClass`, the file sort passes it to the
  runtime as `CobolSort.KeyClass` and the table sort picks the comparer's carrier argument from it. A NATIONAL key
  decodes its UTF-16BE byte pairs back to national POSITIONS before comparing (§2023:8.8.4.2.9 compares national
  character positions), and a NUMERIC key decodes algebraically through its own profile (§2023:8.8.4.2.4); a BOOLEAN key
  does not exist — §2023:14.9.40.3 SR6 c) / SR14 c) / §2023:14.9.24.3 SR4 c) refuse it (`SortKeyAdmission`).
- **The SORT/MERGE procedure PHASE lives in the sort store.** A store exists only while its
  SORT/MERGE statement executes (`Init` → `Close`) and belongs to the RUN UNIT that executes it (`RunUnit.SortFiles`;
  ISO §2023:14.6.1: a run unit shares nothing with another but messages, process files and switches, so
  the EC-SORT-MERGE-ACTIVE scan sees only its own run unit's procedures); the emitter marks the INPUT and OUTPUT procedure ranges with
  `CobolSort.EnterProcedure`, `Sort` ends the input phase, and an output-procedure at-end sets the GR3 latch. The
  program's RELEASE and RETURN STATEMENTS render the checked entries `ReleaseStatement` / `ReturnStatement`, which
  test that phase before acting — §2023:14.9.32.4 GR1 EC-FLOW-RELEASE, §2023:14.9.34.4 GR1 EC-FLOW-RETURN, §2023:14.9.34.4 GR3
  EC-SORT-MERGE-RETURN, each an `EcCheckingEmitter.Gates` row whose `StatementRaiseDeclarations.NodeKindRaises` row is the bound RELEASE / RETURN node —
  while the implicit USING release and GIVING return keep the unchecked `Release` / `Return` primitives, because
  each verb's GR1 governs the statement the program writes. With checking off nothing is raised and the statement
  proceeds (a RELEASE with no SORT executing has no store to release to).
- **The sort-merge STATEMENT conditions are raised by the store too.** EC-SORT-MERGE-ACTIVE reads
  the same phase: `Init` raises it while ANY store is in a procedure phase (§2023:14.9.40.4 GR10/GR13, §2023:14.9.24.4 GR8 —
  before the store is touched, so an enclosing statement on the same file survives), `ReleaseStatement` while one is
  in an output phase and `ReturnStatement` while one is in an input phase, ahead of the EC-FLOW-* test
  (docs/CONFORMANCE.md §3 D-SMA). EC-SORT-MERGE-FILE-OPEN is `FileNotOpen`, emitted per file where the rule places it
  — SORT at the start of phase a) for USING and of phase c) for GIVING (§2023:14.9.40.4 GR9), MERGE at statement start for
  both (§2023:14.9.24.4 GR7/GR12) — and only when the name is enabled there. EC-SORT-MERGE-RELEASE is the record-range
  test of `ReleaseStatement` (§2023:13.18.43.4 GR14b/GR19 b), which also slices the DEPENDING ON size itself so no
  reference modification can raise EC-BOUND-REF-MOD first; with the name not enabled the record is released, except at
  COBOL-85, whose RELEASE is unsuccessful outside the range with no checking at all, §1985:VII.3.8.4 GR10 — the binder's
  `BoundRelease.RangeFailsStatement`, read by the runtime) and of the implicit `Release` (§2023:14.9.40.4 GR12b,
  §2023:14.9.24.4 GR7b — the READ size against the SD's range, min 0 for a fixed SD). EC-SORT-MERGE-SEQUENCE is a
  per-stream scan in `Merge` over the SAME key columns the merge compares with, run only while enabled
  (§2023:14.9.24.4 GR6). The statement's body after `Init` is a `try … finally { Close }`, so every way out — including
  a raise the guard disposes of after the unwind — releases the store. `StatementRaiseDeclarations.NodeKindRaises`' SORT/MERGE rows ask
  these names AND the EC-I-O family per USING/GIVING file, which is what arms the implicit transfers'
  `__IoCheckEc` hooks. The disposition is `EcCheckingEmitter.VerbDisposes`: a condition the SORT/MERGE statement itself
  raised is disposed of by the verb (§2023:14.6.13.1.3 GR2 — declarative, then the statement ends, the run unit
  continues). "Itself" is MARKED by the store: `Init`, `FileNotOpen`, the implicit `Release`, `Sort` and `Merge` run
  under an exception filter that sets `CobolFatalException.RaisedBySortMerge` (an EC-LOCALE-* from a locale-collated
  key included), and the SORT/MERGE guard re-throws only unmarked conditions — a RELEASE or RETURN statement's raise
  and a procedure statement's keep the general fatal disposition.
- **The sort-merge store is an EXTERNAL MERGE SORT in BOUNDED MEMORY (`IO/SortWork.cs`).** ⛔ A store
  never holds a whole file: its memory is bounded by a limit independent of the input's size (`WISEOWL_COBOL_SORT_MEMORY`,
  default 128 MiB, GnuCOBOL's `COB_SORT_MEMORY` default; docs/CONFORMANCE.md §3 D-SWK), and what exceeds it lives in
  temporary RUN files (`WISEOWL_COBOL_SORT_TMPDIR`, else the host temporary directory). `Init` takes the statement's key
  descriptors as well as its two GR5 sequences, so the store can order records while the release phase runs. The
  release phase fills one in-memory CHUNK, each record charged its resident estimate (its image, frame and extent
  table, and the decoded key columns the chunk's sort builds); when the next record would pass the limit, a SORT
  sorts the chunk stably (the one `SortKeyColumns` comparison, a tie broken by release order) and writes it as a run,
  and a MERGE appends each USING stream's part of the chunk to that stream's run (a USING file is already ordered,
  §2023:14.9.24.4 GR6). Runs of one level are merged F at a time into one run of the next level (the fan-in F is the limit
  over four 64 KiB read buffers, between 2 and 16), and only CONSECUTIVE runs are ever merged, so the run list stays in
  release order. The sequence phase (`Sort` / `Merge`) sorts or merges in memory when nothing was written, so a file
  that fits pays no disk cost; otherwise the last chunk is written too, runs are merged until at most F remain, and the
  return phase is a k-way merge of them. ⛔ ONE ORDERING RULE for every merge: the lowest key, and on equal keys the
  EARLIEST run. Runs are in release order (SORT) or input-file order (MERGE) and each is stable, so the result keeps
  §2023:14.9.40.4 GR3 a)/b) (DUPLICATES IN ORDER) and §2023:14.9.24.4 GR4 a)/b). RETURN and the GIVING transfer read the merge
  cursor; `Rewind` restarts it, so each GIVING file still receives the whole result. A run file holds each record's
  UTF-16 code units exactly and its extent table with the record type's layout (interned per statement), so a run
  round-trips every image, HIGH-VALUE U+FFFF and a lone surrogate included. The files are opened delete-on-close on
  Windows and unlinked at creation elsewhere, so none outlives its handle, and `Close` (the statement's `finally`)
  releases every one: `SortWork` registers each file in ONE owner set before its first record is written and a merge
  closes its inputs only after its output is complete, so a failure at any point leaves every open file in the set. The incremental sequencing runs under the statement's own mark, so a condition it raises while
  a RELEASE or RETURN statement executes (an EC-LOCALE-* from a locale-collated key) is still the SORT's or MERGE's
  (§2023:14.6.13.1.3 GR2). The bounded chunk is the store's only record collection.
- **The SD/FD record codec IS the generated `AsImage()`/`FromImage()` pair:** for every image-capable
  record — including mixed-usage records with fixed-point BINARY/PACKED leaves, which serialize each such leaf as
  its TRUE BYTES (§14.4: radix-2 two's complement or BCD, width = `PicInfo.StorageWidth`; ISO §2023:13.18.60.4 GR4/GR11
  implementor representation) — WRITE/RELEASE send `AsImage()`, READ/RETURN distribute via `FromImage()`.
  No separate serializer exists (singular-pattern). A signed
  COMP/COMP-3 SORT/MERGE key is decoded from its byte window through the key leaf's own profile, so it orders
  algebraically (negatives before positives; ST108A/ST127A/ST133A/ST134A) — the rule is stated ONCE, in §14.4's
  total rule ("THE SORT/MERGE KEY CONSEQUENCE"), and `FILES_DESIGN.md` D7 is its file-side determination. The
  on-disk width of such a record is the sum of its leaves' storage widths, the form IBM / Micro Focus / GnuCOBOL write.
  Float (COMP-1/2), COMP-5 and INDEX leaves are inside the codec too (R40: the IEEE interchange images,
  the binary image, the 8-byte occurrence-number image); only a pointer/object-reference leaf and a dynamic-length
  or dynamic-capacity item keep a record outside it (`DataItem.IsImageCapable`).

### 8.3 Hard problems / edge cases

Variable-length REWRITE must equal the replaced length (status 44; remember last-read length); the read-position
state machine (READ NEXT after AT END = 46; sequential REWRITE/DELETE without a preceding READ = 43; START =
inclusive FPI); EXTERNAL FDs (§2023:13.18.22.4 GR4a/GR4b/GR5): the connector keys
the run-unit registry by `FileRegistryKey.ExternalFileBand` (`::EXT::`) + externalized-name (= the FD name, GR5; `FileConnectorKey.Of`) instead of the per-program
`PROG::FILE` qualification, so every describer's verbs converge on ONE connector (`CobolFile.Register` keeps an
existing `::EXT::` key — a later describer's activation never clobbers the live connector; CANCEL's `CloseFiles`
skips external connectors, §2023:14.9.5.4 GR8/GR9), and the record area re-bases onto ONE run-unit `ExternalTable` cell
keyed `"FD::" + externalized-name` via the same Tier-B string-canonical machinery WS EXTERNAL 01s use
(`LinkageBinder.cs::CallBindExternalAndGlobal`); FILE STATUS items stay per-program; the GR6
cross-describer check compares each record under its own name (`ExternalRecordDescription.DescribedBy`, INTERPROGRAM_DESIGN). GLOBAL FD inheritance (§2023:13.18.27.4 GR1): ancestors' GLOBAL FileModels merge into a contained unit's `FilesByName`
ONLY (never `Files` — no re-registration/re-qualification/CANCEL-close; the shared FileModel reference keys the
child's verbs to the owner's connector), the GLOBAL FD's records join `LinkageBinder.GlobalRoots` (record-names are global
names → the standard `__outer` ref-bridges), `FileOperandResolution.ResolveRecordName` — the ONE `record-name-1`
operand rule, shared by WRITE §2023:14.9.51.3 SR5, REWRITE §2023:14.9.35.3 SR1 and RELEASE §2023:14.9.32.3 SR1, whose test is
IDENTITY, not containment (`FILES_DESIGN.md` §"The `record-name-1` operand") — resolves a contained WRITE/REWRITE of the owner's
record through the merge, and the I-O status routes to the owner's local status item (§2023:12.4.5.8.4 GR1 NOTE 1). The owner's FILE STATUS, RELATIVE KEY, ASSIGN USING, RECORD VARYING DEPENDING ON and LINAGE items are the FILE's operands, not names the contained program writes (§2023:8.4.5: an implicit reference resolves in the element that holds the clause; §2023:13.18.27.4 GR2 lets a contained program name only the global names): `FileModel.ClauseOperandItems` is the one list, and the roots on it (`DataForests.GlobalOperandRoots`, which also takes the roots a GLOBAL entry's DEFAULT and DESTINATION operands reach) are bridged and placed in the contained unit like a global root and offered as no name (`ContainerGlobals.BridgedRoots`). A file whose FD has no GLOBAL clause but one of whose records is a global name (its own GLOBAL clause, §2023:13.18.27.3 SR1b) is reached the same way below 2002, where `FileOperandResolution.ResolveRecordName` resolves the record to the container's file (§1985:X.4.6.4 GR2; no §2023:14.9.51.3 SR21 before 2002): `GlobalOperandRoots` lists such a file's clause operands and its non-global record roots too, so the contained unit's `PlaceTable` holds a Place for every item its WRITE, REWRITE or RELEASE reads or stores.
A record may be GLOBAL when its FD is not (§2023:13.18.27.3 SR1b): the record-name is visible in a contained program
and its FILE is not, so the container's non-global FileModels are offered under their names (`GlobalDeclarations.LocalFiles`) for ONE
question — `ResolveRecordName` refuses a contained WRITE / REWRITE of such a record by WRITE §2023:14.9.51.3 SR21 /
REWRITE §2023:14.9.35.3 SR3 (COBOL1757), never by the false "not a logical record" arm;
OPTIONAL files (OPEN INPUT missing → 05 + EOF; non-optional missing → 35);
sequential RELATIVE WRITE assigns the next slot and MOVEs it into the RELATIVE KEY field; LINAGE (LINAGE-COUNTER,
page reset/overflow, footing area, END-OF-PAGE). After each I/O verb the compiler stores the connector's status into the FILE
STATUS item then branches AT END / INVALID KEY on the first char (1 at-end, 2 invalid-key, 3/4/7/9 fatal → a USE
declarative). READ INTO → Read + a typed group MOVE (receiving uses MAX length for ODO records — ST146A).

---

## 9. Interprogram (CALL / cross-program data)

### 9.1 The ONE carrier

`ManagedPointer` (`Control/ManagedPointer.cs`) serves BY REFERENCE args, LINKAGE items,
USAGE POINTER, ADDRESS OF, BASED, ALLOCATE/FREE, SET ADDRESS OF — honoring the singular-pattern rule. Its typed form
`ManagedPointer<T>` has two construction modes, and `ManagedPointer.Null` is the null state:

```csharp
// accessor-over-native-field (the common case — WORKING-STORAGE stays native, zero boxing):
ManagedPointer<long>.OverField(() => WS_X, v => WS_X = v)
// standalone cell (LINKAGE / BY CONTENT copy):
ManagedPointer<long>.Cell(5L)
```

> **DATA-POINTER carrier (the ALLOCATE backing).** DATA-POINTER
> VALUES are a third concrete carrier, `CellPointer(StorageCell, byteOffset)` — a window position inside ONE
> shared character-storage cell (`StorageCell` = the Tier-B `CharacterArea` lifted onto the heap; EXTERNAL
> records, ADDRESS-OF-taken items, and ALLOCATEd areas all use it). WHY not the closures: an accessor pair has
> no address identity for §2023:8.8.4.2 STRUCTURAL pointer equality (two independent `ADDRESS OF X` must compare
> EQUAL) and no byte offset for §2023:14.9.39 Format-10 arithmetic. `OverField`/`Cell` stay exactly what they are —
> the CALL-ABI carriers.

Crucially the carrier does NOT box WORKING-STORAGE: an ordinary `01 WS-X PIC 9(4)` stays a native `long`; a carrier
is built ONLY at a call site as an accessor over the caller's native field, so DISPLAY/MOVE/arithmetic keep zero
indirection. *(Rejected: a parallel second carrier type — violates singular-pattern; making every aliasable item itself
a heap cell — the byte-State sin in new clothes; C# `ref` everywhere — can't be stored in a LINKAGE field,
re-pointed by SET ADDRESS OF, or crossed over the uniform CALL ABI; a carrier over `(byte[], offset, length)` — the byte
substrate.)* **`OverField` is built FROM a `Place`'s read and write** — so it is not a third lvalue mechanism (§14.2).

### 9.2 One calling convention

- **Uniform ABI** for every COBOL CALL, in one assembly or across several: `ICobolProgram.Call(CobolArg[] args, CobolArg? returning)`, reached
  through the run unit's `ProgramTable.CallProgram`. A `CobolArg` is the passing mode (`CobolPassMode`), the carrier and the facts of the
  argument the conformance checks and the adapters read. The callee maps positionally onto LINKAGE items
  (`CobolArgAdapt`), and RETURNING is one more carrier, landed after the call.
- **A typed host entry** for a .NET caller: a generated static class per program and function with typed parameters
  (`docs/rearchitecture/DESIGN-external-repository.md` §4.3), over the same activation.
  *(Rejected: typed signatures as the CALL convention — a dynamic CALL has none to bind; trailing-scratch-buffer RETURNING — a byte ABI.)*

### 9.3 Program model + state matrix

Each program → its own **instantiable** (non-static) C# class; a contained program's class stands beside its container's; a compilation group → one
assembly, whose first program is the entry. State→storage: plain → instance fields on a cached instance (last-used); INITIAL →
a fresh instance each activation; RECURSIVE program or function → a fresh instance per activation over one shared object that holds
its WORKING-STORAGE; LOCAL-STORAGE → re-init
per activation; EXTERNAL → one run-unit cell per name (`ExternalTable`, not reset by CANCEL); GLOBAL → field on the outer
class, which the contained programs' classes reach through the container's instance; LINKAGE → carrier-bound (never initialized); CANCEL → a fresh instance on the next CALL.

### 9.4 Hard problems / edge cases

- **BY REFERENCE category mismatch** (arg `PIC X(4)` seen as formal `PIC 9(4)`) is the ONE sanctioned transient-byte
  boundary: the callee's adapter (`CobolArgAdapt`) decodes and encodes the argument's character image; same-category (the common case) is
  typed.
- **Group BY REFERENCE:** the carrier round-trips the WHOLE struct per access (a value type; a closure copies on
  read) so subordinate mutations propagate as a unit; OCCURS args pass the `T[]` reference directly.
- **Args evaluated once at CALL time** (§2023:14.9.4.4 GR3a): capture subscript/ref-mod into locals BEFORE building lazy
  carriers.
- **GOBACK in a called program = the return to its activation entry** (§5.3 / §14.5); a method's is the same mechanism with
  `MethodReturn`.
- Transitive passing mode (default BY REFERENCE; a phrase applies to all following args); OMITTED → `Null` carrier;
  EXTERNAL survives CANCEL; COMMON callable by siblings; a managed ref cannot serialize to stable bytes (reject
  pointer-to-file / REDEFINES-pointer-as-bytes as undefined).

---

## 10. OO

### 10.1 The model

ONE real C# class per CLASS-ID (`public class Foo : CobolObject` or `: Base`), beside the program classes; instance fields per OBJECT data item; real C# methods per METHOD-ID; INVOKE → a real virtual
call. The binder checks conformance itself, by the clauses (`Oo/OoClassTable.cs`: class → method → {param modes,
return}), and the .NET type system carries the virtual dispatch. *(Rejected: a per-instance byte-array state
model — owner-locked out.)*

`CobolObject` is a runtime base class (every COBOL class derives from it directly or via its `INHERITS` chain) — a
single reflection-free home for universal/dynamic dispatch and NULL/`IS class` semantics
(AOT/WASM-safe). *(Rejected: derive from `System.Object` — universal dispatch then needs reflection.)*

### 10.2 Storage scopes

OBJECT-para WORKING-STORAGE → **INSTANCE** fields; a method has no WORKING-STORAGE (refused by COBOL1519, ISO §2023:13.5.3 SR1); METHOD LOCAL-STORAGE → C# locals
(re-init each call), and so is every compiler temporary of a method's statements (`OoMethodBinding.Temporaries`), because a method is always recursive
(ISO §2023:9.3.4) and its object's members are shared by the activations; LINKAGE → method parameters; a method-local name SHADOWS object data. FACTORY → the
class's factory object, a class of its own (`__FACTORY_C`) with one instance per run unit.

### 10.3 INVOKE + attributes

`Class "New" RETURNING o`→`o = (C?)__FACTORY_C.__Instance.__New()` (New is the standard class BASE's factory method,
§2023:16.2 — present only in a class that INHERITS FROM BASE, COBOL2448 otherwise; its creation step is the generated
ctor: base ctor first, then VALUE-init own instance fields — OO deep-dive D4); `obj "M"`→`obj.M(args)` (virtual); `SELF "M"`→`this.M()` (virtual — runtime-class dispatch,
§2023:8.4.3.8.4 GR2); `SUPER "M"`→the inherited method's body (docs/OO_DESIGN.md); `Class "M"` (non-NEW)→a call of the factory object's method; dynamic/universal (method-name in a data
item, or a universal `CobolObject?` receiver)→`recv.__CobolInvoke(…)` (a per-class switch — reflection-free).
Methods are `virtual` by default (COBOL forbids implicit hiding, §2023:11.7 SR4a → never emit C# `new`); OVERRIDE→
`override`; FINAL→`sealed override`; ABSTRACT→`abstract`. BY REFERENCE → the §9.1 carrier; RETURNING → C# return value. **Parametric polymorphism is DECLINED, not
merely deferred** — an OPTIONAL element (ISO **§2023:9.3.5.3**, rule 7 "Parametric polymorphism is an optional feature in
this Working Draft International Standard"; Annex **A.4.10 item 3**) whose support Wise Owl COBOL does not claim: a duplicate
method name in one class is refused BY NAME with `COBOL0822`, naming the facility and its A.4.10 item. (`PIC 9(4)`/`PIC 9(8)`
both map to `long`, so two methods of one class would collide in the emitted type anyway.) Two methods of one name in different
classes of a lineage are not the option: docs/OO_DESIGN.md "Method resolution".

### 10.4 The method return

**GOBACK in a method ≠ STOP RUN.** Throwing `StopRun` for BOTH — inside a method — would unwind past the INVOKE
caller and drop the RETURNING value. The §5.3/§14.5 model holds: GOBACK/
EXIT METHOD → **the element's return, `ElementReturn.Returned` up frames that test for it, else `MethodReturn` caught at the method's
entry**, which then returns the RETURNING value; STOP RUN keeps throwing the run-unit `StopRun`. A bare C# `return` is
WRONG here for the identical reason it is wrong at program level (§14.5): a method has its own dispatch loop (`__MDispatch`) and
paragraphs, so GOBACK can sit inside a PERFORM (a recursive dispatch within the method), and a `return` would
exit only the innermost dispatch, not the method.

### 10.5 Hard problems / edge cases

Multiple class inheritance (`INHERITS FROM {name}…`) — .NET has only single inheritance, so the class derives from one class of
its lineage and the other inherited definitions are copied into it (§18 item 18; docs/OO_DESIGN.md);
INVOKE on null → EC-OO-NULL (guard before the call). Object GROUP/OCCURS data → per-instance `record struct`/array, laid out as
PROGRAM data is.

---

## 11. Conditions & exceptions

### 11.1 Two code shapes

(1) Conditions are PURE side-effect-free boolean expressions (`ConditionRenderer`) so they compose
into `if`/`while(!(…))`/`?:`/EVALUATE arms. The grammar's rule cascade (Or→Xor→And→unary→primary)
already encodes COBOL precedence NOT > AND > XOR > OR — preserved by construction. (2) The EC exception model is
stateful runtime + emitted guards that appear ONLY when a program uses the feature — **EC checking is OFF by default**
(ISO §2023:14.6.13.1.1), so the typed-native fast path emits zero exception scaffolding in the common case.

### 11.2 Key decisions

- **Fully parenthesize every emitted binary boolean node** (`(a && b)`, `(a || b)`, `(a ^ b)`): C# precedence has `^`
  binding TIGHTER than `&&`/`||`, which does NOT match COBOL AND > XOR > OR — explicit parens make grouping match the
  parse tree.
- **Short-circuit `&&`/`||`** (§7.3).
- **EVALUATE → chained if/else-if** (§5.3).
- **Level-88 → a test of the live parent value** at each use (§3.5); SET cond TO TRUE
  moves the first VALUE; SET TO FALSE moves the WHEN SET TO FALSE literal (§2023:14.9.39.4 GR6/GR7 — ONE store path
  with a `ToTrue` selector; COBOL2049 when the FALSE phrase is absent, COBOL2048 when §2023:13.18.63.3 SR27
  makes literal-4 a TRUE value).
- **Class conditions** run over the character image via the `CobolClass` runtime; for a numeric item held as its value,
  IS NUMERIC folds to `true`, and one stored as its image (§3.2) has the image validated. ALPHABETIC is the closed
  Latin set `{A-Z,a-z,space}` (ISO §2023:8.8.4.4) — NOT `char.IsLetter`.
- **Conditional phrases (ON SIZE ERROR / AT END / INVALID KEY / ON OVERFLOW / ON EXCEPTION) are ALWAYS active when
  written** and do NOT require `>>TURN`; `>>TURN` is resolved at COMPILE time (a `TurnState` walking the procedure
  division) and decides WHETHER an EC guard is emitted at all — OFF compiles to nothing.
- **USE…EXCEPTION/ERROR declaratives** → pc ranges + a compile-time selection keyed (EC/file/open-mode); the
  declarative is a pc range run by the generated `__RunUse`, which turns a RESUME's `ResumeSignal` into the
  `DispatchResult` the raise site reads (`Normal` fell off the end, `ResumeNext` RESUME NEXT STATEMENT, `NoHandler` none,
  `HandledNonfatal` handled nonfatal, `≥0` RESUME AT pc — the conditions deep-dive's "declarative dispatch-result protocol").
- The exception-checking **PERFORM…WHEN** form (M2) is the one place a real C# `try/catch` is used; RAISE/RESUME and
  fatal/nonfatal termination are runtime calls (`ExceptionEngine.Set` and the declarative dispatch; an unhandled fatal EC → `CobolFatalException`
  caught at `Main` → nonzero exit).

### 11.3 EC runtime

`WiseOwl.Cobol.Runtime.Exceptions`: `ExceptionCatalog` (generated from ISO Table 13 — level-3→level-2→EC-ALL hierarchy +
fatality), `ExceptionEngine` (last-exception register, EXCEPTION-OBJECT, file/location/statement),
`CobolFatalException`, and `DispatchResult`, the answer of the generated declarative dispatch.

### 11.4 Hard problems / edge cases

NEXT SENTENCE ≠ CONTINUE (labeled-block + goto, §5.3); IS NUMERIC sign-image validity (overpunch/separate); NOT
POSITIVE = ≤0 (includes zero); abbreviated combined conditions (expand subject+operator); ON SIZE ERROR leaves the
receiver UNCHANGED, ROUNDED before the size test (§6.6); whole-group comparison needs the §14.4 image facility.

---

## 12. Intrinsics, special registers & misc surfaces

### 12.1 Intrinsic catalog (the graded spine)

ONE declarative `IntrinsicCatalog`: function → {ISO §2023:15.2
function-type, result category, arity (fixed/optional-trailing/variadic), per-arg category}, and one `FunctionRecipe` per function for
its lowering (`FunctionRecipes`). §2023:15.2's six types ARE the return-type column, mapped to the substrate:

- **a numeric or integer function → the carrier `FunctionCarrierLaw` chooses** from the columns its row declares, the carriers of its
  arguments and the arithmetic mode: the `Int128` value at a scale, the exact wide forms (`CobolWide`, `CobolExact`), the SDIDI
  (`CobolDec`) or `double`; the value flows straight into the store with the receiver's ROUNDED;
- **alphanumeric/national (UPPER-CASE, LOWER-CASE, REVERSE, TRIM, CONCAT [§2023:15.18, 2023 — CONCATENATE is NOT an
  ISO function at any edition], SUBSTITUTE, CHAR, NATIONAL-OF, DISPLAY-OF, date strings) →
  `string`**; **boolean (BOOLEAN-OF-INTEGER) → `string`**, one character per boolean position (§3.2).

Runtime homes: one type per family of §15 in `Intrinsics/` (`NumericFunctions`, `StatisticalFunctions`, `FinancialFunctions`, `TrigonometricFunctions`, `SelectionFunctions`, `NumvalFunctions`, `TextFunctions`, `ConversionFunctions` and `DateTimeFunctions`). An out-of-domain argument raises EC-ARGUMENT-FUNCTION with a default result; ORD-MAX/ORD-MIN tie = first.
MAX/MIN are category-polymorphic (resolved by arg category at the call site);
`table(ALL)` expands to the variadic arguments; **FUNCTION LENGTH folds at compile time from PIC
metadata** where the length is fixed (and is kept distinct from BYTE-LENGTH, which counts *bytes*).

### 12.2 Special registers

The registers are the ones the standards describe: the DEBUG-ITEM family of the 1985 debug module and EXCEPTION-OBJECT, each a synthesized
`DataItem` view over run-time state (`ImplicitRegisters`); the CAPACITY register of a dynamic-capacity table; the report section's sum
counters; and LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER, bound as counter references (`CounterResolver`). They are resolved before ordinary
name lookup. RETURN-CODE, a nonstandard extension, is a `DataItem` view over the run unit's exit status (`ReturnCodePlace`), resolved AFTER ordinary name
lookup, so any declaration of the name hides it. LENGTH OF, another, is the fold of FUNCTION BYTE-LENGTH (`LengthBinder`). The other vendor registers (TALLY,
SORT-RETURN, WHEN-COMPILED outside FUNCTION) are not provided: a name no entry declares is COBOL1639, and `docs/manual/migrating.md` gives the standard
spelling of each use.
**The run-unit exit code is ONE canonical field** (`RunUnit.ExitStatus`) — written by the STOP RUN /
main-program GOBACK **WITH {NORMAL|ERROR} STATUS** phrase (§2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10). It is the RUN UNIT's state and writes no process-wide cell: a status set by a separately-compiled
CALLed module crosses the assembly boundary because every module of the run unit writes this one shared field (STOP
RUN terminates the whole run unit from anywhere — the delivery cannot live in the main group's generated `Main`,
which never sees the sibling module's parse tree), and the one boundary that IS the process,
`ProgramTable.RunModule` (the generated `Main`'s single statement), writes it to `Environment.ExitCode` once, when the
run unit has ended; a host that embeds a run unit (its generated host entries, inside or outside `RunUnit.Run`) never has its own exit
code rewritten and receives an ended run unit's status in `RunUnitEndedException` (DOC-A.1-167). A cross-subsystem contract (§14/§15); the DISTINCT RETURNING/GIVING activation
result does not feed it — decision 20.

**What the runtime keeps per process.** Run-unit state is on the `RunUnit` object and nowhere else, so any number of run units run in one process, together or in
turn; one run unit executes on one logical thread, and its members take no lock (the manual's run-units page states the contract to a host). A static of the
runtime is one of four things, and each is safe under concurrent use:
- a cache of a pure function of its key: the collators, order vectors and tailoring tables, the locale, monetary and time facts, date-time formats, checking
  profiles, group geometries and the metadata of module files (concurrent or weak tables);
- an identity that has to differ between run units: the bases of pointer images (`PointerImage`), the blocks of message tags (`SlotImageTable`), the collation
  generation;
- a record of what the process has: the modules loaded and those stood in for (`ModuleStandIns`, `SiblingAssemblies`), the run units that owe an ending at
  process exit, the open `RecordWriter`s and the screens released where a signal ends the process (`UnwoundlessEnds`), the encoding of the standard streams, the notices already written, the session of each terminal;
- a scratch cell of the thread, read before the thread does anything else (`CobolTable`'s discarded slot), or the thread's own stack floors (`ActivationStack`).

Generated code has only `static readonly` profiles and tables; every COBOL item is in an object of the run unit. `RunUnitStateDriftTests` holds that a new run unit
is fresh in each member, and `RunUnitScopeHostTests` that run units active together share nothing.

### 12.3 Smaller surfaces

- **Figurative constants** = context-materialized sentinels resolved at each use site against the ASSOCIATED
  operand's category+width (§2023:8.3.3.6.4 GR2, whose NOTE 1 makes a comparison an association exactly as a MOVE is;
  GR3 b/c is the complementary length-unspecified branch — one character, or literal-1's length); HIGH/LOW-VALUE
  per §14.9. The sizing itself is ONE function, `CobolString.FigToWidth`: the VALUE-clause and fixed-receiver
  sites fold it at compile time through `EmitText.RepeatToWidth`, and a RELATION CONDITION sizes at runtime
  through `CobolString.CompareFig` / `ThruMemberFig`, because there the associated operand may be a reference-modified item
  (§2023:8.4.3.3.4 GR5 — the unique data item's own positions) or a function result, whose character-position count is
  not a compile-time property of any PICTURE. The native-sequence arm of those two carriers does not
  build the sized string: it walks the same rule's characters in place (`SizedOperand`, position i is
  `seed[i % seed.Length]` for i < max(width, 1)) and answers exactly as `FigToWidth`'s
  materialized string would; the collating-sequence arms still read the materialized form.
- **INITIALIZE** = a compile-time tree-walk to per-elementary typed stores (default/VALUE/REPLACING; FILLER skipped;
  OCCURS → a for-loop). §2023:14.9.20.4 GR4's "series of implicit MOVE or SET statements" is expanded at BIND time, and
  the lane keeps the standard's TWO rules apart: `Qualify` answers GR5c ("is this a receiving-operand, and WHY")
  and `SenderFor` answers GR6, whose three arms are keyed on that answer.
  **The §2023:14.9.20.3 OPERAND SCREENS are asked where the operands are resolved, and three of the four are ROUTINGS
  rather than checks**. SR7 — "the data item referenced by identifier-1 is the receiving operand" —
  is a consequence, not a designation: identifier-1 therefore resolves through `ReceivingOperandBinder.ResolveReceiving`,
  the ONE receiving chokepoint, and collects every receiving-operand prohibition living there (a CONSTANT RECORD's
  content §2023:13.18.15.3 SR2, a constant-name §2023:13.10.4 GR1, LINE-COUNTER, PAGE-COUNTER, the OCCURS DYNAMIC CAPACITY
  register, and an unimplemented receiver shape) so the NEXT prohibition is free. SR4's MOVE half —
  "a MOVE statement with identifier-2 or literal-1 as the sending item and an item of the specified category as the
  receiving operand shall be valid" — is asked of **`MoveTable16`, the one home of the whole MOVE
  validity question** (§2023:14.9.25.3 SR1's sending half, SR6, SR7, SR8, SR9 and SR10's Table 16), over
  `InitializeCategories.Table16Receiver`, which is the category-name's Table-16 receiving position; the rule needs
  no receiver walk because its receiving operand is the CATEGORY.
  **A THIRD STATEMENT ASKS THE SAME QUESTION OVER TWO DATA ITEMS, so the home has a composite item-keyed entry**:
 §2023:14.7.6 GR2 — "In a MOVE statement, at least one of the data items is an elementary data
  item and the resulting move is valid according to the rules for the MOVE statement" — makes MOVE / ADD /
  SUBTRACT CORRESPONDING's pairing decision the MOVE statement's own validity, with no bound operand in hand (none
  exists for a pair until after the decision) and, crucially, NO DIAGNOSTIC: a pair whose move would be invalid
  simply does not correspond. `MoveTable16.DataItemRefusal(sender, receiver)` is that question in SR order — SR8,
  then SR9, then SR10's table — and `CorrespondingBinder.CorrRule2MoveValid` is ONE call to it, so the next MOVE
  syntax rule reaches CORRESPONDING without an edit. Its two constituents are each written once and read twice:
  `ShapeRefusal` has an item-keyed overload that the bound-operand entry DELEGATES to (SR7/SR6 stay at the bound
  entry, since a data item can never be a figurative constant), and `VariableLengthRefusal` is SR9's relation,
  framed for the written MOVE by `MoveBinder.MoveCategoryLegality` — which keeps only the MOVE statement's framing
  (which operand shapes unwrap to a data item, and COBOL1931) and still reads the ONE
  `VariableLengthCompatibility` module. Asking Table 16 ALONE would be wrong, because SR10 governs only
  "all other cases not described in Syntax rules 8 and 9". SR4's SET half is
  `CheckInitializeReplacingSetCategoryAgrees`, and every category-name is
  screened by exactly one of SR4's two paragraphs. SR1 (identifier-1's class) is one predicate over the one
  §2023:8.5.2.1 Table-2 classifier — class INDEX is the single exclusion — written as its OWN screen because GR5a1's
  exclusion of an index item *contained in* identifier-1 is a different rule that must keep its silence. SR5's
  RENAMES check runs on the RESOLVED item. §2023:14.9.25.3 SR5's figurative→numeric prohibition is asked with SR4's MOVE half
  (`INITIALIZE … REPLACING NUMERIC DATA BY SPACE` is COBOL2031).
  A receiver whose category
  is one of GR4's five — data-pointer, function-pointer, message-tag, object-reference, program-pointer — takes the
  implicit **SET** rather than the MOVE path: `InitializeSetNull` for GR6a1/GR6a2 and GR6c's NULL rows,
  `InitializeSetFrom` for GR6b's `SET receiver TO identifier-2`, each rendered exactly as the explicit SET statement
  renders that operand pair. A GR6b `InitializeSetFrom` is held to the SET rules of its RECEIVING OPERAND, asked at
  the receiver: `PointerStoreScreen.ScreenImplicitSet` applies §2023:14.9.39.3 SR19 (restricted data-pointer),
  SR20 (function-pointer signature), SR22 (restricted program-pointer, §2023:13.18.60.4 GR25) and SR12 (an object
  reference's class) per elementary receiver, because `INITIALIZE g REPLACING PROGRAM-POINTER DATA BY x` reaches
  every program-pointer of `g`, each restricted on its own; the phrase-level check (SR4) only sees the category.
  **A VALUE-phrase receiver a MOVE would transform stores the VALUE recipe's image**: GR6 a) 3.'s
  sending-operand "produces the same result as the initial value of the data item", and for an alphanumeric-edited,
  national-edited or numeric-edited receiver, or a JUSTIFIED one, the MOVE of the raw literal would edit, right-align or
  blank what the VALUE clause did not (§2023:13.18.63.4 GR7/GR8, §2023:13.18.63.3 SR11): `PIC XXBXX VALUE "AB CD"` would become
  `AB  C`. Those receivers (`InitializeBinder.ValueIsNotAMoveResult`) bind an `InitializeStoreValue`, which
  `InitializeEmitter` renders through `DataEmitter.ValueOf` — the ONE §2023:13.18.63 recipe the declaration, a
  report field and `SET condition-name TO TRUE` already share. Every other receiver keeps the MOVE of
  `InitializeValueOperand`.
  **`category-name` IS A SET, not a word**: §2023:14.9.20.2's figure encloses THIRTEEN category names in
  a brace carrying CHOICE INDICATORS, so §2023:5.2.6.4 makes a category-name one or more of them, each at most once —
  `REPLACING NUMERIC ALPHANUMERIC DATA BY …` is conforming COBOL-85 source. `InitializeCategorySet` (a bitmask over
  `InitializeCategory`) is that set, so §2023:14.9.20.3 SR6's "the same category shall not be repeated in a REPLACING
  phrase" and §2023:5.2.6.4's "only once" are ONE check over ONE accumulator, and the fourteenth word would be one enum
  member. The `{ALL | category-name}` before TO VALUE is a plain BRACE — mandatory (§2023:5.2.6.3), COBOL1981 when
  omitted; `TO` and `THEN` are optional words in both phrases (not underlined). The eight post-85 category names are
  gated per word at the edition §2023:8.9 reserves the word (`initialize-category-2002/-2014/-2023`).
- **SET** = dispatch by target kind (index→long, pointer→`ManagedPointer`/NULL, switch→bool, cond-name TO TRUE→store
  the 88's first VALUE).
  **Format 15 (numeric-content, §2023:14.9.39.2, 2014) is a STATEMENT SURFACE OVER AN EXISTING COMPUTATION, not a new
  value calculator**. `SET CONTENT OF x … TO FARTHEST-FROM-ZERO / NEAREST-TO-ZERO` names exactly the
  quantity §2023:15.43/§2023:15.58/§2023:15.83's HIGHEST-/LOWEST-/SMALLEST-ALGEBRAIC name — Annex D.32 says so outright — so the
  extremes live in **ONE evaluator, `AlgebraicRanges.Of`** (`Binding/Model/AlgebraicRange.cs`), and both surfaces read it;
  the `AlgebraicRange` record carries `Farthest` / `FarthestNegative` / `Nearest` / `Zero` because the two surfaces
  select *different* members of the same computation (an unsigned item's LOWEST-ALGEBRAIC is 0, but its
  FARTHEST-FROM-ZERO SIGN NEGATIVE is its magnitude negated). The whole statement folds at BIND time to one store
  per receiver: a numeric literal through the ONE MOVE path for GR32/GR36, and a bit-exact carrier write for
  GR33–GR35's infinity and NaNs, whose encodings and A.1 item 176 payload live in `IeeeSpecials`. The
  IN-ARITHMETIC-RANGE clamp compares against `ArithmeticModes.IntermediateExtremes`, the extremes of the
  mode's intermediate data item, which the IN-ARITHMETIC-RANGE class test and RV1 of the ALGEBRAIC functions read too.
- **ACCEPT/DISPLAY system sources** = the `AcceptSource` runtime with an INJECTABLE clock (`IClock`; DATE/DAY/TIME/DAY-OF-WEEK/
  YYYYMMDD/YYYYDDD; DAY-OF-WEEK remap `((int)DayOfWeek + 6) % 7 + 1` = 1=Mon..7=Sun) + console UPON SYSOUT/SYSERR.
- **SPECIAL-NAMES implementor system-names** (§2023:12.3.7.3 SR8; A.1 items 189/190/191) = ONE table,
  `WiseOwl.Cobol.Editions/ImplementorNames.cs` (kb/Work PB862): each row is a name, its ONE type (§2023:8.3.2.3.1 — device / feature /
  switch), a device's input/output capability and a feature's WRITE ADVANCING rule. Both walkers of the
  switch-name/feature-name/device-name entry — `SpecialNamesBinder.BindImplementorNameEntry` (switch mnemonics + status
  condition-names) and `Procedure.MnemonicRegistry` (the per-unit mnemonic map, OO scopes included) — classify
  through ONE reader, `ImplementorNameEntry`; an unavailable name is COBOL2241 at the declaration. The mnemonic
  map's value is the ROW, so every use is decided by the name's KIND: ACCEPT/DISPLAY (`MnemonicDevice`, SR7 +
  capability, COBOL0817), SET (switch only, §2023:14.9.39.3 SR5), WRITE ADVANCING (feature only, §2023:14.9.51.3 SR16,
  COBOL2243 — C01 = the PAGE advance, CSP = zero lines). A new name is a ROW, and docs/CONFORMANCE.md §7 and the
  diagnostic text restate the table. The entry's SHAPE (a required
  continuation; ON/OFF in either order, each once) is the grammar's.
- **ALPHABET/CLASS/CURRENCY/DECIMAL-POINT IS COMMA** = a SPECIAL-NAMES config object threaded into emit (mostly
  compile-time); CURRENCY SIGN is a SET (symbol → string, r25's implied '$' included) whose per-picture string
  travels on `PicInfo.CurrencyString` — `NUMERIC_DESIGN.md` D4's edge-case list carries the model.
- **The SCREEN SECTION** is built and claimed (Annex A.4.2): its design is
  `docs/rearchitecture/DESIGN-screen-facility.md` — a screen item is a description whose transfers are the MOVE and
  NUMVAL the compiler already binds, one runtime engine per screen record, a virtual screen and an `ITerminal`.
  **JSON/XML GENERATE/PARSE** is no ISO facility and is not provided (§18 item 6).
- **REPORT WRITER**: the deep-dive
  is `docs/REPORT_WRITER_DESIGN.md` — the `CobolReport` engine, compose-at-presentation lines, the
  LINE-/PAGE-COUNTER registers, CONTROL/SUM, USE BEFORE REPORTING.

---

## 13. The runtime (`WiseOwl.Cobol.Runtime`) — consolidated surface

The generated C# calls a small set of runtime classes (the roster is settled in §14.8):

| Class | Responsibility |
|---|---|
| `CobolNum` | the Int128 carrier arithmetic: `Rescale`, `Divide`, `Compare`, `Position` |
| `CobolWide`, `CobolExact`, `CobolDec` | the exact forms past `Int128`, and the standard intermediate data item (§6) |
| `FixedPointStore` | the store in a receiver: `Store`, `TryStore`, `StoreOrRaise` |
| `NumericImage` | the bytes of an item: `FormatImage`, `ParseImage`, `IsNumericImage` |
| `ZonedImage` | the DISPLAY image: `FormatDisplay`, `ParseDisplay`, `RetainSign` |
| `NumericText` | the text of a value no item describes: `FormatFunctionText`, `GroupDigits`, `FromAlphanumeric` |
| `DeviceNumber` | the form a device shows: `DisplayDecimal`, `ParseDeviceDecimal`, `DeviceFunctionText` |
| `CobolEdit` | numeric-edited formatting (`Format(value, scale, EditMask)`) |
| `CobolString` | single-string ops: `Store`, `Compare`, `RefMod`, `SpliceInto` |
| `CobolInspect`, `CobolStringOps` | multi-operand INSPECT (`Tally`/`Replace`/`Convert`) and STRING/UNSTRING (`StringTransfer`/`UnstringExtract`) |
| `CobolClass` | class-condition predicates (`IsNumeric`/`IsAlphabetic`/`IsAlphabeticUpper`/`IsInClass`) |
| `NumericFunctions` … `DateTimeFunctions` (`Intrinsics/`) | the FUNCTION library, one type per family |
| `AcceptSource` | ACCEPT system sources (injectable clock) |
| `ManagedPointer`/`ManagedPointer<T>` | the ONE managed-reference carrier (§9.1 / §14.2) |
| `CobolFile` over `FileRegistry` and `FileConnector` | files (§8) |
| `StopRun` / `ProgramReturn` / `MethodReturn` / `CobolFatalException` / `ExceptionCatalog` / `ExceptionEngine` | control-flow + EC signals (§5/§11) |
| `NotImplementedCobolFeatureException` | the loud-failure runtime guard (§1.4) |

Cross-subsystem runtime constants: the **storage-byte law** (`StorageByte` — byte 0xFF ↔ U+FFFF, every other byte k ↔ U+00kk) is the ONE
lossless 8-bit byte↔char carrier (files, REDEFINES images, whole-group image — §14.4/§14.9); the fixed-record file medium is its
ISO/IEC 8859-1 channel (`FileCharacterSet`), and a LINE SEQUENTIAL file is UTF-8 (D29).

---

## 14. CROSS-CUTTING CONSISTENCY (the reconciliation pass)

This section is the reason the SSOT exists. Where two subsystem designs picked different answers, the **loser is
named**.

### 14.1 ONE lvalue model: `Place` (used identically by every consumer)

`Place` (§3.3) is the universal typed-lvalue. Its one read and one write (`PlaceTree`) are consumed identically by:
**MOVE**, **arithmetic** (the write of `FixedPointStore.TryStore`'s result), **INSPECT/STRING/
UNSTRING** (the write of what `CobolInspect` or `CobolStringOps` made of the read), **files** (`READ INTO` = the read + a typed group MOVE;
`WRITE FROM` = a MOVE + the write), and **CALL/INVOKE BY REFERENCE** (`ManagedPointer<T>.OverField` over the two).
**Named losers:** a separate lvalue per verb family, and an `(Area,Offset,Length)` location (it IS the byte substrate).

### 14.2 The CALL-by-reference carrier is built FROM a Place (one carrier, one lvalue)

`ManagedPointer<T>` (§9.1) is the ONE managed-reference carrier; it is NOT a second lvalue abstraction. At a call site,
`ManagedPointer<T>.OverField` wraps closures over a `Place`'s read and write. **Named loser:** a second carrier type beside it. The type is
typed-native, never `(byte[],offset,length)`.

### 14.3 The data-model lvalue model is used identically by MOVE / arithmetic / files / CALL — including REDEFINES

REDEFINES is reconciled to §4's **one-canonical-backing** model. The redefining views are `Place`s that compute over
the canonical backing, so MOVE/arithmetic/files/CALL touch them through the SAME read and write. **Named
loser (the single most important reconciliation):** separate typed fields, where a write to one is not
visible in the other, because separate fields give a silent stale read. (A write through a view IS visible through every other view of
the same class: Tier A and Tier B accessors share the canonical.)

### 14.4 ONE whole-group / materialize-to-image facility (G6)

> **ONE BYTE REPRESENTATION AT EVERY BYTE BOUNDARY.** A fixed-point
> BINARY or PACKED leaf occupies its TRUE BYTES in the image — radix-2 two's complement (big-endian) or BCD, of
> exactly `PicInfo.StorageWidth` — everywhere the image is consumed: the whole-group codec, file records, SORT/MERGE
> key windows and the Tier-B REDEFINES backing. `NumericImage.FormatImage`/`ParseImage` (`NumericImage.cs`) is the ONE
> codec; `DataItem.ImageWidth` and `DataItem.ByteWidth` are two views of one fact, asserted by
> `ImageWidthIsStorageWidthTests`. The zoned digit image described below is ONLY USAGE DISPLAY's own byte
> form, and the image carries no sign convention of its own — a binary leaf's sign lives in its bytes, so the
> leaf's `PicInfo.SignKind` (a DISPLAY-form concern) is never consulted by an image consumer. **What is NOT the record image: an item's DISPLAY-statement text.**
> An ELEMENTARY numeric operand used as text still renders its DIGITS (§2023:14.9.25.4 GR6 / §2023:8.8.4.2.2 — "as though it
> were moved to an alphanumeric data item"), which is why `DataItem.DisplayTextWidth` exists beside `ImageWidth` and
> why `OperandText` decodes a non-zoned stored image before rendering it. A GROUP operand is the opposite case:
> §2023:8.5.2.1 gives an alphanumeric group class and category alphanumeric and a usage of DISPLAY, so its character
> positions are the items' REPRESENTATIONS and its text IS the record image, bytes and all.
> The pinned binary and packed forms match IBM / Micro Focus / GnuCOBOL, so the files interchange with theirs.


There is ONE facility that turns a typed group/numeric into its alphanumeric image and back: a generated
`string AsImage()` (and `FromImage`) per `record struct`, used by (a) whole-group MOVE/compare, (b) INSPECT/STRING/
UNSTRING of a group/numeric operand (§7.4), (c) ref-mod of a numeric receiver, and (d) RENAMES THRU composition over a
heterogeneous span (§4.3). The canonical name is `AsImage()`/`FromImage()`. It uses the storage-byte-law carrier (§14.9; D29). This is
**transient** (built on demand, never persisted). `AsImage` IS the permanent mechanism for
mixed-usage groups (see the total rule below).

**Mixed-usage (COMP-leaf) groups — the TOTAL rule.** The
standard leaves a binary item's representation to the implementor (§2023:13.18.60.4 GR4 — "Each implementor specifies
the precise effect of the USAGE BINARY clause upon the … representation of the data item …, including the
representation of any algebraic sign"; GR11 the same for PACKED-DECIMAL; §2023:8.5.2.1 — an alphanumeric group
item "has class and category alphanumeric" and "is treated as though it had a usage of display", so its
character positions are its leaves' representations, and §2023:8.8.4.2.1 — "For comparison, an alphanumeric group
item shall be treated as an elementary alphanumeric data item"). The typed-native backend DEFINES that representation, totally, and
it is ONE representation everywhere: **a fixed-point leaf's image IS its bytes** — zoned digits for USAGE DISPLAY,
radix-2 two's complement (big-endian) for BINARY, BCD with a `0xC`/`0xD`/`0xF` sign nibble for PACKED — of exactly
`PicInfo.StorageWidth` (`NumericByteForm`, §6.3). The generated `AsImage()`/`FromImage()` (gated on
`DataItem.IsImageCapable`) implements it for every consumer — whole-group MOVE/compare senders, WRITE/RELEASE,
READ/RETURN distribution, SORT/MERGE key decode, the Tier-B REDEFINES backing — through the ONE codec
`NumericImage.FormatImage`/`ParseImage` with the leaf's OWN `_P_` profile. There is no image-specific sign convention:
a binary leaf's sign is in its bytes, so `SignKind` (a DISPLAY concern) is not consulted. **THE SORT/MERGE KEY
CONSEQUENCE (the one statement; §8.2 and FILES D7 point here):** a numeric key's compile-time descriptor carries the key
LEAF (`BoundSortMergeKey.Item`, bound in `SortBinder`) and the runtime decodes the key's BYTE window through that
leaf's own profile (`CobolSort.Key.Profile` → `NumericImage.ParseImage`, in `SortKeyColumns`), after the window's bytes are read as the
characters of the key's USAGE (`CobolSort.Key.Unit`, `NationalImage.Characters`: a profile describes characters, and a
national one is two bytes whatever the key's class), so a signed COMP / COMP-3 key
orders ALGEBRAICALLY — §2023:14.9.40.4 GR8 and §2023:14.9.24.4 GR3 a)/b), both through §2023:8.8.4.2.4 — and the MERGE sequence check
(§2023:14.9.24.4 GR6, EC-SORT-MERGE-SEQUENCE) judges on that same order. The failure mode of any other decode is SILENT:
everything sorts, but a byte-wise compare orders a negative COMP key (two's complement, high bit set) after every
positive and a packed COMP-3 key by MAGNITUDE (its sign nibble is the last half-byte, so +12 `00 01 2C` follows
-3 `00 00 3D` and precedes -500), and a sequence check reads valid input as out of order and the reverse. Witnesses:
`MixedUsageRecordImageDifferentialTests` (SORT and MERGE, both directions, signed BINARY and PACKED, and the
EC-SORT-MERGE-SEQUENCE path over a signed BINARY key in both verdicts, both directions, with and without a USE
declarative). DISPLAY-statement
output of the same leaf is unchanged (`OperandText` decodes a non-zoned stored image and renders the digits —
§2023:14.9.25.4 GR6 treats an elementary numeric operand used as text as though it were MOVED to an alphanumeric item).
**Named losers:** (a) an inline concatenation of the leaves' texts (a signed leaf's text has a VARIABLE WIDTH, which shifts every following leaf for a negative
value); (b) leading-separate-sign images (buying
only debuggability); (c) **the fixed-width ZONED DIGIT image with a trailing-overpunch sign for a binary or packed leaf.** It is defensible on
§2023:13.18.60.4 GR4's representation latitude alone, but it
contradicts the compiler's OWN pinned widths: `BYTE-LENGTH(G) = 5` while `LENGTH(G) = 8` for one group
(§2023:15.14.4 RV1 vs §2023:15.50.4 RV3, which cannot disagree in a single-byte-character model), it makes a conforming
program observe the disagreement with no file and no byte pun, and it puts a `PIC 9(4) COMP` on disk as the ASCII
bytes `31 32 33 34`. The float family (IEEE 32/64 big-endian), COMP-5 and BINARY-CHAR..DOUBLE (the binary byte form) and
USAGE INDEX (the 8-byte big-endian occurrence number, R40) are inside the codec too; only a
pointer/object-reference leaf and a dynamic-length or dynamic-capacity item stay outside it (`DataItem.IsImageCapable`).
A whole-group **MOVE between two mixed groups with
positionally IDENTICAL leaf layouts** (same usage/digits/scale/sign leaf-by-leaf) is still emitted as a **memberwise
leaf copy** (`MoveEmitter.AlignedLeafPairs`, tried FIRST) — for identical layouts the §2023:14.9.25.4 GR4
representation copy and the memberwise copy are indistinguishable, and the memberwise path skips the encode/decode
round trip (the locked NC107A shape: `MOVE U5 TO U9`, `IF U22 > U12`). Non-aligned receivers fall through to
`FromImage` (ST127A's 10→11-leaf MOVE; ST134A's class-view→SD MOVE). Conformance:
`MixedUsageRecordImageDifferentialTests` + NIST ST108A/ST127A/ST133A/ST134A.

### 14.5 Control-flow PC × declaratives × EXIT × STOP RUN/GOBACK

- **Two distinct ends, never a plain pc:** `StopRun` (run-unit, caught at `Main`) and the element's return to its activator
  (`ElementReturn.Returned` up the frames that test for it, else `ProgramReturn`, or `MethodReturn` in a method, caught at the activation
  entry; §5.3). **Named loser:** "GOBACK → `return;` from the current Dispatch
  level" — a C# `return` exits only the innermost recursive `Dispatch`, so a GOBACK nested in a PERFORM would resume
  the PERFORM caller, not the program's caller. OO's
  method-return and interprogram's called-program-return are the same mechanism.
- **Declaratives share the pc index space but are unreachable by fall-through:** ONE index space over ALL paragraphs
  (so every pc value agrees), and the activation entry starts at `EntryPc`. The handler invocation is the generated `__RunUse(id, start, end)`
  (a GR2 re-entrancy-guarded bounded `__Dispatch`) called from the generated `__IoCheck` selector
  emitted after every FILE STATUS store — selection is COMPILE-TIME knowledge (the program's USE set), so there is
  no runtime registry for local dispatch. The return is VOID only in an EC-FREE group (continue after the failing
  statement, GR7b); a group that uses the EC model gets the int-returning `__RunUse` and an int `__IoCheck` that hand
  the dispatch result back to the verb site. A successful
  CLOSE resets the connector's open-mode view to none (§2023:9.1.4), and so does a failed one (docs/CONFORMANCE.md DOC-A.1-105;
  `FileConnector.Close` clears the mode whatever the outcome) — the mode an OPEN statement attempts, and the mode a CLOSE was issued
  against, is the file's STATEMENT mode for GR6b scoping (`CobolFile.BeginOpen`/`BeginClose`/`EndModeScope`, emitted around the
  statement, its status store and its USE hook as emit-tree nodes by `OpenCloseEmitter.EmitOpenScope`/`EmitCloseStatement`, the SORT/MERGE implicit opens
  and closes too), set before the statement does anything so a refused OPEN ('41', '38') and a CLOSE that answers '30' have it, and
  ended with the statement so no later statement finds a failed OPEN's or CLOSE's mode.
  **⛔ THE PAIR HANDED TO `__RunUse` IS THE DECLARATIVE SECTION'S OWN `PcRange`, AND NOTHING SHORTENS IT**
  (`BoundDeclarative.Range`, built at the ONE site `DispatchState.RunUseNode`). §2023:14.9.49.3 SR1 makes the use
  procedure "the remainder of the section", §2023:14.4.2 ends that section only at the next section header or END
  DECLARATIVES, §2023:14.6.3 GR1 puts the implied transfer back to the controlling USE at the last statement of the
  last procedure IN THE RANGE, and §2023:14.9.14.4 GR7's NOTE places the USE return mechanism after the section's last
  paragraph. A handler end chosen from paragraph shape (a trivial EXIT paragraph followed by a STOP RUN tail) would execute the declarative
  only in part (NIST SQ212A's declarative has that shape; `tests/nist/corpus.tsv` carries the citation). **Cross-program GLOBAL dispatch (GR4b)** is
  a compile-time walk of the `__outer` instance chain, one step at a program, because each container on the way may hold the declarative — no runtime registry
  (local dispatch uses no runtime registry; ONE pattern): `__IoCheck`'s fallthrough (no
  local match, GR4a) calls `__outer.__RunGlobalUse(fileKey)`, which examines that container's `USE … GLOBAL`
  declaratives (file scope before mode scope, GR5), on a match runs the handler via its own `__RunUse` — in the
  DECLARING program's instance, its data (§2023:8.4.6.2) — else forwards to ITS `__outer` ("repeated with the next
  higher directly containing source element", GR4b) or stops at the outermost. A contained program with NO local
  declaratives still emits `__IoCheck` + hooks when an ancestor has GLOBAL ones. The §2023:12.4.5.8.4 GR1 NOTE-1
  corollary is implemented with it: a contained program's I-O on an inherited GLOBAL file stores the I-O status
  into the OWNER's (local-name) FILE STATUS item through the `__outer` chain (the item is one of the file's clause
  operands, `FileModel.ClauseOperandItems`, bridged like a global root).
- **EXIT family is pure pc moves** (§5.2): EXIT PARAGRAPH/SECTION set pc; EXIT PERFORM/CYCLE map to break/continue in
  the inline-PERFORM loop; bare EXIT/CONTINUE are no-ops. They never touch the termination exceptions.

### 14.6 Dispatcher shape: `pc`-variable + `while` loop (`goto case` is the loser)

The dispatcher uses `int pc; while ((uint)pc<(uint)N) switch(pc){…} pre-body atExit check` (§5.1). **Named loser:**
`goto case N` for fall-through — it cannot express PERFORM-THRU exit detection (no clean named-exit
boundary) and C# forbids `goto` into another switch section. ALTER/computed-GO-TO/GO-TO-out all reduce cleanly to
"set pc" only with a pc variable.

### 14.7 `TryStore` — ONE checked store

The numeric store and the ON SIZE ERROR phrase use the SAME operation (store + capacity/inexact check, receiver
unchanged on overflow): **`FixedPointStore.TryStore`** (returns `bool`, `false` = ON SIZE ERROR). There is no second checked-store.

### 14.8 Runtime class roster (settled — §13)

`CobolString` = single-string (Store/Compare/RefMod/SpliceInto); `CobolInspect` and `CobolStringOps` = multi-operand INSPECT and STRING/
UNSTRING. **Named loser:** a `RefMod` beside the multi-operand verbs. Numeric store on `FixedPointStore`, numeric images on `NumericImage` and `ZonedImage`; edited formatting on `CobolEdit`; class predicates on `CobolClass`;
88-membership is the comparison of the conditional variable with each value or range.

### 14.9 Figurative HIGH-VALUE/LOW-VALUE + the byte↔char codepage (settled)

- **HIGH-VALUE → U+FFFF, LOW-VALUE → U+0000, in both classes** (owner decision kb/Work R52): the extremes of the native
  sequence, which is the 65,536 UTF-16 code units for alphanumeric and national alike (§2023:8.3.3.6.4 GR6/GR7), read from
  ONE member, `WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence`.
- **The storage-byte law is the ONE byte↔char mapping** (`WiseOwl.Cobol.Runtime.Values.Text.StorageByte`; FILES_DESIGN D29):
  byte 0xFF is U+FFFF (HIGH-VALUE), every other byte k is U+00kk, a character's byte is its low byte. Every byte-form
  image (binary, IEEE, pointer, bit, national pairs), the whole-group image (§14.4) and the one-byte record medium
  (§8) use it, so U+00FF and U+FFFF share the byte 0xFF (the accepted cost, DOC-A.1-31). A LINE SEQUENTIAL file is
  UTF-8 text instead. A program collating sequence reaches a comparison as an argument of `CobolString.Compare` (§18 item 14), and a CODE-SET is
  converted at the medium (§18 item 14a).

### 14.10 Diagnostic numbering (settled for new diagnostics)

Every Wise Owl COBOL diagnostic carries ONE prefix, **`COBOL####`**, in ONE number space (owner decision,
kb/Work PB3575): the parser's series is `COBOL0001`-`COBOL0313`, every other compiler diagnostic is `COBOL0400` and up
(conditions start at `COBOL07xx`), each registered in `DiagnosticCatalog` and numbered from the next free code `session_probe.py`
prints; the COPY preprocessor's codes are `CBL####`. The two series never overlap.

### 14.11 Dialect, EC-default, and the differential harness are threaded consistently

ONE `EditionInfo` (§2) is the single edition/dialect source; its sole gating consumer is the `VersionConformancePass`
(§1.1) — the binder is edition-agnostic save the documented exception ledger (DESIGN-version-conformance-pipeline §1.1) and the emitters carry no edition gating. EC checking is OFF by default
everywhere (§11.1); conditional phrases are always active. The differential harness (§2) compares against committed goldens (R69).

---

## 15. Owner-level questions, each with the answer in force

The numbers are cited by other documents. §18 holds the settled decisions in their own numbering.

1. **REDEFINES representation.** One canonical backing per class of redefinitions: a typed alias where the views agree, else the
   class's character image, which covers every mixed-usage pun (§4). There is no class-scoped `byte[]`.

2. **Standard-vs-native arithmetic.** Native arithmetic is the default (§6.2). `ARITHMETIC IS STANDARD-DECIMAL`, and the 2002
   `STANDARD`, run on the standard intermediate data item `CobolDec`; `STANDARD-BINARY` is refused by name (COBOL0806).

3. **File serialization format.** (Q-file-1) The on-disk format is Wise Owl COBOL's own framing (a 4-byte little-endian length word a
   record), not an interchange format of another vendor. (Q-file-2, Q-file-3) A relative or indexed file is a paged store on disk (§8.2):
   a statement reads and writes the pages it touches, and the file is never held whole in memory.

4. **Signed-DISPLAY overpunch convention.** **DECIDED BY THE OWNER (kb/Work PB803, questions 28 and
   29): "Keep both behind an option with the default being IBM and Micro Focus compatibility."** The two surveyed
   conventions are the compile option `--sign-encoding=ibm|ascii`, default `ibm` (`{`/`}`, `A-I`/`J-R`) with
   TRAILING overpunch as the no-SIGN-clause position (§6.4). Annex A.1 items 177 and 178 are documented at
   `docs/CONFORMANCE.md` DOC-A.1-177 / DOC-A.1-178; the determination is the numeric deep-dive's D5. Never re-ask.

5. **SCREEN / REPORT WRITER / JSON-XML scope.** REPORT WRITER and SCREEN are built, each with a design of
   its own (`docs/REPORT_WRITER_DESIGN.md`, `docs/rearchitecture/DESIGN-screen-facility.md`); JSON/XML is a vendor
   dialect outside the ISO catalog and is not built.

6. **Program/assembly model.** One compilation makes one assembly, a class for each program, contained or not; separately compiled
   programs are reached by the same uniform calling convention (§9.2).

7. **Managed-pointer naming.** The carrier's name is `ManagedPointer`, its typed form `ManagedPointer<T>` (§9.1).

8. **Multiple class inheritance (OO).** Implemented by the copy model: one C# base, every other
   superclass re-emitted as a copy type above it, carried classes typed by their interfaces (`docs/OO_DESIGN.md`,
   Hard problems).

9. **Int128 substrate.** A numeric item of more than 18 digits is an `Int128` (§3.1, §6.1).

10. **COMP-5 binary-wrap semantics.** Two's-complement binary WRAP by width, not digit truncation (§6.3).

11. **Whole-group `AsImage` permanence.** The generated image pair is the permanent mechanism for every image-capable group,
    mixed-usage groups included (§14.4).

12. **Diagnostic numbering scheme (kb/Work PB3575).** One prefix, `COBOL####`, in one number
    space (§14.10).

13. **Differential oracle (R69).** The regression nets are the committed goldens and the NIST `.txt` oracles.

14. **Fatal-EC termination policy.** ISO §2023:14.6.13.1.3 lets the implementor continue or terminate an unhandled fatal
    EC: the run unit terminates with a diagnostic and a nonzero exit code.

15. **Out-of-range / zero / non-integer reference modification.** The fatal EC-BOUND-REF-MOD when checking for it is enabled, and the
    run unit's termination when it is not; never a clamped slice (§18 item 15).

16. **REDEFINES cross-type reads.** They need no detection: every view of a class reads the one canonical backing (§4).

---

## 16. Stage labels (G0–G8)

The compiler was built in stages G0 to G8, all complete, and other documents keep the labels as tags of what a passage belongs to: G0 the
project layout, G2 the data model, G3 the core verbs, G4 the control-flow engine and back-end neutrality (§18 item 23), G5 files,
interprogram and SORT, G6 the whole-group image (§14.4), G7 per-edition correctness (also tagged G1, "four compilers in one"), G8 the
removal of the engine this compiler replaced (`docs/rearchitecture/LEGACY-ARCHIVE.md`).

> ⛔ **Four compilers in one executable (the rule of G1 and G7).** Every feature carries TWO co-equal obligations (owner decision):
> (1) the complete ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that
> LACKS it (not-yet-introduced or removed). Gating is driven by `docs/VERSION_CHANGE_REFERENCE.md` (the
> edition-change checklist) and validated by the VERSION TEST MATRIX (`docs/VERSION_TEST_MATRIX_DESIGN.md` — test
> the compiler as N per-edition compilers). The default `--std` is 2023.

---

## 17. Project organization and code structure

`docs/PROJECT_ORG_DESIGN.md` is this section's deep-dive and holds the project table, the folder tree of each project, the
structural rules and the C# feature guideline. The decisions:

### 1.1 The project set

One project per layer, and references run one way: `Runtime` ← `Editions` ← `Frontend` ← `Model` ← {`Compiler`, `Lowering`}, each back
end over `Lowering`, and `Cli` over all of them; `Listing` references no other project. The compiler project references no Roslyn,
Cecil or writer package (kb/Work PB6832).

**Decision — name form (owner, kb/Work PB3837).** The code takes the product's name. Assemblies, projects, folders and the solution are **`WiseOwl.Cobol.*`** (`WiseOwl.Cobol.sln`), and so are the namespaces: every project's root namespace IS its project name, except that `WiseOwl.Cobol.Model` keeps the compiler's (`WiseOwl.Cobol.Compiler`), and a namespace is its root plus its folder path (e.g. `WiseOwl.Cobol.Lowering.Verbs`). The NuGet id stays `WiseOwl.COBOL` and the executable `cobol`; the implementor's environment variables are `WISEOWL_COBOL_*` (never `COBOL_*`), the external switches among them (`SwitchStore.Prefix`, §2023:12.3.7.4 GR2 "Switch-name-1 identifies an implementor-defined external switch"). `scripts/rename_retired_names.py` is the RETIRED NAMES audit that keeps the product's earlier names out. **Named loser:** `WiseOwl.COBOL` as the code's root (the NuGet id's casing), against .NET's casing of an acronym of three letters or more.

**Decision — the CLI is a project of its own.** `WiseOwl.Cobol.Compiler` is a library and `WiseOwl.Cobol.Cli` is the exe over it (`<AssemblyName>cobol</AssemblyName>`), so the test projects reference a library.

**Decision — Diagnostics/Common placement.** `Diagnostics/` and `Common/` are folders of `WiseOwl.Cobol.Frontend`, not projects: every consumer of them references the front end anyway.

### 1.5 Build configuration

Central package management means every `.csproj` `PackageReference` is **version-less**; `Directory.Build.props` is the single TFM/lang/nullable/warnings-as-errors source — projects never re-declare those; the `.sln`, the scripts and the CI YAML are the only places project/solution *paths* are hardcoded. The front end's csproj carries the ANTLR generation (`EnsureGeneratedFiles`).

### 2. No god classes, and the C# feature guideline

The structural rules (shared state in an immutable `EmitContext`, one file per statement-family emitter, the bind →
lower → print boundary, generic dispatch, size as a smell) and the C# 15+ / .NET 11+ feature usage guideline are
`docs/PROJECT_ORG_DESIGN.md` §2 and §3.

---

## 18. Settled decisions

The owner reviewed the full list. Other documents cite the items by number.

1. **Bytes only at the boundary.** In-memory **program data is 100% typed** (no
   `ProgramState`, ever). A `byte[]` exists ONLY at the **external medium** for file records, serialized at READ/WRITE
   (§8). A REDEFINES class has one typed or character-image canonical, a mixed-USAGE type-pun included (§4).
2. **Arithmetic mode.** Native arithmetic (ISO §2023:8.8.1.3) is the default. `ARITHMETIC IS STANDARD-DECIMAL` and the 2002 `STANDARD` are
   implemented on `CobolDec`; `STANDARD-BINARY` is refused by name (COBOL0806) (§6.2).
3. **Numeric carrier + division guard.** `long` (≤18 digits), `Int128` (19–38); an intermediate past 38 digits is formed exactly on the
   wide forms, and a nested quotient keeps 14 guard digits (§6.2).
4. **Int128.** The wide tier holds a PICTURE of 19 to 31 digits, the most the 2002 and later editions allow (`EditionInfo.MaxDigits`; 18 at 1985).
5. **COMP-5 / BINARY-\*.** True binary-width two's-complement **wrap** (`PIC S9(4) COMP-5` wraps at ±32768).
6. **Diagnostics.** One **`COBOL####`** code scheme in one number space (§14.10, kb/Work PB3575). **JSON/XML** GENERATE and PARSE are no ISO
   facility and are not provided.
7. **Conformance harness.** The harness compares against the committed goldens and the `.txt` oracles (R69).
8. **Assembly granularity.** One assembly per compilation (multiple/contained programs → a class each, beside one another); a CALL inside it
   uses the same convention as any other (§9.2).
9. **Dispatcher vs pretty output.** The compiler always emits the PC dispatcher (correctness first); it does not lift
   well-behaved (no GO TO/ALTER) paragraphs to structured C#.
10. **ALTER / GOBACK / UNTIL EXIT.** ALTER + the target-less GO TO are **85-ONLY**: obsolete in ANSI X3.23-1985
    (accepted at `--std 85`, no failing diagnostic), DELETED by ISO/IEC 1989:2002 → REJECTED at 2002/2014/2023
    (COBOL0810/0811; the 2023
    standard has no ALTER, and §2023:14.9.17 GO TO has only Formats 1–2). Realization: the D4 per-paragraph mutable field.
    `PERFORM UNTIL EXIT` in scope (`while (true)`, and EXIT PERFORM is `goto __pexit<n>`, the label after the loop); a STOP RUN / main-program `GOBACK` WITH
    {NORMAL|ERROR} STATUS (§2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10) writes the termination status into the run-unit
    `RunUnit.ExitStatus` field, which the process-entry boundary (`ProgramTable.RunModule`) delivers to
    `Environment.ExitCode` when the run unit has ended (the status rides the run-unit field, NOT a
    `ProgramReturn`/`StopRun` payload — `ProgramReturn` is caught at the activation entry, never reaching `Main`; the one shared
    run-unit field is why a separately-compiled module's STOP RUN … WITH STATUS reaches the exit code even when the main
    group has no status phrase; a called-program GOBACK status is inert, GR2).
11. **CALL BY REFERENCE of an irregular receiver.** An array element or a reference-modified slice crosses as the same carrier over its
    `Place` (`ManagedPointer<T>.OverField`): the callee's store reaches the element, or splices the slice.
12. **Pointer carrier.** The typed `ManagedPointer<T>` over the public name **`ManagedPointer`** (owner preference), NOT a
    `byte[]`+offset+length form.
13. **Boundary codec.** The storage-byte law (`WiseOwl.Cobol.Runtime.Values.Text.StorageByte`: byte 0xFF ↔ U+FFFF, every other byte
    k ↔ U+00kk) is the ONE byte↔char mapping — used by every byte-form image, the REDEFINES images, the whole-group
    image and the one-byte record medium (`FileCharacterSet`, which encodes the channel as strict ISO/IEC 8859-1). A
    LINE SEQUENTIAL file is UTF-8 text (`LineSequentialEncoding`). FILES_DESIGN D29.
14. **Figurative HIGH/LOW-VALUE + collating.** No PCS ⇒ `HIGH-VALUE`=U+FFFF / `LOW-VALUE`=U+0000 in BOTH classes —
    the extremes of the 65,536-position native sequence (§2023:8.3.3.6.4 GR6/GR7; owner decision kb/Work R52;
    `WiseOwl.Cobol.Runtime.Values.Text.NativeCollatingSequence`). With a
    PROGRAM COLLATING SEQUENCE they are the sequence's EXTREME characters (ISO §2023:8.3.3.6.4 GR6/7 +
    §2023:12.3.7.4 GR8/9 — character identity, ties: highest→last-specified, lowest→first-specified). An identity sequence
    over fewer characters than the native set — STANDARD-1 / STANDARD-2 (ISO/IEC 646, GR7 c) and the ASCII code-name — has
    128 positions in native order: it needs no comparison carrier (`ConfigurationSlice.Collating` is null), but its
    extent is its own (`ConfigurationSlice.CollatingSequence`, `AlphabetDef.BoundedIdentityPositions`), so HIGH-VALUE is
    U+007F and CHAR's argument is bounded at 128 (§2023:15.15.3 AR2). The custom-`ALPHABET`
    subsystem is LIVE in BOTH classes (§2023:12.3.7.2 two-branch format, the FOR phrase in its ISO position between the
    name and IS; a FOR phrase written after the definition is the grammar's `misplacedSpecialNamesForPhrase` error production, refused by name
    (COBOL2315) for ALPHABET, CLASS and SYMBOLIC CHARACTERS alike in `ClosedFormatPass`):
    - **⛔ ONE literal-operand decoder for the ALPHABET and CLASS clauses**. §2023:12.3.7.3 states the
      same operand rules twice — SR14 b/c for the ALPHABET literal phrase, SR17 b/c for the CLASS clause, under
      different item numbers — so `SpecialNamesBinder.LiteralPhraseOperand` decodes every operand of both, held to a
      per-clause `LiteralPhraseRules` value (the clause's descriptor, rule number and item numbers, its class, and
      the CLASS clause's IN alphabet). The FOR phrase of all three clauses is read
      by ONE helper, `ForPhraseIsNational`; a user class records its class (`UserClassDef.National`).
    - **⛔ ONE table, ONE builder, ONE runtime carrier for BOTH classes**. §2023:12.3.7.4 GR7 k states its
      six sub-rules ONCE, "where the native coded character set is the type of coded character set or collating
      sequence being defined, either alphanumeric or national", and both native sets are the 65,536 UTF-16 code units
      here (implementor item 188 / D-N1) — so `CollatingTable` (binder), `LiteralPhraseCollation` (runtime, with
      `AlphanumericCollation` / `NationalCollation` as its two named arms) and `SpecialNamesBinder`'s
      `AlphabetLiteralPhrase` / `AlphabetOperands` each exist exactly once and take a `national` flag that reaches
      only the diagnostics and the per-operand literal CLASS. An ordinal is never masked into a 256-wide block:
      `ALPHABET A IS 305 THRU 300` names U+012B..U+0130.
    - **The table is SPARSE in both classes**: only the SPECIFIED characters are tabulated; every unspecified one
      takes its GR7 k3 position arithmetically, and the runtime materializes an O(1) weight cache up to the highest
      specified character so the comparison hot path costs one array index. The width is therefore the REPERTOIRE,
      not a block — §2023:12.3.7.4 GR7 1., whose sub-rule **3** places the unspecified tail:
      "Any characters of the native collating sequence that are not specified in the literal phrase shall assume a
      position in the collating sequence that is greater than that of the highest character specified in this
      literal phrase. The relative order within the set of these unspecified characters is unchanged from the
      native collating sequence."), built in `SpecialNamesBinder` (`Alphabets`/`Collating`), rendered as
      the generated `__COLLATE` field (declared by `ObjectComputerEmit.Members` for EVERY runtime-module
      type — a program class and a CLASS-ID's instance/factory classes alike, beside the
      `__COLLATE_NAT` and `__CLASSIFY` members), consumed by the settled seam `CobolString.Compare(a,b,weights)` at every
      relation/condition-name comparison site (§2023:12.3.6.4 GR11), by CHAR/ORD (H5 flag), and by the PCS-aware
      figurative fills.
    - **National**: the SAME `CollatingTable` over the 65,536 UTF-16 code units — built by
      `AlphabetBindNational` through the shared `AlphabetLiteralPhrase` (`ConfigurationSlice.NationalCollating`),
      rendered as the generated `__COLLATE_NAT` `NationalCollation` instance, consumed by
      `CobolString.Compare(a,b,national)` at national relation/condition-name sites (§2023:8.8.4.2.9 / §2023:12.3.6.4 GR11),
      by CHAR-NATIONAL/ORD-over-national (`CollateNat`, §2023:15.16.4/§2023:15.70.4 RV2), and by the national figurative
      fills (§2023:12.3.7.4 GR8/9). Code-set phrases: **UCS-4** names the ISO 10646 collating sequence — on the D-N1
      one-code-unit-per-position substrate that IS the native code-unit order (§2023:8.5.1.4 denies surrogate-pair
      recognition, so the supplementary-plane codepoint/code-unit divergence is unreachable; the correspondence is
      the BMP identity, implementor item 188) — and **UTF-8/UTF-16** name coded character sets ONLY (§2023:12.3.7.4 GR7
      Table 6): referencing them as a collating sequence is rejected (0898), and their coded-set role reaches the
      medium only as the documented A.3 item 27 non-support — a variable-width medium encoding is not a code this
      processor writes (item 14a below; the CODE-SET boundary codec itself is LIVE, kb/Work PB793).
    **§2023:12.3.7.3 SR14/SR15 are enforced once, for both arms** (`COBOL1906` / `COBOL1907`): a) no character
    twice (recovery keeps the first), b1/c1 BOTH halves of its one sentence -- an UNSIGNED integer AND the 1..65,536 range, b2/c2 the operand's literal class,
    b3/c3 one character under THROUGH/ALSO, and SR15 — **a TABLE, `Binding/ImplementorCodeNames.cs`, not a pair of
    arms** (kb/Work PB793). SR15 says "The implementor shall specify the names supported for code-name-1 and
    code-name-2 in the ALPHABET clause, if any", and the answer is one row per supported name carrying everything
    §2023:12.3.7.4 GR7 i/j obliges the implementor to supply for it — the coded character set's ordinal count, the
    collating positions, and the correspondence with the native set. `SpecialNamesBinder.AlphabetCodeName` is a LOOKUP
    keyed by (spelling, class) with the refusal on miss, so **the next supported code-name is a row and no code
    path at all**, and the diagnostic names the supported set FROM the table. The set (owner decision, kb/Work PB793;
    `follow_gnucobol_on_split_latitude`): code-name-1 = **`ASCII`** (ISO/IEC 646 IRV — 128 ordinals, the identity
    correspondence, the native order, i.e. exactly GR7 c's STANDARD-1 set under the spelling other vendors use)
    and **`EBCDIC`** (IBM CCSID 37 — 256 ordinals, collating position = the page's code unit, correspondence = the
    page, DERIVED from `Encoding.GetEncoding(37)` at bind time and never transcribed); code-name-2 = none. Both
    columns of Table 6 are live for a code-name: the sequence rides the SAME sparse `CollatingTable` (built through
    the shared `CollatingTable.Build`, which is also where §2023:12.3.7.4 GR8/GR9's extremes are computed for the
    literal-phrase arm), and the set rides `CodedCharacterSet`, whose `OrdinalCount` and `Medium` read the row.
    A bare word that is NOT in the table and is not a general-format keyword or a §2023:12.3.7.4 GR10 figurative
    constant is a diagnostic and never the characters of its own spelling. b4/c4 needs no check: a) makes every specified character
    distinct, and distinct characters of a set cannot outnumber the set.
    SORT/MERGE: the statement resolves BOTH sequences as a `SortCollation` PAIR — §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5
    determine them SEPARATELY, alphabet-name-1 (GR5a) or the alphanumeric program collating sequence (GR5b) for keys
    of class alphabetic and alphanumeric, alphabet-name-2 / the FOR NATIONAL form (GR5a) or the national program
    collating sequence (GR5b) for keys of class national — and each KEY takes the one its class names, through the
    ONE classifier `CollatingSelection.Of`. A key of class boolean or numeric takes NEITHER: GR5
    names no sequence for those classes, and §2023:8.8.4.2.8 / §2023:8.8.4.2.4 compare them by value.
    RELATION CONDITIONS ask a **different question with a different classifier**, `CollatingSelection.ForComparison`:
   which of §2023:8.8.4.2's per-class comparison clauses does this relation select, given **BOTH**
    operands' categories — boolean if either is boolean (§2023:8.8.4.2.8), else national if either is national
    (§2023:8.8.4.2.9, which §2023:8.8.4.2.6 and §2023:8.8.4.2.5 both route into), else numeric only if **both** are numeric
    (§2023:8.8.4.2.4), else alphanumeric (§2023:8.8.4.2.7, carrying §2023:8.8.4.2.1's normalizations — an alphanumeric group and a
    class alphabetic operand are "treated as" elementary alphanumeric — and §2023:8.8.4.2.5's numeric integer against an
    alphanumeric operand). `CollatingSelection.ForComparison(left, right)` takes the PAIR, so a caller cannot supply half a
    comparison, and all four relation surfaces go through it: the direct relation, the figurative relation, the
    level-88 membership test (§2023:8.8.4.5.3 GR2) and the EVALUATE THRU range (§2023:14.7.8 GR2). ⛔ The two classifiers
    must stay separate: folding the comparison onto `Of` would make `IF numeric-item < SPACE` take the SORT-key answer
    ("numeric ⇒ no sequence") and silently drop the PROGRAM COLLATING SEQUENCE — NIST NC215A SEQ-TEST-GF-6/-7.
14a. **The alphabet as a CODED CHARACTER SET (ISO §2023:12.3.7.4 GR7 Table 6).** An
    alphabet-name references a collating sequence, a coded character set, or both; NOTE 2 of GR7 names the four
    sites that reference the CODED CHARACTER SET — "*the class condition, the CLASS clause …, a SYMBOLIC CHARACTERS
    clause, or the CODE-SET clause*" — and Table 6 which phrases define one (every phrase but LOCALE). ONE model
    serves all four: `Binding/Model/CodedCharacterSet.cs` — `AlphabetDef.CodedSet`
    (null for a LOCALE alphabet, and the ONE refusal `SpecialNamesBinder.CodedCharacterSetOf(name, site, rule)` → COBOL1669
    at every site — §2023:8.8.4.4.3 SR2, §2023:12.3.7.3 SR16g / SR17d, §2023:13.18.13.3 SR1/SR2), with `CharAt(ordinal)` (the
    character at an ORDINAL POSITION — GR11 b/c, GR12 a), `Contains(rune)` (the class test, §2023:8.8.4.4.4 GR3a and
    `Medium` + `MediumCorrespondence` (the medium codec, §2023:13.18.13.4 GR2/GR6 — the ONE classifier that says whether
    a set crosses the storage boundary as the identity, through a conversion, or not at all: `CodeSetMedium`
    `Identity` / `Translated` / `NotProvided`, the last being the documented A.3 item 27 non-support. A `Translated`
    set — a code-name's GR7 i correspondence (EBCDIC, 256 entries) or the 128-entry identity of an ISO/IEC 646
    set (STANDARD-1/2 by GR7 c, the ASCII code-name), carried so the output statement can refuse what the set
    lacks with '91' / '71' — hands the emitter its correspondence, which the connector
    applies as
    `WiseOwl.Cobol.Runtime.IO.CodeSetConversion` at the ONE physical boundary of each organization —
    `SequentialConnector.NextFrame` (its record form's `RecordCodec.ReadPhysicalRecord`) and its `EmitRecord`/`EmitRecordLine`/`OverwriteInPlace` twins, and
    `RecordFraming`'s store payload for RELATIVE and INDEXED. The §2023:9.1.7.2 framing this processor adds AROUND a
    record — the length prefix, the line delimiter — is not data of the record and stays native, kb/Work PB793). **Determinations (implementor items per GR7 c/d/f–k; documented
    in CONFORMANCE.md):** the native ALPHANUMERIC set is the UTF-16 repertoire in code-unit order — ordinal n is
    code unit n−1, 1 ≤ n ≤ 65 536 (the same ordinal FUNCTION CHAR / ORD use — one correspondence, never two);
    **STANDARD-1 / STANDARD-2** are ISO/IEC 646 IRV (128 characters; STANDARD-2's national version IS the IRV), ordinal
    n = code n−1, the correspondence to the native set the identity on U+0000–U+007F; **NATIVE / UTF-16** (national)
    = UTF-16 code units, ordinal n = code unit n−1; **UCS-4 / UTF-8** (national) = ISO/IEC 10646 scalar values,
    ordinal n = scalar n−1 (a supplementary character is ONE character — its UTF-16 surrogate pair); a **literal
    phrase** defines a code set whose ordinals ARE its collating positions (GR7 k4 — "*the implementor defines the
    ordinal number … for each character … not specified*": the unspecified characters follow the highest specified
    position in native relative order, exactly as the sequence does — `CollatingTable.RepByPos` / `NextFree` and the
    code-unit tail; the national twin over the sparse table); an ALSO group's representative is literal-1 (GR7 k6's
    last sentence); and a **code-name** (GR7 i/j) defines whatever its `ImplementorCodeNames` row says — `ASCII` the
    ISO/IEC 646 IRV set with 128 ordinals and the identity correspondence, `EBCDIC` IBM CCSID 37 with 256 ordinals
    whose ordinal n is the native character that page assigns to code unit n−1, both derived rather than transcribed
    (item 14 above; CONFORMANCE.md §7 item 183 publishes them). `CodedCharacterSet` carries the row, so
    `OrdinalCount` (the SR16 e/f and SR17 b2 range bound) and `Medium` come from the table and not from a switch on
    the phrase name. **Consumers:** (a) `SYMBOLIC CHARACTERS` — each symbolic-character-1 defines a FIGURATIVE CONSTANT
    (GR11 a) whose value is the character at ordinal integer-1 in the native set or the `IN` alphabet's set (GR11 b/c;
    SR16 a/c/e/f/g checked); it is carried as a `SymbolicCharacterName` of the configuration's name table (the one-character literal and
    its class) and SUBSTITUTED where a figurative constant may stand (§2023:8.3.3.6.2 Format 7 `[ALL] symbolic-character-1`;
    §2023:8.3.3.6.4 GR2 — it FILLS a fixed-length receiver / VALUE like SPACE, GR3 b — one character in DISPLAY / STRING):
    the substituted form IS the ALL-literal NODE of that one character (`BoundAllLiteral` — the fill semantics of
    §2023:8.3.3.6.4 GR2/GR10 in every context; the VALUE path's raw text `ALL"c"`), carrying `BeginsWithAll = false`
    for the BARE form so the screens that bar "a figurative constant that begins with the word ALL" (STRING /
    UNSTRING §2023:14.9.43.3 SR2, INSPECT §2023:14.9.22.3 SR3) fire only on the written word; `ALL symbolic-character-1`
    is the grammar arm `figurativeConstant : … | ALL cobolWord` (LAST, so the keyword and literal forms win);
    the bare form parses as a data reference and substitutes at the SAME hooks a constant-name does
    (`OperandBinder.FieldOperand` → `SymbolicOperand`, the VALUE capture, INSPECT's operand arm) — ONE
    mechanism for "a word that stands for a literal"; a symbolic character is not a receiver. (b) `CLASS … IN alphabet-name-4` — an
    integer literal is the ordinal IN THAT SET (GR12 a; SR17 b2's range is that set's), a non-numeric literal the
    character itself (GR12 b), THROUGH the native-contiguous range between the two resolved characters; both CLASS
    and SYMBOLIC CHARACTERS bind AFTER the SPECIAL-NAMES walk (the clauses are order-free; the ALPHABET they name may
    follow them — the `ResolveProgramCollating` shape). The walk is DEPENDENCY-ordered throughout: ALPHABET itself
    binds after the paragraph's other clauses, because its `IS LOCALE locale-name-2` names a LOCALE clause the
    §2023:12.3.7.2 format prints AFTER it. (c) The class condition `identifier IS alphabet-name-1`
    (§2023:8.8.4.4.4 GR3a: `BoundCodedSetClassCondition` → `CobolClass.IsInCodedSet(s, kind)` — STANDARD-1/2
    ⇒ every code unit ≤ U+007F; NATIVE / a literal phrase ⇒ every native character (TRUE for any content — GR7 k4 puts
    the whole native set in the code set); the national sets ⇒ well-formed UTF-16 (an unpaired surrogate is not a
    character of UCS-4 / UTF-8 / UTF-16). (d) `CODE-SET` (`FILES_DESIGN.md`): the 2002 format
    (`IS alphabet-name-1 [alphabet-name-2] | {FOR ALPHANUMERIC IS … | FOR NATIONAL IS …}…`), SR1/SR2 through the ONE
    refusal, and the set's conversion registered on the connector: `CodeSetConversion` for a set of one byte a character,
    `NationalCodeSetConversion` for UCS-4 and UTF-8 (big-endian, no BOM), nothing for NATIVE and UTF-16, whose
    correspondence is the identity; a literal phrase is refused (DOC-A.3-27).
15. **Reference modification out of range.** The fatal `EC-BOUND-REF-MOD` when checking for it is enabled; when it is not, the run unit is
    terminated (`CobolImplementorFatalException`). The slice is never clamped (docs/CONFORMANCE.md §4 item 19).
16. **Exception model default.** EC checking OFF by default (NIST-faithful, fast — §2023:7.3.25.4 GR1), enabled only by
    `>>TURN`/phrases; an unhandled **fatal** EC terminates the run unit with a diagnostic + nonzero exit.
17. **VALIDATE.** Implemented (docs/rearchitecture/DESIGN-validate-facility.md; docs/CONFORMANCE.md §4 item 3 and §5 A.4.14): the statement
    runs its five stages and raises the EC-VALIDATE conditions; the cases still refused by name are COBOL7363; it is marked obsolete (2023 Table 13).
18. **OO multiple inheritance.** Implemented by the copy model (`docs/OO_DESIGN.md`, Hard problems).
19. **Intrinsic internals.** Never `decimal` — exact via unscaled `long`/`Int128`, float via `double` (extends the
    owner's decimal ban into intrinsic internals; the `BigInteger` ban has the one exception of invariant 2, the exact
    intermediate past the 256-bit form, `CobolBig`).
20. **RETURN-CODE / termination status.** The run-unit exit code is ONE canonical field — `RunUnit.ExitStatus`
    (long), the run unit's own state (so a separately-compiled CALLed module's STOP RUN … WITH STATUS crosses the assembly
    boundary: every module writes the one shared field) that the process-entry boundary `ProgramTable.RunModule`
    delivers to `Environment.ExitCode` once, when the run unit has ended — runtime-side, never per-`Main` scaffolding,
    upholding §18.16; an embedding host's own exit code is never written). It is written by the STOP RUN / GOBACK
    **WITH {NORMAL|ERROR} STATUS** phrase (§2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10 — the OS termination status);
    the RETURN-CODE special register (§12.2, a nonstandard extension) is this field read and written as a PIC S9(9) COMP-5 item (`RunUnit.ReturnCode`), and STOP RUN
    with a value and GOBACK RETURNING / GIVING in a program with no RETURNING item write it. `ProgramTable.Activate` starts a called program with 0. A single cross-subsystem
    owner AND a single delivery, never duplicated. NOTE: a header RETURNING item is the **activation result** (§2023:14.9.18.4 GR2 — moved into the caller's RETURNING item), a
    DISTINCT mechanism from the OS status — it does NOT feed the exit code.
21. **Whole-group-as-alphanumeric.** A generated `string AsImage()` / `FromImage()` per record struct is the
    PERMANENT typed-native mechanism for whole-group MOVE/compare of every image-capable group; a
    COMP/COMP-3/COMP-5/float leaf's image is its bytes (§14.4). **Numeric-DISPLAY leaves (spec-grounded):** ISO §14.9
    MOVE GR4 fills a group with no conversion (a numeric-DISPLAY subordinate may legitimately hold spaces — using it
    numerically is then incompatible data, §2023:14.6.13.2), so a numeric-DISPLAY leaf *under a whole-referenced group* is
    stored as its character image (`DataItem.StoreAsImage`; numeric use via `ZonedImage.ParseDisplay`/`FormatDisplay`) —
    byte-faithful with NO byte[]. A numeric-DISPLAY leaf never referenced as part of a whole group stays a native
    `long` (invariant #2).
22. **One source of truth.** `ARCHITECTURE.md` summarizes this document and never states a second data model: a numeric item is a native
    `long`/`Int128`, unscaled.
23. **Three back ends, each its own assembly, over one emit tree (owner-confirmed; assemblies owner decision,
    kb/Work PB6832; the emit tree owner decision, kb/Work PB6838).** Codegen is behind a `CodeGenBackend` abstract class.
    The compiler references no back end; the host composes one (`Backends.Create(BackendId)`, default `CSharp`) and passes it
    to `CompilerDriver.Compile`. `WiseOwl.Cobol.Lowering` lowers the bound tree once into the back-end-neutral emit tree
    (`docs/rearchitecture/DESIGN-emit-tree.md`), where every code-generation decision is made. `WiseOwl.Cobol.Backend.CSharp`
    (the C# printer prints the tree as idiomatic C# source compiled by Roslyn, the default) is built;
    `WiseOwl.Cobol.Backend.Cil.Srm` and `WiseOwl.Cobol.Backend.Cil.Cecil` (typed-native CIL written with
    System.Reflection.Metadata and Mono.Cecil) are built: the IL emitter of the shared `WiseOwl.Cobol.Backend.Cil`
    translates the tree to an IL module, which either writer writes as an assembly. The structure→branch lowering is
    the IL emitter's, shared by the two CIL writers only; there is no shared branch-level IR (§1.1). The C# and IL back
    ends cross-check each other in the differential harness; the semantics are checked by the suites, NIST and the spec.
