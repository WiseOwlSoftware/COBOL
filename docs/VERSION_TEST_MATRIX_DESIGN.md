# Version Test Matrix — Design (testing WiseOwl COBOL as N per-edition compilers)

> **STATUS BANNER — DESIGN + live implementation record. The (construct × edition) test matrix is in place: the
> harness scaffold (`VersionMatrixTests` over (construct × edition) + the INV-1 continuity `[Theory]`), the default
> edition flipped to COBOL-2023, the seeded catalogue + `EditionHarness`, and the full INV-1 continuity sweep. Edition
> gating is implemented and enforced by the two-arm `VersionConformancePass` (the SOLE edition gate — §8 / the
> edition-gating implementation section). The negative corpus + obsolete/archaic/new-reserved-word flagging (Phase 3) is in build-out.
> LIVE design reference.**
>
> **Premise (owner, 2026-06-09):** *"Conceptually we have a different COBOL compiler for each ISO edition (1985 /
> 2002 / 2014 / 2023). We should test it as such."* A single corpus run at one dialect cannot validate that. This
> document designs the **(construct × target-edition) test matrix** and the test-infrastructure rework to drive it,
> sourced from [`VERSION_CHANGE_REFERENCE.md`](VERSION_CHANGE_REFERENCE.md). Companion memories:
> `feedback_four_editions_one_compiler`, `feedback_four_editions_one_compiler`, `project_dialect_two_axes`.
>
> **Scope:** the **greenfield** compiler (`src/WiseOwl.Cobol.*`, the active engine) is the target. The legacy
> compiler was the **blueprint** (it had the per-edition machinery) and is deleted (P15 Cut 2).
>
> **Scope honesty (don't over-read this):** this matrix validates the edition **deltas / boundaries** — where gating
> bugs live (the right ~80%): "feature introduced in E is rejected below E", "feature removed by E is rejected at E",
> "85 program still compiles later unless removed or word-collided", per-edition behavior where it differs. It is NOT
> comprehensive per-edition *construct* coverage — exhaustively re-validating every 2002/2014/2023 construct stays
> gated on building those **positive corpora** (now the conformance suite, `conformance-suite/`), which the survey confirms are young
> (≈34 × 2002, ~0 × 2014, 1 × 2023). Delta-correctness first; corpus breadth is a parallel, longer effort.

---

## 1. The conceptual model

`cobol --std V prog.cob` **is** the "COBOL-V compiler." Correctness is per-edition: for every COBOL construct
and every target edition V ∈ {85, 2002, 2014, 2023}, the compiler must produce the **edition-correct outcome** — accept
with the V behavior, or reject with an edition-appropriate diagnostic. We therefore test four logical compilers, not
one, over a shared matrix.

## 2. The matrix

**Axes:** `{construct/feature test case}` × `{target edition 85 | 2002 | 2014 | 2023}`.

Each construct case carries metadata (from the reference doc, see §4):
- `introducedIn` — the edition the construct first became standard (85 = baseline).
- `removedIn` / `deprecatedIn` — the edition that removed / obsoleted it (if any).
- `behaviorVariants` — for constructs whose *behavior* changed across editions, the expected result per edition.

**Expected-outcome function** `f(case, V)` — *computed*, never hand-maintained per cell:

| Condition | Expected outcome at edition V |
|---|---|
| `V < introducedIn` | **REJECT** — diagnostic "feature requires COBOL-`introducedIn`" (introduction-gating) |
| `removedIn ≤ V` | **REJECT / removed** — diagnostic per the reference-doc row (error in strict V; or warn, per policy §8) |
| `introducedIn ≤ V < removedIn` | **COMPILE** — and, if the construct has `behaviorVariants`, emit `behaviorVariants[V]` |

A cell is *green* when the actual outcome equals `f(case, V)`.

## 3. The three correctness invariants (as property tests)

- **INV-1 — Continuity.** ∀ COBOL-85 program P (the NIST CCVS85 corpus) and ∀ V ≥ 85: P **compiles** at V, *unless* P
  hits one of **two** legitimate-breakage classes documented in the reference doc: **(a)** P uses a construct with
  `removedIn ≤ V` (a removed/obsoleted feature); or **(b)** P uses, as a user-defined word, a word that became a
  **reserved word** at some edition ≤ V (Annex E.3.2 — "changes possibly affecting because of the addition of new
  words/names"). A compile failure at a later edition is conformant **only if it traces to a reference-doc removal row
  (a) or new-reserved-word row (b)**; any other failure is a **regression**, not conformance. (Owner's rule: "the ones
  that do not [work later] must have been deprecated by that later version for the failure to be correct.")
  > **Why class (b) matters:** a program using a word newly reserved in 2023 (Row 32 —
  > B-SHIFT-*, COMMIT, RECEIVE, SEND, XOR, …) as a user-defined name must compile pre-2023 and be **rejected at 2023**;
  > the naive "unless `removedIn ≤ V`" form would wrongly flag it as a regression. In the NC corpus `RECEIVE` occurs
  > only as `SPACING-RECEIVE` (hyphenated — a word-boundary occurrence, not a bare user-word collision), and the
  > continuity sweep finds **zero** NC breaks at 2023, so class (b) has no live NC witness. It is instead exercised by
  > synthetic negative-corpus cases: the `VersionConformancePass` reserves words per edition (§2023:8.9) via `ReservedWords`,
  > so a bare 2023-reserved word used as a user-defined name is rejected at 2023 and accepted below.
- **INV-2 — Introduction-gating.** ∀ construct C introduced in edition E and ∀ V < E: C is **rejected** at V with the
  edition diagnostic. (A word newly reserved in 2023 is still usable as a user-defined name at 85/2002/2014.)
- **INV-3 — Behavior-correctness.** ∀ behavior-variant construct and ∀ valid V: the output equals `behaviorVariants[V]`
  (e.g. a hypothetical edition-dependent rounding/sign rule — none confirmed yet; the three investigated de-sign/DISPLAY
  differences are version-INVARIANT).

## 4. Construct catalogue — sourced from the reference doc

**⚠ Source the catalogue from THREE places, not just the reference doc — the 85↔non-85 boundary (the owner's #1
priority) is the part the 2023 reference doc covers *least*** (its Annex E is the 2014→2023 delta only). Harvest the
edition metadata mechanically from the structured in-code sources that already encode it:

| Metadata | Authoritative source | Covers |
|---|---|---|
| `introducedIn` (2002/2014/2023) | the **grammar `is2002()/is2014()/is2023()` gates** (39, per the survey) — each gated rule's predicate IS its introducing edition | the post-85 introduction points — the 85-rejects-post-85-feature half of the owner's #1 |
| `removedIn` + 85↔2002 deltas | the **legacy `FlagsFeaturesRemovedAfter85` + `DialectStrictnessChecks` (ALTER, OPEN REVERSED, L1–L5) + FLAG-02** | constructs removed after 85; the 2002 incompatibilities the ref doc only points at |
| 2014→2023 deltas, obsolete/archaic, new reserved words | **`VERSION_CHANGE_REFERENCE.md`** | the latest delta + the flagging rows |

Each source feeds the same catalogue; the reference doc is canonical for the 2014→2023 slice, the grammar+legacy for
the earlier slices. (This closes the gap the survey flagged: only ~30–40 ref-doc rows are mechanically testable, but
the grammar gates + legacy registry supply the 85↔2002/2014 boundary directly.)

A single **construct catalogue** (data, not code) is the source of truth for the matrix. Each entry:

```
{ id, title, refDocRows[], category,            // from VERSION_CHANGE_REFERENCE.md
  introducedIn, removedIn?, deprecatedIn?,        // edition metadata
  snippet,                                        // a minimal COBOL program exercising the construct
  behaviorVariants?: { "85": out, "2002": out, … },
  expectDiagnostic?: "CBL####",                   // the code expected on rejection
  declined?: "CBL####" }                          // a DECLINED optional element: the code that refuses it
                                                  // at and after introducedIn
```

A **declined** row (`declined`, kb/Work PB5007) is a construct of an optional element WiseOwl COBOL does not claim
(Annex A.4.1, `docs/CONFORMANCE.md` §4): it compiles at NO edition. Below `introducedIn` its introduction gate refuses
it (`expectDiagnostic`, COBOL0900), and from `introducedIn` the decline does (the `declined` code). The grammar spells
it at every edition (the union grammar), so the edition below its introduction is named rather than answered with a
generic parse error. `VersionMatrixCatalogue.ExpectedRejection` is the one statement of which code a reject cell
expects. `validation-clauses-2002` (the VALIDATE facility's data description clauses, COBOL1708) is the first.

**Mapping reference-doc `gatingImplication` → matrix obligation:**

| `gatingImplication` | `introducedIn` / `removedIn` | Matrix obligation |
|---|---|---|
| `new-feature-gate` | `introducedIn = <delta-to edition>` | positive at ≥ intro; **negative (reject) at intro−1** |
| `new-reserved-word` | `introducedIn = <edition>` | user-name OK at < intro; **reject as reserved at ≥ intro** (INV-2 inverted: words are *additive* — collision only at ≥ intro) |
| `flag-obsolete` | `removedIn` / `deprecatedIn` | accepted+warn while archaic; **reject (or warn) once removed**, per policy |
| `gate-behavior-by-dialect` | behavior change | `behaviorVariants` per edition; same snippet, different expected output |
| `none` | — | informational; no matrix row |

**Tag-ability (from the survey):** ~30–40 of the 130 rows are mechanically test-able now (new reserved words → Row 32's
16 words; removed constructs → ALTER/EXIT METHOD/OPEN REVERSED; etc.). Intrinsic-function, EC-condition, and
Unicode-table rows need curated snippets. **Highest-value seed rows:** 1, 3, 9, 27, 28, 29, 30, 32, 35, 65, 89, 90 —
they cover ~70% of real dialect collisions and exercise all five gating patterns.

## 5. Corpora

- **Positive — COBOL-85 baseline:** the NIST CCVS85 corpus (`tests/nist/programs` + `tests/nist/valid`, 364 programs)
  is the authoritative 85 positive set. `NistDifferentialTests` passes **DialectLevel 85 explicitly** (intentional —
  the corpus is COBOL-85 and edition-targeting harnesses name their edition, §10 #2). **INV-1 extends this:** run
  each NIST program at 2002/2014/2023 too and
  assert it still compiles (output need not re-match the golden at a later edition unless behavior is edition-invariant,
  which for the nucleus it is — so re-matching the golden is the strong form; start with "still compiles").
  **Where a gated behaviour variant reaches a NIST program, the strong form compares against that edition's golden**
  (kb/Work PB5101): the program's `tests/nist/corpus.tsv` row declares `BEHAVIOR <DialectBehaviors id>[,…]:`, and the
  golden run at edition V reads `tests/nist/valid-editions/<E>/<name>.txt` for the greatest declared `ChangedIn` E ≤ V
  (else `valid/`), one selection in `CorpusManifest.GoldenPath`. `CorpusManifestTests.EditionGoldens_AreExactlyTheDeclaredBehaviorEditions`
  holds the files equal to the declarations and each different from the golden it supersedes; an undeclared variant
  is the INV-1-strong leg's own red. The one member is NC201A (row 7.53: the 1985 order of a PERFORM VARYING AFTER
  step at 85, the 2002 order from 2002, whose CCVS check then FAILs).
- **The conformance suite** (`conformance-suite/`, `docs/rearchitecture/DESIGN-conformance-suite.md`, approved by
  the owner 2026-10-14, kb/Work PB3160, revision 3 2026-11-04, PB4614): one tree of tests filed by ISO clause (`cases/<clause>-<Name>/<id>.cob`
  + `<id>.out`; WiseOwl's own behaviour under `wiseowl/cases/`), each opening with a metadata header that names its
  `rules` and the editions it is accepted at (`accept`). `conformance-suite/harness/generate.py` reads the headers
  and generates the per-edition suites and WiseOwl's manifest; `ConformanceSuiteTests` (32 partitions,
  `tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteTests.cs`) compiles and runs every test at each accepted
  edition and compares its output. `conformance-suite/README.md` is the authoring guide.
- **Refused programs:** a program WiseOwl must refuse names no `accept` edition; its file
  `conformance-suite/wiseowl/diagnostics/<id>.json` gives the editions it is refused at (`refuse-at`) and the code or
  message it reports (`expect`), and `ConformanceSuiteTests` requires the front end or the binder to refuse it so.
- **Behavior-variant:** a per-edition `<id>.<edition>.out` (only where INV-3 actually applies).
- ⚠ **The migrated tests** of the former per-edition corpus (`tests/conformance/`, moved by kb/Work PB3177) are
  `portable: unverified` and accepted only at the edition their old directory named, so no edition's suite is
  complete yet: each clause pass (design §6 step 2) runs its tests at every later edition and decides each
  difference from the standard.

## 6. Harness design

**6.1 Make the compiler-under-test edition-parameterized (prerequisite).**
- `CompilerDriver.Options.Edition` (a validated `EditionInfo`, kb/Work PB2619) already exists and flows to the front-end. **Thread it into the BINDER only**
  (dual-backend discipline, G4: ALL semantics live in the binder/bound tree behind `CodeGenBackend`; emitters only
  render): an edition-variant behavior is resolved at bind time and carried in the bound tree in edition-resolved
  form, so the Roslyn emitter AND the future Cecil/CIL backend satisfy INV-3 for free. Do NOT pass `dialectLevel`
  into `CSharpEmitter`/`OperandText`/`ConditionRenderer` for semantic decisions (the §3 INV-3 hook; not needed until
  a real behavior-variant appears, but the seam belongs bind-side).
- **`WiseOwlCobolCompiler.CompileAndRun` and `NistDifferentialTests` hard-code `DialectLevel: 85`** — add a target-edition
  parameter (the differential `ICompilerUnderTest` gains a dialect). `WiseOwlCobolTestBase` already exposes a
  `dialectLevel` param — generalize its use.

**6.2 Port the legacy per-edition model to the greenfield (the core rework).** The legacy already solved this; reuse
the design (do not re-invent — `feedback_one_mechanism_per_job`):
- **`DialectConfig` (two-axis, one cached object queried everywhere)** — strictness (`IsStrict`) × version thresholds
  (`IsCobol2002OrLater`…), `FlagsFeaturesRemovedAfter85`, `DisplayName` for diagnostics. Ported from
  the legacy compiler's `Semantics/DialectConfig.cs` (archived).
- **A post-parse edition validator** — in the greenfield this is the parse-tree arm of the `VersionConformancePass`
  (`Validation/VersionConformancePass.cs`) — implementing the **validator pattern** from `DialectStrictnessChecks`: the
  grammar parses the permissive superset; the validator decides accept / warn / reject per `(construct, DialectConfig)`
  and emits the diagnostic. This is where `introducedIn`/`removedIn` gating lives.
- **A `ConstructDialectStatus` registry** (survey recommendation): one table mapping each construct → per-edition
  severity {ERROR | WARNING | SILENT}. The registry is the code-side twin of the construct catalogue (§4) and is
  generated/checked against `VERSION_CHANGE_REFERENCE.md` so the doc and the compiler cannot drift.
- **Version diagnostics:** the edition-gating band `COBOL0900–0999` (`WiseOwl.Cobol.Editions.EditionCodes`):
  0900 "feature requires COBOL-YYYY", 0901 reserved word, 0902 "removed in COBOL-YYYY", 0903 obsolete/archaic flag,
  reported through `ConstructRegistry.Check` — the greenfield successors of legacy `CBL3601/3602/3607/3611…3618`.

**6.3 The matrix test (the payoff).** A parameterized xUnit `[Theory]` over the catalogue × editions:
```
[Theory] [MemberData(nameof(MatrixCases))]   // (caseId, targetEdition)
public void Construct_MatchesEditionExpectation(string caseId, int edition) {
    var case = Catalogue[caseId];
    var expected = ExpectedOutcome(case, edition);     // the f(case,V) of §2
    var actual = WiseOwlCobol.CompileAndRun(case.snippet, edition);
    if (expected.Rejected) AssertRejectedWith(actual, expected.Diagnostic);
    else { AssertCompiles(actual); if (case.behaviorVariants is {}) AssertOutput(actual, expected.Output); }
}
```
plus the INV-1 continuity property test (NIST corpus × {2002,2014,2023}) and a negative-corpus discovery test.

When the Cecil/CIL backend lands (G4, a CIL back end), INV-3 behavior-variant cells run per back end (they
exercise codegen); INV-1/INV-2 gating cells are front-end-only and run once — keep the harness's compile-and-run
seam backend-parameterizable.

**6.4 Negative-test harness (greenfield):** port `DiagnosticTestBase.GetDiagnostics(source, edition)` +
`AssertHasDiagnostic(code)` / `AssertNoDiagnostic(code)` to the greenfield (it has no diagnostic-assertion harness
today — only output differential). Reuse the legacy `FlaggingConformanceTests` shape for obsolete-element flagging.

## 7. The matrix is the worklist

Any construct without edition gating leaves its cells **RED** for V ≠ 85. **Each red cell is a
version-gating task, driven by its reference-doc row** — the matrix is simultaneously the worklist and the acceptance
test for the gating implementation (TDD). "Done" = the row's cells are green at every edition. This makes the
`VERSION_CHANGE_REFERENCE.md` `Status` column actionable: `TODO` → `done` as cells go green.

## 8. Phased rollout (the "substantial rework")

- **Phase 0 — harness scaffold ✅ DONE.** `tests/WiseOwl.Cobol.Tests.Conformance/VersionMatrixTests.cs`
  stands up the matrix `[Theory]` over (construct × edition) with the computed `f(case,V)` and an inline seed catalogue,
  plus the INV-1 continuity `[Theory]`, exercising **introduction-gating both
  directions** (DELETE FILE, introduced 2023 — rejected at 85/2002/2014, compiles at 2023) and **continuity**
  (NC101A/NC211A/NC136A compile at later editions). (ALTER was the design's
  example, but ALTER is a lexer token with no greenfield statement rule — removed-construct gating goes through the
  `VersionConformancePass`; DELETE FILE is the cleaner proof since it is fully grammar-gated AND compiles at its intro
  edition.) **Decision #2 — default `--std`:** the default edition is
  **2023**, `EditionInfo.Latest`, read by the command line (`src/WiseOwl.Cobol.Cli/Program.cs`; `CompilerDriver.Options.Edition` is
  required and has no default of its own, kb/Work PB2619), pinned by a `CliParserTests` regression test; the CLI
  `--std` defaults to 2023 and `--nist` without an explicit `--std` targets 85 (`src/WiseOwl.Cobol.Cli/CliOptions.cs`).
  **Phase 1 — seed + continuity ✅ DONE:** the canonical **`tests/version-matrix/constructs/`** (12 seeded rows —
  85 baseline; 2002: ALLOCATE, FREE, INVOKE, GOBACK RETURNING, STOP-status, BASED, PROCEDURE…RETURNING; 2014: JSON
  GENERATE, XML GENERATE; 2023: DELETE FILE, TYPE IS) loaded by `VersionMatrixTests` — 48 matrix cells, all green;
  the **`EditionHarness`** (`Compile`/`CompileNist`/`GetDiagnostics`/`AssertHasDiagnostic` — THE per-edition
  compile path every edition-targeted test shares); and the **full INV-1 continuity sweep**
  (`scripts/version-continuity-sweep.sh`): **342 NIST programs compile at 85 AND at 2002/2014/2023 — ZERO
  breaks** (117 don't compile at 85 yet — feature gaps, outside the witness set; re-run as features land).
  The JSON/XML statement grammar rules carry the real seam-level GENERATE/PARSE surface (statement heads + COUNT +
  PROCESSING PROCEDURE + exception phrases; detail phrases ride the subsystem wave). `DialectLevel` threads into the
  binder (bind-side only — see §2023:6.1) via `EditionContext`, and grammar-gate rejections carry edition-NAMING
  diagnostics asserted via `AssertHasDiagnostic`.
- **Phase 1 — seed + continuity.** ✅ Done as above.
- **Phase 2 — backfill + implement gating ✅ DONE.** The catalogue grew across the mechanically-testable rows; edition
  gating is built (the two-arm `VersionConformancePass` — its parse-tree arm the absorbed edition validator — plus the
  `ConstructDialectStatus` + `ConstructRegistry`); red cells go green per row. Each new feature ships its
  matrix rows (extends `feedback_goldens_ship_with_the_feature`). The full implementation is the next section.
- **Phase 3 — negative corpus + flagging (in build-out).** The `_negative/` corpus; obsolete/archaic/new-reserved-word
  flagging; behavior-variant rows where INV-3 applies; auto-check the registry against the reference doc (drift guard).

---

## Edition-gating implementation — the `VersionConformancePass`

> The canonical edition-gating design and its as-built shape. The edition validator is the parse-tree arm of the
> two-arm `VersionConformancePass` (the SOLE edition gate); the gating is organized in three waves (§P2.6–P2.8);
> each gate cites its `VERSION_CHANGE_REFERENCE.md` (VCR) row and ISO §.

### P2.1 Channels and policy seam (`Binding/EditionContext.cs`)

`EditionContext` is the seam (its doc comment already names it so). It gains: ctor
`(int dialectLevel, bool permissive = false)`; `Permissive` (the legacy `DialectMode.Default` axis, §10 #1 —
strict is the default, every named `--std` is strict); `List<string> Warnings` + `Warning(code,msg)`;
`HasErrors`; and the ONE severity seam `Removed(code,msg)` = Error when strict / Warning when permissive.
**`Diagnostics` stays ERRORS-ONLY** — `CompilerDriver.Compile` returns on any error diagnostic, so a warning
appended there would fail the compile; `Warning()` is the only writer to `Warnings`. Carriers:
`CompilerDriver.Options` + `bool Permissive = false`; `Result` + `IReadOnlyList<string> Warnings = []` (set on
every return); CLI `--permissive` flag (orthogonal to `--std`/`--nist`; the `--nist`-without-`--std` ⇒ 85 logic
untouched); `Program.cs` prints warnings to stderr always.

### P2.2 The conformance pass (`src/WiseOwl.Cobol.Compiler/Validation/VersionConformancePass.cs`)

- **Two arms.** The gate is the two-arm `VersionConformancePass`: a **parse-tree arm** (the edition validator — it
  fires the syntactic introduction/removal/phrase gates + the §2023:8.9 reserved-word funnel on RECOGNITION) and a
  **bound-tree arm** (the genuinely-semantic statement-level gates).
- **Walk (parse-tree arm):** NO listener is generated (ANTLR runs `-no-listener -visitor`) — the arm derives from the
  generated `CobolParserCoreBaseVisitor<object?>` (namespace `WiseOwl.Cobol.Frontend.Parsing`); overrides return
  `base.VisitChildren(ctx)` to keep descending. Root = the compilation unit produced by `Frontend.Parse`.
- **Hook:** the pass is the NAMED TERMINAL pass of the binder manifest (run by `BinderDriver.Bind`), so the returned
  `BoundCompilation` already carries EVERY edition diagnostic on the sink — for both a full compile and a CheckOnly
  verdict. `CompilerDriver.Compile` fails fast on `edition.Diagnostics` BEFORE the backend runs (a removed/unintroduced
  construct may have no emit path). Edition errors ride the SAME `EditionContext` → the existing BindError path; no new
  `Outcome`.
- **Division of labor:** syntax-only gating lives in the parse-tree arm; gating that needs bind/type information
  (e.g. the MOVE rows) lives in the bound-tree arm or binder-side — but EVERY severity decision routes through
  `Removed()`/the registry (one policy, several emit sites; `feedback_one_mechanism_per_job`).

### P2.3 Diagnostics band (COBOL0900–0999, verified unused)

| Code | Meaning | Severity |
|---|---|---|
| COBOL0900 | construct requires COBOL-YYYY (introduction gating, validator-visible) | error |
| COBOL0901 | word reserved in COBOL-YYYY used as a user-defined word (ISO §2023:8.9) | error strict / warning permissive |
| COBOL0902 | construct removed in COBOL-YYYY | error strict / warning permissive (via `Removed`) |
| COBOL0903 | obsolete/archaic-element flag | warning (always) |

Existing codes are KEPT where tests/history pin them: 0873 (DATA RECORDS, FD+SD), 0810/0811 (ALTER / bare
GO TO), 0882 (CALL ON OVERFLOW).

### P2.3a A diagnostic cites the rule of the edition in force (kb/Work PB4950)

The owner's decision of 2026-11-07: "a diagnostic cite the rule of the edition the program was compiled under", in both
directions: a construct valid in 1985 and 2023 cites the 2023 rule under `--std 2023` and the 1985 rule under `--std 85`. Where
the edition in force has no such rule, the message cites the edition where the rule begins.

- **One decider.** `EditionInfo.Cite(y1985, later, y2002, y2014)` (`src/WiseOwl.Cobol.Editions/EditionInfo.cs`) is the one choice
  of a citation, or of the words a message quotes, by edition: `y1985` at COBOL-85 and `later` from COBOL-2002 on, each text written
  once, with `y2002` and `y2014` overriding only where that edition's own text differs. A text two editions share is written once
  at a site (a local or constant passed twice), never twice. A site never spells its own `DialectLevel < 2002 ? …` between two
  texts. THE BUILD REFUSES IT: `EditionCiteAnalyzer` (`src/WiseOwl.Cobol.Analyzers`, a Roslyn analyzer every `src/` project but the
  analyzer project itself loads through `src/Directory.Build.props`, that one named by its path) runs over the REAL compilation MSBuild builds (its sources,
  every generator's output, the SDK's included, its references), and its finding is a build error, `WOCA0001`. (Until PB4950 round 7
  a Unit test rebuilt each compilation by hand, and every change to how main builds broke the copy: project paths, a new project,
  the System.Text.Json generator.) With the semantic model it computes the EDITION-DERIVED values as a fixed point across the
  compilation's files: the seeds are `EditionInfo`'s public instance `int` properties and `bool`-of-`int` methods (read from its
  symbol), `DialectLevel` and `Std`; a `bool` or `int` local, field, property, method or local function whose initializer or return
  expression reads one is derived, a method only when every parameter carries an edition (one that also takes the program's data
  answers a question about the program). ACROSS ASSEMBLIES the derivation travels by attribute: an analyzer sees one compilation and
  a referenced assembly has no bodies, so a derived member another assembly can read (public, or protected in a public type; the
  products grant `InternalsVisibleTo` only to tests) must carry `[EditionDerived]` (`WiseOwl.Cobol.Runtime.EditionDerivedAttribute`,
  in the runtime because every product project that reads an edition references it), `WOCA0002` where it is declared, and a marked
  member read from metadata is derived in the reading compilation. The rule that requires the mark computes the need for it, so the
  marked set cannot drift (a seed list beside the code could). It refuses a conditional, a switch
  expression or statement, an if/else, or an if that returns before a second return, choosing between two strings (written, or of
  type string and not a call) on a condition that reads a derived value, and an interpolation hole whose own value a derived member
  computes (a string, or a number spliced into a citation such as `§{Printed(edition)}:8.12`). Exempt: `EditionInfo`'s own file (the
  decider), generated
  code and the code generator (whose strings are emitted C#). `EditionInfo`'s `bool` properties are named rule facts, a choice that
  can answer null (a message or none) is a verdict, and a hole that prints the compile edition names it. `EditionCiteAnalyzerTests`
  (Unit) runs the analyzer over planted source through `CompilationWithAnalyzers`, each shape, each alias and the cross-assembly mark,
  and pins its edition list to `EditionInfo.All`; a src file planted with a violation fails `dotnet build` with `WOCA0001`. A second rule of the same project,
  `EditionCiteSlotAnalyzer` (WOCA0004, kb/Work PB5922), asks of every `Cite` and `CiteRule` call that a COBOL-2002 or COBOL-2014
  citation one of its arguments writes (a `§2002:` or `§2014:` in a constant string) is in the argument the call chooses at that
  edition: a 2002 rule passed only as `y1985` prints at 85 and never at 2002 (`EditionCiteSlotAnalyzerTests` plants each shape). Generated trees (an auto-generated header: the ANTLR parser, the `*.Table.cs` files) are analyzed like any other, so a member derived there is derived where it is read; which trees hold no message is the analyzer's own path rule. `AnalyzerWiringDriftTests` (RepoDrift) has MSBuild evaluate every committed `src/**/*.csproj` in Debug and Release and requires each but the analyzer project itself (named by its path, never by a property a project can set on itself) to hold the analyzer reference and leave `RunAnalyzers` and `RunAnalyzersDuringBuild` on, so a clean build stays evidence. Both rules carry `NotConfigurable`, so NoWarn, a lowered severity, an `.editorconfig` or `.globalconfig` entry and `#pragma` cannot silence them (`EditionCiteAnalyzerTests` plants each form). A `[SuppressMessage]` or `[UnconditionalSuppressMessage]` naming a rule silences it after the tag is read, and so would silence any analyzer diagnostic refusing it, the refusal's own id included. So the refusal is WOCA0003, a `#error` (a compiler error, CS1029) that the analyzers' generator `SuppressionRefusal` writes for each such attribute. The attribute is bound and its checkId folded, so no spelling or constant evades it; an id mentioned in a Justification, Scope, Target or MessageId silences nothing and is not refused. `AnalyzerWiringDriftTests` refuses a NoWarn or WarningsNotAsErrors entry naming a rule. Symbols are compared as the member they stand for: a reduced extension method or a member of a constructed generic type is taken through `ReducedFrom` and `OriginalDefinition`. A read through an interface, abstract or virtual member is derived when a member that implements or overrides it is. The climb stops at our assemblies: this compilation's, and every referenced assembly that declares the mark's type or references one that does. A framework or third-party member (`object.GetHashCode`, `IReadOnlyCollection<T>.Count`) is never derived, so an unrelated read of it chooses nothing. An internal member counts as readable from another assembly when its assembly grants `InternalsVisibleTo` to an assembly that is not a test. Every src project but the analyzer project itself loads the analyzer, the exemption named by path, never by a property a project sets. The analyzer is built under one configuration per build: every reference names its configuration (Release on its own; a solution build's configuration mapping overrides the metadata, and the solution's configuration then holds), and a nested build in src (an MSBuild task, or an Exec of dotnet build, publish, pack, test or msbuild) builds no references. `AnalyzerWiringDriftTests` refuses one that does. MSBuild can drop only a named list of inherited global properties, never all of them. `AnalyzerBuildsOnceDriftTests` (RepoDrift, whose key moves with every src project and build file, so the code lane's gate runs it) builds the runtime in Release twice and requires one configuration and no rebuild. Every quotation a COBOL-85
  message carries is the 1985 text of the rule it cites, checked with `cite.py` over the rendered diagnostics of every refusal at 85. A rule family with a numbering map keeps the map in one member that asks `Cite` (for example
  `SearchAllFormat2Rules.Rule`, which maps 2023's SR6 to SR13 of SEARCH to each edition's rule).
- **Declines.** A descriptor whose `Title` is its message (a decline, composed by `EditionContext.Declined`) carries
  `Title1985`, the message at 85 citing the 1985 ground; `Declined` renders it through `Cite`.
- **No 1985 rule.** `DiagnosticDescriptor.No1985Rule` records, in the catalog, why a rule has no 1985 counterpart. An edition gate
  (a refusal whose message names the edition it targets, "requires COBOL-2002 (targeting COBOL-85)") needs no such record: the
  construct is not in 1985, so the message cites the edition where it begins. A RELAXATION is the exception (kb/Work PB6010):
  a construct row whose edge frees a form the 1985 text has and forbids (the areas of the reference format, the GLOBAL clause in
  the linkage section, the Annex F.2 relaxations, the word, literal and PICTURE length bounds) carries `rule1985`, the 1985 rule the
  85 program breaks, and `ConstructRegistry.Check` cites it at 85 in place of the row's `citation` (unchanged from 2002 on).
  `ConstructRegistryDriftTests.EveryRelaxationRow_CitesIts1985RuleAt85` refuses a row whose `vcr` or `description` names a
  relaxation or a restriction and whose 85 message cites no §1985 rule, the case the net's edition-gate arm lets through.
- **The designation.** A message's citation takes its standard's name from ONE function, `EditionInfo.Designated(citation)`:
  `ISO ` before a rule of ISO/IEC 1989 (its 2002, 2014 and 2023 editions), nothing before a 1985 or 1989 rule in the edition form
  (`§1985:VII.2.7.3 SR1`), because the 1985 text this compiler reads is ANSI X3.23-1985 (kb/Work PB6013). `EditionInfo.CiteRule(y1985,
  later, ...)` is `Designated(Cite(...))`, the form a message uses for a rule chosen by edition. `StandardDesignationDriftTests`
  (RepoDrift) refuses any literal `ISO §1985` in `src/` and any `ISO {` or `ISO " +` before a computed citation outside
  `EditionInfo.cs` (the runtime, which has no edition, is outside the computed half); the 439 lines it counted on 2026-11-21 are
  all moved.
- **A construct COBOL-85 lacks.** A message about a construct COBOL-2002 introduced (a RAISING phrase, the >>TURN directive, the
  BASED clause) that also speaks at 85, beside the construct gate's refusal, cites the 2002 rule through
  `EditionInfo.CiteRuleFrom2002(y2002, later, y2014)` (`CiteFrom2002` for message text), never an empty `y1985` (kb/Work PB6175):
  an empty argument printed an empty citation, `()`, at `--std 85`. Where a stage's doctrine is that the construct gate alone speaks
  below 2002 (the >>TURN stage's repetition and name-window rules), the message is not reported there at all.
  A rule COBOL-2014 introduced (a repeated parameter-name in a USING clause, §2014:11.3.2 SR9) is cited through
  `EditionInfo.CiteRuleFrom2014(y2014, later)`; its dialect behavior decides whether the message is reported below 2014.
  A construct COBOL-2014 removed (the PADDING CHARACTER clause, the communication facility) cites its own rule at 85 and 2002 and, at
  2014 and 2023 whose texts no longer state it, the 2014 text that records the removal (`§2014:E.2 item 19`), through
  `EditionInfo.CiteRuleRemoved2014(y1985, y2002, removedIn2014)` (`CiteRemoved2014` for message text), never the 2002 rule as though it
  still governed (kb/Work PB6219). `CiteRuleArgumentDriftTests` (RepoDrift) refuses a `CiteRule` call with an empty edition text, and
  refuses any `Cite`, `CiteRule` or `CiteFrom*` / `CiteRule*` call whose constant citation for an edition begins with another edition's
  prefix (a `§2023:` rule in the COBOL-85 argument, a `§2002:` rule in the `later` argument; kb/Work PB6219); an edition that has no
  rule of its own passes the introducing edition's through `CiteRuleFrom2002` / `CiteRuleFrom2014`. A rule family whose clause moved
  between editions carries each edition's clause (`EcRaiseSite`: RAISE, GOBACK and EXIT, whose 2002 and 2014 clauses number the
  rules as 2023's does, re-derived by `EcRaiseSiteDriftTests` from those editions' texts; GOBACK at 2002 answers to EXIT PROGRAM's
  rules through §2002:14.8.17.3 GR1).
- **The edition value.** `EditionInfo` names a real edition or none (kb/Work PB6082): its one constructor is private behind
  `EditionInfo.Of`, which refuses a year outside `EditionInfo.All`; `Year` has no setter; a `default(EditionInfo)` is refused at
  the first read of `Year`, and `CompilerDriver.Options.Edition` refuses one where the options are made.
- **The catalog's 1985 half.** A diagnostic descriptor whose `IsoSection` cites only a later edition carries `Rule1985` (the 1985
  rule its site cites at 85, in the edition form) or `No1985Rule` (why the 1985 text has none), and
  `EditionCitationCatalogDriftTests` (Unit) asks it of the whole catalog, not only of the refusals the suite runs at 85; its
  `Unmoved` list of descriptor ids ratchets down only (kb/Work PB5993).
- **The net.** `EditionCitationNet` (Conformance) asks every diagnostic of every refusal the wiseowl manifest compiles at 85:
  one that cites a rule of 2002, 2014 or 2023 (in the edition form, or the prose "ISO/IEC 1989:2002") and no rule of the 1985
  standard or its 1989 amendment fails, unless it is
  an edition gate (its words include "(targeting COBOL-85)", which a rule of a construct COBOL-2002 introduced that still fires
  at 85 says too) or its code's descriptors record `No1985Rule`. It is a plain rule with no allowance list: it was laid as a
  ratchet of 301 codes (1656 lines of the 2459 refusals at 85), and the PB4950 sweep emptied it, so the ratchet file and its
  grow/shrink arithmetic do not exist. `EditionCitationNetDriftTests` plants an offending line and each of the three ways out.
- **The net at 2002 and 2014** (kb/Work PB5922, the same decision's other directions). The same net asks every refusal the manifest
  compiles at `--std 2002` and `--std 2014`: a diagnostic that cites a rule of a LATER edition (`§2014:` or `§2023:` at 2002,
  `§2023:` at 2014, or the prose form) and none of its own edition fails, unless it is an edition gate naming the edition it
  targets ("(targeting COBOL-2002)"). It is laid as a RATCHET: `tests/WiseOwl.Cobol.Tests.Conformance/edition-citation-sweep.json`
  holds, per edition, the codes whose message still cites only a later rule somewhere (525 codes and 3395 lines at 2002, 536 codes
  and 3146 lines at 2014, measured 2026-11-24), and the sweep of kb/Work PB6118 empties it a code at a time; no code joins. A run
  with `WISEOWL_COBOL_RECORD_CITATION_SWEEP=<directory>` writes every remaining offence to `<directory>/<edition>.txt` and asserts
  nothing: the sweep's measure. An intrinsic function's argument rules are the first family it emptied: `IntrinsicCitations.Clause`
  turns each §2023:15.n.3 rule into the function's own `15.m.2` clause of the edition (`IntrinsicCatalog.Paragraph` numbers m, the
  catalog's functions in ordinal name order from 15.6 at 2002 and 15.7 at 2014 and 2023; `IntrinsicCitations.Edition2002` and
  `Edition2014` name the rules an edition numbers differently or lacks), and `IntrinsicEditionClausesDriftTests` reads every number back
  from the three transcriptions (COBOL1627 and COBOL1645 left the ratchet: 508 codes at 2002, 517 at 2014).
- **Where a family of sites shares one rule, the 1985 arm lives with the rule, not at the sites** (kb/Work PB4950 slice 1):
  `UniqueReferenceRule` (Compiler/Binding) writes the §1985:IV.4.3.8 / §2023:8.4.2.1 "a reference identifies one resource"
  citation and quotation once, through `Cite`, for every undefined-name, wrong-kind-of-name and unidentified-procedure message;
  a table row carries its 1985 text as data (`ClausePlacementRule.Rule1985`/`Sentence1985`, `OperandPosition.Rule1985`,
  `PlacementRules.SequenceRule.Cite1985`/`Shall1985`, `LiteralPosition`'s `Cite1985`), so the next row of a table is cited by
  adding its 1985 fields. A refusal's `expect` in `conformance-suite/wiseowl/diagnostics` names a phrase every edition's
  message holds, never a citation of one edition.
- **A rule with no numbered 1985 counterpart is cited by the 1985 general format it is read from** (kb/Work PB4950 slice 2): the
  file control entry of each organization prints the clauses it takes, so `FileControlKeyRules.Rules1985` carries rows whose id is
  `1985-FMT-<clause>-<key>` (a clause WRITTEN where the 1985 format of its organization does not print it; an ACCESS RANDOM or
  DYNAMIC relative file without the RELATIVE KEY its format prints), re-derived by `FileControlKeyRuleDriftTests` from the clause's
  "General Format" subsection. A 1985 row (windowed below 2002 by its `FileControlKeyRule.Window`) REPLACES, where it is in force, the
  2023 rows of the id it names in `Supersedes` that report under the same diagnostic (`FileControlKeyRule.Replaces`): one 2023 id can hold two arms under two codes (SR11's sort-merge sentence, COBOL1900,
  and its organization sentence, COBOL2912, whose 1985 row is the sequential entry's format, §1985:VII.2.3.2). A clause COBOL-2002
  introduced, written under `--std 85` past its edition gate, says "requires COBOL-2002 (targeting COBOL-85)" (the net's own
  edition-gate phrase) beside the 2023 rule (the report writer's PRESENT WHEN and VARYING). `SortKeyAdmission` and
  `CorrespondingOperandRule` take the edition: the sort-merge key rule is `§1985:XI.4.4.3 SR4` / `§1985:XI.4.1.3 SR4` with its own
  letters (a, c, e, f), CORRESPONDING's group rule is `§1985:VI.6.19.3 SR3` (MOVE), `VI.6.6.3 SR1` (ADD), `VI.6.26.3 SR1` (SUBTRACT).
- **A run-time message cites its edition** (kb/Work PB6712, PB6760). `EditionCitationNet` reads the rendered compile-time diagnostics of
  the refusals the manifest runs at 85, so it never sees a message the run time builds. A run-time message takes its edition one of two
  ways. Where only COBOL-85 differs, it asks the executing element's edition through `ExceptionState.EditionRule` (an intrinsic
  argument breach, the uncovered fatal I-O status, which cites its module's I-O status paragraph, `§1985:VII.1.3.5 p3`). Where every
  edition's rule differs and the boundary that raises the message has no edition of its own, the call site hands it the citation: a CALL's
  failed activation (`ProgramTable.CallProgram`'s `notFoundRule`, `resourcesRule` and `recursiveCallRule`, read through `CallSiteRules`,
  which `CallEmitter.SiteRulesText` fills with `EditionInfo.CiteRule`: `§1985:X.5.2.4 GR3` / `GR15` at 85, and nothing where the run
  time's own COBOL-2023 text stands).
  The run unit's epilogue (the implicit CLOSE of every open file) runs after the main frame is popped, so the context outside every
  activation answers by the run unit's edition, its main program's (`ModuleStack.PushMain`); a sibling module's registration fault
  answers by the CALLing element's (`ProgramCatalog.NotLocatedRule`, `§1985:X.5.2.4 GR3` at 85).
  `RuntimeMessageEditionRatchetDriftTests` (RepoDrift) parses every runtime source file and finds each string literal naming a §2023
  clause. It proves four shapes from the syntax and counts no line of them: an `EditionRule` argument, or a literal beside an earlier
  edition's on its line or in the other arm of its conditional; an argument of a checking-gated raise (an `ExceptionEngine` or
  `ExceptionState` member whose body is one call of `FatalIfEnabled`, `NonfatalIfEnabled` or another such member; COBOL-85 enables no
  checking); the message of a `throw new` .NET invariant exception; an attribute argument. Every other line is an entry of the register
  `runtime-message-2023-ratchet.json`, keyed `path#Type.Member`, with its count and `at85`, the reading of why a COBOL-85 run never
  prints it (a construct COBOL-85 lacks, a checking gate the syntax cannot see, a size error the statement consumes). A member may
  neither gain a line nor keep a count it has fallen below, and an entry without a reading fails. A message that cites a 1985 rule beside a 2023 clause passes the net, so an arm
  of one that named only 2023 (COBOL2318's switch-mnemonic words, COBOL1639's unreserved-word words, COBOL0862's START NOT EQUAL, `UnreservedKeywordReference`,
  `OoBinder`) is pinned by its own refusal at 85 (`EditionCitationNetDriftTests.AnArmClosedByPb6712_CitesNoLaterEditionAt85`).
- **A rule whose words live in the runtime takes its citations as data** (kb/Work PB4950 slice 3): `MoveValidity` (Runtime, which has no
  edition) states Table 16's reasons once, and each of its checks (`Table16Refusal`, `BinaryWidthRefusal`, `FigurativeRefusal`) takes
  a `MoveCitations` and has no other form: the compiler passes `MoveTable16.CitationsOf(edition)` (the 2023 numbers, or §1985:VI.6.19.4
  GR3a/b/c at 85, and the edition gate's phrase for a cell COBOL-85 lacks), and the run time, which has no edition, passes
  `MoveCitations.Iso2023` explicitly (`ActivationClauses.MoveViolation`). The functions' argument rules have one place, `IntrinsicCitations.Clause`: at 85 the
  paragraph of the 1989 Intrinsic Function module (`IntrinsicCatalog.Paragraph1989`, derived from the catalog and pinned to the
  transcription's headings by `Intrinsic1989ModuleDriftTests`), and for a function a later edition introduced the 2023 clause with
  the gate's "(targeting COBOL-85)". A construct COBOL-2002 introduced whose rule still fires at 85 (a page width, a multiple COLUMN
  clause, the national category) says so the same way (`NotInCobol85`, `MoveCitations`).
- **A shared screen takes its rule as data with the 1985 arm beside it** (kb/Work PB4950 slice 4): `EditionRule(In1985, InLater)` for the
  receiver-category screen of the arithmetic statements, `IndexNameRule` for every index-name-is-no-identifier message,
  `OpenTapePhraseRule.OrganizationClause1985`, `LevelNumberRules.Arm.Citation1985`, `GeneralFormat.Clauses1985` (kb/Work PB6452: one record per closed format, which `ClauseList`, `ClosedFormat` and `ParagraphPeriod` reference)
  for the general-format tables. The next row of such a table is cited by writing its 1985 field.
- **The parser's error strategy reads the edition through ONE member**, `CobolParserCoreBase.EditionInForce` (a diagnosis-only read
  recorded in `EditionReadDriftTests`), asked by the strategy's one `EditionOf`, which refuses a recognizer that is no COBOL parser
  as an internal error rather than default to a later edition's text: the strategy's one `CiteAt`, `AdmittedKinds`, `GoToFormats`, the empty-block message, the
  extension-reserved-word sentence (§1985:I.1.5.2.5.2) and a closed format's `Refusal(word, owner, edition)` all take it. No other parser member answers an edition question for a message.
- **A rule that differs by I-O module is chosen by the file** (kb/Work PB4950 slice 6): COBOL-85 states a READ, REWRITE, DELETE,
  WRITE or SAME rule once per module (sequential VII, relative VIII, indexed IX, sort-merge XI), so `StatementValidation.IoRule`
  picks the module's text by the file's organization and every later edition's single text by `Cite`. The parse-stage messages
  (statement shape, phrase association, mnemonic-name suffix, SEARCH shape) and `MnemonicNameSlot.SuffixMessage` receive the
  strategy's `CiteAt` as a delegate.
- **Slice 7 seams** (kb/Work PB4950): `ArithmeticOperandRule` writes the arithmetic-operand rule once (§1985:VI.6.2.1 / §2023:8.8.1.1) for
  the expression and subscript binders; a closed general format's row carries its 1985 locator (`GeneralFormat.Clauses1985`, shared by every table that screens the format) and renders
  through `Refusal(word, owner, edition)`; `StartRule` and
  `OpenTapePhraseRule.OrganizationClause1985` pick the 1985 module by the file's organization; `MarginRCut.AccountAt`, `SeparatorRule.
  ArithmeticOperatorViolations` and `ReceivingOperandForms.Rule.Message` take the edition.
- **Later.** PB4950's rule lineage (kb/Work PB4991) is to generate the per-edition citations from the change records once the
  1985 chains are adjudicated (kb/Work PB4995); until then each site writes its map by hand, each locator through
  `cite.py --check`. The 2002 and 2014 directions are the same mechanism; their net waits for those editions' work.

### P2.4 Per-edition reserved words (ISO §2023:8.9; the INV-2-inverted obligation)

- **The funnel:** every user-defined word reaches the tree through the `cobolWord` rule (Core/CobolWords.g4#cobolWord —
  `IDENTIFIER` + an allowlist of context keywords). 2023-new words (COMMIT, ROLLBACK, FINALLY, RECEIVE, SEND,
  EDITING, LOCATION, MESSAGE-TAG, END-RECEIVE, END-SEND, B-SHIFT-\*) are NOT lexer tokens — they lex as
  IDENTIFIER, so the check is TEXT-based: `VisitCobolWord` tests `ctx.Start.Text` (upper) against
  `ReservedWords.IsReservedAt(word, edition)`, deduped to ONE diagnostic per distinct word per compilation.
  This also correctly rejects the allowlisted context keywords (RAISE/RAISING/RESUME/CONDITION/LENGTH/SUM…) at
  editions where §2023:8.9 reserves them — the grammar's "legal user word at every edition" posture stays (permissive
  superset), the validator enforces per edition.
- **Tables:** per-word 4-edition flags `(r85, r2002, r2014, r2023)` + confidence + provenance. Generation is
  scripted (`scripts/gen-reserved-words.ps1`): parse the in-repo spec §2023:8.9 (`specs/ISO_COBOL_2023.md`, the
  section from its `8.9 Reserved words` heading to 8.10; strip the 15 symbol entries; the printed list's misprints EMD-START, `i-O` and I-OICONTROL are corrected in the
  transcription itself (its Addendum C1 and C15), so the generator reads the words as they stand; en-dash minus; METHOD is NOT added: the printed 2023 list does not contain it, kb/Work PB2623) ⊕ a small authored delta file
  (`tests/version-matrix/reserved-word-deltas.json`: the authoritative 16-word 2023 additions = VCR row 32; the
  hand-authored X3.23-1985 list; a medium-confidence 2014 IEEE-754 family). Derivation: ∈2023 ∧ ∈85 ∧ ∉added2023
  ⇒ continuous; ∈added2023 ⇒ 2023-only EXCEPT RECEIVE/SEND/END-RECEIVE (85/2002-reserved → unreserved 2014 →
  re-reserved 2023; kb/Work PB656); ∈85 ∧ ∉2023 ⇒ 85-only (removed 2002, flagged); remainder ⇒ added 2002. ROUNDED-mode words etc. are
  §2023:8.10 CONTEXT-SENSITIVE in 2023 — not reserved, not in the table. Script emits BOTH the C# table
  (`src/WiseOwl.Cobol.Editions/ReservedWords.Table.cs`) AND the canonical `tests/version-matrix/reserved-words.json`; a
  drift test compares them.
- **Conservative policy:** only `confidence: high` rows REJECT; lower-confidence rows are present but inert
  (documented), per the VCR scope-limit rule ("confirm against the older standard before gating") — a wrong
  entry must never reject a valid program.
- **⚠ Operational:** build the word tables by script — never have a subagent emit the big lists as
  output (the API content filter blocks dense recalled word dumps).

### P2.5 `ConstructDialectStatus` registry + drift checks

`src/WiseOwl.Cobol.Editions/ConstructDialectStatus.cs` (record: Id, Display, IntroducedIn, RemovedIn, ObsoleteIn?,
DiagnosticCode, Citation) + `ConstructRegistry` with `StatusAt(edition, permissive)` and the one `Check(...)`
entry. `tests/version-matrix/constructs/` stays THE canonical catalogue (§10 #5; gains an optional
`expectDiagnostic` field); a unit drift test asserts registry↔json metadata equality both directions, and the
ReservedWords drift test does the same one level up.

**The 1985 obsolete elements (kb/Work PB5986).** `ObsoleteIn` is the first edition that flags the construct, and for the 18 items of
§1985:C.1 that edition is 85: §1985:I.1.5.2.3 requires an implementation to support them (so an obsolete construct is IN FORCE,
`ConstructDialectStatus.IsInForceAt`, which every site that branches on the edition fact asks, never `StatusAt == Available`),
to document them (the table of `docs/manual/user-guide/editions.md`) and to provide a warning for their use (COBOL0903, the one
obsolete verdict). The doc audit `scripts/docchecks/manual.py` holds the document and the registry to each other, so a row marked obsolete
at 85 without a line in the document fails the gate. ENTER is the one item with no row: the implementor-defined statement is
refused at every edition (COBOL7240).

### P2.6 Wave-1 construct checklist (validator overrides + binder migrations)

85→2002 removals — `Removed` ≥2002 (VCR Table 7 grows a row per item): LABEL RECORDS (FD,
Core/CobolData.g4:106; 0902) · VALUE OF (:118; 0902) · DATA RECORDS FD+SD (:111; **0873** — the DataBinder.cs:322
SD gate MIGRATES into the validator, one enforcement site; Table 7 row 7.1's recorded follow-up) · MEMORY SIZE,
SEGMENT-LIMIT (the modelled `memorySizeClause` / `segmentLimitClause`, CobolParserCore.g4 — kb/Work PB830; 0902) ·
WITH DEBUGGING MODE (the modelled `debuggingModeClause`; NOT a 2002 removal — obsolete from 85 with 0903 (§1985:p.XVII-86 (obsolete list item 18) names the Debug module an obsolete element; kb/Work PB5986), removed 2014,
owner decision kb/Work R61, row `debugging-mode-removed-2014`) · MULTIPLE FILE [TAPE] (CobolIO.g4:170; 0902) · the five identification comment
paragraphs AUTHOR/INSTALLATION/DATE-WRITTEN/DATE-COMPILED/SECURITY (0902) · REMARKS (0902 at EVERY
edition, row `remarks-removed-85`: §1985:VI.3.2.1.1 prints no REMARKS paragraph; kb/Work PB5026) · STOP literal (CobolControlFlow.g4:222;
0902) · OPEN REVERSED (CobolIO.g4:193; 0902).
2014→2023 removals — `Removed` ≥2023: CLOSE WITH LOCK (CobolIO.g4:214; 0902; VCR row 7) · EXIT METHOD / EXIT
FUNCTION (CobolControlFlow.g4:213; ALSO introduction-gated 0900 <2002; VCR rows 5/6).
2023 archaic flags — 0903 warnings @≥2023: EXIT PROGRAM (VCR 89) · NEXT SENTENCE (VCR 90). No 85-obsolete
warnings this wave (NIST noise; the 85 FIPS flagger is future strictness work).
Binder migrations — `Error`→`Removed` at: AlterSwitches 0810/0811, Call 0882; VERIFY each site still BINDS the
construct after a permissive warn (permissive @2002 must run ALTER with 85 semantics).

### P2.7 Harness/test changes (and the continuity consequence)

`EditionHarness` gains `permissive` params + a `CompileFull` returning (Ok, Errors, Warnings) (old tuple methods
delegate); `AssertNoDiagnostic`. `VersionMatrixTests` asserts `expectDiagnostic` on reject cells and gains the
permissive theory: rows with `removedIn`, compiled at ≥removedIn with permissive:true, MUST compile and carry
the diagnostic as a warning (the §10 #1 contract). **⚠ Consequence:** every NIST FD writes LABEL RECORDS, so
once gating lands the INV-1 continuity legs at ≥2002 (the file-suite `[InlineData]` rows AND
`scripts/version-continuity-sweep.sh`) legitimately break under strict — they FLIP TO PERMISSIVE mode (the
migration posture; INV-1's formal statement becomes "compiles permissive at later editions; strict failures
must trace to removal/reserved rows"). New matrix rows: one per P2.6 gate, plus reserved-word rows via the
interval encoding — `user-word-commit-2023` (intro 85 / removedIn 2023 / 0901), `user-word-raising-2002`
(intro 85 / removedIn 2002 / 0901), and `receive-as-user-word` (intro **2014** / removedIn 2023 / 0901 — encodes
85/2002-reserved → 2014-free → 2023-re-reserved in one f(case,V) row; kb/Work PB656).

> **As built (deltas from the plan above).** The reserved-word 85/2014 lists come from GnuCOBOL's per-standard
> `config/*.words` (curl disk-to-disk, gitignored `.cache/`, facts-only into the repo), the 2002 list from the 2002
> standard's own §2023:8.9 (`reserved-words-2002.json`), and the 2014 list loses the 1985 and draft words neither the 2009
> draft's 8.9 nor 2023's reserves (`words-2009-cd.json`; kb/Work PB4297) ⊕ the in-repo spec §2023:8.9 ⊕ VCR row 32: the re-reservation set is THREE words incl. the END- scope terminator; the EC words are reserved since 2002
> (not 2023-only); Annex E.2 item 25 decides only the 2014 edge (E.1 compares with the previous standard), where the GnuCOBOL 2014
> list already agrees; at 2002 the trio stays reserved like the rest of the communication vocabulary (kb/Work PB656). ORDER is
> reserved at 85 (kb/Work PB3957: the 2002 Annex F.1 item 6 does not name it among the words 2002 added; the earlier CCVS-proof
> override misread ST127A's WITH DUPLICATES IN ORDER keyword). The interval rows include
> `end-receive-as-user-word`. The INV-1-strong behavioral leg is `WISEOWL_COBOL_NIST_STD=2023 WISEOWL_COBOL_NIST_PERMISSIVE=1`
> over the golden run — byte-exact at the default edition (the roadmap's fatal-challenge criterion). The four binder
> Error→`Removed()` migrations (0810/0811/0882/0873-SD) run the construct after a permissive warn (zero behavioral
> diffs).

### P2.8 Waves 2–3 (follow-on, same Phase)

W2 (parallel agents, disjoint files): the MOVE rows (VCR 1 — alphanumeric-figurative→numeric `Removed` ≥2023
with the digit-only-ALL exception; VCR 92/128 — ALL-digit→integer obsolete 0903 @2023) + fix the two latent
bugs found by the inventory (STOP literal silently binds as STOP RUN, in `ControlFlowBinder` (the STOP verb) → runtime-loud or
implement; MOVE ALL "5" TO integer fails loud though valid at EVERY edition, §2023:14.9.25.4 GR5); the `_negative/`
corpus discovery (→ Phase 3); VCR Status flips; adversarial review.
W3 (frontend/grammar — FULL legacy guard + committed regen): the XOR/EXCLUSIVE-OR
hole (unconditional lexer tokens wrongly commented "COBOL-2002" — they are 2023, VCR rows 41/32; not in
`cobolWord` ⇒ unusable as user words at EVERY edition and the operator un-gated below 2023); the notInGrammar
85-acceptance set (RERUN, ENTER, USE FOR DEBUGGING, section segment-numbers — generic parse errors today, a G1
co-equal-diagnostic violation at 85); the preprocessor rows (COPY REPLACING non-pseudo-text ≥2023 = VCR 4,
fixed-form word continuation ≥2023 = VCR 2, col-7 hyphen obsolete flag = VCR 94 — `DialectLevel` is not
threaded into `CopyProcessor`/`LogicalLineConverter` today). The COMMUNICATION module is implemented at 85 and 2002
(`docs/rearchitecture/DESIGN-communication-facility.md`, kb/Work PB4677).

> **W2 — as built.**
> **(a) MOVE rows** — the binder-side gate is `MoveBinder.cs` (`Binding/Procedure/Verbs/`): a digit-only
> single-character ALL → integer numeric elementary receiver rides `move-all-digit-integer-obsolete-2023`
> (0903 ≥2023, VCR 92/128); every other alphanumeric-figurative/ALL → numeric/numeric-edited elementary move
> rides `move-alphanumeric-figurative-removed-2023` (0902 @2023, VCR 1) with the §-mandated exemptions (ZERO
> §2023:8.3.3.6.4 GR4; group receivers §2023:14.9.25.4 GR4; ref-mod receivers §2023:8.4.3.3.4).
> ALL-digit folds to its GR6d3b/GR2 value compile-time (`AllDigitFill` in `MoveEmitter`, `Backend.CSharp/Verbs/MoveEmitter.cs`;
> ALL "5"→9(3)=555, →9V9=5.5); non-digit fills deposit the character image via the `StoreAsImage` character-image
> storage form (legacy-oracle-adjudicated, provisional per ratified decision 1). Two legacy NON-conformances
> documented and not mirrored (legacy CBL0906 compile-rejects QUOTE/HIGH/LOW→numeric at every standard;
> legacy DISPLAYs a space-filled numeric as empty). A multi-character ALL literal
> is NOT on these rows: §2023:8.3.3.6.3 SR3 bars its association with a numeric/numeric-edited item, removed 2002
> (`all-literal-multichar-numeric-removed-2002`, VCR Table 7 row 7.13 — an edge quoted from §1985:IV.4.2.2.2.3 SRL3.2 and §2002:F.1 item 1; kb/Work PB422, PB3965).
> **(b) The loud-guard sweep** — `PictureAnalyzer.ParseUsage`/`Analyze` take `(EditionContext, where)`: the silent
> Display catch-all is dead; the 2002+ recognized-but-unimplemented inventory (NATIONAL, BIT, POINTER, OBJECT
> REFERENCE, BINARY-CHAR family, FLOAT-SHORT/LONG/EXTENDED, PIC N/1/E) routes its registry row (0900 below
> 2002) + a COBOL0899 not-implemented error at ≥2002 naming the owning phase; an unknown usage keyword or
> PICTURE symbol is loud (new COBOL0808 invalid-PICTURE-symbol; §2023:13.18.40.3 SR2 whitelist honoring the
> program currency symbol). `UsageKeyword` reads tokens, not stripped text (bare `BINARY-CHAR SIGNED` gates
> identically to the full form). Skeleton enum members (PicCategory.National/.Boolean + 11 Usage members) throw
> loud from every storage-mapping member if reached. `CallCollectUnits` no longer silently drops a
> `classDefinition` (0899, Phase 3). ⚠ This exposed the allocate/free/invoke matrix rows as DOUBLE-silent-hole
> false-greens (pointer usage misbound to Display + statements bind BoundUnsupported) — flipped to pending
> until Phase 4b/3.
> **(c) The negative corpus** — 18 cases enabled (11 2002-removal gates, 3 2023 removals, 4 reserved-word
> interval witnesses), every (case × edition) rejection AND every pre-removal-edition clean compile verified
> against the CLI before enablement.
> **(d) Position-aware reserved words** — reserved-word checking is position-aware:
> non-IDENTIFIER/non-EC-band `cobolWord` occurrences reject 0901 when (and only when) they occupy a slot no
> cobolWord-admitted keyword can legally occupy — the data entry-name (`dataName` under
> `dataDescriptionEntry`/`constantEntry`), paragraph/section DEFINITIONS, the SELECT file-name, and
> the three `programName` sites (`VersionConformancePass.IsProvableUserWordPosition`, grammar-proved per slot). The
> mis-parse-prone optional entry-name slots (`dataName` under `reportGroupEntry` — the RW104A COLUMN hazard — and `screenName`)
> and all reference positions stay unchecked (conservative false-negative, never false-positive). Of the 34
> excluded band tokens only 7 have §2023:8.9 table rows (2 continuous-since-85
> incl. COLUMN, 5 added-2002); the other 27 are §2023:8.10 context-sensitive words with no reservation to enforce —
> the position machinery closes the ENTIRE real gap. New correct strictness: a data item/paragraph/SELECT
> file/program named with a continuously-reserved band word now rejects 0901 even at 85 strict (§2023:8.3.2.1 rule
> 1); corpus-swept clean (the only corpus band-word hits are RW102A/103A/104A report-group COLUMN clause
> keywords — excluded positions by construction). ⚠ Standing hazard, flagged in the slot comments: a future
> grammar change adding a data-description clause that BEGINS with a cobolWord-admitted token would silently
> re-open the RW104A-style hazard for the entry-name slot.

> **W1.5 — as built (with the W2 adversarial-review fixes).** The ~24
> intro-gate upgrade is a PARSE-LAYER mapping (no grammar change): every gated site surfaces below its
> edition as a generic NoViableAlternative, so `EditionGateHints` (frontend) recognizes the per-site
> (token, rule-stack, adjacency) signature and — only when the targeted edition is below the construct's
> introduction — emits the `ConstructRegistry.Check` wording on COBOL0900 through `CobolErrorStrategy`
> (priority-0 hint; the code rides the `[code]`-prefix extraction). All 17 reachable sites verified; JSON/XML
> map to the vendor hint COBOL0313 (not ISO — the 0900 band would be a lie); unmapped residue documented
> in-code (inline method invocation / UDF parameterDescription / SET-TO-objectReference). The 0860/0861
> double allocation (READ PREVIOUS / START FIRST-LAST vs the WRITE END-OF-PAGE diagnostics) resolved by
> registry migration; currency-picture-symbol re-pinned 0893; 5 new rows (repository-class, start-with-length,
> special-names-for-national, call-by-value active; class-definition pending) and `expectDiagnostic:
> COBOL0900` on 21 rows — the matrix reject cells assert the CODE.
> QUOTE→numeric rides its own dual row `move-quote-numeric-obsolete-2014` (Annex E.2 item 21: 0903@2014,
> 0902@2023 — the ObsoleteMatrix theory is bounded below `removedIn` and asserts the FIXED 0903 band code);
> the version-invariant §2023:14.9.25.3 SR1 class-index MOVE check is COBOL0809 (every edition, both operands);
> ref-mod slice stores on numeric-DISPLAY items image-back the item at bind time for EVERY sender
> (`MarkRefModStoreImage` — the round-trip-loss fix). ⚠ KNOWN MISBIND queued to W3: the trailing `,`
> clause-separator twin of the fixed `;` over-capture (VCR Table 7 row 7.14 — needs the lexer-mode cure).

> **W3 ④ — as built: the notInGrammar 85-acceptance set (VCR Table 7 rows 7.15–7.18).** All four constructs
> parse UNGATED at every edition (the STOP-literal house style — a
> `{is85()}?` predicate would be wrong: at ≥2002 they must produce 0902 with edition naming, not a parse
> error) and gate via `VersionConformancePass` → `ConstructRegistry`. Grammar: 7 new lexer tokens (RERUN, ENTER,
> EVERY, CLOCK-UNITS, DEBUGGING, REFERENCES, PROCEDURES), each admitted to cobolWord + `_dataNameTokens` +
> `CheckedTokenTypes` (position-safe: their keyword occurrences parse through dedicated rules, never a name
> slot); `rerunClause` (CobolIO.g4, all four EVERY forms), `enterStatement` (operands are SYSTEM-names via
> `enterOperand : IDENTIFIER | LINKAGE` — NOT cobolWord, else the funnel false-0901s the conforming
> `ENTER COBOL.`), the `USE FOR DEBUGGING ON? useDebugTarget+` format, and `SECTION integerLiteral?` on both
> section-header rules. Inert-at-85 bindings: RERUN rides `BindIoControl`'s non-SAME skip; ENTER →
> `BoundNop`; segment-numbers ignored by the collectors; USE FOR DEBUGGING implements the '85 dual rule —
> switch-absent ⇒ the section is compiled AS IF COMMENT LINES (binder skips it in `DeclCollectSection` AND
> the validator skips the body in `VisitDeclarativeSection`, still visiting the USE so its ≥2002 gate fires;
> DB103M = the corpus witness), switch-present ⇒ compiled-but-never-triggered (`_debuggingModeDeclared`,
> reset per top-level unit so nested programs inherit), and a DEBUG-* register reference under the switch
> diagnoses 0899 not-implemented instead of the false 0901 (DB101A). New coverage: 4 registry+json rows,
> 4 negative-corpus cases, `Ansi85AcceptanceTests` (23 facts: inert runs, operand forms, the SAME+RERUN
> one-period adjacency, DB residue compiles, per-word §2023:8.9 freeing editions per ReservedWords.Table —
> RERUN/ENTER 2002, DEBUGGING 2014, EVERY/CLOCK-UNITS/REFERENCES/PROCEDURES 2023).

### P2.9 The edition band of a clause 15 function rule (kb/Work PB3321)

An inventory row's `editions` band starts at the first edition whose OWN text states the rule's obligation. It is neither the
facility's introduction ("core obligation") nor the first edition whose WORDING matches the 2023 sentence ("as worded"):

- **The same obligation in other words starts the band at the earlier edition.** `LOWER-CASE`'s argument rule (§2023:15.57.3 AR1) is
  §1989:A.2.22.3 at 85 ("class alphabetic or alphanumeric ... at least one character in length"), so its band is `85,2002,2014,2023`;
  2002 adds class national and 2014 the LOCALE phrase, facilities and phrases that do not move the rule's start, the reading
  `FMT-15.57.2` (the format, with its 2014 phrase) already had. The same holds for `DATE-OF-INTEGER`, `DAY-OF-INTEGER`,
  `INTEGER-OF-DATE`, `INTEGER-OF-DAY`, `UPPER-CASE`, `ORD`, `REVERSE`, `NUMVAL` and `NUMVAL-C` argument rules, and `NUMVAL-C`'s format.
- **A rule whose obligation first appears later starts there.** `MAX`'s strong-group bar is 2002 text (§2002:15.47.2 AR1) and its
  zero-length-literal bar 2014 text; `NUMVAL`'s 31-digit limit (a different figure from 85's 18) is 2002's, its 35/34-digit limits are 2014's
  (standard-binary and standard-decimal arithmetic are 2014 modes); `LOWER-CASE`'s locale returned-value rules are 2002 and 2014 text;
  `EXCEPTION-FILE`'s argument-1 is 2023. A rule that names a facility an edition lacks is not in force at that edition, and one that
  states a figure or an arm the earlier text does not is a new rule.
- **A band never starts before its function** (`IntrinsicCatalog`'s window; `SpecTraceabilityInventoryDriftTests
  .EveryFunctionRule_StartsNoEarlierThanItsFunction`) **and never after an edition at or after the window whose text states the
  rule word for word** (`.EveryFunctionRule_StartsNoLaterThanItsFirstVerbatimStatement`: it reads the rule's sentence from
  `specs/ISO_COBOL_2023.md` and looks for it in the 2002 and 2014 text of the same function). The test is the mechanical half of the
  reading; a rule an earlier edition states in other words (the 1989 module's, above) is the adjudicator's half, decided from the
  edition's text with `cite.py --check` and a probe of the compiler at that edition.

### P2.10 The edition band of an Annex A.1 item (kb/Work PB3320)

A DOC-A.1 row documents a determination the standard leaves to the implementor, and its text ends in the rules that leave it
(`(14.9.27, OPEN statement, General rule 23)`). Its band is the editions at which the rule it documents is in force with that
latitude, read from each edition's own text (P2.9):

- **A band never starts before the earliest rule row its text names.** The obligation to document a determination cannot predate
  the rule that leaves it to the implementor. `DocItemBandDriftTests.EveryDocItem_StartsNoEarlierThanTheRulesItNames` reads each
  item whose every reference is a clause with rule numbers and refuses an earlier start. An item that names a whole clause, or chains
  two clauses in one reference, names no one rule and is the adjudicator's. A determination of the behaviour at an edition (an
  owner's or the implementor's choice) creates no latitude that edition's text lacks, so it never widens a band (kb/Work PB6130).
  Two items start earlier than the rule row they name, each because the 2023 cross-reference carries the rule where 2014 and 2023
  moved or renumbered 2002 text, and the test lists each with its reason and fails when an exemption stops being needed:
  `DOC-A.1-64` (2002's ENTRY-CONVENTION clause states both halves, the default in §2002:11.8.5.3 GR2's second paragraph, which
  2023 carries in the GR2 row the item names, banded 2014 for its COBOL keyword) and `DOC-A.1-65` ("EXIT and GOBACK statements":
  its reference to GR3 of 14.9.18 is 2002 numbering; the latitude is §2023:14.9.18.4 GR1a, which EXIT PROGRAM reaches through
  §2023:14.9.14.4 GR3, and §1985:II.6.1 leaves the EXIT PROGRAM arm to the implementor at 85).
- **A band may start later than the earliest rule it names.** The item then documents an arm or a facility the earlier text does not
  state (national characters, the exception conditions, hexadecimal literals, line sequential files); each such row carries its
  facility in its notes (kb/Work PB3173), and no test can read it.
- **An 85 start means the 1985 text leaves the same latitude, not that 1985 has an A.1 item.** The 1985 standard has no Annex A, so no
  item can be found in it; the rule the item documents is in force at 85 (its own row starts there) and 1985's module text leaves the
  matter to the implementor. The item is the later catalogue's name for that latitude. The 85 check is 1985's own Implementor-Defined
  Language Element List (items 1-87, in its section XVII), which names what 1985 leaves to the implementor: an 85 start
  needs the latitude there or in the module text it points to (kb/Work PB6130).

## 9. Reuse / do-not-duplicate map

| Need | Existing (reuse / port) |
|---|---|
| Edition config object | legacy `DialectConfig` (two-axis) |
| Accept/warn/reject-by-edition validator | legacy `DialectStrictnessChecks` (validator pattern) + `ControlFlowBinder` gating |
| Per-edition positive suite discovery | the suite generator's manifests (`conformance-suite/harness/generate.py`) |
| Obsolete-element flagging conformance | legacy `FlaggingConformanceTests` + `CompileNistDiagnostics(name, dialect)` |
| Diagnostic-assertion harness | legacy `DiagnosticTestBase.GetDiagnostics/AssertHasDiagnostic` |
| 85 positive + differential | `NistDifferentialTests` + the `ICompilerUnderTest` differential harness (add a dialect param) |

## 10. Decisions (owner-resolved 2026-06-09 + remaining defaults)

1. **Removed-construct outcome — RESOLVED:** **ERROR under a strict `--std NNNN`; WARNING under the permissive
   `Default`/`--nist` mode** (mirrors legacy `FlagsFeaturesRemovedAfter85`). The matrix's reject cells for removed
   constructs assert an error at strict editions ≥ `removedIn`, a warning under permissive.
2. **Default `--std` — RESOLVED:** **COBOL-2023** (the latest) when no `--std` is given. ⚠ This DIFFERS from
   the legacy default (`StrictCobol85`): the greenfield default edition is 2023 (`EditionInfo.Latest`, which the command line reads).
   Consequence: an unflagged compile of legacy source may hit new-2023 reserved words / removed
   constructs by default (that is intended — newest-standard-by-default). The test harnesses that target a specific
   edition (NIST at 85, the differential harness, per-edition conformance) **pass the edition explicitly**, so the
   default flip does not affect them. CLI `--std` defaults to 2023; `--nist` without an
   explicit `--std` targets 85 (the CCVS corpus's edition). The permissive/strict axis (the legacy `Default` mode)
   is implemented: `EditionContext.Permissive` (set by the CLI `--permissive` flag) drives the `Removed()` severity
   seam — error under a strict `--std`, warning under permissive.
3. **Next step — RESOLVED:** build **Phase 0** now (this session).
4. **INV-1 strong vs weak form:** "still compiles" (weak) vs "re-matches the 85 golden" (strong) at later editions.
   *Default:* weak first (compiles), strengthen to golden-match where behavior is edition-invariant.
5. **Catalogue ↔ registry source of truth:** make ONE **structured data file** canonical — e.g.
   `tests/version-matrix/constructs/` (or `.yaml`) holding every catalogue entry (§4) with its edition metadata.
   BOTH the human-readable `VERSION_CHANGE_REFERENCE.md` table AND the in-code `ConstructDialectStatus` registry are
   derived/diffed from that file (a CI drift check). The "cannot drift" guarantee must **not** parse markdown — the doc
   is a rendering of the data, not the source.
