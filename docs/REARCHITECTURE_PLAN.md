# Wise Owl COBOL — THE PLAN (the ONE rearchitecture + 100%-ISO roadmap · phase detail)

> **THIS IS THE ONLY PLANNING DOCUMENT.** Part I is the plan; Part II holds live-phase detail.
> Design SSOTs stay separate (`docs/DESIGN.md` + the `DESIGN-*.md` deep-dives) — this doc plans work;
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
- **Releases (D14):** v1.0 is the P15 exit (100% conforming across four editions). No back end but the C# one is a condition of it.
- **Diagnostic codes: claim the next free code by RUNNING `session_probe.py`, never by reading a list.** It takes the ceiling of BOTH scans:
  every code in `src/**/*.cs`, and every code in the diagnostic rows (`src/WiseOwl.Cobol.Editions/Diagnostics/Rows/`), the retired ones
  among them. A catalog-max above the src-max is an anomaly (an orphan descriptor: reconcile before allocating). **A gap below the ceiling is
  not filled.** Fixed anchors: introduction gate 0900, new-reserved-word 0901, obsolete 0903, recognized-but-not-implemented 0899.
- **The transcription is lossy in a directed way.** `specs/ISO_COBOL_2023.md` is OCR'd from the printed standard: rule TEXT survived
  faithfully, DIAGRAMS did not, and every normative defect found is FALSELY RESTRICTIVE (legal source made to look illegal). Treat any grammar
  rule, diagnostic or conformance expectation derived from a FIGURE as suspect until that figure has been checked against the printed page:
  `pwsh`/`python3 scripts/render-spec-page.py <page>` (anchor `page-N` is PDF page N). Never derive a general format from prose alone. The
  standard's own Introduction permits reproducing it in whole or in part provided the acknowledgment paragraphs are carried (they are, at page
  28), and the copy is licensed, so a page that cannot be transcribed FAILS LOUDLY with a `TRANSCRIPTION-FAILED` marker and is never
  summarised.
- **Out-of-range table occurrences are UNDEFINED.** Never assert that they default to spaces or zero (§2023:13.18.63.4).
- **The analysis backlog** is in the register (§11): consult it, never duplicate it here.
- **Design SSOT** is `docs/DESIGN.md` plus the `docs/rearchitecture/DESIGN-*.md` deep-dives.

---

# PART I — THE PLAN

## §1 North-star architecture (the end state)

A single commercial-quality COBOL→C# compiler (`cobol.exe`) that translates COBOL into idiomatic, typed-native C#
compiled by Roslyn, implementing full ISO/IEC 1989:2023 plus correct 85/2002/2014 as "four compilers in one." The assemblies under `src/` are
layered; these carry the design:

1. **`WiseOwl.Cobol.Editions`** — the leaf that the Frontend and the Compiler both reference: an immutable `EditionInfo` (the
   single `DialectLevel` source), a `constructs/`-generated `ConstructRegistry` + `ReservedWords`, the first-class
   diagnostic registry (`DiagnosticCatalog` and the parser's `DiagnosticDescriptors`, generated from one row a diagnostic: its code,
   ISO §, severity, suppress-key and messages), and one `EditionSeverityPolicy`, so no edition fact is stated in two assemblies.
2. **`WiseOwl.Cobol.Frontend`** — a **superset** single-ANTLR grammar: every construct parses at every `--std` (a parse-time
   edition read survives ONLY where a construct is genuinely ambiguous across editions or a word is reserved in one and free in
   another), ONE generated context-sensitive word set, no dead grammars / no JSON-XML. (See
   `DESIGN-version-conformance-pipeline.md`.)
3. **`WiseOwl.Cobol.Compiler`** — a REAL Binder phase: a manifest-driven `IBindPass` pipeline whose `Requires`/`Produces`
   DAG is asserted at startup, producing an immutable `BoundCompilation` over a pure `Model/` folder where storage
   representation is one computed `StorageForm` discriminator and name
   lookup is one scope-aware `SymbolTable`; a source-generated exhaustive visitor over the sealed bound tree makes a
   missing arm a COMPILE error; the lowering (`WiseOwl.Cobol.Lowering`) decomposes into `ProgramEmitter` + per-verb
   emitters + renderers over an immutable `EmitContext` and builds one emit tree (`DESIGN-emit-tree.md`), which the C#
   printer prints as source and the IL back ends translate to an IL module, behind the **`CodeGenBackend`** seam; a
   structural (non-string) `Place` is built as nodes by `PlaceTree`, and every runtime member is named through the
   generated `RuntimeRefs` catalogue. Edition conformance is ONE `VersionConformancePass`; the gates that run outside it, through the same
   `ConstructRegistry.Check`, are the DESIGN-version-conformance-pipeline §1.1 ledger, and **bind and emit are SEPARATE phases the
   driver gates** so codegen never runs on an errored tree (`DESIGN-version-conformance-pipeline.md`). Pipeline:
   `parse → bind → VersionConformancePass → emit-if-clean → backend`.
4. **`WiseOwl.Cobol.Runtime`** — the typed-native value library plus one `RunUnit` context owning all run-unit state and
   one `FileConnector`/`FileRegistry` for every file organization.
5. **`WiseOwl.Cobol.Cli`**.

The ISO §2023:4.2.16 conformance documentation is published with the compiler (`docs/conformance/`). Hard invariants upheld
throughout: typed-native data only (a REDEFINES class that needs one image shares one character window; bytes appear at the file
boundary), spec-first correctness, one canonical mechanism per job, no god classes, and a **backend-neutral bound tree that every back
end consumes (§2.1)**.

## §2 Guiding principles (non-negotiable)

1. **Migrate by prove-then-delete.** Each step is independently shippable to `main`. For every mutable flag or
   duplicated computation being retired, compute the new form first, cross-check it against the old across the whole
   corpus, and only then delete the old — never on faith.
2. **Typed-native data ONLY.** A COBOL record IS a C# record struct; an elementary item IS a native field. A `byte[]`
   appears only at a file boundary. Never regress to a byte `ProgramState`.
3. **Spec-first.** Behavior is defined by ISO/IEC 1989:2023 (`specs/ISO_COBOL_2023.md`), derived and cited by § BEFORE
   implementing. The NIST goldens and the GnuCOBOL differential are regression nets with known holes, not authority. Implement each
   feature COMPLETELY to the spec + its deep-dive; tests verify, never scope.
4. **One canonical mechanism per job.** `StorageForm` (not scattered `Pic`/`StoreAsImage`/Tier inference), one
   `RecordLayout` (not 4 offset/width copies), one `CobolLiteral.Decode`, one `PhraseBlocks`, one `SymbolTable`
   lookup, one `IDiagnosticSink`, one `EditionSeverityPolicy`.
5. **Make ordering and completeness STRUCTURAL, not conventional.** The bind pipeline is a manifest of named passes
   with a `Requires`/`Produces` DAG asserted at construction; bound-tree dispatch is a source-generated exhaustive
   visitor so a forgotten arm is a compile error, not a runtime `LoudStmt`. Any NEW tree traversal uses the ONE generated/shared
   visitor (bound tree) or the ANTLR generated visitor/listener (CST), never a fresh bespoke `switch`.
6. **No god classes.** Real collaborator classes over an injected context (`BinderContext`/`EmitContext`), not
   size-driven `sealed partial class` slicing. Folder = sub-namespace; file = its single public type.
7. **Ownership and immutability.** Passes mutate only through a write handle; downstream phases consume an immutable
   `BoundCompilation` / read-only views. No layer writes back into an earlier one (**the emitter must never mutate the
   binder's data model**).
8. **Backend-neutral bound tree (see §2.1).** No C# string, Roslyn `Syntax*`, mangled identifier, or format literal ever
   enters a bound node or `Place`. Neutrality is *proven by the CIL back ends*, not merely asserted.
9. **Four editions in one, harness-validated.** Every construct's (edition × behavior) matrix is proven by fixtures;
   VCR status is DERIVED from the harness, never hand-ticked; every gate ships a negative witness; a too-new or removed
   construct fails LOUD with a named construct + edition, never a generic parse error.
11. **Every post-85 feature ships in ONE change set** with its conformance golden, its reject-at-earlier-edition matrix
    rows, and its negative case. Recognized-but-not-
    implemented is a named diagnostic descriptor, never a silent wrong answer.

## §2.1 First-class mandate: SELECTABLE CODE-GEN BACKENDS (Roslyn ↔ CIL)

The compiler supports swapping the Roslyn/C# back end for a direct IL one, selected by `--backend` (`csharp`, the default; `srm`;
`cecil`), **without touching the frontend, binder, or bound tree**. It is a *cross-cutting architectural driver*:

- The **bound tree is a backend-neutral IR** — a pure semantic model (resolved symbols, a *structural* `Place` lvalue,
  categories, scaled-integer numeric facts). It contains **no** C# strings/identifiers, Roslyn `Syntax*`, `using`
  decisions, .NET type names, or format literals.
- One lowering (`WiseOwl.Cobol.Lowering`) builds ONE emit tree from it (`DESIGN-emit-tree.md`), and each back end behind
  `CodeGenBackend` consumes that tree: `RoslynBackend` prints it as C#, and `WiseOwl.Cobol.Backend.Cil` translates it to IL, which
  `Backend.Cil.Srm` (System.Reflection.Metadata) and `Backend.Cil.Cecil` (Mono.Cecil) write. All call the same
  `WiseOwl.Cobol.Runtime` and share the ONE CLR name allocator `CsNames.Allocate`, whose bind-time names are the module's ABI for every
  back end.
- **Equivalence is tested, not claimed:** CI runs the Conformance population under `cecil` and `srm` as well as under the default
  (`.github/workflows/build-and-test.yml`).
- The default stays the C# back end. IL as the default needs a measured benefit for users and is a new decision (kb/Work PB6838).

Full design: `docs/rearchitecture/DESIGN-backend-abstraction.md` + `DESIGN-codegen-backend.md`.

## §4 Phase roadmap (dependency-ordered)

Tracks: **F**=foundation · **R**=rearchitecture · **I**=feature/ISO · **C**=cleanup. The first column marks a phase complete (✅ or ☑), in progress (◐) or not started (☐).

| ☐ | Phase | Trk | Risk | Deps | Title | Doc |
|---|-------|-----|------|------|-------|-----|
| ✅ | 00 | F | LOW | — | Migration safety net (characterization harness, legacy-output bake-out into goldens, corpus consolidation, ref caching) | complete |
| ✅ | 01 | F | MED | 00 | Mechanical namespace rename + dead-grammar / JSON-XML removal | complete |
| ✅ | 02 | R | MED | 01 | `WiseOwl.Cobol.Editions` leaf assembly + first-class diagnostic registry | complete |
| ✅ | 03 | I | HIGH | 02 | Version-**conformance pipeline** (superset parse + ONE two-arm gating pass) + harness-driven VCR audit; the gates outside the pass are its §1.1 ledger | `DESIGN-version-conformance-pipeline.md` |
| ✅ | 04 | R | MED | 02 | Frontend consolidation (generated word-set + shared literal fragments); subscripts parse as grammar rules, with no lexer mode (D10) | complete |
| ✅ | 05 | R | HIGH | 00,02 | Unified data model (`StorageForm`, `Model/`, `RecordLayout`, pass scaffolding): `Storage` is computed once and the name is its read-only projection; `RecordLayout` is the ONE width/offset authority (§2023:13.18.44.3 SR8 enforced, COBOL1539); `Binding/Model/` + `PictureAnalyzer`/`StrongTypeModel`; sentinels are `DataItem.Pending`; `RedefinesClass.Classify` | complete |
| ✅ | 06 | R | HIGH | 05 | Real binder phase (manifest pass pipeline, `SymbolTable`, immutable `BoundCompilation`) | complete |
| ✅ | 07 | R | HIGH | 06 | Exhaustive visitor dispatch + binder/emitter god-class decomposition (structural `Place`; FUNCTION-arg grammar; no static-channel IntrinsicRenderer) | complete |
| ✅ | 08 | R | MED | 00 | Runtime library reorg (`RunUnit`, `FileConnector`/`FileRegistry`, role-based folders) | complete |
| ✅ | 09 | I | HIGH | 04,07 | M2 OO rearchitecture (`Oo/` + `OoDriver`) + mandatory 2002 OO completion | complete |
| ☑ | 10 | I | MED | 05,08,09 | M2 residual catalog (national/boolean, pointers, UDF, file-2002, RW/CONSTANT/concat) | complete |
| ☑ | 11 | I | MED | 10 | Every intrinsic function + mixed-usage REDEFINES classes on one character window (D8) | complete |
| ☑ | 12 | I | MED | 10 | M3 (COBOL-2014) deltas: DYNAMIC LENGTH, the IEEE float USAGE family (binary32/64 native; binary128/decimal processor-dependent non-support), >>PROPAGATE intro-gate, TYPE TO re-anchor | complete |
| ✅ | 13 | I | HIGH | 11,12 | M4 (COBOL-2023) deltas + EC remnants + behavior rows | complete |
| ◐ | 14 | I | HIGH | 03,13 | **Step 0: the FOUR-EDITION SPEC-TRACEABILITY INVENTORY (the D13 definition-of-done instrument)** and matrix closure. Every edition's inventory is at zero GAP; Steps 1 (VCR zero-todo), 4 (a witness per descriptor) and 12 (the cost model) are open | Part II §PHASE-14 |
| ◐ | 15 | C | MED/HIGH | 14 | **= v1.0 (D14: 100% conforming across four editions).** The legacy engine is deleted and the §2023:4.2.16 conformance documentation is published; the release itself is open | Part II §PHASE-15 |
| ✅ | 16 | R/I | HIGH | 07 (seam) ; 08 (full) | CIL back ends (`srm`, `cecil`) + backend-neutrality proof: every program lowers to one emit tree that the C# printer and both IL writers take (§2.1) | `DESIGN-backend-abstraction.md` |

> **Version-conformance pipeline (cross-cutting driver, `DESIGN-version-conformance-pipeline.md`).** The
> `VersionConformancePass`, the named terminal pass of the bind manifest, is the edition gate; the gates that stand outside it are the
> §1.1 ledger of that document, each through the same `ConstructRegistry.Check`. The pass's parse arm walks the RAW tree (NO bound node
> carries a `.Syntax` back-reference, the BoundTree invariant). `CompilerDriver` splits bind from emit (bind, then the pass, HALT on errors,
> then emit), and `CheckOnly` / `check-batch` / `EditionHarness` / the INV-1 continuity and INV-1-strong legs include the pass's diagnostics.
> The emitters contain no edition gating, and emit is unreachable with non-empty diagnostics. A
> NEW edition-gated construct is a `constructs/` row + a superset grammar rule + a `VersionConformancePass` rule + a negative fixture at EVERY earlier edition: NEVER a new parse-time edition
> predicate (unless a proven load-bearing ambiguity needs a forward-detect), and a binder-side `Check` only for a fact the bind alone knows,
> with its line in the §1.1 ledger.

## §6 Owner decisions (ALL RESOLVED — D1–D20)

**ALL RESOLVED by the owner.** The rulings are recorded below.

| # | Decision | Owner ruling |
|---|----------|--------------|
| D1 | Namespace rename timing (the legacy namespace root → `WiseOwl.Cobol.*`). | ✅ **In Phase 01** (mechanical). |
| D2 | The edition/diagnostics home. | ✅ **The `WiseOwl.Cobol.Editions` leaf assembly**, which both Frontend + Compiler reference. |
| D3 | JSON/XML (non-ISO; 0 spec occurrences). | ✅ **Not in the compiler** (deleted in Phase 01). |
| D4 | CIL back end. | ✅ **Built (Phase 16):** Mono.Cecil and System.Reflection.Metadata writers behind one IL translation. |
| D5 | Structural `Place` (backend-neutral IR). | ✅ **Mandatory & not deferrable** (the §2.1 neutrality contract). |
| D6 | Binder output immutability. | ✅ **Fully read-only `BoundCompilation`** — passes mutate only via explicit write handles; emit consumes read-only views. |
| D7 | Bound-tree dispatch exhaustiveness. | ✅ **Roslyn source generator** (compile-time exhaustive visitor; a forgotten arm fails the build). |
| D8 | A REDEFINES class of mixed usages. | ✅ **Implemented, classified in the one place `RedefinesClass.Classify`.** The class shares one character window in which every numeric representation has a pinned byte form, so there is no confined `byte[]` codec; a class is rejected only where the standard forbids it. |
| D9 | Binder decomposition granularity. | ✅ **One class per verb** over an injected `BinderContext`. |
| D10 | SUBSCRIPT lexer-mode. | ✅ **No lexer mode and no binder re-parse of subscripts:** a subscript list is a grammar rule over real expression nodes. The lexer decides only which `(` opens a list region, because only it sees the space that separates `-1` from `- 1` (§2023:8.3.5). Designed in `DESIGN-frontend-grammar.md §9`. |
| D11 | Emitted `.g.cs`. | ✅ **Keep always-on** (a debugging artifact of the C# back end; the CIL back ends emit IL, not `.g.cs`). |
| D12 | national (`PIC N`) / boolean (`PIC 1`) representation. | ✅ **The VALUE CARRIER stays CHARACTER-width** — one C# `char` per position on the shared `CobolString` substrate (D-N1/D-B1). ⚠ That is a statement about the CARRIER, never about what an item OCCUPIES. A `USAGE BIT` item occupies BITS (§2023:13.18.60.4 GR5) and images packed — design **D19**. Its carrier is the same as any other boolean item's. |
| D13 | The conformance TARGET reading. | ✅ **100% CONFORMING** per ISO §2023:4.2.1 (*"To conform … an implementation of standard COBOL shall provide the required normative elements specified in Clause 6 … through Clause 16 … and optionally meet the normative elements identified in A.4 … and meet the criteria of 4.2.2 through 4.2.17"* — §2023:4.2.16, the USER DOCUMENTATION criterion, is one of the criteria it pulls in, not the definition): the MANDATORY core of each edition complete + every required implementor documentation item (§2023:4.2.16) — with optional modules/processor-dependent elements permitted to remain **documented non-support** (§2023:4.2.6/§2023:4.2.7/Annex A; the CONFORMANCE.md dispositions are part of the deliverable, not a waiver). "Implement every optional module" is explicitly NOT the target; claiming one later is a new owner decision. The definition of DONE is the PHASE-14 Step-0 traceability inventory at zero GAP (every row CONFORMS with a test, or is documented non-support). |
| D14 | RELEASE MILESTONES. | ✅ **v1.0 = the P15 exit** ("100% conforming, four editions" — the D13 target achieved and documented). No CIL back end is a condition of v1.0. v1.0 = zero GAP + the published §2023:4.2.16 documentation. |
| D15 | SCOPE-CONTROL RULE. | ✅ Every new finding/analysis output lands TIERED: **CONFORMANCE-BLOCKING** (may gate a phase exit) · **QUALITY** (scheduled work, never gates) · **POST-v1.0**. Only CONFORMANCE-BLOCKING items may extend a phase's exit criteria; the tier is assigned when the item is filed. |
| D17 | THE OO MANDATORY SURFACE. | ✅ **Implemented, as mandatory surface:** the inline `::` invocation identifier form · object-view §2023:8.4.3.5 · ACTIVE-CLASS/ONLY §2023:13.18.60.2 · parameterized classes/interfaces + REPOSITORY EXPANDS/AS. |
| D18 | HISTORICAL STANDARDS. | ✅ **Each edition is derived from its own text:** the 1985, 2002 and 2014 standards are transcribed beside the 2023 one (`specs/`). |
| D20 | `>>TURN` INSIDE AN EXCEPTION-CHECKING PERFORM. | ✅ **FLAT BAN, SUPPRESSIBLE WARNING.** A `>>TURN` written anywhere lexically within a format-3 PERFORM — `imperative-statement-1` included, not just the handler phrases — draws a suppressible conformance warning citing §2023:7.3.25.3 SR5; the program still compiles (§2023:4.2.2 requires only an optionally-invoked warning for syntax-rule violations), and §2023:14.9.28.4 GR14 sentence 4's semantics are still implemented for the accepted case. Use **ONE shared lexical-containment predicate** for TURN/PUSH/POP (singular-mechanism rule) — do not build a second region-partitioned predicate. **The REJECTED reading, recorded so it is not re-litigated:** the "narrow" reading holds that SR5's wording ("exception **processing** PERFORM") deviates deliberately from the sibling PUSH/POP bans ("exception **checking** PERFORM") and that §2023:3.70 scopes "exception processing procedures" to the WHEN-phrase handlers, so SR5 would ban `>>TURN` only inside WHEN/WHEN OTHER/WHEN COMMON/FINALLY; it is further supported by GR14's implicit `PUSH ALL` + `TURN OFF ALL` … `POP ALL` bracket spanning exactly the handler region (a `>>TURN` there is unwound before END-PERFORM, which is what a syntax rule should forbid), whereas one in `imperative-statement-1` has both a specified effect (GR14 s.4) and specified survival (GR22). It was rejected because **Annex D.16.4 uses the phrase "exception-processing PERFORM statement" for the PUSH/POP ban** — which is stated normatively as "exception checking" and which both readings agree is whole-statement — so the two phrasings are drafting synonyms and the narrow reading's sole tie-breaker fails. Honest residual: D.16.4 is informative, and SR5's wording deviation remains unexplained under the adopted reading. |

## §9 Commands + corpus layout (reference)

- CLI probe (from a scratchpad dir): `cobol.exe <src.cob> --std 85|2002|2014|2023 -o out.dll --run`.
- Greenfield conformance: `dotnet test tests/WiseOwl.Cobol.Tests.Conformance` · unit: `tests/WiseOwl.Cobol.Tests.Unit` ·
  characterization: `tests/WiseOwl.Cobol.Tests.Characterization` · the CLI-level NIST run: `bash scripts/guard-fast.sh`, which drives
  `cobol` (`=== NIST (cobol): … ===`).
- The conformance suite: `conformance-suite/cases/<clause>-<Name>/<id>.cob|.out` (Wise Owl's own behaviour in
  `wiseowl/cases/`), each with a metadata header (`rules`, `accept`, `source-format`); refused programs are
  `wiseowl/diagnostics/<id>.json` files (`refuse-at`, `expect`); `ConformanceSuiteTests` is the runner
  (conformance-suite/README.md). Matrix rows: `tests/version-matrix/constructs/` (+ `reserved-words.json`); regen `.g.cs` via
  `scripts/gen-constructs.ps1` / docs via `doc_audits.py --write-vcr`, `gen_diagnostics.py`.
- Work register: `python scripts/spec/work.py check` (frontmatter well-formed, and the register against the inventory).

## §10 Document map

- **THIS DOC** — the only plan. `docs/DOC_INDEX.md` — the doc registry.
- **Design SSOTs:** `docs/DESIGN.md` (+ §0.5 deep-dive list) · `docs/rearchitecture/DESIGN-*.md` · the subsystem `*_DESIGN.md` corpus.
- **Records:** `PHASE-11-scout-notes.md` (durable spec-to-code traceability) · `docs/conformance/` (the §2023:4.2.16 record, rendered whole
  as `docs/CONFORMANCE.md`) · `docs/VERSION_CHANGE_REFERENCE.md` (its status index is generated) · `docs/DIAGNOSTICS.md` (a rendered view).

## §11 ANALYSIS BACKLOG (the analyses are `kb/Work/` notes)

   ⛔ **THE ROWS ARE IN `kb/Work/` — THIS SECTION IS THE POINTER, NOT THE REGISTER.**
   The analyses are notes (`kb/Work/A*.md`, `kind: analysis`; "§11 row A4" is `kb/Work/A4.md`) alongside the defects, so one query
   answers "what is left" across both. Ask the register:

   | to ask | run |
   |---|---|
   | the analysis backlog | `python scripts/spec/work.py analyses` |
   | everything actionable | `python scripts/spec/work.py next` |

   ⛔ **Do not restore a table here.** If an analysis needs recording, add or edit its `kb/Work/` note.


---

# PART II — LIVE-PHASE EXECUTION DETAIL

# PHASE-14 — Step 0 traceability inventory → matrix closure

### Goal

Close the version-correctness program to zero open work. Concretely: (1) drive every row of `docs/VERSION_CHANGE_REFERENCE.md` (VCR) to
`green`/`GATED` or a written disposition — no `TODO` survives; (2) the INV-1 / INV-2 / INV-3 properties hold in both strict and permissive
modes, **including golden re-match at `--std 2023` (INV-1-strong at the shipping default edition)**; (3) every registered diagnostic
descriptor has ≥1 negative-corpus case.

### Exit criteria

1. **VCR zero-TODO:** every row is `GATED`/`green` or carries a written disposition (a `DISPOSITION:` note with an ISO citation and the
   reason it is intentionally not gated). The status column is generated from the matrix (Step 2).
2. **Edition-band tracing:** every strict later-edition failure of a COBOL-85 program traces to a recognized edition-band code
   (the 08xx, 09xx and 15xx bands, `VersionMatrixTests`); the 2023-permissive golden run byte-matches.
3. **INV properties:** INV-1 (strict + permissive, weak *and* the strong `--std 2023` golden re-match), INV-2 (introduction-gating both
   directions), INV-3 (behavior-variant rows) all hold.
4. **Negative corpus:** every diagnostic descriptor in the registry (P2) has ≥1 negative-corpus case.

### STATUS

`IN PROGRESS` — Steps 1, 4 and 12 are open. Step 0's inventories are at zero GAP (`python scripts/spec/edition_status.py --edition
<1985|2002|2014|2023>` prints each edition's state); Steps 2, 3, 5 and 13 are checks that stay in force.

---

### Rationale

- **An unaudited gate is a claim.** The "four compilers in one" mission (`docs/VERSION_TEST_MATRIX_DESIGN.md`) is only validated at its
  deltas/boundaries; a `TODO` row is an un-proven claim.
- **The default shipping edition (2023) must be behaviorally executed** (owner decision). The
  `WISEOWL_COBOL_NIST_STD` / `WISEOWL_COBOL_NIST_PERMISSIVE` override (`NistDifferentialTests.cs`) re-targets the whole golden run to
  `--std 2023 --permissive`, and CI runs it (Step 3).
- **A registered diagnostic needs a witness.** A registered code with no negative-corpus case can hide behind the 0899 catch-all or `1533`-style code reuse.

---

### Steps

##### Step 0 — THE FOUR-EDITION SPEC-TRACEABILITY INVENTORY (the D13 definition-of-done instrument)

**Why.** D13 sets the target: 100% CONFORMING per §2023:4.2.1. Without a clause-level map, what is left is unknowable: a capped-sample
finder cannot certify completeness.

**The artifact.** One JSON file a rule for each edition: `tests/version-matrix/inventory/` (2023), `inventory-2014/`, `inventory-2002/` and
`inventory-1985/`, over the rule catalogs of the transcriptions, in the shape of `inventory-schema.json`. A row names its rule (a syntax
rule, a general rule, a general format, a function's argument or returned-value rule, or a documentation item of Annex A), its verdict, the
code location, the tests that prove it and the editions it is in force at. `python scripts/spec/inventory_view.py` renders them.

**The verdicts:**
- `CONFORMS` — implemented; the row cites the code and a spec-derived test. A row without that test is a GAP.
- `DOCUMENTED-NON-SUPPORT` — a documented non-claim (§2023:4.2.6/§2023:4.2.7/Annex A — conforming); the row cites the conformance
  document (`docs/conformance/`).
- `DIVERGES`, `PARTIAL`, `NOT-IMPLEMENTED`, `NEEDS-OWNER-DECISION` — a GAP, owned by a `kb/Work/` note.

The definition of done for the whole mission is checkable: 100% conforming = zero GAP rows. `SpecTraceabilityInventoryDriftTests` and
`scripts/spec/record_verdicts.py` hold a row to its evidence.

**Step 0a — the authority of a per-edition fact (§11 row A1).** An edition's applicability is derived from that edition's own text
(`specs/ANSI_COBOL_1985.md`, `ISO_COBOL_2002.md`, `ISO_COBOL_2014.md`, `ISO_COBOL_2023.md`).

**Step 0b — syntax-rule enforcement (§11 row A2).** A syntax rule is a row like any other: it closes on the diagnostic and the refused
program that show it enforced, and each such program is a case of the negative corpus.

#### Step 1 — Drive the VCR to zero-TODO (green/GATED or written disposition)

**Files:** `docs/VERSION_CHANGE_REFERENCE.md`; per-row, a `constructs/` row (`tests/version-matrix/constructs/`) + its `VersionConformancePass`
check (the ONE gating mechanism — never a binder-embedded `Check`; see `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`);
a `conformance-suite/wiseowl/diagnostics/<id>.json` refusal for each newly-gated row.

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

`scripts/doc_audits.py` (`docchecks/vcr.py`) holds the gating status index between the `GEN:VCR-STATUS` markers of
`docs/VERSION_CHANGE_REFERENCE.md` to what the `gate:` anchors and the construct catalogue render, and
`python scripts/doc_audits.py --write-vcr` regenerates it, so a status is never hand-ticked (`DESIGN-edition-framework.md` §2.10).

#### Step 3 — INV-1-strong at `--std 2023`

The NIST golden programs compile and run byte-exact at `--std 2023 --permissive`: CI's step "INV-1-strong" runs
`NistDifferentialTests`'s `NistProgram_MatchesGolden` cases with `WISEOWL_COBOL_NIST_STD=2023` and
`WISEOWL_COBOL_NIST_PERMISSIVE=1` (`.github/workflows/build-and-test.yml`). A program that differs at 2023-permissive is a
version-gating bug: triage it against a VCR behavior row and fix the gate.

#### Step 4 — Complete the negative corpus

A refused program is a `conformance-suite/wiseowl/diagnostics/<id>.json` file (`refuse-at`, `expect`). No test asserts that every
registered descriptor has one: `DiagnosticRegistryDriftTests` holds each descriptor to its row, unique id and unique code. The step is
done when each code has a case, or an inline diagnostic-snapshot case for a code no whole-program `.cob` can trigger (internal
guards), each allowlisted with a reason.

#### Step 5 — INV-1 / INV-2 / INV-3 at every edition (strict + permissive)

Over `VersionMatrixTests` (INV-1 weak + INV-2), CI's INV-1-strong step (Step 3), `VersionBehaviorMatrixTests` (INV-3) and
`scripts/version-continuity-sweep.sh` (INV-1 permissive, check-batch), every failure is a version-gating bug to fix. A strict later-edition
failure of a COBOL-85 program must carry one of the recognized edition-band codes. INV-3 (behavior-variant, `DESIGN-edition-framework.md`
§2.10): running every `variant` row under all four `--std` and comparing stdout catches un-gated semantic deltas.

#### Step 12 — PERFORMANCE BENCHMARK + generated-code cost model (§11 row A6)

An in-repo benchmark suite (BenchmarkDotNet or a timed harness): compile throughput on large programs/deep copybooks; runtime cost of the
Tier-B string-canonical storage on MOVE-heavy loops; PC-dispatcher overhead (PERFORM-dense kernels); sequential/indexed file throughput;
allocation profile (strings per MOVE; Int128 paths). It produces the COST MODEL note (what the typed-native model costs where, vs the design
claims); any architecture-relevant surprise is an owner decision (the benchmark compares against GnuCOBOL under WSL).

#### Step 13 — the GnuCOBOL testsuite (§11 row A4, owner-directed)

**Goal.** Run the GnuCOBOL project's testsuite (the largest maintained external COBOL test corpus: the `tests/testsuite.src/*.at` groups —
syntax `syn_*.at` + runtime `run_*.at`, ~1000+ groups) through Wise Owl COBOL, and adjudicate every divergence. External corpora find what every in-house instrument is blind to.

**⚖ LICENSING POSTURE (load-bearing — do not deviate):** GnuCOBOL and its testsuite are GPL-licensed; this repo is under the Apache License 2.0. Therefore:
**NEVER commit GnuCOBOL test text into this repo.** The committed artifacts are OURS only: (a) the retrieval script
(`scripts/fetch-gnucobol-tests.ps1` — pinned release tarball from the official GNU mirror, checksum-verified, extracted into the git-ignored
`tests/external/gnucobol/`); (b) the `.at`-format EXTRACTOR (`scripts/gnucobol_extract.py`: parses autotest groups into (source,
expected-stdout | expected-diagnostic) pairs at run time, in memory or under the ignored dir); (c) the DIFFERENTIAL
(`scripts/gnucobol_differential.py`: compiles each extracted case with `cobol.exe` and compares the accept/reject verdicts); (d) the
VERDICT BASELINE (`tests/external/gnucobol-verdict-baseline.tsv`: one row a case). The nightly run fails on a case whose verdict changed
(`.github/workflows/nightly.yml`).

**WHERE THE LINE SITS (owner decision — refines the above):** the prohibition is on the **substantial expressive content** — their COBOL
test SOURCE and their EXPECTED OUTPUT/diagnostic text. Those are never committed and never reproduced. Short factual **group TITLES and
KEYWORDS are citable identification** — the same nominative use a magazine article or online write-up describing the suite would make — so
our differential report and the baseline MAY carry them, and doing so is what makes them usable for triage. Case IDs
(`syn_move:38`) are coordinates we compute, not their expression. Net effect: **our reports are committable; their corpus is not.**

Many cases use GnuCOBOL's own extensions (non-ISO surface — reject-with-diagnostic is OUR correct outcome and is so recorded).
Every divergence is adjudicated spec-first: our bug → a `kb/Work/` note; their fault → GnuCOBOL's register for the edition
(`conformance-suite/gnucobol/<edition>.md`); implementor freedom → the element's row in `docs/conformance/`.

# PHASE-15 — the v1.0 release

The legacy engine is deleted (`docs/rearchitecture/LEGACY-ARCHIVE.md` is the one pointer to it), the runtime's namespace is its
assembly's, `WiseOwl.Cobol.Runtime`, no static façade repeats a part of the run unit (DESIGN-runtime-library §2.1), and the §2023:4.2.16
conformance documentation is published (`docs/conformance/`, rendered whole as `docs/CONFORMANCE.md` and carried by the NuGet packages).
What is open is the release.

### The v1.0 RELEASE DEFINITION (D14; QUALITY-tier items marked)

1. **User documentation** (v1.0-required — "commercial-quality" + §2023:4.2.16 imply it): the USER MANUAL (`docs/manual/`) covers
   installation, the CLI reference (`cobol` options, `check-batch`, `--std`/`--permissive` semantics), the per-edition language support,
   migration from other compilers, the diagnostics reference (`docs/manual/reference/diagnostics/`) and the conformance record.
2. **Packaging**: the `dotnet tool` package and the other NuGet packages are published as previews (`VersionSuffix` in
   `Directory.Build.props`); v1.0.0 has no suffix.
3. **Versioning**: semantic versioning from v1.0.0; an annotated git tag; release notes stating the D13/D14 conformance claim verbatim.
(QUALITY-tier per D15: the manual's migration note and packaging polish never gate the conformance claim
itself — but item 1's language-support statement does.)
