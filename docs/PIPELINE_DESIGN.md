# Wise Owl COBOL — Pipeline & Emitter Architecture (deep-dive design)

> **Status: LIVE / authoritative subsystem design** of Wise Owl COBOL (COBOL -> idiomatic
> typed-native C# via Roslyn; no byte substrate). The condensed cross-referenced view is
> `docs/DESIGN.md` §2; THIS is the full design (decisions + rationale + C# mapping + hard
> problems + edge cases). The locked invariants and cross-cutting consistency live in the SSOT.

## Summary

The Wise Owl COBOL compiler is a 6-phase pipeline: Frontend (ANTLR preprocess/lex/parse of the SUPERSET grammar — one grammar recognising the union of all editions → parse tree) → Bind (edition-AGNOSTIC (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1): resolve symbols + build a typed/categorized BOUND TREE that PRESERVES COBOL structure — zero edition checks) → VersionConformancePass (the ONE edition-gating funnel over the bound tree; the driver HALTS before emit when any diagnostics exist — canonical mechanism doc: `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`) → Lower (reachable only on a clean tree: `WiseOwl.Cobol.Lowering.Lowerer` lowers the bound tree once into `EmitModule`, the ONE structured, back-end-neutral emit tree (kb/Work PB6838, DESIGN-emit-tree.md), NO shared branch-level IR) → one of three back ends behind `CodeGenBackend`, each its own assembly (DESIGN-backend-abstraction §3), chosen by `--backend`, else `WISEOWL_COBOL_BACKEND`, else the default, csharp, which `auto` also names: **csharp** (`CSharpPrinter` prints the emit tree as idiomatic C#; Roslyn compiles it → assembly + PDB + .g.cs), or **cecil** / **srm** (the IL emitter of `WiseOwl.Cobol.Backend.Cil` prints the same emit tree as an IL module, with its OWN private structure→branch lowering, and the Mono.Cecil or System.Reflection.Metadata writer writes it → assembly + portable PDB). Daily discipline: ALL semantics live in the binder/bound tree; emitters only RENDER — bound nodes never carry pre-rendered C#-specific fragments where a structured form is feasible (SSOT §18 decision 23).

TWO MAKE-OR-BREAK DECISIONS (both validated against owner-locked constraints):

1) NO shared branch-level IR. Generate code from a bound semantic tree, lowered once into a STRUCTURED emit tree (kb/Work PB6838) that the C# printer prints directly. Rationale: a basic-block/SSA IR serves a target that lacks if/while/switch/try; C# has all of them, so lowering to branches and reconstructing structure both wastes work AND destroys the idiomatic readable output the owner requires. Reject a direct parse-tree walk (every reference, scale and category would be re-derived at each call site, with no place for a semantic diagnostic). The bound tree is THE single model of the COBOL program (feedback_one_mechanism_per_job); DataBinder/DataItem is already its data half. The emit tree below it holds the code-generation decisions, made once for every back end (DESIGN-emit-tree.md).

2) Control flow = a SINGLE program-counter DISPATCHER per program/method (owner-locked: "paragraphs/sections are LABELS (PC cases) in one flow, NOT separate methods"). Realize as (see SSOT §5.1/§14.6): `int pc = startPc; while ((uint)pc < (uint)N) { bool atExit = pc==exitPc; switch (pc) { case 0: ...; pc = 1; break; } if (atExit && pc == exitPc+1) return pc; }`. Fall-through = `pc = i+1; break;` GO TO = `pc = target; break;` PERFORM range = a RECURSIVE bounded `Dispatch(start,exit)`; STOP RUN throws `StopRun` (unwinds ALL Dispatch frames in ALL programs, caught at run-unit `Main`); GOBACK/EXIT PROGRAM is the element's return, DISTINCT from it (`ElementReturn.Returned` up the frames that test for it, else `ProgramReturn`, caught at the program's activation entry; SSOT §5.3). The dispatch is return-address dispatch. Critical synergy: paragraphs become pc INDICES, not C# identifiers — an entire identifier-collision class disappears.

Plus: a decomposed emitter (one emitter per statement family over a shared EmitContext) so it never becomes a god class; one owner for each kind of generated name (D4); a binder scope-tree for multiple/nested/contained programs (GLOBAL/COMMON/EXTERNAL); a DIFFERENTIAL conformance harness (each NIST program and each differential case against its committed golden); ONE typed edition carrier (EditionInfo) threaded from CLI to the driver — the grammar parses the superset, the binder is edition-agnostic (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1), and edition gating + flagging lives in the single VersionConformancePass; and the loud-failure invariant: bind success ⇒ emit MUST produce compilable C#; any Roslyn error on generated code is an ICE, never silent.

## Decisions

### D1. Introduce a BOUND SEMANTIC TREE (resolved symbols + typed/categorized expressions + structure-preserving statement nodes) as the one model of the program, and generate code from it through one STRUCTURED emit tree (the dual-backend note below). Do NOT introduce a lowered basic-block/SSA IR. The [IR?] in the architecture diagram resolves to: no branch-level IR layer; the bound tree IS the model, and the emit tree below it holds only the code-generation decisions, made once for every back end.

**Rationale.** The target language is C#, which natively has if/while/for/switch/try/using, GC, and exceptions. Lowering COBOL structure to branches and then reconstructing it into idiomatic C# is both wasted work and actively destroys the readable output the owner mandates ('idiomatic, readable C# where the construct allows'). A bound tree lets MOVE/IF/EVALUATE/PERFORM map almost 1:1 to their C# equivalents. It also gives ONE place to resolve qualified names (OF/IN), subscripts, ref-mod, and condition-names (resolve once, store on the node) and ONE place to hang semantic diagnostics.

**Rejected alternatives.** (a) Direct parse-tree walk: rejected — it re-resolves the same symbol N times, re-derives scale and category ad hoc at every call site, has no semantic-diagnostic seam, and cannot scale to qualified names. (b) A lowered IR of basic blocks: rejected — it presupposes a CIL target and destroys structure.

**Dual-backend note (SSOT §18 decision 23).** 'NO shared branch-level IR' means no SHARED basic-block phase: the backend-neutral bound tree is lowered once into one STRUCTURED emit tree (kb/Work PB6838), and every back end behind `CodeGenBackend` (three back ends, each its own assembly; DESIGN-backend-abstraction §3) consumes it: the C# printer prints it as source, and the IL emitter translates it to an IL module, which the Cecil or SRM writer writes as an assembly. The CIL back ends (`WiseOwl.Cobol.Backend.Cil.Srm` and `.Cil.Cecil`, built) do their structure→branch lowering in the IL emitter of `WiseOwl.Cobol.Backend.Cil`, which only those two writers share — never a phase the C# back end (`WiseOwl.Cobol.Backend.CSharp`, built) consumes.

### D2. Realize ALL control flow as a single program-counter dispatcher per program/method (the dispatcher IDEA is owner-locked; the concrete SHAPE is below — canonical: SSOT §5.1/§14.6 + `CONTROL_FLOW_DESIGN.md`).

> **The dispatcher SHAPE** is a **`pc`-variable + bounded `while` loop with a PRE-body `atExit` check** (SSOT §14.6):
> `int pc = startPc; while ((uint)pc < (uint)N) { bool atExit = pc==exitPc; switch (pc) { … pc = next; break; } if
> (atExit && pc == exitPc+1) return pc; } return pc;`. **Why not `goto case`:** it cannot express PERFORM-THRU exit
> detection (no clean named-exit boundary — the `atExit`-captured-before-the-body check is needed because the body
> overwrites `pc`), and C# forbids `goto` *into* another switch section. **GOBACK is NOT "return the current Dispatch
> level"** (SSOT §14.5): a C# `return` exits only the innermost recursive `Dispatch`, so a GOBACK nested inside a
> PERFORM would resume the PERFORM caller, not the program's caller — GOBACK/EXIT PROGRAM return
> `ElementReturn.Returned` up the frames that test for it, else throw `ProgramReturn`, caught at the program's activation entry; STOP RUN
> throws `StopRun` caught at run-unit `Main`. This shape is `DispatchEmitter.EmitDispatcher`'s.

**Rationale.** This is OWNER-LOCKED ('paragraphs/sections are LABELS (PC cases) in one flow, NOT separate methods. GO TO sets the PC; fall-through is PC++; PERFORM range is a recursive bounded dispatch'). It is the ONLY shape that correctly expresses GO TO, ALTER, and PERFORM THRU-with-an-internal-GO-TO. Its semantics are a return-address model, not a physical-range model: it follows each paragraph's next-pc anywhere and returns only when the exit paragraph falls off its end, so it handles inverted/non-contiguous THRU ranges (ISO 14.9.30). ALTER is the tie-breaker FOR switch-on-pc over goto/labels: ALTER mutates a GO-TO target at runtime, trivial when the target is a real `pc` variable, awkward in pure labels. Bonus: paragraphs become pc indices/enum constants, so paragraph names NEVER become C# identifiers — a whole collision class vanishes.

**Rejected alternatives.** (a) A `Main` that calls each paragraph-method in sequence: CANNOT express GO TO, ALTER, or PERFORM THRU with a mid-range GO TO. (b) Paragraph-methods-returning-PC + a Dispatch loop calling them: forbidden by the owner ('NOT separate methods'). (c) Pure C# goto/labels with no pc variable: defeated by ALTER (runtime-mutable target) and by the owner's explicit 'PC cases' wording.

### D3. The lowering is decomposed into focused collaborators over a shared EmitContext (the unit's `TreeEmission` — its `EmitBuilder` and `PlaceTree` — the bound model, the `NameAllocator` and the configuration; no edition state: emitters carry no edition gating): `ProgramEmitter` (run-unit orchestration, the module's units), `UnitEmitters` (the per-unit composition root), `ProgramClassEmitter` (the class shell, multiple/nested programs), `DataEmitter` and `RecordStructEmitter` (fields/record structs/arrays/VALUE init), `DispatchEmitter` (the pc-dispatcher), `StatementEmitter` (the statement visitor, routing each bound statement to its family emitter under `Verbs/`), `NumericRenderer` (arithmetic/scale-tracking → `CobolNum` calls), `ConditionRenderer` (relational/class/sign/condition-name/abbreviated). Each builds emit-tree nodes and returns the statements and members it lowers (`docs/rearchitecture/DESIGN-emit-tree.md` section 4).

**Rationale.** One emitter class holding every verb grows past the god-class line; a shared EmitContext (not inheritance) is the seam, and one file per statement family keeps each verb's lowering in one place. This satisfies the commercial-quality/decades-sustainable north star and feedback_change_the_dispatch_not_the_callers.

**Rejected alternatives.** (a) One growing emitter class: rejected — it becomes a god class. (b) A hand-written switch on bound-node type: rejected in favour of the source-generated exhaustive visitor (`IBoundStatementVisitor<T>`), so a new bound statement is a compile error in `StatementEmitter`.

### D4. One owner for each kind of generated name (SSOT §2). `CsNames` names what a COBOL word names: once, at bind time, stored on the symbol (`ClrName`), an injective mapping of the word's characters allocated in a `CsNameScope` seeded with the C# keywords, the imported types and the members the emitter writes itself, with a deterministic `_2`/`_3` when the name is taken. `NameAllocator` numbers the names the lowering repeats or nests, all in the `__` space no COBOL word can reach. Paragraphs are pc indices (no name). Groups become nested record structs, so duplicate data-names in different groups don't collide at all.

**Rationale.** An injective character mapping alone is NOT collision-safe: it does not fold case (FOO and foo are one word), does not dedup duplicate data-names, and a synthetic FILLER name can meet a real data-name. A name computed in two places is two sources of truth. Allocate-once-store-on-symbol answers all of it.

**Rejected alternatives.** (a) A per-call `Sanitize`: rejected — not collision-safe, computed in multiple places. (b) Escape every COBOL name with @ and hope: rejected — does not solve case-folding or duplicate names. (c) Hash-suffix every name: rejected — destroys readability (the owner's stated value); deterministic _N suffixing on actual collision keeps clean names for the common no-collision case.

### D5. Model multiple/nested/contained programs as a binder SCOPE TREE: each program (incl. nested/contained) → its own C# class; the program nest gives lexical visibility. GLOBAL data/files are visible to contained programs (lexical); COMMON programs are callable by siblings; EXTERNAL storage → a run-unit cell (`ExternalTable`). Every CALL, in the compilation or outside it, goes by name through the run unit's `ProgramTable` (SSOT §9.2). The emitter walks ALL program units.

**Rationale.** The scope-tree is the natural home for GLOBAL (ISO 8.4.2/14)/COMMON/EXTERNAL visibility rules, which are inherently lexical/scoped.

**Rejected alternatives.** (a) One program per compilation: rejected — cannot compile a source with nested or contained programs at all. (b) Flat list of programs with no scope tree: rejected — GLOBAL/COMMON visibility is intrinsically a lexical-nesting question; a flat list cannot answer 'is this GLOBAL item visible here'.

### D6. A DIFFERENTIAL conformance harness: each NIST program's stdout is asserted against its committed oracle (`NistDifferentialTests`), each `*DifferentialTests` case against its committed golden under `tests/differential/`, and the features of every edition ship their `.cob`+`.out` pairs in `conformance-suite/` (feedback_goldens_ship_with_the_feature).

**Rationale.** The NIST corpus and the goldens are a regression net that runs on every back end; the spec, not a golden, decides what is right. The harness's THIRD leg is the VERSION TEST MATRIX (`docs/VERSION_TEST_MATRIX_DESIGN.md`): each construct case from `docs/VERSION_CHANGE_REFERENCE.md` is compiled at all four `--std` editions and asserted to either compile with that edition's behavior or be rejected with the correct diagnostic — the per-edition negative corpus the NIST-85 suite cannot provide.

**Rejected alternatives.** Another compiler as a live oracle: rejected — a bug present in BOTH compilers would pass, and agreement proves no conformance.

### D7. Thread exactly ONE typed edition carrier (EditionInfo: Cobol85/2002/2014/2023 + the strictness axis, NOT a bare int) from CLI → driver. The grammar parses the SUPERSET of all editions; the binder is edition-AGNOSTIC (save the documented exception ledger, DESIGN-version-conformance-pipeline §1.1); edition gating AND flagging — not-yet-introduced, removed/obsolete, extension diagnostics — lives in the single VersionConformancePass over the bound tree. The model has two axes: version and strictness.

**Rationale.** A bare int has no place for the strictness axis or the flagging behavior (`FlagConformancePass`). A single typed edition carrier held by the driver (one source of truth) matches feedback_one_mechanism_per_job and the documented project_dialect_two_axes two-axis model. Concentrating gating in ONE bound-tree pass — never scattered parse-time predicates or binder-embedded checks — keeps the grammar a superset, keeps the binder edition-agnostic, and gives every edition diagnostic one funnel with full bound-node context (a parse-time reject at a stuck token misattributes plain typos as edition errors). Flagging (e.g. an OBSOLETE construct used under --std 2023) is a conformance-pass diagnostic, not a parse error. The grammar's semantic predicates (`Lookahead`, `EditionWords`, `Words`, `Locale`) only disambiguate — which of two readings a word or an operand has where the lookahead or §2023:8.9's word status at the edition decides it — and are no edition gates: none refuses a construct. Emit is unreachable when any diagnostics exist (the driver runs bind → pass → HALT on errors → emit).

**⛔ "SUPERSET" IS ACROSS EDITIONS, NEVER ACROSS THE PRINTED GENERAL FORMATS.** D7 licenses ONE widening and only one: a construct some edition lacks still PARSES, so the VersionConformancePass can name the edition instead of the user getting a stuck-token syntax error. It is NOT a licence to write a statement rule as the UNION of its clause's general formats with every element optional and leave the complement — every shape no format prints — to be answered downstream. §2023:4.2.2's first paragraph fixes what may be ACCEPTED ("An implementation shall accept the syntax and provide the functionality for all standard language elements required by this Working Draft International Standard and the optional or processor-dependent language elements for which support is claimed"), and a construct no general format prints is neither; §2023:4.2.2's second paragraph then obliges the compiler to be able to indicate violations of the general formats. So a statement rule carries **one alternative per printed general format**, plus an explicitly adjudicated arm where an edition-gated legacy form needs to be named rather than refused (`goToStatement`'s ANSI-85 target-less arm is the one such arm today). Where the shape question then has to be asked in C#, it is asked ONCE — `WiseOwl.Cobol.Frontend.Parsing.GoToFormats` is that classifier for GO TO — never re-derived from optional children at each reader. `PrintedFormatAlternativeDriftTests` holds both halves true from the spec transcription and the grammar text, and `CobolErrorStrategy` re-codes the resulting syntax error so the diagnostic names the format (COBOL2172, COBOL2173) rather than the token the parser stopped on. A union rule fails in silence: under `GO TO? procedureName? (procedureName)* (DEPENDING ON? dataReference)?`, `GO TO A B.` would bind its first target and DISCARD the rest.

**Per-edition gating (the four-compilers-in-one mission, G1).** Every edition-varying construct carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they never SCOPE. Gating is driven by `docs/VERSION_CHANGE_REFERENCE.md` — the edition-change checklist (its Table 7 holds the 85→2002 and 2002→2014 rows) — and validated by the VERSION TEST MATRIX (`docs/VERSION_TEST_MATRIX_DESIGN.md` — the (construct × edition) matrix). Default `--std` is COBOL-2023; `--nist` without an explicit `--std` targets 85.

**Rejected alternatives.** (a) Bare int DialectLevel: rejected — no strictness axis, no flagging seam. (b) Parse-time `{isXXXX()}?` edition predicates + binder-embedded edition checks: rejected — they scatter one job (edition gating) across phases against feedback_one_mechanism_per_job, fork the grammar per edition, and re-diagnose typos as edition errors at the stuck token; the sole edition gate is the VersionConformancePass.

### D8. Establish the LOUD-FAILURE invariant as a stated design contract: (1) an unbound or unsupported construct emits a TRACKED DEFERRAL DIAGNOSTIC (a `COBOL####` code), never a silent `// TODO` no-op; (2) IF bind succeeds, emit MUST produce compilable C# — any Roslyn error on the generated code is an INTERNAL COMPILER ERROR (ICE), surfaced with the .g.cs path, never reported as a user error.

**Rationale.** A silent no-op makes a program 'compile and run' while doing nothing: the silent miscompile the 'fail LOUD' culture exists to prevent (feedback_spec_is_the_oracle, the adversarial-panel discipline). Making 'bind-success ⇒ compilable-emit' an invariant turns every Roslyn error into a caught ICE. SSOT §1.4 has the mechanism (the refusal ledger).

**Rejected alternatives.** (a) Silent `// TODO` continue: rejected — produces silently-wrong programs that pass a naive 'it ran' check, the worst failure mode. (b) Throw on first unsupported construct: rejected — a tracked deferral diagnostic lets the program's supported parts still compile and run while making the gap LOUD and counted.

### D9. Assembly/runtime deploy: the compiler and the runtime have one pinned TFM (net11.0, `Directory.Build.props`; a later .NET / C# upgrade is pre-authorized whenever its features advance the goals, owner directive feedback_north_star_commercial_quality), and a compiled program's `runtimeconfig.json` names the shared framework the compiler runs on (`AssemblyPackager.WriteRuntimeConfig`); one assembly per compilation, a console application with the main program as entry point, or a library where the compilation asks for one; a portable PDB whose sequence points map to the COBOL source; the C# back end writes the .g.cs next to the assembly.

**Rationale.** The PDB lets a debugger step through the COBOL source, and the .g.cs keeps the generated code inspectable. One assembly per compilation matches the COBOL run-unit model.

**Rejected alternatives.** (a) No PDB: rejected — loses step-through debugging, a stated value. (b) Per-program assemblies: rejected — a separately compiled program already is one, and one compilation is one unit of deployment.

## C# mapping

PIPELINE TYPES (namespaces `WiseOwl.Cobol.*`, in the projects `src/WiseOwl.Cobol.{Frontend,Compiler,Lowering,Backend.CSharp,Backend.Cil,Backend.Cil.Cecil,Backend.Cil.Srm,Runtime,Cli}` — see `PROJECT_ORG_DESIGN.md`):
- WiseOwl.Cobol.Frontend.Pipeline.FrontendDriver → parse tree.
- WiseOwl.Cobol.Compiler: CompilationGroupBinder (the phase order) over WiseOwl.Cobol.Compiler.Binding: DataBinder/DataItem/PicInfo (the data half) and the procedure binders (`StatementBinder`, `Binding/Procedure/Verbs/`) → a BoundProgram tree.
- WiseOwl.Cobol.Compiler.Binding.Bound: BoundProgram, BoundParagraph, BoundStatement subtypes (BoundMove, BoundAddTo…BoundCompute, BoundIf, BoundEvaluate, BoundInlinePerform, BoundOutOfLinePerform, BoundGoTo, BoundAlter, BoundStop, BoundGoback, BoundCallProgram, BoundInvoke, ...), BoundExpr subtypes (BoundNumRef, BoundNumLiteral, BoundBinary, ...), BoundOperand subtypes (BoundFieldOperand, BoundStringLiteral, BoundFigurative, ...), BoundCondition.
- VersionConformancePass (over the bound tree, between Bind and Lower): the ONE edition-gating funnel — bound nodes carry a `.Syntax` back-reference it reads; the driver order is bind → pass → HALT on errors → back end.
- WiseOwl.Cobol.Lowering: Lowerer (entry: bound compilation → EmitModule), ProgramEmitter (orchestrator), + UnitEmitters/ProgramClassEmitter/DataEmitter/DispatchEmitter/StatementEmitter/the Verbs/*Emitter family emitters/NumericRenderer/ConditionRenderer, all sharing EmitContext and building the emit tree through EmitBuilder; NameAllocator; TreePrinterBackend. WiseOwl.Cobol.Backend.CSharp: CSharpPrinter (prints the emit tree as C# source), RoslynBackend. WiseOwl.Cobol.Backend.Cil: IlEmitter (prints the emit tree as an IlModule), CilBackend; the writers CecilBackend and SrmBackend.

CONTROL-FLOW MAPPING (the centerpiece):
COBOL:
  PROCEDURE DIVISION.
  A. DISPLAY "A". 
  B. IF X = 1 GO TO D.
  C. DISPLAY "C".
  D. DISPLAY "D". STOP RUN.
C# (the pc-variable + bounded-while shape of DispatchEmitter.EmitDispatcher; SSOT §5.1):
  public void __Activate(){ try { __Dispatch(0, /*LAST*/3, true); } catch (ProgramReturn) { } }   // bounded at the last paragraph (control-flow design D10); StopRun is caught at the run-unit Main
  const int __N = 4;
  int __Dispatch(int __startPc, int __exitPc, bool __direct = false){
    int __pc = __startPc;
    while ((uint)__pc < (uint)__N) {
      bool __atExit = __pc == __exitPc;                                       // captured BEFORE the body overwrites __pc
      switch (__pc) {
        case 0: Console.WriteLine("A"); __pc = 1; break;                      // A: fall through
        case 1: if (X == 1L) { __pc = 3; __atExit = false; goto __xfer; }     // B: GO TO D
                __pc = 2; break;
        case 2: Console.WriteLine("C"); __pc = 3; break;                      // C
        case 3: Console.WriteLine("D"); throw new StopRun();                  // D
        default: __pc = __N; break;
      }
      __xfer: ;
      if (__atExit && __pc == __exitPc + 1) return __pc;                      // a named THRU exit paragraph fell off its end
      if (__pc == 4) { if (__direct) return ElementReturn.Returned; throw new ProgramReturn(); }   // past the last paragraph, range not completed: the implicit GOBACK (§2023:14.6.3)
    }
    return __pc;
  }
PERFORM A THRU C  → __Dispatch(0, 2);   (recursive bounded dispatch; returns when para 2 falls off its end — the return-address model, handles inverted ranges)
PERFORM P 3 TIMES → for (long i=0;i<3;i++) __Dispatch(idxP, idxP);
GOBACK            → `if (__direct) return ElementReturn.Returned; throw new ProgramReturn();` (every frame above that tests for the value returns it in turn; the signal is caught at the program's activation entry; SSOT §14.5); STOP RUN → `throw new StopRun();` (unwinds all levels, caught at run-unit Main).
ALTER X TO PROCEED TO Y → a mutable target field: the GO TO at X transfers to `_alter_X` and ALTER emits `_alter_X = idxY;` (trivial because pc/target is a real variable — the decisive reason for switch-on-pc).
DECLARATIVES/USE: declarative paragraphs occupy their own pc indices but the activation starts at `EntryPc` (first non-declarative, ISO 14.4); a USE handler is reached only via a Dispatch(declStart, declEnd) call, never main fall-through.

DATA MAPPING (DataItem/PicInfo; SSOT §3 has the full table): PIC X→string, PIC 9/S9→long (unscaled, scale=metadata), scaled/COMP-3→long unscaled too (the implied decimal point is compile-time Scale metadata; more than 18 digits → Int128 — NO decimal, owner lock), COMP-1/2→float/double, group→nested record struct, OCCURS→T[], POINTER→ManagedPointer, OBJECT REFERENCE/class→.NET class. CobolNum/CobolString runtime substrates carry truncation/ROUNDED/SIZE ERROR.

NAME ALLOCATION: `CsNames` for a COBOL word, once, stored on the bound symbol; `NameAllocator` for a numbered generated name (`__i0`); paragraphs get no identifier (pc index).

PROGRAM NESTING: each BoundProgram→an instantiable class, a contained program's beside its container's; GLOBAL items emitted in the container, reached from a contained program through the container's instance; EXTERNAL → a run-unit cell; CALL "X" → by name through `ProgramTable`.

EDITION: EditionInfo held by the driver; the VersionConformancePass is its sole gating consumer — the frontend parses the superset, the binder and emitters are edition-agnostic, and emit is unreachable when any diagnostics exist.

HARNESS: WiseOwlCobolCompiler compiles and runs a source at a chosen edition; NistDifferentialTests asserts WiseOwl.Cobol stdout == nist/valid/*.txt, and the *DifferentialTests compare with the committed goldens under tests/differential/.

## Hard problems

### GO TO that EXITS a PERFORM range (control transfers out of the bounded dispatch and never returns to the PERFORM site).

The recursive Dispatch(start,exit) is a RETURN-ADDRESS model, not a physical-range model. A GO TO sets pc to a target that may be OUTSIDE [start,exit]; the switch follows it anywhere. The bounded level returns ONLY when the EXIT paragraph completes by falling off its end. A GO TO that lands outside the range and never falls through the exit paragraph means control legitimately left the PERFORM — the dispatch keeps running until it hits STOP RUN (throw, unwinds all levels) or another exit. This exactly mirrors ISO 14.9.39 semantics.

### Inverted / non-contiguous PERFORM A THRU B where B physically PRECEDES A (ISO §2023:14.9.28.4 GR6 permits it: enter at A, return when B falls off its end).

Do NOT swap into a contiguous [min,max] block (it executes the wrong paragraphs: NIST NC102A 'RETURN MECHANISM LOST'). The switch covers the FULL paragraph table; Dispatch(idxA, idxB) enters at idxA, follows fall-through/GO TO anywhere, and returns only when paragraph idxB falls off its end. The pc-variable model makes this free. Cite ISO §2023:14.9.28.4 GR6.

### DECLARATIVES/USE procedures must NOT be reached by main fall-through, only via the exception/error dispatch, yet they share the same pc index space.

ONE index space over ALL paragraphs INCLUDING declaratives (so every pc value agrees), but the activation starts Dispatch at `EntryPc` (first paragraph after END DECLARATIVES, ISO 14.4). Declarative paragraphs occupy low pc indices in the switch but are unreachable by the main loop; a triggered USE handler calls Dispatch(declStart, declEnd). The off-by-N bug (dispatch order excluding declaratives while pc values included them) is the precise trap to avoid.

### Duplicate paragraph names across different SECTIONs (legal in COBOL) — name-based GO TO resolution disagrees with index-based dispatch.

Resolve every control transfer by a paragraph SYMBOL (scope-qualified), not by name. The binder assigns each paragraph a distinct pc and resolves a (possibly section-qualified) GO TO target to the correct duplicate's pc at bind time, storing it on BoundGoTo (`TargetPc`). The emitter never does name lookup.

### Qualified data references (X OF Y OF Z), subscripts (T(I,J)), and reference modification (X(p:l)) — pervasive.

Resolve entirely in the binder: a `Place` (SSOT §3.3) carries the resolved DataItem (found by walking the group tree for OF/IN qualification), the bound subscripts, and the optional refmod (leftmost, length). Because groups → nested record structs, a subscript is a C# array index and OF-qualification is C# member access (a.b.c) — mostly free. Ref-mod on a string → `CobolString.RefMod`; on a numeric or a group → its character image, then the slice (SSOT §14.4). Resolve ONCE, store on the node.

### EVALUATE (the COBOL case statement) with multiple WHEN subjects, TRUE/FALSE subjects, THRU ranges, and ANY — does not map cleanly to a C# switch.

Bind EVALUATE to a BoundEvaluate with a list of subjects and WHEN branches each holding per-subject selection objects (value/range/TRUE/FALSE/ANY/condition). Emit as an if/else-if chain (each WHEN = the AND of its per-subject comparisons), NOT a C# switch (C# switch cannot express multi-subject AND, THRU ranges, or condition subjects). This is correctness-first.

### Multiple/nested/contained programs with GLOBAL/COMMON/EXTERNAL visibility and CALL resolution.

Binder scope tree (program nest = lexical scope). GLOBAL data declared in a container is visible to contained programs (emit it in the container class, reference by name). COMMON programs are callable by siblings. EXTERNAL storage → a run-unit cell keyed by name. Every CALL is a by-name dispatch through the run unit's `ProgramTable`. Cite ISO 8.4.2, 14.

### Scale-correct fixed-point arithmetic with ROUNDED (8 modes) and ON SIZE ERROR, on native long/Int128 (SSOT §6: the value engine is Int128; storage stays the narrow native type).

`NumericRenderer` tracks (expr, scale) pairs (`NumX`) and routes every store through `FixedPointStore`, which applies the receiver's PICTURE truncation, ROUNDED mode, and SIZE-ERROR detection. ON SIZE ERROR becomes a `TryStore`-returns-bool + a guarded block. The pipeline threads the item's `NumProfile` to every arithmetic emit site (one chokepoint).

### The loud-failure invariant: how to compile+run the supported parts of a program while making a gap loud, without silent no-ops.

An unsupported bound construct emits a tracked deferral diagnostic AND emits a runtime guard (throw new NotImplementedCobolFeatureException("...")) rather than a silent `// TODO`. So the program still compiles (invariant: bind-success ⇒ compilable C#), but executing the unsupported path fails LOUD at runtime with a precise message, and the deferral is counted in diagnostics. Any Roslyn error on emitted C# is treated as an ICE (the .g.cs path is surfaced), never a user error.

## Edge cases

- FILLER synthetic names (_filler1) must not collide with a real data-name — one `CsNameScope` allocates both.
- COBOL case-insensitivity: data-names FOO and foo are the SAME item; `CsNames.WordIdentifier` folds the word to upper case before it maps it.
- A-B and A_B are different words: `CsNames` maps them to different identifiers (A_B and A_u005F_B).
- A COBOL paragraph/method literally named Main, Dispatch, pc, or StopRun — paragraphs become pc indices (no identifier), the generated names are in the `__` space, and the scope of a data-name is seeded with the names the emitter writes.
- Empty PROCEDURE DIVISION / a program with no paragraphs — Dispatch must handle a zero-case switch.
- A paragraph that is the LAST in the program and falls off the end with no STOP RUN — implicit GOBACK/program termination at end of PROCEDURE DIVISION (ISO 14.4).
- PERFORM of a single paragraph vs PERFORM THRU where start==end — both → Dispatch(idx, idx); verify the single-paragraph fall-through-to-exit boundary fires.
- Nested PERFORM and recursive PERFORM (a PERFORM whose range contains another PERFORM of an overlapping range) — recursive Dispatch calls naturally nest; verify the pc/exit locals are per-call (they are, as method parameters/locals).
- GO TO DEPENDING with an out-of-range index → no transfer (fall through), per ISO §2023:14.9.17.4 GR2 — the computed-pc switch must guard the index.
- An ALTERed GO TO before any ALTER executes uses its default target — the `_alter_X` field is initialized to the default target's pc.
- DISPLAY of a numeric shows the form of its description (display image with sign/scale), never raw ToString.
- Roslyn nullable/unused-variable warnings on machine-generated C# — the generated code is compiled with nullable off and only its errors are surfaced, so a warning never rejects valid generated code.
- A NIST program that reads DATA files / writes report files — each program of the harness runs in an ISOLATED working dir, so file producer/consumer chains don't cross-contaminate.
- Conditional-compilation (>>IF/>>DEFINE), COPY REPLACING and the NIST placeholders run BEFORE binding (`TextStages.Preprocess`).

## ISO citations

- ISO/IEC 1989:2023 §2023:14.4 — execution begins at the first paragraph/section after END DECLARATIVES (drives `EntryPc`; declaratives reached only via USE dispatch)
- ISO/IEC 1989:2023 §2023:14.9.28 (PERFORM) — out-of-line/inline, THRU range (the exit procedure may stand before the entry), TIMES/UNTIL/VARYING, TEST BEFORE/AFTER (the recursive bounded-dispatch model)
- ISO/IEC 1989:2023 §2023:14.9.17 (GO TO, and GO TO ... DEPENDING ON) — out-of-range index falls through (no transfer)
- ANSI X3.23-1985 §1985:VI.6.7 (ALTER, which no later edition has) — runtime mutation of a GO-TO target (the decisive case for the pc-variable model)
- ISO/IEC 1989:2023 §2023:8.4.2 — GLOBAL / EXTERNAL attributes and contained-program visibility (the binder scope tree)
- ISO/IEC 1989:2023 §2023:11.2, §2023:11.7 — OO CLASS-ID / METHOD-ID → .NET class / methods
- ISO/IEC 1989:2023 §2023:8.8.1 / §2023:8.8.4 — arithmetic expression composite-of-operands, intermediate scale, and relation-condition comparison rules (`NumericRenderer` scale tracking)
- ISO/IEC 1989:2023 §2023:14.9.42.4 GR1 (STOP RUN) — run-unit termination (throw StopRun unwinding all Dispatch levels)
- ISO/IEC 1989:2023 §2023:13.18.x — DATA DIVISION clauses (PICTURE/USAGE/VALUE/OCCURS/REDEFINES/RENAMES) governing the data→.NET mapping
