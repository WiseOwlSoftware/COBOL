# WiseOwl COBOL — THE PLAN (the ONE rearchitecture + 100%-ISO roadmap · phase detail)

> **THIS IS THE ONLY PLANNING DOCUMENT.** Part I is the plan; Part II holds live-phase detail and §8 the consolidated
> residue ledger. Design SSOTs stay separate (`docs/DESIGN.md` + the `DESIGN-*.md` deep-dives) — this doc plans work;
> those specify design.

## §0 — Where we are

State is computed, never written here: `python scripts/session_probe.py` prints it. This section carries the rules and the
pointers.

- **The measure.** Done is every edition's traceability inventory at zero GAP (D13, §2023:4.2.1). `python scripts/spec/edition_status.py
  --edition <1985|2002|2014|2023>` prints an edition's verdict line, and `python scripts/spec/inventory_view.py --summary` prints the
  inventory counts. A hand-written figure in a doc goes stale, so this document quotes none. No edition is called
  complete except by quoting its `edition_status.py` line.
- **The worklist is `kb/Work/`.** `python scripts/spec/work.py next` names what is ready. One note per item; its `status` and `closes_rows`
  are the tally. A note's own statement of its defect or root cause is a claim: measure it before building on it.
- **Priority: the compiler and zero GAP come first** (kb/Work PB2911). Restructuring runs between fixes
  (`DESIGN-architecture-review.md` §2).
- **One own-edition rule for every older edition** (kb/Work PB5675). A KEPT row of 1985 or 2002 closes only on its chain and a witness of
  its own, a suite case that runs at its own edition (`DESIGN-spec-conformance-review.md`). A verdict shared with a later edition does not
  close an older edition's row; each KEPT row owes a code adjudication at its own `--std`.
- **Specs.** `specs/ISO_COBOL_2023.md` is an ordinary public file; the private submodule `specs-private/` holds only the licensed PDFs.
  Tools that measure the printed page resolve `specs-private/` and say so if it is absent (`git submodule update --init specs-private`).
  Page citations in a transcription are PRINTED FOLIOS; the `#page-N` anchors are PDF sequence, which runs folio + 30. A clause reference
  (14.9.41.2) is unambiguous either way and is the better citation.
- **The GnuCOBOL differential compares compile-time accept/reject verdicts.** It is blind to a change in run-time output, though not to a
  run-time-shaped defect that stops the program compiling. A change that leaves compilability unaltered is invisible to it.
- **Every spec citation is checked:** `python scripts/spec/cite.py --check "§2023:<clause>" "<text>"` (CLAUDE.md rule 1). The
  failure mode is inheriting a citation, not inventing one: a note carries a §, its quoted text is genuinely in the standard, and the clause
  number is never re-derived. The tool reads the MARKDOWN, never `spec-rule-catalog.json`: the catalog has no block for a prose clause and its
  ordinal stops tracking the printed number once a rule has sub-letters.
- **Validating the rule text is not validating the premise.** Ask what the construct can SYNTACTICALLY BE, not only what the rule says about
  it. A Format-3 `USE` cannot carry `GLOBAL` at all (§2023:14.9.49.2 gives `[ GLOBAL ]` to Formats 1 and 2 only, confirmed by rendering
  printed page 804), so a rule that asks for an outward GLOBAL walk from a Format-3 `USE` is unreachable however correct its citation.

- **Mission (owner decision D13):** 100% CONFORMING per ISO §2023:4.2.1 across ALL FOUR editions (85/2002/2014/2023): mandatory core
  complete plus every required implementor-documentation item; optional modules may remain documented non-support. **Done = the P14 Step-0
  traceability inventory at zero GAP.**
- **Releases (D14):** v1.0 is the P15 exit (100% conforming across four editions). P16 CIL is v2, off the conformance critical path.
- **Diagnostic codes: claim the next free code by RUNNING `session_probe.py`, never by reading a list.** It takes the ceiling of BOTH scans
  (src grep + `DiagnosticCatalog`). Two channels legitimately diverge: compiler-channel raw `Edition.Error` codes are NOT catalog
  descriptors, so src-max >= catalog-max is the expected
  steady state; catalog-max > src-max is the real anomaly (an orphan descriptor: reconcile before allocating). **Reserved mid-band holes are
  not filled:** 1550-1552, 1589-1590, 1598 (no §2023:14.9.28.3 SR backs operand-exclusivity), 1602/1603 (XS-POP/PUSH ride the unimplemented
  `>>POP`/`>>PUSH`), 1609 (subsumed by COBOL0712), 1613 (XS-DELETE-FILE-MULTI, unreachable until the 2023 multi-file `DELETE FILE` grammar
  lands). Fixed anchors: introduction gate 0900, new-reserved-word 0901, obsolete 0903, §2023:4.2.6 recognize-and-name warning band 1560,
  staged-not-implemented 0899. A wave that does not need its whole reservation releases the remainder in its own edit rather than leaving a
  hole.
- **The transcription is lossy in a directed way.** `specs/ISO_COBOL_2023.md` is OCR'd from the printed standard: rule TEXT survived
  faithfully, DIAGRAMS did not, and every normative defect found is FALSELY RESTRICTIVE (legal source made to look illegal). Treat any grammar
  rule, diagnostic or conformance expectation derived from a FIGURE as suspect until that figure has been checked against the printed page:
  `pwsh`/`python3 scripts/render-spec-page.py <page>` (anchor `page-N` is PDF page N). Never derive a general format from prose alone. The
  standard's own Introduction permits reproducing it in whole or in part provided the acknowledgment paragraphs are carried (they are, at page
  28), and the copy is licensed, so a page that cannot be transcribed FAILS LOUDLY with a `TRANSCRIPTION-FAILED` marker and is never
  summarised.
- **Out-of-range table occurrences are UNDEFINED.** Never assert that they default to spaces or zero (§2023:13.18.63.4).
- **Other registers: consult them, never duplicate them here:** §8 forward-residue ledger, §11 analysis backlog, §12 risk register.
- **Design SSOT** is `docs/DESIGN.md` plus the `docs/rearchitecture/DESIGN-*.md` deep-dives.

---

# PART I — THE PLAN

## §1 North-star architecture (the end state)

A single commercial-quality COBOL→C# compiler (`cobol.exe`) that translates COBOL into idiomatic, typed-native C#
compiled by Roslyn, implementing full ISO/IEC 1989:2023 plus correct 85/2002/2014 as "four compilers in one." **FIVE
assemblies with clean layering:**

1. **`WiseOwl.Cobol.Editions`** — a new lowest leaf both Frontend and Compiler reference: an immutable `EditionInfo` (the
   single `DialectLevel` source), a `constructs/`-generated `ConstructRegistry` + `ReservedWords`, a first-class
   `DiagnosticDescriptors` registry (every code = one rule, ISO §, severity, suppress-key), and one
   `EditionSeverityPolicy` — the root fix for today's frontend/compiler edition-metadata duplication.
2. **`WiseOwl.Cobol.Frontend`** — a **superset** single-ANTLR grammar: the edition `{isXXXX()}?` gates are REMOVED so
   every construct parses at every `--std` (a committed-match construct-id **annotation** local to each version-gated
   rule carries identity forward; a forward, identity-carrying lookahead survives ONLY where a construct is genuinely
   ambiguous across editions), ONE generated context-sensitive word set, no dead grammars / no JSON-XML,
   `ReservedWordEditionHints` **deleted**, and a typed `Cst` façade replacing ~336 `GetText()` walks. (See
   `DESIGN-version-conformance-pipeline.md`.)
3. **`WiseOwl.Cobol.Compiler`** — a REAL Binder phase: a manifest-driven `IBindPass` pipeline whose `Requires`/`Produces`
   DAG is asserted at startup, producing an immutable `BoundCompilation` over a pure `Model/` folder where storage
   representation is one computed `StorageForm` discriminator (killing the 7-site mutable `StoreAsImage`) and name
   lookup is one scope-aware `SymbolTable`; a source-generated exhaustive visitor over the sealed bound tree makes a
   missing arm a COMPILE error; the lowering (`WiseOwl.Cobol.Lowering`) decomposes into `ProgramEmitter` + per-verb
   emitters + renderers over an immutable `EmitContext` and builds one emit tree (`DESIGN-emit-tree.md`), which the C#
   printer prints as source and the IL emitter translates to an IL module, behind the **`CodeGenBackend`** seam; a
   structural (non-string) `Place` is built as nodes by `PlaceTree`, and every runtime member is named through the
   generated `RuntimeRefs` catalogue. **The binder is edition-AGNOSTIC** (zero `Check` calls save the UDF exception; the complete remainder is the DESIGN-version-conformance-pipeline §1.1 ledger);
   edition conformance is ONE `VersionConformancePass` over the bound tree, and **bind and emit are SEPARATE phases the
   driver gates** so codegen never runs on an errored tree (`DESIGN-version-conformance-pipeline.md`). Pipeline:
   `parse → bind (edition-agnostic) → VersionConformancePass → emit-if-clean → backend`.
4. **`WiseOwl.Cobol.Runtime`** — the typed-native value library plus one `RunUnit` context owning all run-unit state and
   one `FileConnector`/`FileRegistry` replacing the three duplicated file machines.
5. **`WiseOwl.Cobol.Cli`**.

The legacy engine is deleted (Cut 2, archived at a tag), its differential net first baked into committed greenfield goldens;
and the full ISO §2023:4.2.16 conformance documentation set is published. Hard invariants upheld throughout: typed-native data
only (`byte[]` confined to the sanctioned Tier-C REDEFINES / file boundary), spec-first correctness, one canonical mechanism per
job, no god classes, and a **backend-neutral bound tree so a CIL backend is droppable in (§2.1)**.

## §2 Guiding principles (non-negotiable through the migration)

1. **Migrate by prove-then-delete.** Each phase is independently shippable to `main`. For every mutable flag or
   duplicated computation being retired, compute the new form first, cross-check it against the old across the whole
   corpus, and only then delete the old — never on faith.
2. **Typed-native data ONLY.** A COBOL record IS a C# record struct; an elementary item IS a native field. A `byte[]`
   appears only at the genuine REDEFINES Tier-C codec or a file boundary. Never regress to a byte `ProgramState`.
3. **Spec-first.** Behavior is defined by ISO/IEC 1989:2023 (`specs/ISO_COBOL_2023.md`), derived and cited by § BEFORE
   implementing. The NIST goldens and the GnuCOBOL differential are regression nets with known holes, not authority. Implement each
   feature COMPLETELY to the spec + its deep-dive; tests verify, never scope.
4. **One canonical mechanism per job.** `StorageForm` (not scattered `Pic`/`StoreAsImage`/Tier inference), one
   `RecordLayout` (not 4 offset/width copies), one `CobolLiteral.Decode`, one `PhraseBlocks`, one `SymbolTable`
   lookup, one `IDiagnosticSink`, one `EditionSeverityPolicy`.
5. **Make ordering and completeness STRUCTURAL, not conventional.** The bind pipeline is a manifest of named passes
   with a `Requires`/`Produces` DAG asserted at construction; bound-tree dispatch is a source-generated exhaustive
   visitor so a forgotten arm is a compile error, not a runtime `LoudStmt`.
6. **No god classes.** Real collaborator classes over an injected context (`BinderContext`/`EmitContext`), not
   size-driven `sealed partial class` slicing. Folder = sub-namespace; file = its single public type.
7. **Ownership and immutability.** Passes mutate only through a write handle; downstream phases consume an immutable
   `BoundCompilation` / read-only views. Eliminate every cross-layer write-back (**the emitter must never mutate the
   binder's data model** — the `MarkStoreAsImage` write-back this principle eliminated was the exemplar breach).
8. **Backend-neutral bound tree (see §2.1).** No C# string, Roslyn `Syntax*`, mangled identifier, or format literal ever
   enters a bound node or `Place`. Neutrality is *proven by a second backend*, not merely asserted.
9. **Four editions in one, harness-validated.** Every construct's (edition × behavior) matrix is proven by fixtures;
   VCR status is DERIVED from the harness, never hand-ticked; every gate ships a negative witness; a too-new or removed
   construct fails LOUD with a named construct + edition, never a generic parse error.
10. **Interleave; keep sequencing risk behind the safety net.** Stand up characterization and the golden bake-out FIRST; land the
    independent early feature track (version-gating) on the new editions framework; then the deep data-model/binder/
    emitter rearchitecture; then the big feature waves (OO, national, M3, M4) ONLY on the rearchitected foundation.
11. **Every post-85 feature ships in ONE change set** with its conformance golden, its reject-at-earlier-edition matrix
    rows, and its negative case. Recognized-but-not-
    implemented is a named diagnostic descriptor, never a silent wrong answer.

## §2.1 First-class mandate: SELECTABLE CODE-GEN BACKENDS (Roslyn ↔ CIL)

The compiler **must** support swapping the Roslyn/C# backend for a direct CIL/IL backend (owner goal
`project_dual_backend_goal`), selected at will, **without touching the frontend, binder, or bound tree**. This is not
aspirational — it is a scheduled deliverable and a *cross-cutting architectural driver*, not a late add-on:

- The **bound tree is a backend-neutral IR** — a pure semantic model (resolved symbols, a *structural* `Place` lvalue,
  categories, scaled-integer numeric facts). It must contain **no** C# strings/identifiers, Roslyn `Syntax*`, `using`
  decisions, .NET type names, or format literals. Phases 05/06/07 must each enforce this (see
  `DESIGN-backend-abstraction.md` for the exact contract + the "backend-neutrality" test).
- Code generation is **one visitor per backend over that IR**, behind `CodeGenBackend`; `RoslynBackend` and the future
  `CilBackend` share the model walk, a neutral `RuntimeMembers` runtime-op vocabulary (both call the same `WiseOwl.Cobol.Runtime`), and the ONE CLR
  name allocator `CsNames.Allocate`, whose bind-time names are the module's ABI for both backends. **Backend = Mono.Cecil** (chosen for real portable-PDB /
  sequence-point support — Reflection.Emit lacks it — plus explicit metadata authoring for EXTERNAL/GLOBAL/cross-CALL
  + OO hierarchies, MIT license, decades-mature; isolated in a leaf `WiseOwl.Cobol.Backend.Cil` assembly so the default
  Roslyn path stays Cecil-free). Reflection.Emit is used ONLY for the throwaway seam-proof.
- The **seam-proof lands as PHASE-16 Milestone 0** — a `NullBackend` + a tiny in-box Reflection.Emit `DisplayBackend`
  + the executable backend-contract test — proving `CodeGenBackend` is real and the bound tree carries no C# *by a
  second consumer* before the full backend build-out. (Originally scoped as a post-P07 milestone; P07 closed at
  Step 12 without it, and `DESIGN-backend-abstraction.md` formalizes it as PHASE-16 M0.) **Phase 16** then
  delivers the full `CilBackend`, gated by a **backend-equivalence harness** (the golden corpus byte-identical across
  `--backend csharp` and `--backend srm`).
- ⚠ **Neutrality is broader than `Place`.** The backfill review found the leak reaches into `BoundTree.cs` itself
  (bound *statement* nodes carrying C# path/identifier strings — `BoundSearch.IndexField/DependCount/DynTable`,
  `BoundSetCapacity.TablePath`, `CapacityRegisterPlace.TablePath`, `BoundIndexRef.IndexField`)
  and into the whole **program skeleton** (PC dispatcher, `ICobolProgram` ABI, USE/`__IoCheck`, GLOBAL bridges, entry
  wrapper, file registration) — none of which the original P07 covered. `DESIGN-backend-abstraction.md` folds these
  in as required PHASE-05/06/07 additions + a program-skeleton neutralization checklist (see §7).

Full design: `docs/rearchitecture/DESIGN-backend-abstraction.md` + `DESIGN-codegen-backend.md`. Step-by-step:
Part II §PHASE-16 of this document.

## §4 Phase roadmap (dependency-ordered)

Tracks: **F**=foundation · **R**=rearchitecture · **I**=feature/ISO · **C**=cleanup. The first column marks a phase complete (✅ or ☑), in progress (◐) or not started (☐).

| ☐ | Phase | Trk | Risk | Deps | Title | Doc |
|---|-------|-----|------|------|-------|-----|
| ✅ | 00 | F | LOW | — | Migration safety net (characterization harness, legacy-output bake-out into goldens, corpus consolidation, ref caching) | complete |
| ✅ | 01 | F | MED | 00 | Mechanical namespace rename + dead-grammar / JSON-XML removal | complete |
| ✅ | 02 | R | MED | 01 | `WiseOwl.Cobol.Editions` leaf assembly + first-class diagnostic registry | complete |
| ✅ | 03 | I | HIGH | 02 | Version-**conformance pipeline** (superset parse + ONE two-arm gating pass; **residue-first**) + harness-driven VCR audit; the binder is edition-agnostic save the §1.1 exception ledger | `DESIGN-version-conformance-pipeline.md` |
| ✅ | 04 | R | MED | 02 | Frontend consolidation (generated word-set + shared literal fragments + typed `Cst` façade); D10 (SUBSCRIPT-mode removal) is PHASE 15 §"CUT 2.5" | complete |
| ✅ | 05 | R | HIGH | 00,02 | Unified data model (`StorageForm`, `Model/`, `RecordLayout`, pass scaffolding): `Storage` is computed once and the name is its read-only projection; `RecordLayout` is the ONE width/offset authority (§2023:13.18.44.3 SR8 enforced, COBOL1539); `Binding/Model/` + `PictureAnalyzer`/`StrongTypeModel`; sentinels are `DataItem.Pending`; `RedefinesClass.Classify` | complete |
| ✅ | 06 | R | HIGH | 05 | Real binder phase (manifest pass pipeline, `SymbolTable`, immutable `BoundCompilation`) | complete |
| ✅ | 07 | R | HIGH | 06 | Exhaustive visitor dispatch + binder/emitter god-class decomposition (structural `Place`; FUNCTION-arg grammar; no static-channel IntrinsicRenderer) | complete |
| ✅ | 08 | R | MED | 00 | Runtime library reorg (`RunUnit`, `FileConnector`/`FileRegistry`, role-based folders) | complete |
| ✅ | 09 | I | HIGH | 04,07 | M2 OO rearchitecture (`Oo/` + `OoDriver`) + mandatory 2002 OO completion | complete |
| ☑ | 10 | I | MED | 05,08,09 | M2 residual catalog (national/boolean, pointers, UDF, file-2002, RW/CONSTANT/concat) | complete |
| ☑ | 11 | I | MED | 10 | Deferred-intrinsics backlog at zero + Tier-C rejection single-sourced; the confined-byte[] codec (Step D) is a scheduled increment | complete |
| ☑ | 12 | I | MED | 10 | M3 (COBOL-2014) deltas: DYNAMIC LENGTH, the IEEE float USAGE family (binary32/64 native; binary128/decimal processor-dependent non-support), >>PROPAGATE intro-gate, TYPE TO re-anchor | complete |
| ◐ | 13 | I | HIGH | 11,12 | M4 (COBOL-2023) deltas + EC remnants + behavior rows; the open work is in `kb/Work/` (`work.py next`) | `kb/Work/` |
| ◐ | 14 | I | HIGH | 03,13 | **Step 0: the FOUR-EDITION SPEC-TRACEABILITY INVENTORY (the D13 definition-of-done instrument: every clause/statement/function/directive/format × edition mapped LIVE/STAGED/DISPOSED/GAP; + Step 0a authority-sufficiency + Step 0b SR-enforcement)** + **the D17 OO MANDATORY-SURFACE OPENING WAVE** → matrix closure (VCR zero-todo); §11 analyses A4/A6 run here | Part II §PHASE-14 |
| ◐ | 15 | C | MED/HIGH | 14 | **= v1.0 (D14: 100% conforming across four editions).** G8 legacy retirement (Cuts 1, 2 and 2.5 are decoupled from v1.0) + §2023:4.2.16 conformance docs + runtime namespace flip (Cut 3) + **§"CUT 2.5" D10 SUBSCRIPT-mode removal** | Part II §PHASE-15 |
| ◐ | 16 | R/I | HIGH | 07 (seam) ; 08 (full) | **= v2 (D14: off the conformance critical path). CIL/Cecil backend + backend-neutrality proof.** Every construct family lowers to emit-tree nodes, and the C# printer and both IL writers (`--backend csharp`, `cecil`, `srm`) take every program; CI runs the Conformance population under each (kb/Work PB7251). Open: promoting families to `Lowered` so `--backend auto` writes IL (kb/Work PB6838), the IL image's debuggability (PB7250) and nullable metadata (PB7252) | Part II §PHASE-16 |

> **Phase 16 sequencing:** the emit tree is complete: the lowering builds only nodes (`DESIGN-emit-tree.md`), and every family's
> status in `EmitFamilies` is `Converted`, so an explicit `cecil` or `srm` writes IL for every program while `auto` is still the
> C# back end exactly. A family becomes `Lowered`, and `auto` writes IL for it, when the tests and CI show its programs behave
> through the IL emitter as through C# (kb/Work PB6838). See `PHASE-16` for the milestone breakdown.

> **Version-conformance pipeline (cross-cutting driver, `DESIGN-version-conformance-pipeline.md`).** The
> `VersionConformancePass` over the bound tree funnels every compiler-embedded `ConstructRegistry.Check` call site and is the SOLE edition
> gate; the binder is edition-agnostic (zero `Check`s save the §1.1 ledger), and the pass's parse arm walks the RAW tree (NO bound node
> carries a `.Syntax` back-reference, the BoundTree invariant). `CompilerDriver` splits bind from emit (bind, then the pass, HALT on errors,
> then emit), and `CheckOnly` / `check-batch` / `EditionHarness` / the INV-1 continuity and INV-1-strong legs include the pass's diagnostics.
> Each phase keeps it: the frontend (**P04**) holds the superset grammar plus the committed-match construct-id ANNOTATION convention (grammar
> actions + side-table storage keyed by parse context) and introduces NO edition predicates; the only surviving parse predicates are the two
> load-bearing forward-detects (the openClause `{is2002() || retryPhraseAhead()}?` and the `boolExprAhead()`-based condition ENTRY). The
> real binder (**P06**) makes the pass a NAMED pass in the `IBindPass` manifest: zero `ConstructRegistry.Check` calls in any `IBindPass`
> other than the conformance pass. The emitters (**P07**) contain no edition gating, and emit is unreachable with non-empty diagnostics. A
> NEW edition-gated construct (**P13**) is a `constructs/` row + a superset grammar rule (stamped with its construct-id annotation, or a
> self-identifying bound node) + a `VersionConformancePass` rule + a negative fixture at EVERY earlier edition: NEVER a new parse-time edition
> predicate (unless a proven load-bearing ambiguity needs a forward-detect) and NEVER a binder-embedded `Check`. The matrix-closure gates of
> **P14** reference the `VersionConformancePass`.

## §4.1 — Tooling-first execution order (owner directive: front-load the tooling foundations)

The §4 order is dependency-correct, but the two highest-leverage tooling foundations, the shared visitor and the `SymbolTable`, serve every
later phase: without them each phase pays the ad-hoc-walker tax (duplicated `case Bound` arms across hand-walkers synced by a prose
comment, hand-rolled dispatch, `GetText()` pokes, no symbol table). Evaluation: `docs/rearchitecture/EVAL-antlr-leverage-and-traversal.md`.
Every later phase leverages them instead of hand-rolling; this ordering changes *execution order*, not the phase numbers.

| Exec | Work |
|------|------|
| **A** | **Source-generated exhaustive bound-tree visitor.** `WiseOwl.Cobol.Compiler.SourceGen` is a Roslyn incremental generator (`BoundVisitorGenerator` + `[BoundNode]` + generated `Accept<T>`/`IBound*Visitor<T>` + `BoundStatementTree.StatementChildren`); the walkers, the emitter dispatch and the renderers use it. |
| **B** | **`BinderDriver` → immutable `BoundCompilation`:** the declared `GroupTail` manifest with the `VersionConformancePass` as the NAMED terminal pass; one DAG + DEBUG watermark gate; sealed `IReadOnly` binder collections; the ONE scope-aware `SymbolTable` (`TryResolve`/`TryResolveIndex`/`IndexCellOf` over explicit `Scope`, per binder). |
| **C** | **Unified data model:** collected facts feed `StorageFormPass`; readers use `Storage`/`RecordLayout` (SR8 enforced, COBOL1539); `Binding/Model/` + `PlaceDecorator` + `StrongTypeModel` + `PictureAnalyzer`. |
| **D** | **Both god classes dissolved;** structural `Place`; FUNCTION-arg grammar; no IntrinsicRenderer static channel. |
| **E** | **The inline edition gates are folded into the two-arm `VersionConformancePass`** (each row in the version matrix); the canonical §1.1 gating-exception ledger is in `DESIGN-version-conformance-pipeline.md`. |
| **F** | P08-P16: runtime reorg, feature waves (M2/M3/M4), matrix closure, G8 legacy cut, CIL backend, on the tooling-leveraged foundation. |

**Guiding rule:** any NEW tree traversal uses the ONE generated/shared visitor (bound tree) or the ANTLR generated visitor/listener (CST),
never a fresh bespoke `switch` (`[[feedback_one_mechanism_per_job]]`).

## §6 Owner decisions (ALL RESOLVED — D1–D20)

**ALL RESOLVED by the owner.** The rulings are recorded below. Where the ruling equals the recommended
default the phase docs already assume it (no change needed); the ONE exception is **D10** — an owner override that
EXPANDS PHASE-04 (see the note under the table).

| # | Decision | Owner ruling |
|---|----------|--------------|
| D1 | Namespace rename timing (the legacy namespace root → `WiseOwl.Cobol.*`). | ✅ **Pull forward to Phase 01** (mechanical; reduces G8 to a pure deletion). |
| D2 | The edition/diagnostics home. | ✅ **New `WiseOwl.Cobol.Editions` leaf assembly** that both Frontend + Compiler reference. |
| D3 | JSON/XML (non-ISO; 0 spec occurrences). | ✅ **Hard-delete now** (Phase 01). |
| D4 | CIL/Cecil backend. | ✅ **Active — Phase 16 (Mono.Cecil).** |
| D5 | Structural `Place` (backend-neutral IR). | ✅ **Mandatory & not deferrable** (the §2.1 neutrality contract). |
| D6 | Binder output immutability. | ✅ **Fully read-only `BindModel`** — passes mutate only via explicit write handles; emit consumes read-only views. |
| D7 | Bound-tree dispatch exhaustiveness. | ✅ **Roslyn source generator** (compile-time exhaustive visitor; a forgotten arm fails the build). |
| D8 | Tier-C confined-`byte[]` codec. | ✅ **Implement in Phase 11 as its own increment**; single-source the loud rejection until then. |
| D9 | Binder decomposition granularity. | ✅ **One class per verb (~18)** over an injected `BinderContext`. |
| D10 | SUBSCRIPT lexer-mode. | ✅ **FULLY REMOVE** the lexer `SUBSCRIPT` mode + the binder subscript re-parse (a grammar-level `x(i)` rule) — the ambitious option, NOT the "defer" default. **The ruling belongs to PHASE 15 §"CUT 2.5"**, which runs after P15 Cut 2 deletes the legacy compiler's shared `SUB_*`/`SubscriptEntryContext` consumer. Designed in `DESIGN-frontend-grammar.md §9`. |
| D11 | Emitted `.g.cs`. | ✅ **Keep always-on** (a Roslyn-backend debugging artifact; the CIL backend emits IL, not `.g.cs`). |
| D12 | national (`PIC N`) / boolean (`PIC 1`) representation. | ✅ **The VALUE CARRIER stays CHARACTER-width** — one C# `char` per position on the shared `CobolString` substrate (D-N1/D-B1). ⚠ That is a statement about the CARRIER, never about what an item OCCUPIES. A `USAGE BIT` item occupies BITS (§2023:13.18.60.4 GR5) and images packed — design **D19**. Its carrier is unchanged, which is exactly why every MOVE/compare/ref-mod path was untouched. |
| D13 | The conformance TARGET reading. | ✅ **100% CONFORMING** per ISO §2023:4.2.1 (*"To conform … an implementation of standard COBOL shall provide the required normative elements specified in Clause 6 … through Clause 16 … and optionally meet the normative elements identified in A.4 … and meet the criteria of 4.2.2 through 4.2.17"* — §2023:4.2.16, the USER DOCUMENTATION criterion, is one of the criteria it pulls in, not the definition): the MANDATORY core of each edition complete + every required implementor documentation item (§2023:4.2.16) — with optional modules/processor-dependent elements permitted to remain **documented non-support** (§2023:4.2.6/§2023:4.2.7/Annex A; the CONFORMANCE.md dispositions are part of the deliverable, not a waiver). "Implement every optional module" is explicitly NOT the target; claiming one later is a new owner decision. The definition of DONE is the PHASE-14 Step-0 traceability inventory reaching zero-GAP/zero-UNKNOWN (every row LIVE, STAGED-with-schedule, or DISPOSED). |
| D14 | RELEASE MILESTONES. | ✅ **v1.0 = the P15 exit** ("100% conforming, four editions" — the D13 target achieved and documented). **P16 (the CIL backend) = v2** — an architecture deliverable, explicitly OFF the conformance critical path. Intermediate nameable milestones: **M4-beta** = the P13 merge to `main`; **conformance-mapped** = P14 Step 0 complete (every GAP scheduled). The legacy deletion (P15 Cuts 1, 2 and 2.5) is decoupled from v1.0; v1.0 = zero GAP + Cut 3 + the §2023:4.2.16 documentation. |
| D15 | SCOPE-CONTROL RULE. | ✅ Every new finding/analysis output lands TIERED: **CONFORMANCE-BLOCKING** (may gate a phase exit) · **QUALITY** (scheduled work, never gates) · **POST-v1.0**. Only CONFORMANCE-BLOCKING items may extend a phase's exit criteria; the tier is assigned when the item is filed. |
| D16 | THE P13 CLOSE-LINE. | ✅ P13 closes on: the M4 feature waves (the grammar batch + Wave D) + review fixes to P13-LANDED code only + Wave I close. The REST of the §24 fix queue is formally RESCHEDULED into P14's GAP-closing work (the Step-0 inventory re-derives and re-tiers it). P13 is thereby bounded at ~4–6 sessions. |
| D17 | THE OO MANDATORY SURFACE (review V16–V19). | ✅ **Implement inside P14 as its own wave — the P14 OPENING FEATURE WAVE** (inline `::` invocation identifier form + disposition of the shipped non-ISO statement rule · object-view §2023:8.4.3.5 · ACTIVE-CLASS/ONLY §2023:13.18.60.2 · parameterized classes/interfaces + REPOSITORY EXPANDS/AS). Spec-first; sized 4–8 sessions; runs beside the Step-0 inventory. |
| D18 | HISTORICAL-STANDARDS ACQUISITION (the A1 trigger). | ✅ **PRE-AUTHORIZED if needed**: should Step 0a find per-edition facts underivable from the 2023 spec, acquiring the 1985/2002/2014 standards proceeds without a further decision round. The owner's stated expectation: the 2023 spec correctly identifies every statement's version across editions, so A1 is expected to CONFIRM derivability — the pre-authorization is the hedge, not the plan. |
| D19 | C4/C5 STAY IN THE GRAMMAR BATCH. | ✅ PICTURE EDITING and PERFORM Format 3 are **retained in the P13 grammar batch** with their spec forks adjudicated inline, rather than deferred to dedicated waves. D16's close-line is therefore unchanged. (Adjudication outcome: 4 of the 5 claimed forks dissolved into spec — see D20 for the one that did not.) |
| D20 | `>>TURN` INSIDE AN EXCEPTION-CHECKING PERFORM. | ✅ **FLAT BAN, SUPPRESSIBLE WARNING.** A `>>TURN` written anywhere lexically within a format-3 PERFORM — `imperative-statement-1` included, not just the handler phrases — draws a suppressible conformance warning citing §2023:7.3.25.3 SR5; the program still compiles (§2023:4.2.2 requires only an optionally-invoked warning for syntax-rule violations), and §2023:14.9.28.4 GR14 sentence 4's semantics are still implemented for the accepted case. Use **ONE shared lexical-containment predicate** for TURN/PUSH/POP (singular-mechanism rule) — do not build a second region-partitioned predicate. **The REJECTED reading, recorded so it is not re-litigated:** the "narrow" reading holds that SR5's wording ("exception **processing** PERFORM") deviates deliberately from the sibling PUSH/POP bans ("exception **checking** PERFORM") and that §2023:3.70 scopes "exception processing procedures" to the WHEN-phrase handlers, so SR5 would ban `>>TURN` only inside WHEN/WHEN OTHER/WHEN COMMON/FINALLY; it is further supported by GR14's implicit `PUSH ALL` + `TURN OFF ALL` … `POP ALL` bracket spanning exactly the handler region (a `>>TURN` there is unwound before END-PERFORM, which is what a syntax rule should forbid), whereas one in `imperative-statement-1` has both a specified effect (GR14 s.4) and specified survival (GR22). It was rejected because **Annex D.16.4 uses the phrase "exception-processing PERFORM statement" for the PUSH/POP ban** — which is stated normatively as "exception checking" and which both readings agree is whole-statement — so the two phrasings are drafting synonyms and the narrow reading's sole tie-breaker fails. Honest residual: D.16.4 is informative, and SR5's wording deviation remains unexplained under the adopted reading. |

> **D10 belongs to PHASE 15 §"CUT 2.5".** The owner override: FULLY remove the lexer `SUBSCRIPT` mode AND the binder subscript re-parse,
> replacing them with a grammar-level subscript (`x(i)`) rule (retaining the minimal ISO §2023:8.3.5-compelled WS mechanism per
> `DESIGN-frontend-grammar.md §9.4`). It cannot land in PHASE 04's byte-neutral window: the legacy compiler consumed
> `SUB_*`/`SubscriptEntryContext` (`ExpressionBinder.BindSubscriptEntry`), so the SUBSCRIPT machinery could not leave the SHARED grammar until
> the legacy tree was deleted (PHASE 15 Cut 2). D10 runs as the **§"CUT 2.5"** sub-track (staged D10.1–D10.5, §9.5), immediately after Cut 2.
> See PHASE 15 §"CUT 2.5" and `DESIGN-frontend-grammar.md §9`.

## §7 Backfill findings & roadmap refinements

Gaps surfaced by the re-run survey/critique units and the dual-backend track, folded back into the phase docs.

Six survey/critique units + the dual-backend track were re-run after schema failures in the main workflow. Their
verdict: **the 16-phase plan is sound and its diagnoses match the code almost line-for-line** — the refinements below
are corrections/extensions, not missing pillars. Each refinement applies to the phase it is tagged with (detail +
file:line in the cited `SURVEY-*.md` ROADMAP GAP CHECK sections).

- **R1 — Backend-neutrality is broader than `Place`** *(→ PHASE-05/06/07, PHASE-16).* The C#-leak reaches into
  `BoundTree.cs` itself (bound *statement* nodes carry C# path/identifier strings: `BoundSearch.IndexField/DependCount/
  DynTable`, `BoundSetCapacity.TablePath`, `CapacityRegisterPlace.TablePath`, `BoundIndexRef.IndexField`)
  and into the whole **program skeleton** (PC dispatcher, `ICobolProgram` ABI, USE/`__IoCheck`,
  GLOBAL bridges, entry wrapper, file registration) — none covered by the original P07. Fold in the exact PHASE-05/06/07
  additions + the program-skeleton neutralization checklist in `DESIGN-backend-abstraction.md`; the runtime is named
  through one generated catalogue for every back end (`RuntimeRefs` in the lowering, `RuntimeMembers` in `Backend.Cil`). *(DESIGN-backend-abstraction.md)*
- **R2 — Frontend diagnostics stay stringly-typed** *(→ PHASE-02, PHASE-04).* PHASE-02's diagnostic registry is scoped
  to the compiler side; the frontend preprocessor emits the `07xx/08xx/09xx` band as bare string literals with no
  descriptor (`TurnDirectiveProcessor`/`ReferenceFormatProcessor`/`CopyProcessor`), so the "one diagnostic model" exit
  criterion could be declared met while a second stringly-typed path survives. Also: `ConditionalCompilationProcessor`
  (2002+ `>>DEFINE/IF`) is never edition-gated though its sibling is (correctness), and a `SourceLocation.Line`
  0-vs-1-based off-by-one between parser and preprocessor. *(SURVEY-frontend-plumbing.md)*
- **R3 — Run-unit statics under-scoped** *(→ PHASE-08).* PHASE-08 limits Intrinsics to
  "Pow10+clock," leaving `CobolIntrinsics._random`, `CobolSort.Files`, `ExternalSwitches.States`, and
  `CobolTable.Scratch<T>.Slot` (a `ref`-returning process-global generic static) as un-homed run-unit state — so the
  "ONE owner of run-unit state" exit criterion is NOT actually met and concurrent/repeat in-process run units collide
  on RANDOM/SORT/switches. Home ALL of them on `RunUnit`. *(SURVEY-runtime-io-control.md)*
- **R4 — Data-model: the OO cross-unit `StorageForm` harmonization is the real risk** *(→ PHASE-05).* The `StorageForm`
  bet is validated (COMP-3 is the same `long` as DISPLAY; the ~5 concurrent numeric representations the
  pre-rearchitecture engine reconciled only by mutating a public `StoreAsImage` flag are now one computed `StorageForm`). But the OO override-
  harmonize step (the OO crossing harmonize in `BindPipeline`) is a *pairwise cross-unit* reconciliation between two independently-bound
  formals — the design assumes it collapses to "one declarative per-item rule" and under-specifies it; it is the hardest
  parity risk. Also: the Tier-C `byte[]` codec (D8) stays unimplemented, so the "unified" model still cannot represent
  common mixed-usage REDEFINES; and the `Place`-from-`StorageForm` mapping must distinguish *phantom* items (CAPACITY
  register, RENAMES alias) from real stored ones. *(SURVEY-xcut-data-model-coherence.md)*
- **R5 — Encapsulation: pillars adequate, 4 refinements** *(→ PHASE-06/07/09).* The plan's `BinderContext` +
  `SymbolTable` + immutable `BoundCompilation` (deleting `MarkStoreAsImage`) fix all three worst offenders (emitter
  mutating `DataItem`; the bind pipeline living inside the emitter, now `BindPipeline` run by `BinderDriver`; the public-dictionary
  blackboard). Refinements: (a) the P6 `OoBindCallbacks` seam temporarily re-introduces an emitter→binder callback —
  P9 removes it; (b) the settable `DataBinder.OoClasses` handshake is a write channel not in the
  Step-5 sealing list; (c) `WholeGroupReferenced` needs a named `UsageCollectionPass` owner, not the resolver's
  incidental mid-resolve writes; (d) `ProcedureBindPass`/`StorageFormPass` must be *required* in the manifest (no "or
  leave a TODO" escape) so the whole-group→storage-form ordering watermark actually holds.
- **R6 — Doc-drift + G8 flip under-scopes direct compile-time runtime calls** *(→ PHASE-08, PHASE-15).* `CobolNum`'s
  class doc wrongly describes a native-`long` engine with an "Int128 escape hatch" that does not exist (computation is
  Int128-uniform; `long` is storage-only) — correct it and name the `CobolNum.Store` funnel as the unifying invariant.
  The G8 namespace flip is scoped to emitted `using`s, but the compiler makes **direct** compile-time calls into the
  runtime (`CobolEdit.Format`/`MaskScale` for constant-VALUE folding) that the flip must also cover.

### Improvement registry (I1–I4)

Owner-proposed refinements, each anchored to EXISTING infrastructure with **zero architecture impact**
(the bound-tree shape, the edition data, and the conformance machinery already exist). Adopted as below, with the
mechanism refinements noted inline. These turn already-asserted invariants into tests of what the compiler does and publish
already-derivable coverage; none change the pipeline.

- **I1 — Bound-tree backend neutrality** *(→ PHASE-16 M0).* R1's neutrality claim is proven by a second consumer: a
  non-C# back end consumes the bound tree and prints what the Roslyn back end prints. The leaks are the C#-SPECIFIC
  patterns R1 enumerates (`*.CsName`, `*.TablePath`, `*.IndexField`, `*.DependCount`, the `*.DynTable` path string —
  i.e. mangled identifiers / .NET type names / Roslyn `Syntax*` / format literals), NOT legitimate COBOL-domain strings
  (data-names, literal text, PIC). The R1-listed existing leaks are the P16 M0 neutralization checklist.
  ⚠ **Anchor correction:** the seam-proof (`NullBackend`/`DisplayBackend` + the contract test) is **PHASE-16
  Milestone 0** per `DESIGN-backend-abstraction.md`, NOT "PHASE-07 Step 13" — P07 closed at Step 12 and
  the seam-proof did not land there. *(R1; DESIGN-backend-abstraction.md)*
- **I2 — ICE-free robustness** *(→ PHASE-14).* The §1.4 loud-failure invariant holds
  against MALFORMED input: `CompilerInvocationHarness.TryCompile` over a deterministic **one-token-deletion corpus of
  the committed NIST sources** must never throw an uncaught exception — only diagnostics or a clean success (an
  internal compiler error is a bug, a NAMED diagnostic is the contract). ⚠ **Refinement:** do NOT commit the mutated
  corpus (NIST × per-token ≈ 10^5 files → repo bloat); commit the harness + a fixed seed and GENERATE the deletions at
  test time (reproducible). Explicitly a bounded deterministic corpus, NOT a continuous fuzzer. *(§1.4)*
- **I3 — Edition-delta coverage report** *(→ PHASE-14 deliverable; published PHASE-15).* `scripts/gen-edition-delta-
  report.ps1` (a sibling to `gen-vcr.ps1`) folds `constructs/` + `docs/VERSION_CHANGE_REFERENCE.md` +
  `docs/CONFORMANCE.md` dispositions into `docs/EDITION-DELTA-COVERAGE.md` — Supported / Deferred / Rejected-loud
  tables per 2014→2023 (and prior) delta. Land the generator at **P14** (all source data exists now;
  it also renders the live P13 wave rollup) and finalize/publish with the **P15** conformance docs.
  *(VERSION_CHANGE_REFERENCE.md, the construct catalogue, CONFORMANCE.md, gen-vcr.ps1)*
- **I4 — Negative-corpus edition-boundary coverage** *(→ PHASE-14, extends exit criterion 4).* EC#4 already
  asserts every DIAGNOSTIC descriptor has ≥1 negative case; I4 adds the orthogonal CONSTRUCT×EDITION axis:
  `NegativeCorpusCoverageTests` enumerates every `constructs/` row and asserts a below-edition negative fixture
  exists at each earlier-edition boundary the construct crosses (introducedIn 2023 ⇒ 85/2002/2014 witnesses; 2002 ⇒
  85). A missing fixture fails the coverage assertion; `gen-negative-stubs.ps1` only scaffolds the fixture files to
  author. Scoped against the existing `VersionMatrixTests` (which already
  compile-and-reject per edition from each row's `source`/`expectDiagnostic`): I4 adds the COMPLETENESS check, never
  duplicate reject-tests. *(§2 principle 11; the VCR / version-matrix harness)*

## §8 CONSOLIDATED FORWARD-RESIDUE LEDGER (absorbed from the retired phase docs; every named residue lives HERE now)

- **P10 residues (by name):** INITIALIZE-over-pointer-categories · line-seq 06/09/71 + REWRITE + the LINE SEQUENTIAL gate · keyed GR10a FPI
  + keyed ADVANCING emission · cross-run-unit sharing · multiple-LINE repetition (+
  report-OCCURS family) · narrowed-1509 shapes · signed-leaf strong ordering (0899 `strong-group-ordering-
  signed-leaf`) · MAX/MIN-under-explicit-collating.
- **P12 residues:** external-float `E` PICTURE (staged 0899) · FUNCTION-POINTER runtime + restricted
  PROGRAM-POINTER + `ADDRESS OF` spellings (staged 0899) · >>PROPAGATE §2023:7.3.21.3 SR1
  placement (the runtime semantics are implemented) · DYNAMIC LENGTH national FUNCTION LENGTH/BYTE-LENGTH runtime paths (staged
  loud; also inventory row A.4.5-Partial).
- **P13-session residues:** UDF/INVOKE activation boundaries carry EC-EXTERNAL site-mask 0 (no raise there; the
  INVOKE GR7d leg needs the OO activation seam) · Tier-C confined-`byte[]` codec (DESIGN-data-model §2.3;
  deferred, design needs re-basing) · the Wave-I documented follow-ons (SET SIZE SR34 compile check; PERFORM
  UNTIL EXIT SR8 nested-under-VARYING) · everything in the review ledger §24 fix queue (the fix SSOT).
- **P7 pickups still queued:** SymbolTableBuilder-owned storage · route `NameResolution.ResolveUnqualified` +
  the StatementBinder condition lookup through the `SymbolTable` · image-fact caching (O(subtree) perf).

## §9 Commands + corpus layout (reference)

- CLI probe (from a scratchpad dir): `cobol.exe <src.cob> --std 85|2002|2014|2023 -o out.dll --run`.
- Greenfield conformance: `dotnet test tests/WiseOwl.Cobol.Tests.Conformance` · unit: `tests/WiseOwl.Cobol.Tests.Unit` ·
  characterization: `tests/WiseOwl.Cobol.Tests.Characterization` · the CLI-level NIST run: `bash scripts/guard-fast.sh`, which drives
  `cobol` (`=== NIST (cobol): … ===`).
- The conformance suite: `conformance-suite/cases/<clause>-<Name>/<id>.cob|.out` (WiseOwl's own behaviour in
  `wiseowl/cases/`), each with a metadata header (`rules`, `accept`, `source-format`); refused programs are
  `wiseowl/diagnostics/<id>.json` files (`refuse-at`, `expect`); `ConformanceSuiteTests` is the runner
  (conformance-suite/README.md). Matrix rows: `tests/version-matrix/constructs/` (+ `reserved-words.json`); regen `.g.cs` via
  `scripts/gen-constructs.ps1` / docs via `gen-vcr.ps1`, `gen-diagnostics-doc.ps1`.
- Work register: `python scripts/spec/work.py check` (frontmatter well-formed, and the register against the inventory).

## §10 Document map (post-consolidation)

- **THIS DOC** — the only plan. `DEVLOG/` — the history. `docs/DOC_INDEX.md` — the doc registry.
- **Design SSOTs (unchanged):** `docs/DESIGN.md` (+ §0.5 deep-dive list) · `docs/rearchitecture/
  DESIGN-*.md` (10) · the subsystem `*_DESIGN.md` corpus.
- **Records (unchanged):** `PHASE-11-scout-notes.md` (durable spec-to-code traceability) · `docs/CONFORMANCE.md` (the §2023:4.2.16 record) ·
  `docs/VERSION_CHANGE_REFERENCE.md` + `docs/DIAGNOSTICS.md` (generated).
- **Frozen analyses:** SURVEY-*/EVAL-* are pre-rearchitecture analyses (cited by §7 and the
  review ledger); delete at the P15 doc sweep.


## §11 ANALYSIS BACKLOG (owner-recorded — the durable register of USEFUL-BUT-MISSING analyses; every row has a scheduled home)

   ⛔ **THE ROWS MOVED TO `kb/Work/` — THIS SECTION IS THE RATIONALE, NOT THE REGISTER.**
   All 17 analyses are now notes (`kb/Work/A*.md`, `kind: analysis`) alongside the defects, so one query
   answers "what is left" across both. A table here as well was a SIXTH register re-forming — the exact
   thing CLAUDE.md rule 8 forbids, and it appeared because the migration copied the rows without retiring
   the source. Ask the register:

   | to ask | run |
   |---|---|
   | the analysis backlog | `python scripts/spec/work.py analyses` |
   | everything actionable | `python scripts/spec/work.py next` |

   ⛔ **Do not restore a table here.** If an analysis needs recording, add or edit its `kb/Work/` note.


## §12 RISK REGISTER (top risks to v1.0; review at each phase close)

| # | Risk | Trigger | Response |
|---|---|---|---|
| R-1 | The D17 OO wave overruns (largest single feature block, 4–8 sessions) | the wave slipping past session 8 | Split: land inline-invocation + ACTIVE-CLASS first (smaller), re-tier object-view/parameterized-classes with a D15 review; v1.0 date moves only on owner sign-off |
| R-2 | Step 0a finds underivable per-edition facts | any "underivable" inventory row | D18 pre-authorized acquisition of the historical standards; rows carry documented assumptions in the interim |
| R-3 | A perf surprise in the Tier-B storage model | the Step 12 cost model flags an order-of-magnitude issue | the benchmark compares against GnuCOBOL; escalation is an architecture decision |
| R-5 | Inventory GAP-count blowout re-opens unbounded scope | Step 0 yields ≫ expected GAP rows | D15 tiering at fold time: only CONFORMANCE-BLOCKING rows gate v1.0; QUALITY/POST-v1.0 scheduled behind it |


---

# PART II — LIVE-PHASE EXECUTION DETAIL (absorbed step-by-steps)

# PHASE-14 — Step 0 traceability inventory → matrix closure

### Goal

Close the version-correctness program to zero open work. Concretely: (1) drive every row of `docs/VERSION_CHANGE_REFERENCE.md` (VCR) to
`green`/`GATED` or a written disposition — no `TODO` survives; (2) the INV-1 / INV-2 / INV-3 properties hold in both strict and permissive
modes, **including golden re-match at `--std 2023` (INV-1-strong at the shipping default edition)**; (3) every registered diagnostic
descriptor has ≥1 negative-corpus case.

**OUT of scope (P15):** the static runtime façades' deletion (the namespace flip came with the product rename) and the §2023:4.2.16
documentation.

### Exit criteria

1. **VCR zero-TODO:** every row is `GATED`/`green` or carries a written disposition (a `DISPOSITION:` note with an ISO citation and the
   reason it is intentionally not gated). The status column is generated from the matrix (Step 2).
2. **Edition-band tracing:** every strict later-edition failure of a COBOL-85 program traces to a recognized edition-band code
   (0801/0802/0810/0811/0873/0875–0879/0882/0893/0900-band); the 2023-permissive golden run byte-matches.
3. **INV properties:** INV-1 (strict + permissive, weak *and* the strong `--std 2023` golden re-match), INV-2 (introduction-gating both
   directions), INV-3 (behavior-variant rows) all hold.
4. **Negative corpus:** every diagnostic descriptor in the registry (P2) has ≥1 negative-corpus case.

### STATUS

`IN PROGRESS` — the Step-0 inventory is the instrument: `python scripts/spec/edition_status.py --edition <1985|2002|2014|2023>` prints each
edition's state.

---

### Rationale

- **Version-gating was unaudited and the VCR ledger was stale** (`DESIGN-edition-framework.md` P7/P8). The "four compilers in one" mission
  (`docs/VERSION_TEST_MATRIX_DESIGN.md`) is only validated at its deltas/boundaries; a `TODO` row is an un-proven claim. P3 made the
  status harness-driven (`scripts/gen-vcr.ps1` + `--emit-status`); P14 is where the burn-down reaches zero.
- **The default shipping edition (2023) must be behaviorally executed** (`COMPLETION_ROADMAP_COUNCIL.md` decision #10). The
  `WISEOWL_COBOL_NIST_STD` / `WISEOWL_COBOL_NIST_PERMISSIVE` override (`NistDifferentialTests.cs`) re-targets the whole golden run to
  `--std 2023 --permissive`; P14 makes that run a first-class test.
- **A registered diagnostic needs a witness.** P2 built the first-class descriptor registry; a registered code with no negative-corpus case
  can hide behind the 0899 catch-all or `1533`-style code reuse.

---

### Steps

##### Step 0 — THE FOUR-EDITION SPEC-TRACEABILITY INVENTORY (the D13 definition-of-done instrument)

**Why.** D13 sets the target: 100% CONFORMING per §2023:4.2.1. Every earlier coverage instrument was partial (the audit missed mandatory OO
surface; capped-sample finders cannot certify completeness). "All remaining work" is unknowable without a clause-level map.

**The artifact.** `docs/rearchitecture/TRACEABILITY-INVENTORY.md` + `tests/version-matrix/inventory/`
(machine-readable; the .md renders from it). One row per construct at CLAUSE/STATEMENT/FUNCTION/DIRECTIVE/FORMAT
granularity — §7.3.x directives · §8 fundamentals sub-clauses (incl. the EC catalog raise surface, identifier
forms §2023:8.4.3.x, operators) · §9 I-O concepts + the §2023:9.1.13 status table · §10–§12 division/paragraph clauses ·
§2023:13.5–13.18 entry types + clauses · §2023:14.9.x statements PER FORMAT · §15.x functions · the §2023:4.2 conformance
obligations + Annex A implementor-documentation items (cross-referenced to CONFORMANCE.md). Rows carry
per-edition applicability flags (85/2002/2014/2023), NOT 4x duplication. SR/GR-level notes only on PARTIAL rows.

**The four states:**
- `LIVE` — implemented; row cites the code seam + the test/golden that proves it.
- `STAGED` — recognized and rejected LOUD with a NAMED diagnostic; row cites the descriptor.
- `DISPOSED` — documented non-claim per CONFORMANCE.md (§4.2.6/§4.2.7/Annex A — conforming); row cites the row.
- `GAP` — anything else (unimplemented+silent, generic parse error, untested claim, wrong behavior).
`UNKNOWN` is a transient load-state.

Every `GAP` row has an owner: a `kb/Work/` note or an explicit CONFORMANCE.md disposition (which converts it to `DISPOSED`). The definition
of done for the whole mission is checkable: 100% conforming = zero GAP rows.

**Step 0a — the per-edition AUTHORITY SUFFICIENCY analysis (§11 row A1).** For every pre-2023 applicability flag the inventory assigns,
record the DERIVATION AUTHORITY: the 2023 text / an Annex E backward statement / a NIST fixture / or NONE (underivable). Any "underivable"
class escalates to the owner as a decision (acquire the historical standard vs a documented assumption).

**Step 0b — the SR-ENFORCEMENT pass (§11 row A2; deepens the inventory).** For each inventory row, its SRs get one of: ENFORCED
(diagnostic + fixture cited) / LENIENT (dialect-registered leniency) / UNENFORCED (glued VALUEs, DISPLAY UPON, ASSIGN USING, BWZ/JUST/SIGN).
Every UNENFORCED SR either gets a scheduled fix or a leniency-registry entry, and feeds the negative corpus.

#### Step 0-W — the OO MANDATORY-SURFACE OPENING WAVE (owner decision D17)

The four mandatory gaps V16–V19, implemented as ONE feature wave, with a golden and a below-edition negative per construct: (1) **inline
method invocation** (implemented): the ISO §2023:8.4.3.4 IDENTIFIER form `{class|id} :: literal [(args)]` in every sending position
that admits a function-identifier, over the §2023:8.7.4 `::` lexer token; the registry row is
`inline-method-invocation-2002`, gated on RECOGNITION (the ISO introduction is 2002, not 2023);
(2) **object-view** §2023:8.4.3.5 (`identifier AS [FACTORY OF] class [ONLY] | interface | UNIVERSAL`) +
the EC-OO-CONFORMANCE raise site; (3) **USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS + the ONLY phrase**
§2023:13.18.60.2 (today ACTIVE-CLASS mis-diagnoses as unknown-class); (4) **parameterized classes/interfaces**
(CLASS-ID/INTERFACE-ID USING, REPOSITORY EXPANDS/AS — mandatory 2023 surface) — USING + EXPANDS are implemented
(`OO_DESIGN.md` D12 — one ordinary class per expansion, by re-parse); the
class-/interface-specifier `AS literal` is not yet parsed. CONFORMANCE-BLOCKING (D15).

#### Step 1 — Drive the VCR to zero-TODO (green/GATED or written disposition)

**Files:** `docs/VERSION_CHANGE_REFERENCE.md`; per-row, a `constructs/` row (`tests/version-matrix/constructs/`) + its `VersionConformancePass`
check (the ONE gating mechanism — never a binder-embedded `Check`; see `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`);
`tests/conformance/negative/<row>.{cob,err}` for each newly-gated row.

For each `TODO` row, ONE of:
- **Gate it** (the row names a real, in-scope gating obligation whose feature is implemented): add/confirm the `constructs/` row + its
  `VersionConformancePass` check + a negative witness, then flip the status to `GATED` with the code and site.
- **Disposition it** (the row is intentionally not gated — e.g. an Annex A.4 documented-non-support module per ratified decision #3, a
  behavior with no observable edition delta, or a spec-undefined choice): replace `TODO` with `DISPOSITION: <one line + ISO § + reason>`.
  Non-support dispositions trace to a `COMPLETION_ROADMAP_COUNCIL.md` §5 decision (screen/MCS/commit-rollback/locale/extended-letters/
  A.4.8/A.4.13/VALIDATE) or the §2023:4.2 conformance document.

Natural row families: Table 1 (2014→2023 E.2 substantive), Table 2/3 (new directives / reserved words), Table 5 (behavior rows), the
archaic/obsolete flags (VCR 89/90/126/127), the 85→2002 interim rows. Each is derived from the edition's own text and cites the § in the row
and (for a gate) in the code.

#### Step 2 — VCR status is derived from the matrix

`scripts/gen-vcr.ps1` regenerates every row's status column from `constructs/` + a `VersionMatrixTests --emit-status` run (a row is `GATED`
iff its `(construct × edition)` cells pass; `DISPOSITION` rows are pass-through from a `disposition` field in `constructs/`), so a status is
never hand-ticked (`DESIGN-edition-framework.md` §2.10 / P8).

#### Step 3 — INV-1-strong at `--std 2023`

`Inv1StrongGoldenTests` compiles AND runs every golden-bearing program in `corpus.tsv` (status `green`) at `DialectLevel: 2023, Permissive:
true` and compares the normalized output with `tests/nist/valid/<name>.txt`, sharing one NIST runner with `NistDifferentialTests`
(`RunNist` / `Normalize` / `Chains`). The env override stays for ad-hoc runs at 2002/2014. A program that differs at 2023-permissive is a
version-gating bug: triage it against a VCR behavior row and fix the gate (decision #10).

#### Step 4 — Complete the negative corpus

`DiagnosticRegistryCoverageTests` enumerates every `DiagnosticDescriptor` in the P2 registry and asserts each `Code` is unique and appears
in ≥1 negative-corpus `.err` case (or an inline diagnostic-snapshot case for codes no whole-program `.cob` can trigger, e.g. internal ICE
guards, each allowlisted with a reason). Each uncovered code gets a minimal `<name>.cob` that triggers it + a `<name>.err` naming the code,
listed in `tests/conformance/negative/manifest.json` with the editions it should reject at.

#### Step 5 — INV-1 / INV-2 / INV-3 at every edition (strict + permissive)

Over `VersionMatrixTests` (INV-1 weak + INV-2), `Inv1StrongGoldenTests` (INV-1 strong), `VersionBehaviorMatrixTests` (INV-3) and
`scripts/version-continuity-sweep.sh` (INV-1 permissive, check-batch), every failure is a version-gating bug to fix. A strict later-edition
failure of a COBOL-85 program must carry one of the recognized edition-band codes. INV-3 (behavior-variant) is "the currently-weakest leg of
four-compilers-in-one" (`DESIGN-edition-framework.md` §2.10): running every `variant` row under all four `--std` and diffing stdout catches
un-gated semantic deltas.

#### Step 12 — PERFORMANCE BENCHMARK + generated-code cost model (§11 row A6)

An in-repo benchmark suite (BenchmarkDotNet or a timed harness): compile throughput on large programs/deep copybooks; runtime cost of the
Tier-B string-canonical storage on MOVE-heavy loops; PC-dispatcher overhead (PERFORM-dense kernels); sequential/indexed file throughput;
allocation profile (strings per MOVE; Int128 paths). It produces the COST MODEL note (what the typed-native model costs where, vs the design
claims); any architecture-relevant surprise is an owner decision (the benchmark compares against GnuCOBOL under WSL).

#### Step 13 — the GnuCOBOL testsuite (§11 row A4, owner-directed)

**Goal.** Run the GnuCOBOL project's testsuite (the largest maintained external COBOL test corpus: the `tests/testsuite.src/*.at` groups —
syntax `syn_*.at` + runtime `run_*.at`, ~1000+ groups) through WiseOwl COBOL, and fold every divergence into the traceability inventory /
the conformance dispositions. External corpora find what every in-house instrument is blind to.

**⚖ LICENSING POSTURE (load-bearing — do not deviate):** GnuCOBOL and its testsuite are GPL-licensed; this repo is BSL 1.1. Therefore:
**NEVER commit GnuCOBOL test text into this repo.** The committed artifacts are OURS only: (a) the retrieval script
(`scripts/fetch-gnucobol-tests.ps1` — pinned release tarball from the official GNU mirror, checksum-verified, extracted into the git-ignored
`tests/external/gnucobol/`); (b) the `.at`-format EXTRACTOR (parses autotest groups into (source, expected-stdout | expected-diagnostic)
pairs at run time, in memory or under the ignored dir); (c) the ADAPTER test project (compiles each extracted case with `cobol.exe` per
edition and compares); (d) the CLASSIFICATION + EXPECTATIONS LEDGER (`tests/external/gnucobol-expectations.json`, independently authored
facts: per-case id → ISO-CONFORMING | GNUCOBOL-EXTENSION (excluded, non-ISO) | IMPLEMENTOR-SPECIFIC (dispositioned) | DIVERGENT (triaged),
with our §-cited rationale).

**WHERE THE LINE SITS (owner decision — refines the above):** the prohibition is on the **substantial expressive content** — their COBOL
test SOURCE and their EXPECTED OUTPUT/diagnostic text. Those are never committed and never reproduced. Short factual **group TITLES and
KEYWORDS are citable identification** — the same nominative use a magazine article or online write-up describing the suite would make — so
our differential report and the expectations ledger MAY carry them, and doing so is what makes the ledger usable for triage. Case IDs
(`syn_move:38`) are coordinates we compute, not their expression. Net effect: **our reports are committable; their corpus is not.**

The GNUCOBOL-EXTENSION class is expected to be large (non-ISO surface — reject-with-diagnostic is OUR correct outcome and is so recorded).
Every DIVERGENT case is adjudicated spec-first: our bug → an inventory GAP row / a `kb/Work/` note; their bug or implementor freedom → a
documented disposition in the ledger.

### ISO feature work in this phase

The VCR burn-down (Step 1) closes the last version-gating gaps and the INV properties (Step 5) may surface un-gated behavior deltas. All work
is spec-first; cite `specs/ISO_COBOL_2023.md` §s in every row and gate.

**Spec sections / editions in play:**
- **2014→2023, Annex E.2 substantive changes** (VCR Table 1, ~50 rows): the remaining `TODO` removal/behavior rows — CALL … ON OVERFLOW removal (E.2 item 1c, §2023:14.9.11), ALIGN/strong-typing bit alignment (E.2 item 2), boolean shift operators B-SHIFT-* (E.2 item 3, §2023:8.8.x — new-feature-gate ≥2023), UCS user-defined-word character changes (E.2 item 4), the nine new directive words (E.2 item 5). Each: positive at ≥ intro, negative (reject with the edition-band code) at intro−1; behavior rows diff stdout per `--std` (INV-3).
- **2023 new reserved words** (VCR Table row 32; ISO §2023:8.9): the interval-encoded witnesses already exist — each has a matrix row + negative case (Step 4).
- **Archaic / obsolete flags** (VCR 89/90/126/127; ISO §2023:4.2.12 archaic / §2023:4.2.13 obsolete): EXIT PROGRAM, NEXT SENTENCE — 0903 warnings at ≥2023, their own sub-code in the band (`COMPLETION_ROADMAP_COUNCIL.md` D12).
- **85→2002 / 2002→2014 interim rows** (VCR Table 7): where no edition text adjudicates, disposition with a provisional edge + legacy-inventory citation (ratified decision #1). Never gate on a guess: a wrong gate can reject a valid program.
- **Annex A.4 documented-non-support dispositions** (screen A.4.2, MCS A.3, commit/rollback A.4.3, locale A.4.9, extended-letters A.4.6, A.4.8, A.4.13, VALIDATE A.4.14 — per ratified decision #3): these VCR rows are `DISPOSITION:` (documented non-support with a uniform diagnostic + the §2023:4.2 conformance document), never `TODO`.

**Conformance tests / goldens:**
- One negative-corpus `.cob`/`.err` per newly-gated VCR row (Step 1) + per uncovered diagnostic descriptor (Step 4), listed in `tests/conformance/negative/manifest.json`.
- INV-3 behavior-variant `.out` fixtures for every `variant`-tagged row (Step 5), one per edition where the behavior differs.
- The INV-1-strong run (Step 3) adds no new goldens — it re-runs the existing `tests/nist/valid/*.txt` at `--std 2023 --permissive`.

# PHASE-15 — G8 legacy retirement (three cuts + CUT 2.5 D10) + conformance docs + namespace flip

### GOAL (one paragraph)
The legacy engine is severed from the build and test graph (Cut 1) and deleted from `main` (Cut 2), archived at the annotated git tag
`legacy-byte-engine-final` with a WSL reproduction recipe (`docs/rearchitecture/LEGACY-ARCHIVE.md`). The phase also removes the SUBSCRIPT
lexer mode (Cut 2.5, D10), deletes the static runtime façades (the runtime's root namespace equals its assembly, `WiseOwl.Cobol.Runtime`),
and publishes the complete ISO/IEC 1989:2023 §2023:4.2.16 user / conformance documentation set (the implementor-defined element list A.1,
the processor-dependent claims-and-absences A.3, the optional-element claims A.4 including the A.4.10/11/12 rows, nonstandard extensions and
any added reserved words §2023:4.2.10, archaic §2023:4.2.12 and obsolete §2023:4.2.13 identification, and the §2023:4.2.3/§2023:4.2.4
interaction statements). Cuts 1, 2 and 2.5 are decoupled from v1.0; v1.0 keeps Cut 3 and the §2023:4.2.16 documentation.

> **⛔ SUB-TRACK — D10 (SUBSCRIPT-mode removal).** The owner's D10 ruling (master §6 D10) — FULLY REMOVE the lexer
> `SUBSCRIPT` mode + the binder subscript re-parse, replacing the flat `SUB_*` stream + the hand-rolled C#
> re-parsers with interpreted grammar rules — is the isolated **§"CUT 2.5"** sub-track, sequenced after Cut 2 (which deleted the legacy
> compiler that consumed `SUB_*`/`SubscriptEntryContext` from the shared grammar) and before the Cut-3 namespace flip. The
> decision-complete DESIGN is `DESIGN-frontend-grammar.md §9` (incl. the §2023:9.4 ISO §2023:8.3.5 space-separator decision).

### EXIT CRITERIA
0. **(D10 sub-track) The SUBSCRIPT lexer mode + the flat `SUB_*` stream + the hand-rolled C# subscript re-parsers are
   REMOVED**, replaced by interpreted grammar rules per `DESIGN-frontend-grammar.md §9` (retaining only the minimal
   spec-compelled WS mechanism per §2023:9.4); a subscript/ref-mod/space-separated-args/nested-FUNCTION corpus (the §9.5 D10.1 set)
   runs correctly. (Sequenced after Cut 2; see §"CUT 2.5".)
1. **Legacy references are gone:** the legacy projects, their `ProjectReference`s, their
   solution entries and the legacy guard scripts do not exist, and no doc, skill or code comment describes the
   engine as present; the one pointer is `docs/rearchitecture/LEGACY-ARCHIVE.md`.
2. **The §2023:4.2.16 conformance document is published:** the statement (its sources under `docs/conformance/`, rendered whole as
   `docs/CONFORMANCE.md` and carried by the NuGet packages) is complete per the section map in
   §7 of this doc, is linked from `README.md` and `docs/DOC_INDEX.md`, and every claim cites a spec § and (where a
   behavioral claim) a passing conformance test / golden.
3. **Static runtime facades are retired with the flip (owner-ratified, DESIGN-runtime-library §6 Q3):**
   the P8 delegating facades (`ProgramRegistry`/`ExceptionState`/`ExternalStore`/`CobolModule`/
   `ExternalSwitches`/`CobolFile`/`AcceptSource` statics) exist only as the pre-G8 byte-stability scaffold and are
   DELETED at Cut 3; emitted code reaches the instances through the run-unit driver's ONE captured
   `RunUnit` local (capture-once — never a per-statement `AsyncLocal` read on hot paths), each reference a generated
   `RuntimeRefs` member, so the retirement is one emitted-surface change.
4. **Runtime namespace flipped:** `RootNamespace` is `WiseOwl.Cobol.Runtime`; a representative program compiles, its `.g.cs` shows the
   new `using`, and it runs with the same output as before the flip. Met by the product rename.

### STATUS
`IN PROGRESS — Cuts 1, 2 and 2.5 are done and Cut 3's namespace flip is met; the static runtime façades' deletion (item 3) and the §2023:4.2.16 documentation stay with v1.0`

---

### 1. Rationale — the problems this phase fixes
**Fixed (Cuts 1 and 2).** The differential net was coupled to code that was to be deleted: the conformance project referenced the legacy
engine and ~60 differential tests asserted `wiseowl-cobol == legacy` at run time. The legacy stdout is baked into committed goldens
(`tests/differential/**/*.out`), so the edge was dead. The NIST run drives `cobol` (a run that drove the legacy CLI would not see a wrong
answer in the current compiler).

**What the rest of the phase fixes:**
1. **The static runtime façades** (the P8 delegating statics) are the byte-stability scaffold of the runtime namespace and are deleted at Cut 3
   (exit criterion 3). The emitted `using`s are the module's `ModuleDecl.Imports`, built from `CsNames.ImportedNamespaces`, so
   the namespace is a one-place emitted change.
2. **No published conformance documentation.** ISO §2023:4.2.16 *requires* an implementation to document its
   implementor-defined (§2023:4.2.5 / A.1), processor-dependent (§2023:4.2.6 / A.3), optional (§2023:4.2.7 / A.4), nonstandard
   (§2023:4.2.10), archaic (§2023:4.2.12 / F.1) and obsolete (§2023:4.2.13 / F.2) elements and its non-COBOL / cross-implementation
   interaction (§2023:4.2.3 / §2023:4.2.4). A "commercial-quality, full-ISO compiler" (the North Star) cannot *claim* conformance
   without this artifact. It is authored here because only now (post P9–P13) is the feature set frozen enough to be
   accurately documented.

---

### 2. Target end-state
**Cuts 1 and 2 leave:** the legacy source trees and their solution entries, every `ProjectReference` and
`InternalsVisibleTo` to them, the legacy CI jobs and the legacy guard arms are deleted. The archive is the tag
`legacy-byte-engine-final` plus `docs/rearchitecture/LEGACY-ARCHIVE.md`.
`WiseOwl.Cobol.sln` builds only the `WiseOwl.Cobol.*` projects.

**Cut 3 and the documentation set:**
- `src/WiseOwl.Cobol.Runtime/WiseOwl.Cobol.Runtime.csproj`: `RootNamespace` → `WiseOwl.Cobol.Runtime`.
- `CsNames.ImportedNamespaces` (`src/WiseOwl.Cobol.Compiler/Binding/Model/CsNames.cs`): the ONE place the emitted `using`
  namespace(s) is produced, held in `ModuleDecl.Imports`. Every runtime member reference in generated code is a generated
  `RuntimeRefs` member and follows.
- `docs/CONFORMANCE.md` — the complete ISO §2023:4.2.16 conformance / user-documentation set.

Invariants upheld: typed-native data only; four-editions-in-one; JSON/XML absent.

---

### 3. The cuts

#### CUT 1 and CUT 2 — the legacy engine is gone from the build, the tests and `main`
- The conformance project has no legacy `ProjectReference` and no `LegacyCompiler`; no test asserts `wiseowl-cobol == legacy` at run time.
- The NIST run drives `cobol`; the legacy test legs and the guard scripts' legacy arms do not exist.
- `docs/rearchitecture/LEGACY-ARCHIVE.md` is the one pointer to the engine: the annotated tag `legacy-byte-engine-final` marks `main`'s
  last commit that contains it, and the page carries the build-and-run recipe.
- The five legacy trees and their solution entries are deleted, with every `InternalsVisibleTo` and CI reference; the solution file is
  `WiseOwl.Cobol.sln`.

#### CUT 2.5 — D10: SUBSCRIPT-mode removal (the owner-override sub-track)
Sequenced after Cut 2, because Cut 2 deletes the legacy compiler — so `SUB_*`/`CobolParserCore.SubscriptEntryContext`
have no second front-end consumer and the SUBSCRIPT machinery can leave the grammar. Designed in
`docs/rearchitecture/DESIGN-frontend-grammar.md §9`, staged §9.5 D10.1–D10.5:

- [x] **D10.1 — resolve §2023:9.4 + the before-corpus.** (Option A from §2023:8.3.5 1)/2); the corpus
  is `conformance:cases/_unassigned/pb2113_subscript_list_separators`, `conformance:cases/_unassigned/pb2113_subscript_expressions_and_arguments` and
  `conformance:cases/_unassigned/pb2113-keyword-omitted-arguments-85`.) Option A preserves ISO §2023:8.3.5 space-separated subscript/argument lists via a
  scoped WS mechanism; Option B narrows the language and is a spec violation. The corpus covers multi-subscript space/comma lists,
  relative offsets `I+1` vs `I + 1`, signed literals `+1`/`-15.6`/`-.5`, ref-mod `(a:b)`/`(a:)`, qualified subscripts, nested FUNCTION
  args, string/national/boolean args, `table(ALL)`.
- [x] **D10.2 — converge ref-mod** onto the DEFAULT-mode `refModPart` (`refModPart` takes REF_LPAREN); the ref-mod branch of the binder's
  `InterpretSubscripts` is deleted.
- [x] **D10.3 — interpreted subscript grammar rule** (`subscriptPart : REF_LPAREN subscriptList? REF_RPAREN`;
  `WrittenListReader.SegmentsOf` reads one segment per parsed item; the typed position walk replaces `RenderSegment` and the D18 text
  re-parse, DESIGN-binder-bound-tree.md §3.9) + `ReferenceResolver`'s subscript interpreters
  (`HasDepth0Colon`/`InterpretSubscripts`/`SplitSubscriptTokens`/`RenderSegment`/`ResolveSubscriptName`)
  rewritten over real `arithmeticExpression`/`subscript` nodes.
- [x] **D10.4 — reduced by P7 Step 12** (the keyword-omitted channel binds the parsed items, `FunctionArgFragment` is deleted; FUNCTION
  arguments parse as real trees through `functionArgList`, UdfBinder and keyword-omitted route through the ONE `BindArgOperand`). Residual
  scope: reunify `functionArgList` with `inlineMethodInvocationStatement`'s
  `argumentList` (one argument rule), and convert the keyword-omitted D2 channel from the `FunctionArgFragment`
  text re-parse to the interpreted-subscript grammar.
- [x] **D10.5 — delete the SUBSCRIPT-mode block** + the `LPAREN` mode-entry action + the now-dead structured
  `subscriptList/subscriptEntry/subscriptQualification/relativeOffset` rules. Under §2023:9.4's Option A
  `PreviousTokenCouldBeDataName` and the `subscriptTrigger` column stay — the lexer still decides which '(' opens a list
  region (REF_LPAREN), because only it can see the space that separates `-1` from `- 1`.
- Token equivalence is NOT the measure (tokens change by design); program OUTPUT is. Exit criterion 0 holds when D10.5 lands.

#### CUT 3 — Runtime namespace flip
The runtime's root namespace equals its assembly, `WiseOwl.Cobol.Runtime`, and the generated program's `using` names it through the one
list of imported namespaces, `CsNames.ImportedNamespaces` (the product rename, `scripts/rename_retired_names.py`, made every project, assembly and namespace `WiseOwl.Cobol.*` in one
change). What remains of the cut is exit criterion 3, the static runtime façades' deletion. A namespace rename cannot change program
output; the only permitted difference is the emitted `.g.cs` `using` line. No lowering spells a runtime reference as text: each is a
generated `RuntimeRefs` member, so none can be missed by the flip.

#### Conformance documentation
- [ ] **Author `docs/CONFORMANCE.md` (the §2023:4.2.16 set).** See §7 for the required section map, sourcing, and
  the derive-don't-guess method. Every claim cites a spec § and, where behavioral, a passing conformance test / golden; the "claimed
  optional features" table matches what actually compiles+runs. Cross-linked from `README.md`.

---

#### The v1.0 RELEASE DEFINITION (D14 deliverable checklist; QUALITY-tier items marked)

P15's exit SHIPS v1.0:

1. **User documentation** (v1.0-required — "commercial-quality" + §2023:4.2.16 imply it): a USER MANUAL covering
   installation, the CLI reference (`cobol` options, `check-batch`, `--std`/`--permissive` semantics), the
   per-edition language-support statement (generated FROM the traceability inventory — LIVE/DISPOSED rows),
   a migration-from-other-compilers note, and pointers to the error-message reference (`docs/DIAGNOSTICS.md`)
   and the conformance record (`docs/CONFORMANCE.md` + the A8 interpretations register).
2. **Packaging**: a `dotnet tool` package + release binaries (win-x64 / linux-x64), reproducible from a tag.
3. **Versioning**: semantic versioning from v1.0.0; an annotated git tag; release notes stating the D13/D14 conformance claim verbatim.
(QUALITY-tier per D15: the manual's migration note and packaging polish never gate the conformance claim
itself — but item 1's language-support statement does.)

---

### 7. ISO conformance documentation — `docs/CONFORMANCE.md` (spec sourcing + section map)
The ONLY ISO feature *work* in P15 is authoring the mandatory user documentation (§2023:4.2.16). No new language features
are implemented here (they landed in P9–P13). The document is the artifact that lets the compiler *claim* conformance.

#### 7.1 What §2023:4.2.16 requires
`specs/ISO_COBOL_2023.md` §2023:4.2.16 (line 2539): "An implementation shall satisfy the user documentation requirements
specified in **4.2.3, 4.2.4, 4.2.5, 4.2.6, 4.2.10, 4.2.12, and 4.2.13** by specification in at least one form of
documentation." Documentation may reference other documents. So the required set is:

| ISO § | Requirement | Source in this repo |
|---|---|---|
| §2023:4.2.3 (line 2402) | Non-COBOL runtime-module interaction: document languages/implementations supported (or state none). | Runtime is typed-native .NET; document .NET interop stance (CALL to non-COBOL: supported/none). |
| §2023:4.2.4 (line 2407) | Interaction between COBOL implementations: document implementations supported (or none). | Cross-vendor object/file interchange stance. |
| §2023:4.2.5 (line 2422) → **A.1** (line 39232) | Implementor-defined language elements: document each supported; at minimum the ones A.1 marks *required*; document those A.1 marks as *requiring user documentation*. ~100 rows. | Derive from A.1 rows × what the compiler actually does (collating, default USAGE, currency, coded char set, line delimiter, arithmetic limits, etc.). |
| §2023:4.2.6 (line 2431) → **A.3** (line 40052) | Processor-dependent elements: document those for which support is CLAIMED **and** the ABSENCE of those not supported (§2023:4.2.6 last ¶: "The absence of processor-dependent elements … shall be specified"). | A.3 rows × claim/absence + `--std` gating. |
| §2023:4.2.7 (line 2440) → **A.4** (line 40229) | Optional elements: identify those claimed; if partial, list supported vs not-supported parts. Includes **A.4.10 Object orientation**, **A.4.11 Report Writer**, **A.4.12 RESUME statement** (and A.4.2 screen, A.4.3 commit/rollback, A.4.4 dynamic-capacity tables, A.4.5 dynamic length, A.4.6 extended letters, A.4.7 sharing/locking, etc.). | A.4 subsection rows × implemented?/edition. |
| §2023:4.2.10 (line 2466) | Nonstandard extensions claimed **and any reserved words added** for them. | The compiler's extension list (if any) + added reserved words from `reserved-words.json`. |
| §2023:4.2.12 (line 2496) → **F.1** | Archaic elements present in the implementation. | F.1 rows × supported. |
| §2023:4.2.13 (line 2505) → **F.2** | Obsolete elements present in the implementation. | F.2 rows × supported. |

Also include (good practice + referenced by the required sections): §2023:4.2.2 the warning mechanism (`--std`, permissive/
strict), §2023:4.2.8 reserved words recognized (§2023:8.9), §2023:4.2.9 standard extensions, §2023:4.2.15 limits (max digits, table sizes),
§2023:4.2.17 character substitution.

#### 7.2 Sourcing method — DERIVE, do not hand-guess (owner rule: cite the §)
The canonical machine-readable inputs already exist; the document must be generated/validated from them, not written
from memory:
- `tests/version-matrix/constructs/` (+ P3's generated `docs/VERSION_CHANGE_REFERENCE.md`) — which constructs are
  introduced/removed/available at each edition. Every A.1/A.3/A.4/F.1/F.2 claim maps to construct rows here.
- `reserved-words.json` / `ReservedWords.Table` — for §2023:4.2.8 recognized words and §2023:4.2.10 added reserved words.
- The passing conformance tests + NIST goldens — a claim of "supported" MUST be backed by a green test. For each
  claimed A.4 subsection, cite ≥1 passing program (e.g. A.4.10 OO → `OoSpineTests`; A.4.4 dynamic-capacity tables →
  `OccursDynamicGuardTests`; A.4.11 Report Writer → `ReportWriterConformanceTests`; A.4.7 sharing/locking → the file
  I/O locking tests).
- `docs/ISO2023_CONFORMANCE_PLAN.md` — the M3/M4 pending list; anything still pending is documented as **not supported**
  (honest absence), not silently claimed. §2023:4.2.6/§2023:4.2.7 explicitly require documenting non-support.

Recommended: extend an existing generator (P3's `scripts/gen-vcr.ps1`) to emit the A.1/A.3/A.4/F.1/F.2 claim tables
from `constructs/` + harness results so the conformance doc is regenerated from the implementation's own data. A
hand-written narrative wraps the generated tables.

#### 7.3 `docs/CONFORMANCE.md` section map (author to this outline)
1. **Title / scope / edition.** "ISO/IEC 1989:2023 conformance statement for WiseOwl COBOL (cobol). Default `--std 2023`;
   supported editions 85/2002/2014/2023." Note conformance is claimed per the edition selected by `--std`.
2. **§2023:4.2.2 Warning mechanism.** How to invoke conformance/extension/archaic/obsolete/nonstandard warnings (`--std`,
   `--permissive`/strict, the diagnostic codes band). Reference the diagnostic registry / `docs/DIAGNOSTICS.md`.
3. **§2023:4.2.3 Non-COBOL interaction.** State the supported interop (typed-native .NET; CALL semantics) or explicit none.
4. **§2023:4.2.4 COBOL-implementation interaction.** State supported cross-implementation interchange or explicit none.
5. **§2023:4.2.5 / A.1 Implementor-defined elements.** The full A.1 table (row → the implementor's definition → cite the
   compiler behavior/spec §). Mark required rows. This is the ~100-item core.
6. **§2023:4.2.6 / A.3 Processor-dependent elements.** Table of claimed (with the syntax/functionality subset if a standard
   extension) AND a table of **absences** (explicitly not supported).
7. **§2023:4.2.7 / A.4 Optional elements.** Per A.4 subsection: claimed? fully/partially? at which editions? backing test.
   MUST include A.4.10 (OO), A.4.11 (Report Writer), A.4.12 (RESUME) rows.
8. **§2023:4.2.9 Standard extensions / §2023:4.2.10 Nonstandard extensions.** The extension list + any reserved words added
   (§2023:4.2.10 last ¶ mandates specifying added reserved words).
9. **§2023:4.2.12 / F.1 Archaic** and **§2023:4.2.13 / F.2 Obsolete** elements present in the implementation.
10. **§2023:4.2.15 Limits.** Max numeric digits (standard/extended), table dimensions, nesting, etc.
11. **§2023:4.2.17 Character substitution & §2023:8.1.3 repertoire.** The coded character set (UTF-16 native), any substitutions.
12. **References.** The spec, the version matrix, the diagnostics doc, the test corpus.

#### 7.4 Conformance tests / goldens to add in P15
No new *language* goldens (features are frozen). Every claim the document makes cites a passing conformance test or
golden (§7.2).

---

# PHASE-16 — CIL/Cecil backend + backend-neutrality proof

### 2. Rationale — the problem this phase fixes

The rearchitecture plan names the dual-backend seam (`DESIGN-codegen-backend.md §2.2`) and makes `Place` structural
(P7 Step 11), but **no phase actually builds or even seam-proves a second backend**. Consequences the plan leaves
open:

1. **The seam is untested by a real consumer.** `CodeGenBackend` with one implementation is a contract, not a
   proven abstraction — nothing forces the tree to be genuinely neutral. A single C# string can creep back into a
   node (as `BoundSetCapacity.TablePath` `BoundTree.cs:516` and `BoundSearch` `BoundTree.cs:531` show today) and
   nothing fails until someone tries to write the second backend, years later.
2. **The owner-emphasized goal has no delivery vehicle.** `project_dual_backend_goal` is a durable directive ("a
   direct CIL/IL backend must be droppable in later WITHOUT touching the frontend, binder, or bound tree"). The plan
   must contain the phase that delivers it and the milestone that proves it early.
3. **Neutrality rots silently without a live second consumer.** `DESIGN-codegen-backend.md §6 R5` foresaw this and
   proposed a reflection test; this phase makes the guarantee **executable** — an actual non-C# backend consumes the
   tree (Milestone 0), so residual C# is caught by construction, not just by a reflection heuristic.

This phase closes all three: an early seam-proof (dependency-free), the production Cecil backend, an equivalence
harness, and both backends selectable from the CLI — additive and Roslyn-default.

---

### 3. Target end-state for this phase (concrete)

When P16 is DONE, these exist with these responsibilities (grounded in `DESIGN-backend-abstraction.md §2–§4`):

**Seam-proof (Milestone 0 — in-box, dependency-free)**
- `tests/WiseOwl.Cobol.Tests.Unit/NullBackend.cs` (the test assembly is a friend of the compiler; no back end lives in
  the compiler or inside another back end, kb/Work PB6832) — `NullBackend : CodeGenBackend` — consumes `BoundCompilation`, produces a
  `BackendArtifact(Success:true, …, AssemblyPath:null)` doing nothing; proves the driver→seam plumbing.
- `DisplayBackend.cs` beside it in the test assembly — `DisplayBackend : CodeGenBackend` over **`System.Reflection.Emit`
  `PersistedAssemblyBuilder`** (.NET 10 in-box) — lowers ONLY `BoundProgram`s whose statements are `BoundDisplay` of
  literal/field operands + `BoundStop`, emitting `Console.WriteLine` IL; every other node → a loud `NotSupported`.
  The dependency-free proof that a non-C# backend consumes the neutral tree.
- The backend-contract test's **assertion 3** (`DESIGN-backend-abstraction.md §6`) round-trips a DISPLAY-only
  `BoundCompilation` through Roslyn AND `DisplayBackend`, asserting byte-identical stdout.

**Production CIL back ends (Milestones 1–6 — two writers under one IL emitter)** (`DESIGN-backend-abstraction.md §3`)
- assembly `src/WiseOwl.Cobol.Backend.Cil/` (refs `WiseOwl.Cobol.Compiler` and `WiseOwl.Cobol.Lowering`; no writer
  library): the IL data model and the writer seam (`Model/`), the generated runtime catalogue `RuntimeMembers` and its
  importer `ReferenceImporter` (`Catalog/`), the IL emitter (`Backend.Cil/Emission/`: `IlEmitter`, whose `Emit` translates
  the `EmitModule` the lowering builds to an `IlModule`, and `IlBodyEmitter`, which lowers each body's structured control
  to branches and exception regions), and `CilBackend : TreePrinterBackend`, which admits the tree (`Admission`), has it
  emitted and writes the PE + portable PDB + `.runtimeconfig.json`.
- `src/WiseOwl.Cobol.Backend.Cil.Srm/` (`SrmWriter`, `SrmBackend`) and `src/WiseOwl.Cobol.Backend.Cil.Cecil/`
  (`CecilWriter`, `CecilBackend`, the ONLY place the Cecil dependency lives): each writes the finished `IlModule` as an
  assembly.
- No CIL back end reads a bound statement: every code-generation decision is the lowering's, in the one emit tree
  the C# printer prints as source (`DESIGN-emit-tree.md`).

**Wiring & tests**
- `Cli/Program.cs`: the `--backend {csharp|srm|cecil}` option (and `WISEOWL_COBOL_BACKEND`), which arrives with
  the second back end; `Cli/Backends.cs#Create(BackendId)` constructs the back end by name and the host passes it to
  `CompilerDriver.Compile(Options, CodeGenBackend)`. The back end is never an `Options` property (each is a key of the
  compiled-program cache) and the compiler holds no factory (kb/Work PB6832 decisions 2 and 3).
- `tests/WiseOwl.Cobol.Tests.BackendEquivalence/` — the harness (§ Milestone 2); a per-program `[Theory]` over the
  enabled corpus subset, byte-comparing `dotnet r.dll` vs `dotnet c.dll`.

---

### 4. STEP-BY-STEP

> Ordering principle: **seam-proof first (cheap, in-box), then the Cecil backend feature-by-feature, each gated by the
> equivalence harness.** The CIL backend is additive: a not-yet-implemented node lowers to a loud `NotSupported`, and the
> equivalence harness only enables a program once every node it uses is implemented.

#### Milestone 0 — the seam-proof (recommended: execute as PHASE-07 Step 13)

##### Step 0.1 — `NullBackend` through the seam

- **Files:** create `tests/WiseOwl.Cobol.Tests.Unit/NullBackend.cs` and its test.
- **Change:** `NullBackend : CodeGenBackend` returns a successful `BackendArtifact` with no assembly. The test passes it
  to `CompilerDriver.Compile(options, new NullBackend())`: the driver already takes the back end as an argument, so no
  option and no factory is added. Proves the seam carries a `BoundCompilation` end-to-end with zero C# rendering.

##### Step 0.2 — in-box `DisplayBackend` (Reflection.Emit, DISPLAY-only)

- **Files:** create `tests/WiseOwl.Cobol.Tests.Unit/DisplayBackend.cs`.
- **Change:** `DisplayBackend : CodeGenBackend` over `System.Reflection.Emit.PersistedAssemblyBuilder` (.NET 10
  in-box — no external dependency, `DESIGN-backend-abstraction.md §3.3`). Walk `BoundCompilation`; for a
  `BoundProgram` whose statements are `BoundDisplay` (of `BoundStringLiteral`/`BoundNumericLiteral`/simple
  `BoundFieldOperand`) and `BoundStop`, emit a `Main` that `call`s `Console.WriteLine`/`Console.Write`; every other
  node throws `NotSupportedException` at emit (loud, never silent). Save a runnable `.dll` + `.runtimeconfig.json`.
- **Why:** the dependency-free proof that a **non-C#** backend consumes the neutral tree. If any node still exposed a
  C# string, this backend could not be written — that is the point.

##### Step 0.3 — the backend-contract test, assertion 3 (two real consumers)

- **Files:** create `tests/WiseOwl.Cobol.Tests.Unit/BackendContract/` fixtures (assertions 1–2 land in P7 Step 11; this
  adds assertion 3, `DESIGN-backend-abstraction.md §6`).
- **Change:** a `[Category("BackendContract")]` test builds a fixed DISPLAY-only `BoundCompilation` and runs it
  through `RoslynBackend` AND `DisplayBackend`, asserting byte-identical stdout. Now a residual C# string in any node
  used by that program breaks the build.

> **Milestone 0 exit:** the seam is real, and neutrality is proven by a second consumer + an executable test — the
> anti-rot guarantee. Everything below is the production backend and is **out of P7**; it can proceed whenever the CIL
> backend is scheduled without ever un-proving the seam.

#### Milestone 1 — the `WiseOwl.Cobol.Backend.Cil` assembly + a Cecil DISPLAY-only backend

##### Step 1.1 — create the isolated assembly + `CilBackend` skeleton

- **Files:** create `src/WiseOwl.Cobol.Backend.Cil/WiseOwl.Cobol.Backend.Cil.csproj` (refs `WiseOwl.Cobol.Compiler`,
  `WiseOwl.Cobol.Runtime`, `Mono.Cecil` NuGet); `CilBackend.cs`; add the project to the solution, to the compiler's
  `InternalsVisibleTo` grants and to the host's `Backends.Create` (an arm per `BackendId` it ships).
- **Change:** `CilBackend : CodeGenBackend` with a `ModuleDefinition` targeting `net11.0`, a `Program`
  `TypeDefinition`, an empty `Main`; writes the PE + a portable PDB + `.runtimeconfig.json` (reuse the shared
  `AssemblyPackager.WriteRuntimeConfig` JSON shape, `AssemblyPackager.cs:40-54`). No statements yet — a
  non-DISPLAY program lowers to a loud `NotSupported`.
- **Why:** stands up the isolated Cecil assembly (default path stays Cecil-free, `DESIGN-backend-abstraction.md §3.2`)
  and the PE/PDB writer.

##### Step 1.2 — the runtime catalogue import; DISPLAY

- **Files:** `Backend.Cil/Catalog/` (`RuntimeMembers`, generated by `Compiler.SourceGen`'s `RuntimeMembersGenerator`;
  `ReferenceImporter`), `Backend.Cil/Emission/`.
- **Change:** the IL emitter imports every runtime and base-library reference by its canonical signature from
  `RuntimeMembers` (`DESIGN-backend-abstraction.md §2.3`) and translates the DISPLAY and STOP nodes the lowering builds
  (`DisplayNodes`, `TerminationNodes`) to calls of `Console.Write*` and the runtime. Names are the allocated CLR names the
  model carries (`CsNames.Allocate`, §2.4).

#### Milestone 2 — the backend-equivalence harness (the growth engine)

- **Files:** create `tests/WiseOwl.Cobol.Tests.BackendEquivalence/BackendEquivalenceTests.cs` + an
  `enabled-cil-corpus.txt` manifest (starts with the DISPLAY-only programs).
- **Change:** a `[Theory]` over the manifest: for each program, `CompilerDriver.Compile` with `Backend=Roslyn` → run
  → capture stdout/stderr/exit; same with `Backend=Cil`; assert **byte-identical** all three. A program enters the
  manifest ONLY when every bound-node kind it uses is implemented in the CIL backend (so the harness is always green;
  it grows as milestones land). Provide a `scripts/cil-corpus-add.sh <glob>` helper that trial-runs candidates and
  reports which pass, to grow the manifest safely.
- **Why:** the single mechanism that keeps CIL provably equal to Roslyn as features land; it is the CIL backend's
  differential check (`DESIGN-codegen-backend.md §2` bonus — the two backends cross-check each other).

#### Milestone 3 — numerics + moves (multi-sub-commit)

- **Files:** extend `CilExpressionEmitter` (full `IBoundExprVisitor<CilVal>`: `BoundBinary`/`BoundNegate`/
  `BoundPower`/`BoundNumLiteral` scaled-integer lowering per SSOT §1.2 #2 — `long`/`Int128`), `CilPlaceLower.Write`,
  `CilStatementEmitter` MOVE + arithmetic (`BoundMove` reading `MoveKind`+`StorageForm` from the node — P7 Step 7;
  `BoundAddTo`/…/`BoundCompute` with `ReceiverContext` scale/rounding lowered to IL).
- **Change:** lower the scaled-integer numeric pipeline to IL (unscaled value in a native int; scale is compile-time
  metadata — the CIL emitter aligns scales exactly as the Roslyn `NumX` render does, over the SAME `RuntimeMembers`
  numeric members). MOVE per `MoveKind` (group/elementary/edited/figurative-fill/ref-mod-slice) — a pure switch on
  the node, no re-classification (P7 Step 7 already moved that onto the node). Add the newly-covered programs to the
  equivalence manifest.

#### Milestone 4 — control flow + the PERFORM dispatcher (multi-sub-commit) — the HIGH-risk core

- **Files:** create `CilDispatcher.cs`; extend `CilStatementEmitter` (`BoundIf`, `BoundInlinePerform`,
  `BoundOutOfLinePerform`, `BoundGoTo`, `BoundGoToDepending`, `BoundExitParagraph`/`Perform`, `BoundEvaluate`,
  `BoundNextSentence`, `BoundSearch`, SET index/capacity, ALTER).
- **Change:** lower the single PC dispatcher (SSOT §1.2 #3; the Roslyn `while`/`switch(__pc)` dispatcher
  `DispatchEmitter.cs:76-104`) to an **IL branch table** — this is the CIL backend's **private** structure→branch
  lowering (SSOT §1.1: NOT a shared phase). `GO TO` sets `__pc` + branches to the dispatch head; an out-of-line
  PERFORM is a recursive bounded `__Dispatch(start,end)` IL call; inline PERFORM/EVALUATE lower to loops/branch
  chains. `BoundSearch`/`BoundSetCapacity` consume the **symbol/`Place`** the node now carries (P6 L3 de-C#-ing),
  not a path string.
- **Why:** the dispatcher is the backbone every non-trivial program uses; getting it byte-equal is the make-or-break
  of the backend.

#### Milestone 5 — file I/O (multi-sub-commit)

- **Files:** extend `CilStatementEmitter` (`BoundOpen`/`Close`/`Read`/`Write`/`Rewrite`, keyed I/O, SORT/MERGE,
  Report Writer verbs, `BoundUnlock`), reusing the SAME `WiseOwl.Cobol.Runtime.IO` façade the Roslyn backend calls (each
  reference imported from `RuntimeMembers`). File-connector keys come from the neutral `FileModel` (the emit-side
  qualification in `Verbs/CallEmitter.cs` is a P6/driver concern, not a node string).
- **Change:** lower OPEN/READ/WRITE/CLOSE + FILE STATUS + USE declaratives to IL calls into the runtime file system;
  no new runtime code (the runtime is shared). Grow the manifest with the SQ/RL/IX corpus families.

#### Milestone 6 — OO + the EC exception model (multi-sub-commit)

- **Files:** extend `CilProgramEmitter` (class/factory/interface `TypeDefinition`s, `__CobolInvoke` dispatch),
  `CilStatementEmitter` (`BoundInvoke*`, `BoundSetObjectRef`, `BoundRaise`/`Resume`/`RaiseObject`/`Raising`,
  `BoundEcChecked` → IL try/finally, pointers/`ALLOCATE`/`FREE`).
- **Change:** lower the OO type model (the method names are the allocated CLR names, `BoundMethod.ClrName` /
  `OoMethodSymbol.ClrName`, DESIGN-backend-abstraction §2.4) and the EC machinery (try/finally + the runtime
  `ExceptionState`/`__EcDispatch` calls via `RuntimeMembers`). This is the last feature family; at its end the manifest
  can grow toward the full corpus.

#### Milestone 7 — CLI on both backends

- **Files:** `Cli/CliOptions.cs`, `Cli/Program.cs`, `CompilerDriver.cs`.
- **Change:** add `--backend {csharp|srm|cecil}` (default `csharp`) to the command line; the host maps it to a
  `BackendId`, constructs the back end with `Backends.Create` and passes it to `CompilerDriver.Compile(options, backend)`
  (an id this cobol does not ship is refused by name). Roslyn remains the default and the full-corpus authority.

---

### 5. Exit checks

1. **Byte-equivalence over the defined subset.** The equivalence manifest covers the target subset (grown from
   DISPLAY-only to the full feature families in Milestones 3–6); every entry's Roslyn and Cil stdout/stderr/exit are
   byte-identical. The subset's size and the growth-to-full plan are recorded in the manifest header.
2. **The neutrality contract holds (proven by construction).** A non-C# backend (`DisplayBackend`, and now
   `CilBackend`) consumes the tree and prints what the Roslyn backend prints — the executable proof that the IR carries
   no C#.
3. **Roslyn is untouched as default.** `--backend csharp` is the default; the Cecil dependency exists ONLY in `WiseOwl.Cobol.Backend.Cil` (grep: `Mono.Cecil` appears in no other csproj).
4. **A missing node is a compile error in BOTH backends** (the source-generated exhaustiveness, P7 Step 6, inherited by the
   CIL visitor).

---

### 6. Risks

- **Milestone 0 is the floor.** Even if Milestones 1–6 are deferred indefinitely, the seam-proof
  (`NullBackend` + `DisplayBackend`) + the contract test show neutrality with NO Cecil dependency.
- **CIL is additive.** An unimplemented node lowers to a loud `NotSupported`, and the equivalence manifest only enables a
  program once every node it uses is implemented, so a half-built CIL backend leaves the manifest smaller.
- **Risks & mitigations:**
  - **R — CIL control-flow parity (HIGH, Milestone 4).** The private dispatcher branch lowering must match the
    Roslyn `while(true)switch` byte-for-byte in behavior. Mitigation: the equivalence harness on branch-heavy
    programs, one construct at a time.
  - **R — `RuntimeMembers` overload identity (MEDIUM).** A Cecil `MethodReference` import must pick the exact overload.
    Mitigation: a catalogue name is a function of its member's own signature, and `ReferenceImporter` imports by the
    canonical signature text, throwing `IlModelException` on a declaring type of the wrong arity.
  - **R — PDB / debug-info scope (LOW for correctness).** Portable-PDB sequence points are a quality goal, not a
    correctness one; the equivalence harness compares runtime behavior, not debug info. Defer full source-line PDBs
    to a follow-on if needed.
  - **R — neutral tree regressions from later phases.** Any phase after P7 that adds a bound node with a C# string
    field breaks the CIL backend's reading of the tree (§5 check 2), so the equivalence harness catches it.

---

### 7. ISO feature work in this phase

**None.** P16 is a **backend-additive** phase — it adds NO ISO construct and changes NO observable output of the
default (Roslyn) backend. The CIL backend's entire correctness criterion is *byte-equality with the Roslyn backend*
over the enabled corpus subset; it introduces no new semantics, no new goldens (it re-uses the existing conformance
goldens through the equivalence harness), and touches no `.g4`. The four owner-locked
invariants (SSOT §1.2) and "no shared branch-level IR" (§1.1) are upheld: the CIL backend does its structure→branch
lowering **privately**, and the tree it prints is the SAME emit tree the C# printer prints (kb/Work PB6838).

---

### Appendix A — file/line anchors (AS-IS, for the executing session)

| Concern | AS-IS location |
|---|---|
| The `CodeGenBackend` seam (CIL adds a sibling impl) | `Compiler/Backend/CodeGenBackend.cs`; `Backend.CSharp/RoslynBackend.cs:16` (`RoslynBackend : CodeGenBackend`; refs cached `:95-98`) |
| Bind/emit split (P6-extracted) | `Binding/BinderDriver.cs` → `BoundCompilation`; `Backend.CSharp/RoslynBackend.cs` lowers it through `Lowerer.Lower` and prints it (emit lives in `ProgramEmitter`/`DispatchEmitter`/`Verbs/*Emitter`; no bind-host facade remains) |
| `Place.Read()/Write()` C# strings (P7 Step 11 removes) | `Binding/Model/Place.cs:22-25` + every subtype |
| C#-path node fields (P6 L3/L4 de-C#, `DESIGN-backend-abstraction §1.3`) | `Binding/Bound/BoundTree.cs:238` (`BoundIndexRef.IndexField`), `:1749` (`SetIndexTarget.IndexField`), `:1843` (`BoundSearch.IndexField`); `BoundSetCapacity` now carries an `AccessPath`, and `BoundMethod.ClrName` is a CLR name both backends emit, not a leak |
| Shared `WriteRuntimeConfig` JSON (share with CIL) | `Compiler/Backend/AssemblyPackager.cs:40-54` |
| The PC dispatcher (Roslyn `while`/`switch(__pc)` → CIL branch table) | `Backend.CSharp/DispatchEmitter.cs:76-104` |
| Exhaustive visitor interfaces (CIL visitors inherit exhaustiveness) | P7 Step 6 (`Binding/Bound/BoundTree.cs` `[BoundNode]`) |
| The runtime catalogue (`RuntimeRefs` for the lowering, `RuntimeMembers` for the IL emitter) | `DESIGN-backend-abstraction.md §2.3`; `Compiler.SourceGen/RuntimeMembersGenerator.cs`; `Backend.Cil/Catalog/` |
| CLI options (add `--backend`) | `Cli/Program.cs`, `Cli/Backends.cs` (the back end is an argument of `CompilerDriver.Compile`, never an `Options` property) |
