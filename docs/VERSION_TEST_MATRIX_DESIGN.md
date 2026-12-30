# Version Test Matrix — Design (testing Wise Owl COBOL as N per-edition compilers)

> **What it describes.** The compiler is tested as four compilers: the (construct × edition) matrix
> (`tests/WiseOwl.Cobol.Tests.Conformance/VersionMatrixTests.cs`) over the construct catalogue, the continuity of the COBOL-85 corpus
> (INV-1), and the behaviour variants (INV-3). Edition gating is the two-arm `VersionConformancePass`, over the one funnel
> `ConstructRegistry.Check`.
>
> **Premise (owner decision):** *"Conceptually we have a different COBOL compiler for each ISO edition (1985 /
> 2002 / 2014 / 2023). We should test it as such."* A single corpus run at one dialect cannot validate that. This
> document designs the **(construct × target-edition) test matrix** and the harness that drives it,
> sourced from [`VERSION_CHANGE_REFERENCE.md`](VERSION_CHANGE_REFERENCE.md).
>
> **Scope honesty (don't over-read this):** this matrix validates the edition **deltas / boundaries** — where gating
> bugs live (the right ~80%): "feature introduced in E is rejected below E", "feature removed by E is rejected at E",
> "85 program still compiles later unless removed or word-collided", per-edition behavior where it differs. It is NOT
> comprehensive per-edition *construct* coverage: that is the conformance suite's (`conformance-suite/`, §5), which holds each edition's
> rules.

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
- `removedIn` / `obsoleteIn` / `archaicIn` — the edition that removed / obsoleted / called it archaic (if any).
- `variant` — for constructs whose *behavior* changed across editions, the expected result per edition.

**Expected-outcome function** `f(case, V)` — *computed*, never hand-maintained per cell:

| Condition | Expected outcome at edition V |
|---|---|
| `V < introducedIn` | **REJECT** — diagnostic "feature requires COBOL-`introducedIn`" (introduction-gating) |
| `removedIn ≤ V` | **REJECT / removed** — diagnostic per the reference-doc row (error in strict V; or warn under `--permissive`, §10 #1) |
| `introducedIn ≤ V < removedIn` | **COMPILE** — and, if the construct has a confirmed `variant`, print `variant.outputs[V]` |

A cell is *green* when the actual outcome equals `f(case, V)`.

## 3. The three correctness invariants (as property tests)

- **INV-1 — Continuity.** ∀ COBOL-85 program P (the NIST CCVS85 corpus) and ∀ V ≥ 85: P **compiles** at V, *unless* P
  hits one of **three** legitimate-breakage classes: **(a)** P uses a construct with
  `removedIn ≤ V` (a removed/obsoleted feature); **(b)** P uses, as a user-defined word, a word that became a
  **reserved word** at some edition ≤ V (Annex E.3.2 — "changes possibly affecting because of the addition of new
  words/names"); or **(c)** V's own general format prints elements P writes in another order, and V's sequence rule
  binds it (§2014:5.2, §2023:5.2.1). A compile failure at a later edition is conformant **only if it traces to a
  reference-doc removal row (a), a new-reserved-word row (b) or a row of `tests/version-matrix/continuity-refusals.json`
  (c)**; any other failure is a **regression**, not conformance. A class (c) row names the program, the editions that
  refuse it, the one code of the refusal and both editions' formats; at those editions the continuity theory
  asserts that the permissive compile draws that code and no other error, and that every strict error is that code or
  an edition-band code (a strict removal error can end the compile before the sequence check runs), and the INV-1-strong golden run asserts it when its edition is one of them.
  The rows today are NC108M, NC174A, NC254A and NC401M at 2014 and 2023 (COBOL2987): they write the switch entry first,
  as §1985:VI.4.5.2 and §2002:12.2.6.1 print it, where §2014:12.3.6.1 and §2023:12.3.7.2 print it after CLASS,
  ALPHABET and CURRENCY SIGN. (Owner's rule: "the ones
  that do not [work later] must have been deprecated by that later version for the failure to be correct.")
  > **Why class (b) matters:** a program using a word newly reserved in 2023 (Row 32 —
  > B-SHIFT-*, COMMIT, RECEIVE, SEND, XOR, …) as a user-defined name must compile pre-2023 and be **rejected at 2023**;
  > the naive "unless `removedIn ≤ V`" form would wrongly flag it as a regression. In the NC corpus `RECEIVE` occurs
  > only as `SPACING-RECEIVE` (hyphenated — a word-boundary occurrence, not a bare user-word collision), and the
  > continuity sweep finds no NC break of that class at 2023, so class (b) has no live NC witness. It is instead exercised by
  > the catalogue's `user-word-*` rows: the `VersionConformancePass` reserves words per edition (§2023:8.9) via `ReservedWords`,
  > so a bare 2023-reserved word used as a user-defined name is rejected at 2023 and accepted below.
- **INV-2 — Introduction-gating.** ∀ construct C introduced in edition E and ∀ V < E: C is **rejected** at V with the
  edition diagnostic. (A word newly reserved in 2023 is still usable as a user-defined name at 85/2002/2014.)
- **INV-3 — Behavior-correctness.** ∀ behavior-variant construct and ∀ valid V: the output equals `variant.outputs[V]`
  (the catalogue's one confirmed variant is `arithmetic-intermediate-precision-2023`: standard arithmetic at 2002 and 2014, the documented
  native mode at 2023; the de-sign and DISPLAY differences are version-INVARIANT).

## 4. Construct catalogue — sourced from the reference doc

The edges come from each edition's own text: the 2023 reference doc's Annex E holds the 2014→2023 delta only, so the 85↔2002 and 2002↔2014
edges are read from the four transcriptions (`specs/`) and recorded, with how each edge was derived, in Table 7 of
[`VERSION_CHANGE_REFERENCE.md`](VERSION_CHANGE_REFERENCE.md).

A single **construct catalogue** (data, not code: `tests/version-matrix/constructs/`, one JSON file per construct) is the source of truth for
the matrix. Each entry:

```
{ id, description, display, vcr,                 // vcr: the row of VERSION_CHANGE_REFERENCE.md
  introducedIn, removedIn, obsoleteIn?, archaicIn?,   // edition metadata
  citation, citation2002?, citation2014?, rule1985?,  // the rule each edition's message cites
  source,                                         // a minimal COBOL program exercising the construct
  variant?: { confirmed, confirm, outputs },      // the output at each edition, where the behaviour differs
  diagnosticCode, expectDiagnostic?, expectDiagnosticBelow?,   // the code expected on rejection
  declined?,                                      // a DECLINED optional element: the code that refuses it
                                                  // at and after introducedIn
  status? }                                       // "pending": the metadata is frozen, its cells do not run
```

A **declined** row (`declined`) is a construct of an optional element Wise Owl COBOL does not claim
(Annex A.4.1, `docs/CONFORMANCE.md` §4): it compiles at NO edition. Below `introducedIn` its introduction gate refuses
it (`expectDiagnostic`, COBOL0900), and from `introducedIn` the decline does (the `declined` code). The grammar spells
it at every edition (the union grammar), so the edition below its introduction is named rather than answered with a
generic parse error. `VersionMatrixCatalogue.ExpectedRejection` is the one statement of which code a reject cell
expects. `enter-removed-2002` (the ENTER statement, COBOL7240) is one.

**Mapping reference-doc `gatingImplication` → matrix obligation:**

| `gatingImplication` | `introducedIn` / `removedIn` | Matrix obligation |
|---|---|---|
| `new-feature-gate` | `introducedIn = <delta-to edition>` | positive at ≥ intro; **negative (reject) at intro−1** |
| `new-reserved-word` | `introducedIn = <edition>` | user-name OK at < intro; **reject as reserved at ≥ intro** (INV-2 inverted: words are *additive* — collision only at ≥ intro) |
| `flag-obsolete` | `removedIn` / `obsoleteIn` / `archaicIn` | accepted+warn while archaic; **reject (or warn) once removed**, per policy |
| `gate-behavior-by-dialect` | behavior change | `variant.outputs` per edition; same source, different expected output |
| `none` | — | informational; no matrix row |

## 5. Corpora

- **Positive — COBOL-85 baseline:** the NIST CCVS85 corpus (`tests/nist/programs` + `tests/nist/valid`, 374 programs with a golden)
  is the authoritative 85 positive set. `NistDifferentialTests` compiles at **85 explicitly** (`CorpusManifest.GoldenRunEdition`) (intentional —
  the corpus is COBOL-85 and edition-targeting harnesses name their edition, §10 #2). **INV-1 extends this:** it
  compiles each NIST program at 2002/2014/2023 too; re-matching the golden at COBOL-2023 is the strong form (§8).
  **Where a gated behaviour variant reaches a NIST program, the strong form compares against that edition's golden**:
 the program's `tests/nist/corpus.tsv` row declares `BEHAVIOR <DialectBehaviors id>[,…]:`, and the
  golden run at edition V reads `tests/nist/valid-editions/<E>/<name>.txt` for the greatest declared `ChangedIn` E ≤ V
  (else `valid/`), one selection in `CorpusManifest.GoldenPath`. An undeclared variant fails the INV-1-strong golden run. The members are NC201A (row 7.53: the 1985 order of a PERFORM VARYING AFTER
  step at 85, the 2002 order from 2002, whose CCVS check then FAILs) and RL118A (a WRITE whose relative key is out of range).
- **The conformance suite** (`conformance-suite/`, `docs/rearchitecture/DESIGN-conformance-suite.md`, approved by
  the owner decision, kb/Work PB3160): one tree of tests filed by ISO clause (`cases/<clause>-<Name>/<id>.cob`
  + `<id>.out`; Wise Owl's own behaviour under `wiseowl/cases/`), each opening with a metadata header that names its
  `rules` and the editions it is accepted at (`accept`). `conformance-suite/harness/generate.py` reads the headers
  and generates the per-edition suites and Wise Owl's manifest; `ConformanceSuiteTests` (32 partitions,
  `tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteTests.cs`) compiles and runs every test at each accepted
  edition and compares its output. `conformance-suite/README.md` is the authoring guide.
- **Refused programs:** a program Wise Owl must refuse names no `accept` edition; its file
  `conformance-suite/wiseowl/diagnostics/<id>.json` gives the editions it is refused at (`refuse-at`) and the code or
  message it reports (`expect`), and `ConformanceSuiteTests` requires the front end or the binder to refuse it so.
- **Behavior-variant:** a per-edition `<id>.<edition>.out` (only where INV-3 actually applies).

## 6. Harness design

**6.1 The compiler under test is edition-parameterized.** `CompilerDriver.Options.Edition` (a validated `EditionInfo`) flows to the front end
and the binder. An edition-variant behavior is resolved at bind time and carried in the bound tree in edition-resolved form (ALL
semantics live in the binder and the bound tree), so every back end, printing one emit tree, satisfies INV-3; the lowering's emitters and
renderers (`ConditionRenderer`, `OperandCharacters`) take no dialect level for a semantic decision. `EditionHarness` (`Compile`,
`CompileFull`, `CompileNist`, `CompileAndRun`, `GetDiagnostics`, `AssertHasDiagnostic`, `AssertNoDiagnostic`) is the one per-edition compile
path of the edition-targeted tests; each test names its edition.

**6.2 The gate.** `EditionInfo` carries both axes, the edition and strict/permissive. The grammar parses the permissive superset;
`VersionConformancePass` decides accept / warn / reject per (construct, edition) through `ConstructRegistry.Check`, whose table is generated from the
catalogue (§4). The edition-gating band is `COBOL0900–0903` (`WiseOwl.Cobol.Editions.EditionCodes`, P2.3).

**6.3 The matrix tests.** Parameterized xUnit theories over the catalogue × editions, in twelve partitions:
- `Construct_MatchesEditionExpectation`: the outcome is `f(case, V)` of §2, and a reject cell carries the row's code.
- `RemovedConstruct_CompilesPermissive_WithWarning` and `ObsoleteConstruct_CompilesEverywhere_WarnsFromObsoleteEdition` (P2.7).
- `Cobol85Program_StillCompilesAtLaterEdition`: INV-1 over the NIST corpus × {2002, 2014, 2023}.
- `VersionBehaviorMatrixTests`: INV-3, each `variant` row run at every edition it is available at.

CI runs the Conformance population under each back end, so the variant cells run on every one.

## 7. The matrix is the worklist

Any construct without edition gating leaves its cells **RED** for V ≠ 85. **Each red cell is a
version-gating task, driven by its reference-doc row**: a new feature ships its catalogue row with it, and "done" means the row's cells are
green at every edition. A row with `status: "pending"` is outside the matrix: its metadata is frozen by the registry's drift
tests, and its cells run when the status goes.

## 8. The standing runs

- **INV-1, weak form.** `VersionMatrixTests.Cobol85Program_StillCompilesAtLaterEdition`: every corpus program that compiles at 85 compiles
  permissively at 2002, 2014 and 2023, and a strict rejection carries an edition-band code. `scripts/version-continuity-sweep.sh` is the same
  question from the command line.
- **INV-1-strong.** `WISEOWL_COBOL_NIST_STD=2023 WISEOWL_COBOL_NIST_PERMISSIVE=1` over the NIST golden run: byte-exact at the default
  edition in migration mode, a step of every Linux shard of CI. A program whose 2023 output differs from its 85 output is an undeclared
  behavior variant.
- **The default edition** is 2023, `EditionInfo.Latest`, read by the command line (`CompilerDriver.Options.Edition` is required and has no
  default of its own); `--nist` without an explicit `--std` targets 85.

---

## Edition-gating implementation — the `VersionConformancePass`

> The edition gate is the two-arm `VersionConformancePass`; each gate's catalogue row names its `VERSION_CHANGE_REFERENCE.md` (VCR) row and
> its ISO §.

### P2.1 Channels and policy seam (`Binding/EditionContext.cs`)

`EditionContext(EditionInfo)` is the seam. The edition value carries `Permissive` (§10 #1: strict is the default, every named `--std` is
strict). `Diagnostics` holds the rendered ERRORS only and `Warnings` the warnings: `CompilerDriver.Compile` returns on any error. The
ONE severity seam is `Removed(code, msg)`: Error when strict, Warning when permissive. The CLI's `--permissive` is orthogonal to `--std` and
`--nist`.

### P2.2 The conformance pass (`src/WiseOwl.Cobol.Compiler/Validation/VersionConformancePass.cs`)

- **Two arms.** The gate is the two-arm `VersionConformancePass`: a **parse-tree arm** (`ConformanceWalk` and its `ConstructGate`s, `Validation/EditionGates/` — it
  fires the syntactic introduction/removal/phrase gates + the §2023:8.9 reserved-word funnel on RECOGNITION) and a
  **bound-tree arm** (the genuinely-semantic statement-level gates).
- **Hook:** the pass is the NAMED TERMINAL pass of the binder manifest (run by `CompilationGroupBinder.Bind`), so the returned
  `BoundCompilation` already carries EVERY edition diagnostic on the sink — for both a full compile and a CheckOnly
  verdict. `CompilerDriver.Compile` fails fast on `edition.Diagnostics` BEFORE the backend runs (a removed/unintroduced
  construct may have no emit path). Edition errors ride the SAME `EditionContext` → the existing BindError path; no new
  `Outcome`.
- **Division of labor:** syntax-only gating lives in the parse-tree arm; gating that needs bind/type information
  (e.g. the MOVE rows) lives in the bound-tree arm, or in the binder where only binding recognizes the construct — but EVERY severity decision routes through
  `Removed()`/the registry (one policy, several emit sites; `feedback_one_mechanism_per_job`).

### P2.3 Diagnostics band (COBOL0900–0999)

| Code | Meaning | Severity |
|---|---|---|
| COBOL0900 | construct requires COBOL-YYYY (introduction gating) | error |
| COBOL0901 | word reserved in COBOL-YYYY used as a user-defined word (ISO §2023:8.9) | error strict / warning permissive |
| COBOL0902 | construct removed in COBOL-YYYY | error strict / warning permissive (via `Removed`) |
| COBOL0903 | obsolete/archaic-element flag | warning (always) |

Three removals carry a code of their own: 0873 (DATA RECORDS, FD+SD), 0810/0811 (ALTER / bare
GO TO), 0882 (CALL ON OVERFLOW).

### P2.3a A diagnostic cites the rule of the edition in force (kb/Work PB4950)

The owner's decision: "a diagnostic cite the rule of the edition the program was compiled under", in both
directions: a construct valid in 1985 and 2023 cites the 2023 rule under `--std 2023` and the 1985 rule under `--std 85`. Where
the edition in force has no such rule, the message cites the edition where the rule begins.

- **One decider.** `EditionInfo.Cite(y1985, later, y2002, y2014)` (`src/WiseOwl.Cobol.Editions/EditionInfo.cs`) is the one choice
  of a citation, or of the words a message quotes, by edition: `y1985` at COBOL-85, `y2002` at COBOL-2002, `y2014` at COBOL-2014 and
  `later` at COBOL-2023. EVERY ARM IS REQUIRED: `Cite`, `CiteRule`, `CiteByChain`, `CiteRuleByChain` and the
  `y2014` of `CiteFrom2002`/`CiteRuleFrom2002` have no default, so a call that leaves an edition out does not compile. Clause numbers
  move between editions (a statement is §2002:14.8.n and §2014:14.9.n; a syntax-rule list is subclause .2 in 2002 and 2014 and .3 in
  2023; a rule's ordinal moves when an edition adds one before it), so a 2023 clause never stands for the 2002 or 2014 one by default.
  Each arm is found from the 2023 rule's text in the other edition's transcription (the clause by its title path, the rule by its
  words; `docs/rearchitecture/spec-lineage-candidates-2002.json` pairs 2002 rules with 2023's) and checked with `cite.py --check` in
  its own edition, its quotation that edition's words. A null arm says that edition prints the next one's text (`y2014` null: the
  2002 text; `y2002` null: 2023's), and a site writes one only where the two editions' texts are the same. A
  sentence whose words every later edition shares and whose citation is chosen inside it (`FormatSequenceRule`) is chosen with
  `EditionInfo.Choose`, which is a choice of words, not of a citation. A text two editions share is written once at a site (a local
  or constant passed twice) where the site's shape allows.
- **A rule every edition prints in the same words**. A message that names a 2023 rule needs no arm for an edition
  that prints that rule in the same words: every diagnostic record is made through `EditionInfo.CitingInForce` (the algorithm is `IsoCitations.Restate`, which the run time shares; callers: the binder's
  `EditionContext.Record`, the front end's `DiagnosticBag`), which at COBOL-2002 and COBOL-2014 rewrites each §2023 citation of the
  message to that edition's. The map is generated (`RuleChains.Iso.g.cs`, by `scripts/spec/iso_rule_chains.py --write` from the three
  transcriptions and rule catalogs): a 2023 rule or sub-item maps to the one rule of the same kind whose normalized text is identical
  and whose clause has the same subject, a 2023 clause to the clause with the same heading path. The rewrite is all or nothing: a
  message any of whose 2023 citations has no counterpart, or that numbers anything else in 2023's terms (a bare `SR3`, a Format or
  Table number, an annex item), is left whole, so it is never half in one edition's numbers. Such a message chooses its words with
  `Cite` at its site (below), and the conformance suite's citation net (`EditionCitationNet`, below) refuses it at 2002 and 2014.
- **An edition with no such rule**. A message never cites a clause the edition in force does not have, and
  never another edition's clause in its place. (a) The construct is absent from the edition: its edition gate refuses it, citing the
  edition that introduces it (`citation2002` or `citation2014` of the construct row, `ConstructDialectStatus.CitationAt`), and a
  message that also speaks there cites the introducing edition's rule (`CiteRuleFrom2002`, `CiteRuleFrom2014`, below). (b) One of
  the constructs a sentence names is absent: that edition's arm names only the ones it has (the WHEN OTHER sentence cites EVALUATE's
  format alone at 2002 and 2014, since PERFORM's exception-checking format, the other WHEN OTHER, is 2023's). (c) The construct exists
  but the edition lacks the restriction (a rule a later edition added, such as 2023's zero-length-literal sentence of a clause 2002
  has): the message is not that edition's to report, a behavior question decided by the edition's text and filed as its own note,
  never answered by citing the later rule. (d) The rule exists with other words or another number: the arm cites and quotes that
  edition's own rule. A site never spells its own `DialectLevel < 2002 ? …` between two
  texts (nor any other comparison of the year: WOCA0010, `DESIGN-version-conformance-pipeline.md` §2.4.3). THE BUILD REFUSES IT: `EditionCiteAnalyzer` (`src/WiseOwl.Cobol.Analyzers`, a Roslyn analyzer every `src/` project but the
  analyzer project itself loads through `src/Directory.Build.props`, that one named by its path) runs over the REAL compilation MSBuild builds (its sources,
  every generator's output, the SDK's included, its references), and its finding is a build error, `WOCA0001`. (A Unit test that rebuilt each compilation by hand
  would break on every change to how main builds: project paths, a new project, the System.Text.Json generator.) With the semantic model it computes the EDITION-DERIVED values as a fixed point across the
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
  can answer null (a message or none) is a verdict, and a hole that prints the compile edition names it. A second rule of the same project,
  `EditionCiteSlotAnalyzer` (WOCA0004), asks of every `Cite` and `CiteRule` call that a COBOL-2002 or COBOL-2014
  citation one of its arguments writes (a `§2002:` or `§2014:` in a constant string) is in the argument the call chooses at that
  edition: a 2002 rule passed only as `y1985` prints at 85 and never at 2002. Generated trees (an auto-generated header: the ANTLR parser, the `*.Table.cs` files) are analyzed like any other, so a member derived there is derived where it is read; which trees hold no message is the analyzer's own path rule. Both rules carry `NotConfigurable`, so NoWarn, a lowered severity, an `.editorconfig` or `.globalconfig` entry and `#pragma` cannot silence them. A `[SuppressMessage]` or `[UnconditionalSuppressMessage]` naming a rule silences it after the tag is read, and so would silence any analyzer diagnostic refusing it, the refusal's own id included. So the refusal is WOCA0003, a `#error` (a compiler error, CS1029) that the analyzers' generator `SuppressionRefusal` writes for each such attribute. The attribute is bound and its checkId folded, so no spelling or constant evades it; an id mentioned in a Justification, Scope, Target or MessageId silences nothing and is not refused. Symbols are compared as the member they stand for: a reduced extension method or a member of a constructed generic type is taken through `ReducedFrom` and `OriginalDefinition`. A read through an interface, abstract or virtual member is derived when a member that implements or overrides it is. The climb stops at our assemblies: this compilation's, and every referenced assembly that declares the mark's type or references one that does. A framework or third-party member (`object.GetHashCode`, `IReadOnlyCollection<T>.Count`) is never derived, so an unrelated read of it chooses nothing. An internal member counts as readable from another assembly when its assembly grants `InternalsVisibleTo` to an assembly that is not a test. Every src project but the analyzer project itself loads the analyzer, the exemption named by path, never by a property a project sets. The analyzer is built under one configuration per build: every reference names its configuration (Release on its own; a solution build's configuration mapping overrides the metadata, and the solution's configuration then holds), and a nested build in src (an MSBuild task, or an Exec of dotnet build, publish, pack, test or msbuild) builds no references. MSBuild can drop only a named list of inherited global properties, never all of them. Every quotation a COBOL-85
  message carries is the 1985 text of the rule it cites, checked with `cite.py` over the rendered diagnostics of every refusal at 85. A rule family with a numbering map keeps the map in one member that asks `Cite` (for example
  `SearchAllFormat2Rules.Rule`, which maps 2023's SR6 to SR13 of SEARCH to each edition's rule).
- **Declines.** A descriptor whose `Title` is its message (a decline, composed by `EditionContext.Declined`) carries
  `Title1985`, the message at 85 citing the 1985 ground; `Declined` renders it through `Cite`.
- **No 1985 rule.** `DiagnosticDescriptor.No1985Rule` records, in the catalog, why a rule has no 1985 counterpart. An edition gate
  (a refusal whose message names the edition it targets, "requires COBOL-2002 (targeting COBOL-85)") needs no such record: the
  construct is not in 1985, so the message cites the edition where it begins. A RELAXATION is the exception:
  a construct row whose edge frees a form the 1985 text has and forbids (the areas of the reference format, the GLOBAL clause in
  the linkage section, the Annex F.2 relaxations, the word, literal and PICTURE length bounds) carries `rule1985`, the 1985 rule the
  85 program breaks, and `ConstructRegistry.Check` cites it at 85 in place of the row's `citation` (unchanged from 2002 on).
- **The designation.** A message's citation takes its standard's name from ONE function, `EditionInfo.Designated(citation)`:
  `ISO ` before a rule of ISO/IEC 1989 (its 2002, 2014 and 2023 editions), nothing before a 1985 or 1989 rule in the edition form
  (`§1985:VII.2.7.3 SR1`), because the 1985 text this compiler reads is ANSI X3.23-1985. `EditionInfo.CiteRule(y1985,
  later, ...)` is `Designated(Cite(...))`, the form a message uses for a rule chosen by edition. No site writes `ISO §1985`, and
  no site outside `EditionInfo.cs` writes `ISO` before a computed citation (the runtime, which has no edition, is outside the
  computed half).
- **A construct COBOL-85 lacks.** A message about a construct COBOL-2002 introduced (a RAISING phrase, the >>TURN directive, the
  BASED clause) that also speaks at 85, beside the construct gate's refusal, cites the 2002 rule through
  `EditionInfo.CiteRuleFrom2002(y2002, later, y2014)` (`CiteFrom2002` for message text), never an empty `y1985`:
  an empty argument printed an empty citation, `()`, at `--std 85`. Where a stage's doctrine is that the construct gate alone speaks
  below 2002 (the >>TURN stage's repetition and name-window rules), the message is not reported there at all.
  A rule COBOL-2014 introduced (a repeated parameter-name in a USING clause, §2014:11.3.2 SR9) is cited through
  `EditionInfo.CiteRuleFrom2014(y2014, later)`; its dialect behavior decides whether the message is reported below 2014.
  A construct COBOL-2014 removed (the PADDING CHARACTER clause, the communication facility) cites its own rule at 85 and 2002 and, at
  2014 and 2023 whose texts do not state it, the 2014 text that records the removal (`§2014:E.2 item 19`), through
  `EditionInfo.CiteRuleRemoved2014(y1985, y2002, removedIn2014)` (`CiteRemoved2014` for message text), never the 2002 rule as though it
  still governed. No `CiteRule` call passes an empty edition text, and no `Cite`, `CiteRule` or `CiteFrom*` / `CiteRule*` call's
  constant citation for an edition begins with another edition's
  prefix (a `§2023:` rule in the COBOL-85 argument, a `§2002:` rule in the `later` argument); an edition that has no
  rule of its own passes the introducing edition's through `CiteRuleFrom2002` / `CiteRuleFrom2014`. A rule family whose clause moved
  between editions carries each edition's clause (`EcRaiseSite`: RAISE, GOBACK and EXIT, whose 2002 and 2014 clauses number the
  rules as 2023's does; GOBACK at 2002 answers to EXIT PROGRAM's
  rules through §2002:14.8.17.3 GR1).
- **The edition value.** `EditionInfo` names a real edition or none: its one constructor is private behind
  `EditionInfo.Of`, which refuses a year outside `EditionInfo.All`; `Year` has no setter; a `default(EditionInfo)` is refused at
  the first read of `Year`, and `CompilerDriver.Options.Edition` refuses one where the options are made.
- **The catalog's 1985 half.** A diagnostic descriptor whose `IsoSection` cites only a later edition carries `Rule1985` (the 1985
  rule its site cites at 85, in the edition form) or `No1985Rule` (why the 1985 text has none).
- **The net.** `EditionCitationNet` (Conformance) asks every diagnostic of every refusal the wiseowl manifest compiles at 85:
  one that cites a rule of 2002, 2014 or 2023 (in the edition form, or the prose "ISO/IEC 1989:2002") and no rule of the 1985
  standard or its 1989 amendment fails, unless it is
  an edition gate (its words include "(targeting COBOL-85)", which a rule of a construct COBOL-2002 introduced that still fires
  at 85 says too) or its code's descriptors record `No1985Rule`. It is a plain rule with no allowance list.
- **The net at every edition**. A diagnostic of a refusal cites a rule of the edition in force, in the edition form
  (`§1985:` or `§1989:` at 85, `§<edition>:` from 2002 on), or it fails: one that cites no rule is as much an offence as one that
  cites another edition's. An edition gate and, at 85, a code with `No1985Rule` pass, and so does a code with a reason in
  `edition-citation-sweep.json`: `recorded`, per edition, where the message rightly names another edition (the communication section at 2014
  and 2023), and `no-rule`, where no rule stands behind the message (the parser's report of an unexpected token).
  Each reason names one refusal that draws it.
- **The net at 2002 and 2014** (the same decision's other directions). The same net asks every refusal the manifest
  compiles at `--std 2002` and `--std 2014`: a diagnostic that cites a rule of a LATER edition at all (`§2014:` or `§2023:` at
  2002, `§2023:` at 2014, or the prose form) fails, whether it cites its own edition's rule beside it or not, unless it is an
  edition gate naming the edition it targets ("(targeting COBOL-2002)"). Two lists in
  `tests/WiseOwl.Cobol.Tests.Conformance/edition-citation-sweep.json`, per edition and code, can excuse a line. `open`, for a
  code whose message still cites a later rule, is empty. `recorded` holds a later
  citation that is right as it stands, with its reason and one refusal that draws it (`EditionCitationNetDriftTests` compiles
  the witness, so a reason no message needs fails): a message that names the edition which removed an element (COBOL0903), and
  a rule about a phrase only a later edition has, which the phrase's own gate refuses beside the message (WITH NO SIGN).
  For an intrinsic function's
  argument rules `IntrinsicCitations.Clause`
  turns each §2023:15.n.3 rule into the function's own `15.m.2` clause of the edition (`IntrinsicCatalog.Paragraph` numbers m, the
  catalog's functions in ordinal name order from 15.6 at 2002 and 15.7 at 2014 and 2023; `IntrinsicCitations.Edition2002` and
  `Edition2014` name the rules an edition numbers differently or lacks).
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
  DYNAMIC relative file without the RELATIVE KEY its format prints), read from the clause's "General Format" subsection. A 1985 row (windowed below 2002 by its `FileControlKeyRule.Window`) REPLACES, where it is in force, the
  2023 rows of the id it names in `Supersedes` that report under the same diagnostic (`FileControlKeyRule.Replaces`): one 2023 id can hold two arms under two codes (SR11's sort-merge sentence, COBOL1900,
  and its organization sentence, COBOL2912, whose 1985 row is the sequential entry's format, §1985:VII.2.3.2). A clause COBOL-2002
  introduced, written under `--std 85` past its edition gate, says "requires COBOL-2002 (targeting COBOL-85)" (the net's own
  edition-gate phrase) beside the 2023 rule (the report writer's PRESENT WHEN and VARYING). `SortKeyAdmission` and
  `CorrespondingOperandRule` take the edition: the sort-merge key rule is `§1985:XI.4.4.3 SR4` / `§1985:XI.4.1.3 SR4` with its own
  letters (a, c, e, f), CORRESPONDING's group rule is `§1985:VI.6.19.3 SR3` (MOVE), `VI.6.6.3 SR1` (ADD), `VI.6.26.3 SR1` (SUBTRACT).
- **A run-time message cites its edition**. `EditionCitationNet` reads the rendered compile-time diagnostics of
  the refusals the manifest runs, so it never sees a message the run time builds. The run time knows the edition of the element that is
  running: a program class compiled for an edition before COBOL-2023 says so (`ICobolProgram.Edition`), and each activation frame
  installs it (`ActivationContext.Edition`, read as `ExceptionEngine.Edition`). At COBOL-2002 and COBOL-2014 the constructors of the three
  exceptions a program can end with (`CobolFatalException`, `CobolImplementorFatalException`, `CobolCallException`) restate their message in that
  edition's numbers, by the compiler's algorithm (`IsoCitations.Restate`, all or nothing) over a table of the run time's
  own: `IsoCitations.g.cs`, which `scripts/spec/iso_rule_chains.py --write` fills with every 2023 rule a text of `src/WiseOwl.Cobol.Runtime` or
  `src/WiseOwl.Cobol.Lowering` cites. A counterpart is derived where the words are the same and stated in
  `scripts/spec/run-time-citation-arms.json`, read by hand, where they differ (null where the edition has no such rule). `--check` (a step of
  `doc_audits.py`) refuses a citation of the run time that has neither, and a clause named without its edition. So a site writes its 2023
  citation once, in the canonical form. Only COBOL-85, which has its own words, is chosen at the site, which asks the executing element's edition through `ExceptionEngine.EditionRule` (an intrinsic
  argument breach, the uncovered fatal I-O status, which cites its module's I-O status paragraph, `§1985:VII.1.3.5 p3`). Where the
  call site knows a rule the boundary that raises the message does not, it hands the citation over: a CALL's
  failed activation (`ProgramTable.CallProgram`'s `notFoundRule`, `resourcesRule` and `recursiveCallRule`, read through `CallSiteRules`,
  which `CallSiteEmitter.ProgramSpecifiers` fills with `EditionInfo.CiteRule`: `§1985:X.5.2.4 GR3` / `GR15` at 85, and nothing where the run
  time's own COBOL-2023 text stands).
  The run unit's epilogue (the implicit CLOSE of every open file) runs after the main frame is popped, so the context outside every
  activation answers by the run unit's edition, its main program's (`ModuleStack.PushMain`); a sibling module's registration fault
  answers by the CALLing element's (`ProgramCatalog.NotLocatedRule`, `§1985:X.5.2.4 GR3` at 85).
  A run-time message citing only a §2023 clause needs no 1985 arm where a COBOL-85 run never prints it: a construct COBOL-85
  lacks, a checking-gated raise (COBOL-85 enables no checking), a size error the statement consumes, or a .NET invariant
  exception.
- **A rule whose words live in the runtime takes its citations as data** (kb/Work PB4950 slice 3): `MoveValidity` (Runtime, which takes no
  edition) states Table 16's reasons once, and each of its checks (`Table16Refusal`, `BinaryWidthRefusal`, `FigurativeRefusal`) takes
  a `MoveCitations` and has no other form: the compiler passes `MoveTable16.CitationsOf(edition)` (the 2023 numbers, or §1985:VI.6.19.4
  GR3a/b/c at 85, and the edition gate's phrase for a cell COBOL-85 lacks), and the run time passes
  the ones of the running element's edition (`ConformanceClauses.InForce`, read by `ActivationClauses.MoveViolation`). The functions' argument rules have one place, `IntrinsicCitations.Clause`: at 85 the
  paragraph of the 1989 Intrinsic Function module (`IntrinsicCatalog.Paragraph1989`, derived from the catalog and matching the
  transcription's headings), and for a function a later edition introduced the 2023 clause with
  the gate's "(targeting COBOL-85)". A construct COBOL-2002 introduced whose rule still fires at 85 (a page width, a multiple COLUMN
  clause, the national category) says so the same way (`NotInCobol85`, `MoveCitations`).
- **A shared screen takes its rule as data with the 1985 arm beside it** (kb/Work PB4950 slice 4): `EditionRule(In1985, InLater, In2002, In2014)` for the
  receiver-category screen of the arithmetic statements, `IndexNameRule` for every index-name-is-no-identifier message,
  `OpenTapePhraseRule.OrganizationClause` (an `EditionCite`), `LevelNumberRules.Arm.Citation1985`, `GeneralFormat.Clauses1985` (one record per closed format, which `ClauseList`, `ClosedFormat` and `ParagraphPeriod` reference)
  for the general-format tables. The next row of such a table is cited by writing its 1985 field.
- **The parser's error strategy reads the edition through ONE member**, `CobolParserCoreBase.Edition` (a diagnosis-only read), asked by one `EditionOf` (`FaultTokenFacts`), which refuses a recognizer that is no COBOL parser
  as an internal error rather than default to a later edition's text: the one `CiteAt` (`ParseErrorDiagnoses`), `AdmittedKinds`, `GoToFormats`, the empty-block message, the
  extension-reserved-word sentence (§1985:I.1.5.2.5.2) and a closed format's `Refusal(word, owner, edition)` all take it. No other parser member answers an edition question for a message.
- **A rule that differs by I-O module is chosen by the file** (kb/Work PB4950 slice 6): COBOL-85 states a READ, REWRITE, DELETE,
  WRITE or SAME rule once per module (sequential VII, relative VIII, indexed IX, sort-merge XI), so `StatementPhraseRules.IoRule`
  picks the module's text by the file's organization and every later edition's single text by `Cite`. The parse-stage messages
  (statement shape, phrase association, mnemonic-name suffix, SEARCH shape) and `MnemonicNameSlot.SuffixMessage` receive the
  strategy's `CiteAt` as a delegate.
- **Slice 7 seams** (kb/Work PB4950): `ArithmeticOperandRule` writes the arithmetic-operand rule once (§1985:VI.6.2.1 / §2023:8.8.1.1) for
  the expression and subscript binders; a closed general format's row carries its 1985 locator (`GeneralFormat.Clauses1985`, shared by every table that screens the format) and renders
  through `Refusal(word, owner, edition)`; `StartRule` picks
  the 1985 module by the file's organization; `MarginRCut.AccountAt`, `SeparatorRule.
  ArithmeticOperatorViolations` and `ReceivingOperandForms.Rule.Message` take the edition.

### P2.4 Per-edition reserved words (ISO §2023:8.9; the INV-2-inverted obligation)

- **The funnel:** every user-defined word reaches the tree through the `cobolWord` rule (Core/CobolWords.g4#cobolWord —
  `IDENTIFIER` + an allowlist of context keywords). A word is a lexer token at one edition and a user's word at another, so
  the check is TEXT-based: `CobolWordGate.CheckCobolWord` tests the word against the unit's `ReservedWordSet` at the
  edition, deduped to ONE diagnostic per distinct word of a text.
  This also correctly rejects the allowlisted context keywords (RAISE/RAISING/RESUME/CONDITION/LENGTH/SUM…) at
  editions where §2023:8.9 reserves them — the grammar's "legal user word at every edition" posture stays (permissive
  superset), the gate enforces per edition.
- **Tables:** per-word 4-edition flags `(r85, r2002, r2014, r2023)` + confidence + provenance, generated by
  `scripts/gen-reserved-words.ps1`. Each flag is membership in that edition's own list (§1985:IV.8, §2002:8.9, §2014:8.9, §2023:8.9);
  GnuCOBOL's per-standard word lists for 85 and 2002 are cross-checks, and VCR row 32 is the check of the 2014 to 2023 edge. RECEIVE and
  END-RECEIVE are reserved at 85 and 2002, free at 2014 and reserved again at 2023. The printed 2023 list's misprints (EMD-START, `i-O`,
  I-OICONTROL) are corrected in the transcription itself (its Addendum C1 and C15), and METHOD is not in the printed 2023 list. ROUNDED-mode
  words etc. are §2023:8.10 CONTEXT-SENSITIVE in 2023 — not reserved, not in the table. The script emits BOTH the C# table
  (`src/WiseOwl.Cobol.Editions/ReservedWords.Table.cs`) AND `tests/version-matrix/reserved-words.json`.
- **Conservative policy:** only `confidence: high` rows REJECT, a lower-confidence row being present but inert: a wrong
  entry must never reject a valid program. Every row is high.

### P2.5 `ConstructDialectStatus` registry

`src/WiseOwl.Cobol.Editions/ConstructDialectStatus.cs` (record: Id, Display, IntroducedIn, RemovedIn, ObsoleteIn, ArchaicIn,
DiagnosticCode, Citation) + `ConstructRegistry` with the one `Check(...)` entry. The registry is generated
(`scripts/gen-constructs.ps1`) from `tests/version-matrix/constructs/`, THE canonical catalogue (§10 #5).

**The 1985 obsolete elements.** `ObsoleteIn` is the first edition that flags the construct, and for the 18 items of
§1985:C.1 that edition is 85: §1985:I.1.5.2.3 requires an implementation to support them (so an obsolete construct is IN FORCE,
`ConstructDialectStatus.IsInForceAt`, which every site that branches on the edition fact asks, never `StatusAt == Available`),
to document them (the table of `docs/manual/user-guide/editions.md`) and to provide a warning for their use (COBOL0903, the one
obsolete verdict). ENTER is the one item that is
refused at every edition (COBOL7240, the declined row `enter-removed-2002`): its language-names are the implementor's.

### P2.6 Edges that need a reason

The catalogue holds every edge; these are the ones whose choice is not evident from the clause.

- DATA RECORDS (FD and SD) is one gate with its own code, 0873. LABEL RECORDS, VALUE OF, MEMORY SIZE, SEGMENT-LIMIT, MULTIPLE FILE, the
  five identification comment paragraphs, STOP literal and OPEN REVERSED are removed in 2002 (0902).
- WITH DEBUGGING MODE is NOT a 2002 removal: the Nucleus's switch at 85 with no warning (§1985:VI.7.1 p1), obsolete at 2002 with 0903
  (§2002:G.2 item 2), removed 2014 (owner decision kb/Work R61, row `debugging-mode-removed-2014`).
- REMARKS is 0902 at EVERY edition (row `remarks-removed-85`): §1985:VI.3.2.1.1 prints no REMARKS paragraph.
- EXIT METHOD and EXIT FUNCTION have two edges: 0900 below 2002, 0902 from 2023.
- A 0903 warning is worded "archaic" from the row's `archaicIn` and "obsolete" from its `obsoleteIn`.

### P2.7 The permissive contract

A construct the targeted edition removed COMPILES under `--permissive`, with its pre-removal semantics and its diagnostic as a warning (§10
#1): ALTER at 2002 runs as at 85. Every NIST FD writes LABEL RECORDS, so strict INV-1 cannot hold at 2002 and later: the continuity
legs compile permissively, and a strict failure must trace to a removal or reserved-word row.

A word's reservation interval is a catalogue row like any other: `user-word-commit-2023` (free 85 to 2014), `user-word-raising-2002` (free at 85),
`receive-as-user-word` and `end-receive-as-user-word` (reserved at 85 and 2002, free at 2014, reserved again at 2023), one `f(case, V)` each.

### P2.8 Diagnostic quality below an introduction, and acceptance at 85

- **A too-new construct is named.** Below its introduction a construct is refused through `ConstructRegistry.Check` with the edition that
  introduces it and the edition targeted (COBOL0900), never as a generic parse error. JSON and XML GENERATE/PARSE are vendor statements, not
  ISO's, so they carry COBOL0313 and not the edition band.
- **The MOVE rows** (bound-tree arm, since they depend on the receiver's picture; `FigurativeAssociation`): a digit-only single-character ALL to an integer
  numeric receiver is `move-all-digit-integer-obsolete-2023` (VCR 92/128); QUOTE to numeric is `move-quote-numeric-obsolete-2014` (Annex E.2
  item 21: 0903 at 2014, 0902 at 2023); every other alphanumeric figurative or ALL to a numeric or numeric-edited elementary receiver is
  `move-alphanumeric-figurative-removed-2023` (0902 at 2023, VCR 1). Exempt: ZERO (§2023:8.3.3.6.4 GR4), group receivers (§2023:14.9.25.4 GR4)
  and reference-modified receivers (§2023:8.4.3.3.4). A multi-character ALL literal is not on these rows: §2023:8.3.3.6.3 SR3 bars its association
  with a numeric or numeric-edited item, removed 2002 (`all-literal-multichar-numeric-removed-2002`, VCR Table 7 row 7.13, an edge quoted from
  §1985:IV.4.2.2.2.3 SRL3.2 and §2002:F.1 item 1). The check of §2023:14.9.25.3 SR1 is COBOL0809 at every edition.
- **Nothing falls back silently.** An unknown usage keyword or PICTURE symbol is an error (COBOL0808 for the symbol, §2023:13.18.40.3 SR2, honoring
  the program's currency symbol), never a default to DISPLAY.
- **Reserved words are checked by position** (`CobolWordGate`). IDENTIFIER and the words whose keyword uses parse only through dedicated rules are
  checked everywhere; any other `cobolWord` token rejects 0901 only where it is provably a name: the data entry-name under
  `dataDescriptionEntry` and `constantEntry`, a paragraph or section DEFINITION, the SELECT file-name, the cd-name and the `programName` sites
  (`IsProvableUserWordPosition`). The entry-name slots of `reportGroupEntry` and the screen description stay unchecked, because the
  grammar can bind a COLUMN clause's keyword there (RW104A), and so do reference positions: a possible false negative, never a false positive.
  ⚠ A grammar change that lets a data-description clause BEGIN with a `cobolWord`-admitted token must keep the entry-name slot unambiguous.
- **The 1985 elements outside the general grammar are accepted at 85** (VCR Table 7 rows 7.15–7.18): RERUN, USE FOR DEBUGGING and section segment-numbers
  parse at every edition and gate as removed from 2002 (0902 naming the edition), because a parse-time predicate would answer a later edition with a
  parse error. ENTER parses the same way and is declined. Without WITH DEBUGGING MODE a debugging section is compiled AS IF COMMENT LINES
  (DB103M is the corpus witness), and its USE statement is still visited, so its 2002 gate fires.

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
- **A band never starts before its function** (`IntrinsicCatalog`'s window) **and never after an edition at or after the window
  whose text states the rule word for word** (the rule's sentence from `specs/ISO_COBOL_2023.md`, found in the 2002 or 2014 text of
  the same function). A rule an earlier edition states in other words (the 1989 module's, above) is decided from the edition's
  text with `cite.py --check` and a probe of the compiler at that edition.

### P2.10 The edition band of an Annex A.1 item

A DOC-A.1 row documents a determination the standard leaves to the implementor, and its text ends in the rules that leave it
(`(14.9.27, OPEN statement, General rule 23)`). Its band is the editions at which the rule it documents is in force with that
latitude, read from each edition's own text (P2.9):

- **A band never starts before the earliest rule row its text names.** The obligation to document a determination cannot predate
  the rule that leaves it to the implementor. An item that names a whole clause, or chains two clauses in one reference, names no
  one rule and is decided from the text. A determination of the behaviour at an edition (an
  owner's or the implementor's choice) creates no latitude that edition's text lacks, so it never widens a band (kb/Work PB6130).
  Two items start earlier than the rule row they name, each because the 2023 cross-reference carries the rule where 2014 and 2023
  moved or renumbered 2002 text:
  `DOC-A.1-64` (2002's ENTRY-CONVENTION clause states both halves, the default in §2002:11.8.5.3 GR2's second paragraph, which
  2023 carries in the GR2 row the item names, banded 2014 for its COBOL keyword) and `DOC-A.1-65` ("EXIT and GOBACK statements":
  its reference to GR3 of 14.9.18 is 2002 numbering; the latitude is §2023:14.9.18.4 GR1a, which EXIT PROGRAM reaches through
  §2023:14.9.14.4 GR3, and §1985:II.6.1 leaves the EXIT PROGRAM arm to the implementor at 85).
- **A band may start later than the earliest rule it names.** The item then documents an arm or a facility the earlier text does not
  state (national characters, the exception conditions, hexadecimal literals, line sequential files); each such row carries its
  facility in its notes (kb/Work PB3173).
- **An 85 start means the 1985 text leaves the same latitude, not that 1985 has an A.1 item.** The 1985 standard has no Annex A, so no
  item can be found in it; the rule the item documents is in force at 85 (its own row starts there) and 1985's module text leaves the
  matter to the implementor. The item is the later catalogue's name for that latitude. The 85 check is 1985's own Implementor-Defined
  Language Element List (items 1-87, in its section XVII), which names what 1985 leaves to the implementor: an 85 start
  needs the latitude there or in the module text it points to (kb/Work PB6130).

## 10. Decisions

- **#1 Removed-construct outcome:** **ERROR under a strict `--std NNNN`; WARNING under `--permissive`**. The matrix's reject cells for removed
   constructs assert an error at strict editions ≥ `removedIn`, a warning under permissive.
- **#2 Default `--std`:** **COBOL-2023** (the latest, `EditionInfo.Latest`) when no `--std` is given.
   Consequence: an unflagged compile of legacy source may hit new-2023 reserved words / removed
   constructs by default (that is intended — newest-standard-by-default). The test harnesses that target a specific
   edition (NIST at 85, the differential harness, per-edition conformance) **pass the edition explicitly**.
- **#4 INV-1 strong vs weak form:** both run (§8): "still compiles" (weak) at 2002, 2014 and 2023, and "re-matches the 85 golden" (strong) at 2023.
- **#5 Catalogue ↔ registry source of truth:** ONE **structured data store** is canonical, `tests/version-matrix/constructs/`, holding every
   catalogue entry (§4) with its edition metadata. The in-code registry is generated from it; `VERSION_CHANGE_REFERENCE.md` is written by hand, and
   each catalogue row names its row there.
