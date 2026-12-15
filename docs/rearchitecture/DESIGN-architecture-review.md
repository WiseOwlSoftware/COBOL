# DESIGN — The comprehensive architecture review and restructuring (kb/Work PB1754)

> **Status: DESIGN. R0 and R1 are done (§8 is the approved target architecture and binds every R2–R5 wave); R2 to R5 are
> sequenced in §2 and §3.** The owner asked for "a full, 100%, end-to-end, architectural review
> of the entire COBOL compiler codebase, grammar and C# lexer/parser/code generator. Everything", using the latest
> review techniques, to eliminate duplicate code, refactor god classes, and refactor the file-system layout, file
> names and classes as necessary, following proven architectural designs. All C# is to use the latest .NET and C#
> features, upgrading the SDK if necessary. This is the **comprehensive pass** that `PROMPT.md` §4 requires "once
> the design has settled". The owner decides WHEN it starts (kb/Work PB1754). This document is the plan it follows; the skill
> that runs it is `.claude/skills/architecture-review`, over the public `brent-tools:architecture-audit` base.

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
- **The legacy engine** is deleted and never refactored; the census and every wave exclude `src/Legacy.*`.
- **Behavior.** No change to any compiled program's output, any diagnostic, or any conformance verdict. A defect the
  review finds becomes a `kb/Work` note and is fixed in the normal fix lane, never inside a refactor (§4).

## 2. Preconditions (the trigger)

The review runs when all of these hold. The owner confirms the start (kb/Work PB1754).
1. **The design has settled.** No open redesign of a subsystem (such as the ordered gate) is in flight.
2. **P15 is done.** The legacy engine is deleted, so the review never touches code that is about to vanish.
3. **The behavior-neutrality oracle exists** (§4, built in phase R0).
4. **A quiet fix lane.** The review's refactors touch every file, so fix waves pause or run only in subsystems the
   current review wave does not touch. Merge conflicts across a whole-codebase rename are the main schedule risk.

**The split start (owner decision R69).** R0 (census, oracle capture, performance baseline) and R1 run before preconditions
1 and 2 hold, because they cannot conflict with the fix lane; R1 takes the approved `DESIGN-external-repository.md` as
given. After R1's approval, **R2 and every R3 wave** (the Delete program included) run between fix-lane trains, each
dispatched only while running work does not edit the same member of a file it edits (§8.7). That **file-set partition is
the only gate** between restructuring waves and fix-lane trains: there is no hold on binding and code-generation
restructuring and none on the `tests/` layout, because the partition handles the reason for such a hold mechanically (a
wave declares its file set, the dispatcher checks it against the in-flight trains, and an edit to the same member defers
the wave, never the train). Kept: "leaves first" as an ORDERING preference, never a gate; the v1.0 timing of Cut 3 (a
release decision on the public runtime namespaces); an external-repository slice whose RESULT a note needs (that note
names the slice in `blocked_by`; a slice that only shares a file is no gate); the drift test and the edges file before any
Move/rename or Extract; the grammar prerequisite note before any grammar wave; and the approval of §8 before any R3 wave.
Why now: the remaining GAP rows land in the god classes, so every fix landed before the split enlarges the extraction,
and R1 lets those fixes be written into the target layout. R0's census, oracle and baseline records are what §8 cites.
§8 binds every R2–R5 wave (R69 §7); the god-class findings are Extract notes, and the designed extraction steps, the
tolerated rows' removals, `BoundTree.cs`'s split, the grammar regroup, the NumX re-model, the four namespace-root flips,
the report models' parse-context extract and the drift test's landing are notes of the `PB1754` cluster.

## 3. Phases

Every phase lands through `enqueue.py land` and GitHub's merge queue, like every branch. Every phase is behavior-neutral by the §4 contract.
Every finding is a `kb/Work` note (CLAUDE.md rule 8), never a list in this document.

### R0 — Baseline and oracle (measured, before any opinion)
- **Census** (`scripts/arch/census.py`, built in R0; a Roslyn workspace pass, not grep):
  - per type, including every partial file: lines, members, fields, fan-in/fan-out, and the namespace-to-folder
    agreement;
  - per project, the dependency graph;
  - clone families (`roslyn-analysis`'s type-2 detector);
  - unreachable members, measured, never deduced (`engineering-standards`);
  - dead artifacts beyond code: scripts, configuration, docs, test scaffolds and drift-test literals with no caller
    or reader, measured by a caller query (the Delete program's input). The frozen evidence tree
    (`docs/rearchitecture/evidence/`) is not judged: a record there is kept as evidence and a later
    result supersedes it with a `superseded_by` marker, never a deletion.
  R0's instruments are the census, the oracle capture and the performance baseline (which is also kb/Work A6's
  instrument: one mechanism, one place).
- **God-class candidates.** Any type over ~800 lines across its partials, or with more than one reason to change.
  The MEASURED list, with each candidate's responsibilities named, is the newest census record's `godClasses`
  table and its findings file (`docs/rearchitecture/evidence/arch-census/<sha>.json` and `<sha>.findings.json`);
  this document keeps no copy, because a hand-kept list is stale the day after it is written.
- **The census instrument** is `scripts/arch/census.py` driving the Roslyn host `tools/ArchCensus` (MSBuildWorkspace,
  never grep). It measures a DETACHED worktree at one commit; its scope rule makes every `src/WiseOwl.Cobol.*` project a
  census project and every `tests/WiseOwl.Cobol.*` project a reader, and refuses a solution project it does not classify.
  Its POPULATION CHECK compares the types it saw with the type definitions of each built assembly's metadata and
  refuses to write a record on any difference. Reachability is a semantic walk confirmed by `SymbolFinder`, with
  every exclusion a stated rule the record carries. `ArchCensusDriftTests` keeps the newest record whole and the
  script's policy arms firing. Its findings are filed as kb/Work notes by a clerk, never kept as a list.
- **The oracle** (§4.1) is captured at the baseline commit: `python scripts/arch/capture_oracle.py` (nothing is
  committed; a wave compares against the capture of its own base commit).
- **Performance baseline** (`brent-tools:performance-diagnosis`): the compile-throughput benchmark and the
  whole-population gate time, so no refactor regresses speed unseen. The instrument is
  `scripts/arch/perf_baseline.py` (which is also kb/Work A6's): warm compile throughput and the
  generated programs' hot paths through `tests/WiseOwl.Cobol.Benchmarks` (BenchmarkDotNet, each with a witness), cold
  whole-process compiles, the same hot paths against GnuCOBOL 3.2 under WSL with a 1x/2x/4x scaling curve, the peak
  resident set of every whole process, SORT and MERGE both in memory and spilling to temporary files,
  and the gate time read from `build-local.ps1`'s `verdict.json`. It writes the record, conditions and noise band included, to
  `docs/rearchitecture/evidence/perf-baseline/<product commit>.md`. The legacy byte engine is not a baseline
  (kb/Work R69 §1).

### R1 — The target architecture (designed, adversarially reviewed, owner-approved)
**Status: DONE** — §8 is the approved target architecture. A design section, not code, produced by an architect agent,
broken by an adversarial reviewer and revised until approved. It states:
- **The layers and their allowed dependencies.** Editions → Frontend (preprocessor, lexer, parser) → syntax tree →
  Binding (data, procedure) → bound tree → Validation → Lowering → CodeGen (the Roslyn backend behind
  `CodeGenBackend`, keeping the CIL backend's seam) → Runtime.
  - Each allowed edge is written down, and an **architecture drift test** fails on any other edge: a Roslyn- or
    reflection-over-metadata test, one rule in one place.
- **Layout rules.** The namespace equals the folder path; one public type per file; a file name equals its type; and
  a partial type is split only along a named responsibility (one partial per concern, each named for it).
- **Decomposition targets** for each god-class candidate:
  - the responsibilities it holds;
  - the types they become;
  - the seam each new type exposes;
  - the order of extraction.
  Data-shaped code becomes data: `DiagnosticCatalog` is the obvious candidate, a generated or data-driven table
  keeping the lessons on static-state coupling.
- **Grammar structure.** Modular grammars per division or facility, where ANTLR's import rules allow. The rules
  already enforced stay: no left-edge semantic predicate in a lexer mode (`LexerDfaCacheDriftTests`); version
  predicates follow `{isXXXX()}?` factoring (the five live ones are enumerated in §8.4); generated parsers are never
  committed.
- **The .NET and C# target** (§5.5).

### R2 — The review fleet (findings, not fixes)
The fleet follows `.claude/skills/review`
over `brent-tools:review`, extended by `brent-tools:architecture-audit` Phase 2 for whole-codebase mode. Every part
is tracked tooling with a self-test, so the next batch is a command, never a brief written from memory.
- **Subsystems are computed file sets**. `scripts/arch/r2_subsystems.py` holds the table below, the one place
  it is written; this block is rendered from it (`--write-design`), and `--check` fails when the block differs or
  when the sets do not PARTITION the reviewed code (a file in no subsystem is a hole, a file in two an overlap). The
  drift test `ArchReviewFleetDriftTests` runs the check on the committed tree, so a new folder no subsystem owns is
  red until the table owns it. The check reads the tree's paths only, never a blob (reading every
  blob to count lines it never uses would run past the test harness's 120 s budget in the Linux gate); only the shards
  read lines, and only the domain files'. The partition has 0 holes and 0 overlaps. The runtime's collation, Unicode and
  globalization code is a seventeenth subsystem, and the source generator belongs to the bound tree it generates for.
<!-- r2-subsystems:begin -->
| Subsystem (`key`) | Files: include | except |
|---|---|---|
| preprocessor (`preprocessor`) | `src/WiseOwl.Cobol.Frontend/Preprocessor/**` | — |
| lexer and grammar (`lexer-grammar`) | `src/WiseOwl.Cobol.Frontend/Grammar/**` `src/WiseOwl.Cobol.Frontend/*.ps1` | — |
| parser drivers and the syntax tree (`parser-tree`) | `src/WiseOwl.Cobol.Frontend/{Parsing,Cst,Expressions,Pipeline,Common}/**` `src/WiseOwl.Cobol.Frontend/*.csproj` | — |
| data binding (`data-binding`) | `src/WiseOwl.Cobol.Compiler/Binding/*.cs` `src/WiseOwl.Cobol.Compiler/Binding/Model/**` `src/WiseOwl.Cobol.Compiler/Binding/Passes/**` `src/WiseOwl.Cobol.Compiler/Binding/Repository/**` `src/WiseOwl.Cobol.Compiler/Binding/ReportSection/**` | `src/WiseOwl.Cobol.Compiler/Binding/ReferenceResolver*.cs` `src/WiseOwl.Cobol.Compiler/Binding/{CounterResolver,NameResolution,RefModBinder,SubscriptBinder,PositionBinder,WrittenListReader,ObjectPropertyResolver}.cs` `src/WiseOwl.Cobol.Compiler/Binding/RefResolution.cs` `src/WiseOwl.Cobol.Compiler/Binding/QualifiedNameClasses.cs` `src/WiseOwl.Cobol.Compiler/Binding/EcNameResolution.cs` `src/WiseOwl.Cobol.Compiler/Binding/ReportGroupResolution.cs` `src/WiseOwl.Cobol.Compiler/Binding/Oo*.cs` `src/WiseOwl.Cobol.Compiler/Binding/Prototype*.cs` |
| procedure binding (`procedure-binding`) | `src/WiseOwl.Cobol.Compiler/Binding/Procedure/**` | — |
| reference resolution (`reference-resolution`) | `src/WiseOwl.Cobol.Compiler/Binding/ReferenceResolver*.cs` `src/WiseOwl.Cobol.Compiler/Binding/{CounterResolver,NameResolution,RefModBinder,SubscriptBinder,PositionBinder,WrittenListReader,ObjectPropertyResolver}.cs` `src/WiseOwl.Cobol.Compiler/Binding/RefResolution.cs` `src/WiseOwl.Cobol.Compiler/Binding/QualifiedNameClasses.cs` `src/WiseOwl.Cobol.Compiler/Binding/EcNameResolution.cs` `src/WiseOwl.Cobol.Compiler/Binding/ReportGroupResolution.cs` `src/WiseOwl.Cobol.Compiler/Binding/NameTables/**` | — |
| validation and edition gating (`validation`) | `src/WiseOwl.Cobol.Compiler/Validation/**` `src/WiseOwl.Cobol.Compiler/Binding/Validation/**` | — |
| lowering and the bound tree (`bound-tree`) | `src/WiseOwl.Cobol.Compiler/Binding/Bound/**` `src/WiseOwl.Cobol.Compiler.SourceGen/BoundVisitorGenerator.cs` `src/WiseOwl.Cobol.Compiler.SourceGen/EmitNodeGenerator.cs` `src/WiseOwl.Cobol.Compiler.SourceGen/*.csproj` | — |
| Roslyn code generation (`codegen`) | `src/WiseOwl.Cobol.Lowering/**` `src/WiseOwl.Cobol.Backend.CSharp/**` `src/WiseOwl.Cobol.Compiler/Backend/**` `src/WiseOwl.Cobol.Compiler/*.{cs,csproj}` | — |
| CIL code generation (the lowering, the SRM and Cecil writers) (`cil-codegen`) | `src/WiseOwl.Cobol.Backend.Cil/**` `src/WiseOwl.Cobol.Backend.Cil.Srm/**` `src/WiseOwl.Cobol.Backend.Cil.Cecil/**` `src/WiseOwl.Cobol.Compiler.SourceGen/RuntimeMembersGenerator.cs` `src/WiseOwl.Cobol.Compiler.SourceGen/RuntimeRefsRenderer.cs` `src/WiseOwl.Cobol.Compiler.SourceGen/CatalogSignature.cs` | — |
| OO (`oo`) | `src/WiseOwl.Cobol.Compiler/Oo/**` `src/WiseOwl.Cobol.Compiler/Binding/Oo*.cs` `src/WiseOwl.Cobol.Compiler/Binding/Prototype*.cs` | — |
| runtime values and numerics (`runtime-values`) | `src/WiseOwl.Cobol.Runtime/{Values,Intrinsics,Verbs}/**` `src/WiseOwl.Cobol.Runtime/*.{cs,csproj}` | — |
| runtime collation, Unicode and globalization (`runtime-text`) | `src/WiseOwl.Cobol.Runtime/{Collation,Unicode,Globalization}/**` | — |
| runtime I/O (`runtime-io`) | `src/WiseOwl.Cobol.Runtime/IO/**` `src/WiseOwl.Cobol.Runtime/Communication/**` `src/WiseOwl.Cobol.Runtime/Messaging/**` `src/WiseOwl.Cobol.Runtime/Mcs/**` `src/WiseOwl.Cobol.Runtime/Interop/**` | — |
| runtime control and exceptions (`runtime-control`) | `src/WiseOwl.Cobol.Runtime/{Control,Exceptions,Repository}/**` | — |
| editions and diagnostics (`editions-diagnostics`) | `src/WiseOwl.Cobol.Editions/**` `src/WiseOwl.Cobol.Frontend/Diagnostics/**` `src/WiseOwl.Cobol.Analyzers/**` | — |
| the source listing (`listing`) | `src/WiseOwl.Cobol.Listing/**` `src/WiseOwl.Cobol.Compiler/Listing/**` `src/WiseOwl.Cobol.Compiler/Symbols/**` | — |
| CLI (`cli`) | `src/WiseOwl.Cobol.Cli/**` | — |
| tests, scripts and CI (`tests-scripts-ci`) | `tests/**` `scripts/**` `tools/**` `.github/**` `.claude/**` `*.ps1` `Directory.*.props` `WiseOwl.Cobol.sln` | — |

Under review: `src/**/*.{cs,g4,ps1,csproj}`, `tests/**/*.{cs,csproj,props,py,ps1,sh}`, `scripts/**/*.{py,ps1,sh,js,mjs,cs,yml}`, `tools/**/*.{cs,csproj,targets,sh,py,ps1}`, `.github/**/*.yml`, `.claude/**/*.{py,js,ps1}`, `.claude/agents/*.md`, `*.ps1`, `Directory.*.props`, `WiseOwl.Cobol.sln`. Left out: `**/*.{g.cs,g.i.cs,Designer.cs}` (generated, by the census rule `generated`; reviewed through its generator); `**/Generated/**` (a build output, the ANTLR parser, never committed); `**/obj/**` (a build output); `tools/claude-skills/**` (the pinned public-skills submodule, BrentRector/claude-skills, reviewed in its own repository).
<!-- r2-subsystems:end -->
- **Shards a reviewer can read whole**. Each subsystem is cut by path into balanced shards of at most 6,000
  physical lines at the pin (the census `lines` column is per type, and a partial type's files fall in different
  shards, so only a file-level size adds up); a single larger file is its own shard. A shard (or a resumed pair's unread remainder)
  over 4,000 lines gets two finders that start from opposite ends (base `review` Scale: audit) and meet in the middle:
  each skips a file any finder of its pair has marked read. Every finder records a `read` line for each file it read
  WHOLE; the workflow diffs the union against the shard's files and sends a finisher to exactly the remainder (twice
  at most), and a pair still missing a file is reported INCOMPLETE.
- **The census and member index of the pin**. The fleet reads one pinned commit, and its census record and
  member index are recorded at that commit first (`census.py --commit`, `member_index.py --record`); every reviewer
  cites the record of the tree it reads, and the shards and inputs are computed from it.
- **Mechanical inputs, once**. `scripts/arch/r2_inputs.py --pin <tree> --out <dir>` runs the semgrep
  invariants, the analyzers at `AnalysisLevel=latest-all` (one C# project at a time in a detached worktree of the pin,
  each cached; `--projects` measures some now, and a shard's input is written once the projects holding its files
  are measured, because csc on `WiseOwl.Cobol.Compiler` with every rule on runs past 2,000 CPU-seconds and 28 GB while
  the leaf projects take under a minute), the drift-rule query
  per file and the open-notes scan ONCE, caches each step under the KEY it was made for (the pin, the step's version,
  the rule table; a step cached under another key is recomputed, never reused), and writes one self-contained input
  per shard: its files
  and lines, those facts filtered to its files, the census rows for it (god classes, unreachable and test-only
  families, folder/namespace disagreements, clone families touching it) and the measured namespace edges of its
  namespaces. **Duplication** is ONE whole-codebase pass over the census clone report (every family, each copy
  mapped to its shard, a cross-shard family one finding), plus each shard's "two mechanisms, one rule in two places"
  lens. **Performance** gets the R0 baseline record and `perf_baseline.py --against`; a claim without a measurement
  on the pin (a row of the baseline, or a count at a stated input size read from the pinned code; a reviewer builds
  nothing) is a lead. **Modern C#** is analyzer-first: a finding is one analyzer rule (`wave_kind: modernize`,
  `analyzer_rule`), and a point without a rule id is a lead. `AnalysisLevel=latest-all` turns on the CA rules
  only, so the analyzer tree's `.globalconfig` raises the IDE and SYSLIB rules of §5.5's features to warning; the
  feature-to-rule table (`MODERN_RULES` in `r2_inputs.py`, carried in every shard input) is the one place that mapping
  is written, and a feature with no rule (extension members, `params` spans, frozen collections, `required`) is a lead.
- **The workflow** is `.claude/skills/workstream/templates/wf_r2_review.js` (`check_practices.py` holds its required
  parts; `scripts/arch/test_wf_r2_review.mjs` dry-runs every arm with stubbed agents). Every agent is the read-only
  role `cobol-reviewer` (Opus, effort high, 120 turns, the read-only hook, the bar; N1). It records one JSON line
  per decision the moment it decides, through ONE tool that owns the format: `r2_collect.py --append <file>
  '<json>'` validates the record as the collector will (and refuses it with the reason, so the agent fixes it in
  context), into its own checkpoint file `review-<shard>--<dimension>--f<k>.jsonl`, `null-<pair>.jsonl` or
  `refute-<pair>--c<j>--<lens>.jsonl`; `r2_collect.py --status <batch dir> <pair>` tells it what its PAIR has decided
  (the files any finder read, every finding on disk, the decisions per lens, the next finding number), and it skips
  that. **Resume is from disk, per pair** (a workflow that planned from what agents RETURNED would re-read a finisher's files on a relaunch, never run the
  finisher again, leave its findings unverified and re-decide findings whose skeptic chunks had moved). **The launch is a file** (a Workflow script cannot read one, and a relaunch state is too large to transcribe by hand). Every launch, the first included,
  is `<batch dir>\launch.js`, which `r2_collect.py --out <batch dir> --launch` writes: the template with its one plan
  line (`const A = args`) replaced by the PLAN it built from disk, and the operator's whole call is
  `Workflow({scriptPath: "<batch dir>\\launch.js"})` with no args, whatever the batch's progress. The plan holds one
  entry per pair with work left — the files no finder has read, with their lines, the finder number reached, the
  findings on disk (a count) and, per lens, the findings no skeptic has decided — so it is O(undecided pairs and
  findings): a decided pair is not in it at all. The template run directly has no plan and refuses to start, and a
  refused launch (below) removes any earlier launch.js, so a stale plan is never launched. The workflow plans each
  pair from its entry: finders only for the unread files, each new agent under a new finder number, a finisher after
  any agent that returned nothing (only an agent can read the disk), skeptics for the findings the plan lists
  undecided under their lens plus the findings this launch's agents wrote (told apart by their finder number). Width:
  eight agents at once across every stage; a stop file (the owner's `scratch\STOP` or the fleet's `scratch\STOP-r2`)
  ends the batch after the agent that saw it.
- **Verification**. Every finding is attacked by three skeptics with distinct lenses — the site (real, current,
  not already a note), the rule (it applies, the target agrees with §8, the wave kind and severity), the scenario (it
  occurs; the measurement; a defect is a spec defect) — in chunks of four findings per transcript. A finding stands
  when two of the three fail to refute it, and takes the corrections of the skeptics that upheld it, each only for
  the fields its lens judged (site: files, sites, members, the existing note; rule: design reference, wave kind,
  severity; scenario: measurement, harm, clauses), validated again after. A pair that found NOTHING is examined by an agent that tries to find what
  the finders missed, and a null result is accepted only when the pair is complete and examined.
- **Every finding carries** its id, kind (finding · lead · defect), title, the rule it breaks, a concrete
  scenario, the target, the repository-relative `files` (each must exist in the pin), the exact `sites`, the
  `members` a wave would move or change, the `census_ids` it rests on, its `design_ref` (§8.x, or the PBnnnn that
  already plans it), its wave kind (extract · unify · move-and-rename · data-ize · delete · modernize · a
  defect for the fix lane, with its harm and its `spec_refs` — the clause and its words, each run through
  `cite.py`'s check at collection, so a defect note's `spec_refs:` holds only checked clauses), calibrated severity
  (Critical · Warning · Suggestion; long-lived, high consequence; Critical files as MAJOR, the register reserving
  BLOCKER for an adjudicated severe wrong answer), `existing_note` and `owner_question`.
- **Deciding and filing.** `scripts/arch/r2_collect.py --out <batch dir>` reads the JSON lines FROM DISK (never the
  workflow's return) and decides each finding (upheld · refuted · unverified · lead · invalid · already tracked;
  two records under one id are invalid, never last-wins), each pair's completeness and each null, and says COMPLETE
  or LAUNCH NEEDED. **One mechanism, one note** (two finders can read the whole shard, and five dimensions read each shard, so one mechanism can be found several times):
  upheld findings are one mechanism, whichever finder, pair or dimension found them, only when they are of the same
  wave kind, name mostly the same members (the exact member names, at least half of either's; a shared code site, or a
  type and one of its members, is not a shared mechanism) and say the same thing (their rule and
  target share words); a finding joins a group only when it matches every finding in it, and the most specific record
  is its primary. A note an earlier batch filed absorbs a new finding by the same test, never by a site or a type, and a
  finding the test matches to a closed note is named with that note in the filer's report, not dropped unseen.
  `python scripts/arch/file_census_notes.py --r2 <batch dir>/collected.json` refuses a batch that is not COMPLETE
  (an unverified duplicate upheld later would become a second note) and files every upheld MECHANISM as one note in
  the **`PB1754` cluster** (the planner's `--cluster PB1754` reads it), carrying every id and an "Also found as"
  line per merged provenance; a mechanism an earlier batch filed takes the new ids on that note instead:
  `kind: analysis` for a restructuring finding, `kind: defect` for a defect the fleet hands the fix lane, its sites as
  backticked paths each followed by a parenthesis of its members, each in a code span (the form `work.py`'s site
  reader takes a member from; a symbol the file does not declare, or a file with no symbol, claims the file whole with
  `(whole: why)`) and its members as the `**Moves or changes:**` line, so `fix_clusters.py`, the member index and
  `plan_wave.py` compute the wave's file set (§8.7) rather than anyone listing it. Ids come from `alloc.py`; the
  finding ids on the note's `r2_ids:` line (and its `r2_members:`) make a re-run file only what is new; a path the
  committed tree does not have is refused as stale.
- **Sizing a batch**. A batch launched with no estimate can exhaust the session window with its finders paid and nothing
  decided. `scripts/arch/r2_cost.py` is the one estimator: a plan's work is the
  unread shard lines per dimension, the undecided lens verdicts, the verdicts the unread lines are expected to need,
  the unexamined nulls and the clone pass, priced at rates pooled from every batch recorded in `model_rules.json`
  `cost.r2.batches`. Each record is `r2_cost.py --measure <batch dir> <its Workflow runs' subagent dirs>`, the counted
  tokens (the kinds `budget.py` counts) of every agent transcript by kind; the recorded batches give
  90.3 tokens per shard line per dimension, 29,330 per lens verdict and 0.00128 findings per line (29.4 M and 52.5 M
  counted tokens for 36 and 65 pairs: about 0.8 M a pair, so a session window holds about 40 pairs). Tokens become weekly points at the Opus rate (every reviewer is
  Opus) and session points at `session_pct_per_weekly_pct`. The room is `budget.py`'s for the running account: the
  session's soft stop less what it has spent less `--session-reserve` (what the orchestrator loop running beside the
  batch will spend), and the week's headroom of the allowance in force (borrow 0, kb/Work PB5357, unless the owner's
  grant recorded for the account is in force: DESIGN-landing-pipeline.md section 9.5). `r2_inputs.py --batch` REFUSES a batch that cannot finish in that room,
  writes nothing, and prints the estimate with the batches to write instead (`<label>a`, `<label>b`, ...: the
  shards packed in the order given, the first part into the room left now, each later one into one fresh session
  window while the week has room, the rest after the weekly reset; a shard is never split). `r2_collect.py --launch`
  sizes every launch the same way at the moment it is made and refuses one that does not fit, naming its parts as
  `--launch --shards ...`, one call each. A batch then always finishes inside one window, and each finished batch is
  filed on its own.
- **Running a batch** (MANDATORY-PRACTICES O8, N7): write its args with `r2_inputs.py --out <dir> --batch <label>
  --shards <ids>` (the SMALL shards first, so the shape is measured before binding's 76,000 lines), which sizes it
  as above; `r2_collect.py --out <batch dir> --launch`, then `Workflow({scriptPath: "<batch dir>\\launch.js"})`;
  start `tools/claude-skills/skills/agent-fleet/references/stall_watch.py <its transcript dir>` beside it; after it
  ends (or stops), `r2_collect.py --out <batch dir>` decides it, and while it says LAUNCH NEEDED, `--launch` again and
  launch the launch.js it rewrites; file once it says COMPLETE, then append the batch's `r2_cost.py --measure` record
  to `model_rules.json`.
- **Dimensions:** the four of `PROMPT.md` §4 (architecture · full code · performance · duplication and efficiency),
  plus modern-C# conformance (§5.5). Their criteria are written once, in `.claude/skills/review/SKILL.md`, the base
  skill's `references/dimensions.md` and §5; the workflow adds only each batch's inputs.
- **When:** after R1's approval, between fix-lane trains under the file-set partition (§2; R69 §2 as the
  owner amended it): the fleet writes findings, never code, so it collides with no train. Authority:
  R1's approval ("Yes, approve and land"), this section, and the standing Workflow opt-in
  (kb/Work R49).

### R3 — Restructuring waves (behavior-neutral, one mechanism each)
Rolling waves, one mechanism per implementer. Each wave is one of:
- **Extract** (a responsibility out of a god class);
- **Unify** (a duplicate family into one rule in one place);
- **Move and rename** (layout, namespaces, file and type names, with EVERY caller changed in the same change, and no
  alias, forwarder or shim: CLAUDE.md rule 4);
- **Data-ize** (code that is a table becomes data plus a generator or loader);
- **Delete** (a census-measured dead member, type, file, script, doc or scaffold, removed with every caller and
  the drift test that pinned it; the wave records HOW the item was measured dead; a deletion that changes behavior
  is a `kind: defect` note for the fix lane, never a deletion). Owner mandate R69 §3.

**Order.** Leaves first: runtime values, then editions, then the front end, then binding, then code generation.
Each move then has a stable base, and renames land before extractions in the same area, so extraction diffs stay
readable. "Leaves first" is the ORDER the planner prefers, never a gate: every R3 wave runs between fix-lane trains
once R1 is approved, held only while running work edits a member of a file it edits (the file-set partition, §8.7; there is no hold on binding and code-generation restructuring).

**Every wave:**
- proves the §4 contract;
- adds or extends the drift test that keeps its new boundary true;
- updates the design docs it changes (CLAUDE.md rule 6).

### Who does what (R69 §4)
- **Mythos** (the family's newest Mythos or Fable model id, looked up at dispatch and recorded in that brief, never an id carried over from an earlier brief or this document (MANDATORY-PRACTICES P1; owner decision: every model family runs at its latest version); Fable-tier price): R1's author and a second
  adversarial round only if the Opus refuter cannot break the design; explicit owner approval per dispatch, never a
  default.
- **Opus**: R0 tooling, the R1 refuter, the R2 refuter of a split verdict (the R2 finders, completeness passes, null examiners and lens skeptics run on Sonnet; see DESIGN-orchestrator-loop.md section 17.5), extract and unify waves, landers and refuters;
  `model_rules.json` routes `^architecture` and `^build/(ci|legacy)` to it.
- **Sonnet**: census re-runs, the prose and register sweeps, move-and-rename and analyzer waves driven by a Roslyn
  rewriter or a code fix, Delete waves whose items the census measured dead. The §4 oracle proves a mechanical
  wave; the model does not. A Sonnet agent that meets a judgment returns `NEEDS-OPUS`.
- Review waves are planned from the `PB1754` cluster like any campaign (kb/Work 
  `DESIGN-orchestrator-loop.md` section 9.1): `plan_wave.py --cluster PB1754`, or `orchestrate.ps1 -Cluster PB1754`.

### R4 — Modernization (mechanical, analyzer-driven)
Per §5.5: language-version and SDK upgrade first, then one analyzer rule per wave applied with its code fix or a
`roslyn-analysis` rewriter across the whole tree, each wave behavior-neutral by §4.

### R5 — Close
- The full battery, the GnuCOBOL differential and the NIST run.
- The performance re-measure against the R0 baseline (a regression is a finding).
- Docs: `DESIGN.md`, `DOC_INDEX.md` and this document's status (the drift-rule index is a rendered view,
  `scripts/rendered_views.py`, never committed).
- The architecture drift tests stay in the suite, so the structure stays true after the review.

## 4. The behavior-neutrality contract (every R3 and R4 wave)

A refactor is proven neutral by ALL of these, compared case by case, never by totals:
1. **Emitted C#.** Every program the suites compile (the corpus, NIST and the version-matrix samples) emits C#
   byte-identical to the baseline's, or each difference is a listed, explained, output-irrelevant change (a
   renamed runtime helper). The capture is recorded in R0.
2. **Diagnostics.** Every negative fixture and every diagnostic golden produces the same codes, severities,
   positions and messages.
3. **Tokens and parse trees**, for any grammar or lexer change: the token-stream differential that M6 used (type,
   channel, offsets, line, column, text and final mode) plus a parse-tree shape differential.
4. **Program output.** The whole-population gate (Conformance, Unit, Characterization), the Linux gate, and CI.
5. **Performance** not worse than the R0 baseline beyond noise, with conditions recorded:
   `python scripts/arch/perf_baseline.py --against docs/rearchitecture/evidence/perf-baseline/<R0 record>.md`. A row
   slower than its band (the script's docstring states the band) is a REGRESSION and a finding; a row the run does not
   produce is a red too. No test asserts a time: the record is compared, never a stopwatch.

### 4.1 The oracle of items 1 and 2

**What is captured is a manifest of hashes, and NOTHING IS COMMITTED.** A capture writes
`TestResults/arch-oracle/<commit12>/` (gitignored): `manifest.json`, one line per case with the SHA-256 of its
emitted C# (null when the backend never ran) and of its diagnostic stream, beside the blobs themselves (`<id>.g.cs`,
`<id>.diag.txt`), so a difference is diffed locally. Each line also holds two hashes of the SAME compile (kb/Work PB6856, plan r2
W1-10; null when the compile made none, hash only, no blob): the `TreeHash`, the SHA-256 of the emit tree's canonical dump
(`EmitTreeDump`, read from the `<out>.tree.txt` the oracle's cold compile asks the C# back end for), and the `RoslynIlHash`, the
SHA-256 of `IlDecodedView` (`tests/_shared/IlDecodedView.cs`) of the assembly it wrote, without the PDB and without the MVID the view
never renders. The compiled-program store is not involved: the oracle never reads it, so it carries neither hash and its
entry layout is unchanged. Two captures of one commit are identical (below), so a capture
is a pure function of its commit and the baseline of a comparison is the capture of the change's own BASE commit,
made on demand. No manifest is committed under `docs/rearchitecture/evidence/arch-oracle/`: GitHub's merge queue builds each pull request
into a tree no branch recorded (its group sits on every group queued ahead of it). A committed record cannot describe a
tree that only the queue builds; a capture of a commit can be made whenever it is needed.

**The population is the suites' own, by construction.** The cases and their compiles live in the Conformance
assembly (`tests/WiseOwl.Cobol.Tests.Conformance/ArchOracle.cs`), beside the theory families they mirror. Each case comes
from a `[PartitionedRowSource]` row member and is compiled through the same option builder or harness path its
theory calls (`ConformanceCorpus.PositiveOptions` and `NegativeCase`, `CorpusManifest.CompileOptions`,
`EditionHarness.CompileStaged` and `CompileNistObserved`), so a golden added to a manifest is captured with no edit.
The cases are:
- `corpus/<edition>/<name>`: each enabled positive golden at its edition directory's edition.
- `negative/<name>`: one per fixture, every edition its `*> reject-at:` header names, folded into one stream.
- `nist/<name>`: each green or divergent CCVS program at the golden run's edition (85), plus the chain predecessors
  its run compiles first.
- `nist-continuity/<name>@<edition>`: the INV-1 cells, check-only, permissive then strict.
- `matrix/<construct>@<edition>[+permissive]`: every compile the version-matrix theories perform. The obsolete
  theory's strict compiles are the strict matrix cells, so they count once.
- `optword/<format>/<unit>`: each subset spelling of a format's optional words, as `OptionalWordSubsetDriftTests`
  compiles it, named by the spelling's PROGRAM-ID (one case per spelling).

The characterization corpus is not enrolled. It is already a byte-for-byte emitted-C# and diagnostic snapshot
oracle of its own (`EmittedCSharpSnapshotTests`, `DiagnosticSnapshotTests`). Programs written inline in test
classes are not enumerable from a row source and are covered by item 4 alone.

**A diagnostic stream** is the outcome, the compile-time DISPLAY output, every error and warning in the order the
driver produced them (code, severity, line, column and message, as the driver formats them), and whether the
compilation read the compile clock. **Portability:** the repository root and each scratch directory are written
`<repo>` and `<scratch>` with forward slashes, line endings are LF, and a compilation that read the compile clock has
its WHEN-COMPILED stamp masked. The capture also runs with every `COBOL*` variable scrubbed, the compiled-program
cache off (the oracle observes the compiler, never a stored result; its `digests` verb, the program differential's capture,
alone goes through the store, DESIGN-test-build-ci.md section 3.14.13), and the repository root as its working
directory. Two captures of one commit are therefore identical, and so are the Windows and Linux captures of it: a
COPY text found by a case-insensitive probe is named by the file's own directory-entry spelling
(`CompilationInputs.LocateFile`, so `K1FDA.cpy` on both), and the manifest records no platform.

**Commands.** A wave runs `python scripts/arch/compare_oracle.py [--base REV]`. It captures the baseline, the
change's base commit (default: the merge base of HEAD and origin/main), by running THAT commit's own
`capture_oracle.py` in a detached worktree of it (its host, its population), and keeps the capture under
`TestResults/arch-oracle/<commit12>/`, where a later comparison against the same base finds it; then it captures the
current tree and compares the two case by case, printing `CSHARP`, `DIAGNOSTICS`, `ADDED` or `REMOVED` per case and
the verdict line `=== ARCH-ORACLE: IDENTICAL|DIFFERENT …`. A capture made before the two hashes existed holds only the first two
columns, and only the columns both captures hold are compared. `--diff` adds a unified diff of each differing case from
the two captures' blobs. Two existing captures compare as
`compare_oracle.py <baseline manifest.json> <new manifest.json>`. The wave's DEVLOG entry shows the IDENTICAL line or
explains every listed case; a fix-lane landing, which legitimately changes emitted C#, records nothing.

**`--presentation`: the presentation re-base package's proof (kb/Work PB6856).** A reviewed change to the C# text with nothing else in
it re-bases the `.g.cs` hashes, and is neutral exactly when Roslyn compiles the old and the new text to one IL. With
`compare_oracle.py --presentation` a case whose C# differs and whose `TreeHash` and `RoslynIlHash` are unchanged is printed
`PRESENTATION <id>` and accepted (verdict `=== ARCH-ORACLE: PRESENTATION-ONLY …`, exit 0); a changed diagnostic, tree or IL is still a
difference (`DIAGNOSTICS`, `TREE`, `IL`), and a baseline with no hashes is exit 2. The IL is the proof, so a case whose `RoslynIlHash`
is not a SHA-256 on both sides (null: no assembly was written) is reported `CSHARP`, never accepted; a compilation that read the
compile clock has a real IL hash, its WHEN-COMPILED stamp masked in the decoded view as in the C# text and the tree. The sequence points are not hashed: they follow the
text's layout, which a presentation change moves. The host process is
`tests/WiseOwl.Cobol.ArchOracle`, a member of the solution that holds no logic of its own.

**`--conversion`: a family conversion package's proof (kb/Work PB6871).** A package that turns a family's statements into emit-tree nodes moves
the tree by definition and may move the C# text (rule B2 prints an explicit cast where the text converted implicitly); it is neutral exactly
when the IL and the diagnostics are unchanged. With `compare_oracle.py --conversion` a case whose `CSHARP` and/or `TREE` differ, whose
diagnostics are equal and whose `RoslynIlHash` is a SHA-256 on both sides and equal is printed `CONVERTED <id>` and accepted (verdict
`=== ARCH-ORACLE: CONVERSION …`, exit 0); a case that differs in nothing is identical and unlisted. A changed diagnostic stream or IL is still
`DIAGNOSTICS`/`IL`, and a moved case with no real IL hash on both sides (null, a placeholder) is printed `NOIL <id>` and is a difference: with no
IL there is nothing to prove the move neutral. The package names what it converted (`--conversion --families Move`, comma-separated `EmitFamily`
names, required): the capture host writes the families that built a node of each case's tree (`<out>.families.txt` beside the `.tree.txt`, the
seventh column of `cases.tsv`, from `EmitCensus`), and a case whose tree moved with no node of the named families is printed `NOFAMILY <id>` and is
a difference, so a tree that moved for another reason cannot hide in the count. The families column is metadata, never an observation: only the four observed columns decide IDENTICAL or DIFFERENT, in every mode. A baseline
without the hashes, or a new capture without the families column, is exit 2. What the column does not prove is that every moved statement is
of the named family: the base tree holds an unconverted family's statements as recorded text with no origin, so a masked-tree comparison cannot
name which text became a node (the IL equality is the neutrality proof; kb/Work PB6884, owned by PB6838's P3/P4, closes it once the recording is gone and every statement is a node with an origin). The option excludes `--presentation` and `--parse`.

**Drift.** `ArchOracleDriftTests` holds every `[PartitionedRowSource]` of the Conformance assembly enrolled, every
non-sentinel row a case, no two rows one case, and an observation free of machine paths and the clock. It pins the
enumerator; no capture is committed for it to pin (`landing_rules.py --self-test` keeps it so).

### 4.2 The oracle of item 3: tokens and parse trees

**The oracle of every grammar and lexer wave**, and the same shape as §4.1: a capture is a manifest of hashes beside
its blobs under `TestResults/arch-oracle-parse/<commit12>/` (gitignored), a pure function of its commit, and the
baseline of a comparison is the capture of the change's own base commit. Nothing is committed.

**The population is §4.1's, by construction.** It is the second observation of each `ArchOracle` case: the host's
`parse` verb compiles every case exactly as the `capture` verb does (the same row sources, option builders and
scratch directories), with `ParseReadings` (`tests/WiseOwl.Cobol.Tests.Conformance/ParseReadings.cs`) set as the
compile's reading observer. So a golden added to a manifest is observed with no edit, and `ArchOracleDriftTests`
pins the population for both kinds. The inputs observed are every reading the compile makes, never only the
whole-group parse: every reading of COBOL text takes its lexer, its stream and its parser from `CobolTokenStream`
(`TokenStreamPreparationDriftTests`), and the three calls there report to `IReadingObserver`
(`src/WiseOwl.Cobol.Frontend/Parsing/IReadingObserver.cs`), an `AsyncLocal` that only the observing compile sets. A
product compile has none and pays one read of it per lexer, stream and parser. The one reading left unobserved is the
keyword probe (`CobolKeywordTokens.LexProbe`): the process memoizes its answer, so observing it would make a case's
observation depend on which case asked first (`IReadingObserver.Unobserved`).

**An observation** is two texts. *Tokens*: one section per stream a reading prepared, in order, written when
`CobolTokenStream.Prepare` returns it: each token's index, type, channel, start and stop offsets, line, column and
quoted text, then each error the reading's last lexer reported and the mode and mode stack that lexer ended in (the
form the replay compares). *Trees*: one section per parse any parser ran, in order, written when its
outermost rule exits: the rule, then either `SLL bailed at @<token>` (the speculative SLL pass of the whole-group
parse, whose partial tree is discarded) or the syntax-error count and the tree's SHAPE, one node a line indented by
depth: a rule by its name (and its alternative's label, `#Label`), a terminal as `TYPE@index`, an error node as
`!TYPE@index`. The shape holds no text, because the tokens carry it. A tree over a token list no reading prepared,
such as a parameterized class's expansion or a copy of the stream, still names each terminal's type. Each blob is
gzipped (`<id>.tokens.txt.gz`, `<id>.trees.txt.gz`); the hashes are of the text.

**Commands.** `python scripts/arch/compare_oracle.py --parse [--base REV] [--diff]` captures the base with that
commit's own `capture_oracle.py --parse` in a detached worktree, captures the current tree, and prints `TOKENS` or
`TREES` per differing case (`ADDED`, `REMOVED` as in §4.1), then the verdict line
`=== PARSE-ORACLE: IDENTICAL|DIFFERENT …`. `--diff` adds the unified diff of each differing blob. A grammar or
lexer wave's DEVLOG entry shows the IDENTICAL line or explains every listed case. A base older than the parse oracle has no
`--parse` and is refused (exit 2). A capture at a different job count is IDENTICAL. A planted grammar change
(`PROGRAM_ID DOT` → `PROGRAM_ID plantDot`, `plantDot: DOT`) shows `TREES` and no `TOKENS` on every case, each diff
showing the new node.

**Drift.** `ParseOracleDriftTests` checks five things. A directive's fragment reading is observed beside the
whole-group parse. A memoized probe is observed as no reading. Two observations of a positive golden, a refusal, a
NIST program and a matrix cell are identical and name no machine path. Every section is well formed: a stream ends
at EOF and is followed by its lexer errors and its mode, and a tree's depth grows one level at a time. A lexer error
is observed with its stream. `scripts/selftests/arch/compare_oracle/` covers the two kinds' comparison. Like §4.1,
it pins the enumerator and the observation, and no capture is committed for it to pin.

## 5. Standards applied

### 5.1 Architecture
Single responsibility per type; clean phase boundaries (no C# text in a bound node, no semantics in a renderer);
dependency direction enforced by test; one mechanism per job; explicit registries over reflection discovery;
composition over deep inheritance; closed hierarchies with exhaustive switches.

### 5.2 Duplication
Clone families by structure, not text: `roslyn-analysis` type-2 detection. Duplicate RULES matter as much as
duplicate code (one rule in one place); parallel mechanisms are the anti-pattern.

### 5.3 Layout and naming
Folder equals namespace; one type per file; names state the responsibility (no `Helper`, `Utils` or `Manager`
without a noun that says what); a partial type splits only along named concerns.

### 5.4 Review technique
- Parallel dimension agents with adversarial verification (`review`).
- Mechanical checks before judgment: semgrep invariants, analyzers at `latest-all`, and the drift-rule query.
- Calibrated severity.
- A sibling sweep for every confirmed finding (`variant-analysis`).
- A measured, not deduced, premise for every performance claim (`performance-diagnosis`).

### 5.5 .NET and C#
- **Today:** `net11.0`, C# 15 (`LangVersion` 15); `global.json` pins SDK 11.0.100 with `latestMinor` roll-forward.
- **Target: the latest STABLE .NET and its C# at the time R4 runs.** If .NET 11 is GA by then (its usual November
  release), that is `net11.0` with C# 15. Moving to a preview SDK is an owner decision (kb/Work PB1754), never a default.
- **The one named exception:** `WiseOwl.Cobol.Compiler.SourceGen` targets `netstandard2.0` because Roslyn hosts
  generators on it. That is a real consumer, and it stays.
- **Features applied analyzer-first** (`brent-tools:dotnet-engineering`, "Modernizing an existing codebase"):
  - primary constructors; collection expressions; the `field` keyword;
  - extension members (C# 14); `System.Threading.Lock`;
  - `params` spans; frozen collections for static tables;
  - `[GeneratedRegex]`; span-based parsing on hot paths;
  - `required` members; pattern matching over type tests.
  Each is one R4 wave, and each is kept only if the §4 contract and the performance baseline hold.

**.NET 11 and C# 15** (owner decision):
1. **C# 15 `closed` hierarchies: adopted** (owner decision, kb/Work PB6168; §8.5). The C# 15 features were evaluated
   against this codebase that day. `closed` gives the bound tree and the binding model's hierarchies compile-time
   exhaustive switches with no change to the generator. Union types are a candidate only for a sum whose cases share no
   base type. Collection-expression arguments, extension indexers, labeled `break`/`continue` and non-virtual static
   interface members were measured as giving this code nothing, and memory safety is preview only.
2. **.NET 11 JIT improvements**, for the compiler's own throughput and for the generated programs.
   - They are adopted only on a MEASURED gain: re-run the R0 performance baseline (the whole-population gate time
     and the compile-throughput benchmark) on net11.0 against net10.0, with conditions recorded
     (`brent-tools:performance-diagnosis`).
   - A regression blocks the upgrade, however the release notes describe it.

**Analyzer rules decided once, with no wave:**
- **CA1062 (validate arguments of public methods) is off** in `src/.editorconfig` for every product assembly.
 `Nullable=enable` is the null contract: the compiler checks every caller of a non-nullable
  parameter, and a parameter that may really be null is annotated instead. A `ThrowIfNull` guard would be a second,
  run-time null mechanism on hot paths, so no R4 wave applies the rule's code fix. Whether a flagged member should be
  public at all is a separate visibility question.

**Considered and set aside** (measured):
- **Runtime-native async.** Only 2 files of the current compiler use `async`/`await`, so there is little to gain.
- **NativeAOT for the CLI.** The compiler runs Roslyn in-process and loads the assemblies it emits, and NativeAOT
  supports neither. AOT-publishing a compiled COBOL program would be a separate feature, not part of this review.
- **SIMD for packed and zoned decimal.** Those bytes exist only at the file boundary, so it is only a candidate if
  profiling shows that codec is hot.

### 5.6 Tests, scripts and CI
Layout and duplication only. Test behavior is the oracle and is not rewritten, except to follow a renamed
production type. Scripts follow the same no-wrapper rule, and the same one-rule-in-one-place rule: a rule every script
needs is stated once per shell and the statements are held equal by a drift test (the interpreter every gate script
runs: `scripts/python-resolve.sh` and its PowerShell twin, `scripts/toolchain_audit.py`,
DESIGN-test-build-ci.md §3.14.11).

## 6. Risks
- **Merge conflicts with the fix lane.** A whole-codebase rename touches everything. Mitigation: §2's quiet lane,
  renames per subsystem in one wave, then an immediate landing.
- **A neutral-looking refactor that changes behavior** through static-state or registration order (the PB1708
  lesson). Mitigation: the §4 emitted-C# and diagnostic differentials, not only test results.
- **Scope creep into fixes.** Mitigation: a defect found is a note, fixed in the fix lane (§1).
- **The split start** (R69): an R3 or Delete wave in a subsystem a fix-lane train is also editing. Mitigation: the
  wave's brief declares its file set, checked against the in-flight trains' file sets before dispatch; a collision
  defers the wave, never the train.
- **Cost.** 17 subsystems cut into about 75 shards (`r2_subsystems.py`) × 5 dimensions of review agents, each
  finding with three skeptics, then tens of R3 waves. R2's findings set R3's real
  size, and the owner sees the estimate before R3 starts.

## 7. Owner decisions (tracked in PB1754, never here)
When to start; whether a preview .NET SDK is acceptable; whether project and assembly names may change (the NuGet id
`WiseOwl.COBOL` is public); and whether the tests/ layout is in R3's scope. **Decided:** the start is SPLIT as §2 states; the SDK question trails zero GAP; names may change; tests/ is in scope; the
legacy delete runs now; Delete is a wave kind; Mythos authors R1 under explicit approval; and the file-set partition of
§8.7 is the only gate between restructuring waves and fix-lane trains (no zero-GAP hold on binding and code-generation
waves or on the tests/ layout). Zero GAP stays v1.0's conformance half.

## 8. Target architecture (R1)

> **Status: approved by the owner** ("Yes, approve and land"). It is the design every R2–R5 wave executes against. Every claim about the code cites the R0 census record
> `docs/rearchitecture/evidence/arch-census/79a4b6c58bcae74f5b22964457b2c890a0b85ed4.json` (commit `79a4b6c58`;
> its findings file carries the `R0-nnnn` ids) by a field or an id, a `file:line`, or a number that record
> computes; a count the census does not yet compute is marked *text scan, provisional* and §8.2 makes the census compute
> it. Every claim about COBOL cites the standard through `cite.py --check`. The oracle (§4.1, against each wave's base) and
> the baseline (`perf-baseline/5259e660dc35`) bound every wave below. **This section holds shapes only**: the work
> (each wave's order, blockers and sites) is the `kb/Work` notes that cite it (CLAUDE.md rule 8).

What the census measured, in one line: 2,087 types (1,413 authored) in 6 product projects; 52 god-class candidates;
206 namespace-to-namespace edges across 34 authored namespaces; 9 clone families; 219 unreachable members in 71
families and 1 unreachable type; 266 test-only members in 64 families and 3 test-only types; 15 dead artifacts; 234
findings. They are filed as notes: the leaf findings as Delete, Move/rename and Unify notes, and the 52 god-class findings as Extract
notes (one per finding, in finding order, by `scripts/arch/file_census_notes.py --targets` from §8.3's shapes). The same
targets file, kept in the repository beside the record it refines
(`docs/rearchitecture/evidence/arch-census/targets/79a4b6c58bcae74f5b22964457b2c890a0b85ed4.json`), also names the later
steps of the seven designed extraction orders of §8.3 and the designed waves no census finding names (the removals of
§8.1's tolerated rows and the report models' parse-context extract they need, `BoundTree.cs`'s steps, the grammar regroup
of §8.4, the NumX re-model of §8.5, the four namespace-root flips of §8.2 and the drift test's landing, §8.1). The notes
are rendered from that file and never hand-edited (`--rerender` keeps them equal to it). The candidates of later census records
have a targets file of their own, of `designed` records only (§8.3 (14)–(24)). The 67 test-only findings are judged by the rule of §8.7.

### 8.1 Layers and allowed edges

**The layers, as the code is.** The plan's list (Editions → Frontend → syntax tree → Binding → bound tree →
Validation → Lowering → CodeGen → Runtime) is refined on three measured points. (1) **There is no lowering layer**:
`PIPELINE_DESIGN.md` D1 decided "no separate IR layer; the bound tree IS the model", `DESIGN-codegen-backend.md`
§2.3 made `Place` backend-neutral and structural, and the census has no namespace between the bound tree and code
generation; the lowering-shaped computations (`MoveClassifier`, `MoveOverlap`, `AccessPath`, `TableValuePlan`) are
bound-tree and model types, and each backend lowers privately. (2) **The runtime is a foundation, not the last
stage**: `WiseOwl.Cobol.Runtime` references no other project (census `projects`), and every compiler layer uses it —
`WiseOwl.Cobol.Frontend.Expressions → WiseOwl.Cobol.Runtime` 13 uses, `WiseOwl.Cobol.Binding → WiseOwl.Cobol.Runtime` 50,
`WiseOwl.Cobol.CodeGen → WiseOwl.Cobol.Runtime` 81 — because the one numeric and text law is written there once
(`CobolDec`, `CobolNames`, `CobolSpace`, `ExceptionCatalog` are the runtime types the front end names) and the
compiler folds constants with the same code the generated program runs; the editions layer joined them for
`CobolNames`, the Annex C fold its word tables are keyed by (the `["editions", "runtime"]` edge
below). (3) **The compiler's own layers are already
namespaces**: `WiseOwl.Cobol.Binding.Model` (147 types), `WiseOwl.Cobol.Binding.Bound` (263), the binders (`WiseOwl.Cobol.Binding`
229, `.Procedure` 101, `.Passes` 10, `.Validation` 4, `WiseOwl.Cobol.Compiler.Oo` 22), `WiseOwl.Cobol.Validation` (25),
`WiseOwl.Cobol.CodeGen` (77) and `.Emit` (17); the layering is enforced between them, and inside a layer the structure is
§8.3's concern. Within the front end, the ANTLR-generated parser and its hand-written superclass are one unit by
construction (`CobolParserCore.g4` names `superClass = CobolParserCoreBase`; the measured edges run both ways,
`Generated → Parsing` 2 and `Parsing → Generated` 40), so they are one layer with the compile-time expressions that
parse directive fragments (`Expressions → Parsing` 1, `Preprocessor → Expressions` 17).

**What the backend reads today, and what it may read.** `DESIGN-backend-abstraction.md` §1.1 (given, §8.6) lists what
a bound node MAY contain — resolved symbols ("References, not names"), a structural `Place`, categories and numeric
facts, literal values, neutral runtime-data strings and the control-flow shape — and neither a binder nor a parse
context is on that list. The input that crosses `CodeGenBackend` carries both today: `BoundCompilation` holds
`Core.CompilationUnitContext Tree` and `IReadOnlyDictionary<OoInterfaceSymbol, DataBinder> InterfaceData`
(`Binding/Model/BoundCompilation.cs:34,38`); each `BoundUnit` holds `Core.ProgramUnitContext Ctx`, `DataBinder Data`
and `ReferenceResolver Refs` (`Binding/Model/BoundUnit.cs:34,48-49`); `EmitContext` exposes `DataBinder Data`
(`Lowering/Emit/EmitCore.cs:19,34`), and `OoEmitter`, `ProgramEmitter` and `CSharpEmitter` call `BinderDriver`. (The emit-time
`Place` calls are not counted here: `UnitEmitters.Refs` and the emit-time `ResolveItem` calls do not exist: a `PlaceBuilder`
builds every item's `Place` at bind time into `BoundUnit.Places` and `OoClassUnit.Places`.) Those are the facts §8.1's refusals rest on (the leak is absent from
backend-abstraction §1.3's table), and the wave kind that removes them is an Extract
(§8.3 (1) and (4): the binder hands the backend an immutable `DataBindResult`, and `PlaceBuilder` moves to
`compiler.model` and runs at bind time), not a Move.

The layers, bottom up, (the §8.2 renames of the compiler and the front end have each namespace join its folder's layer, so the JSON block below is R1's
proposal in R1's names; the file below is keyed on the
names as they are at the time the test runs):

| # | Layer id | Namespaces (census `types` ids) | ISO anchor |
|---|---|---|---|
| 0 | `runtime` | `WiseOwl.Cobol.Runtime`, `.Collation`, `.Collation.Cache`, `.Collation.Cldr`, `.Collation.Locale`, `.Exceptions`, `.Globalization`, `.IO`, `.Unicode`, `.Unicode.Segmentation` | none: the standard defines no run-time library; its general rules assign duties to "the runtime system" (§2023:8.4.3.2.4 GR6b, "the runtime system attempts to locate the function being activated"), which this layer is part of. It is not a runtime module: "A runtime module results from compiling a compilation unit" (§2023:14.6.1), which is the emitted `Cobol.<S>` assembly |
| 1 | `editions` | `WiseOwl.Cobol.Editions`, `WiseOwl.Cobol.Editions.Diagnostics` | the editions' word lists (§2023:8.9, Reserved words) and the conformance criteria (§2023:4.2.1: "To conform to this Working Draft International Standard, an implementation of standard COBOL shall provide the required normative elements") |
| 2 | `frontend.common` | `WiseOwl.Cobol.Frontend.Common` (`WiseOwl.Cobol.Common` absorbed) | source text, spans, literals, compilation inputs |
| 3 | `frontend.diagnostics` | `WiseOwl.Cobol.Frontend.Diagnostics` | the front end's diagnostic bag; its severity is the one `DiagnosticSeverity` of `editions`, so a layer that writes a diagnostic's severity (the C# back end's Roslyn diagnostics, `backend.csharp → editions`) names that layer |
| 4 | `frontend.parse` | `WiseOwl.Cobol.Frontend.Parsing` (the generated parser's too, through `AntlrNamespace`; `.Generated` absorbed), `WiseOwl.Cobol.Frontend.Cst`, `WiseOwl.Cobol.Frontend.Expressions` | the compilation stage's syntax: lexer, parser, parse tree, compile-time expressions (§2023:7.1) |
| 5 | `frontend.preprocessor` | `WiseOwl.Cobol.Frontend.Preprocessor` | the text manipulation stage (§2023:7.1) |
| 6 | `frontend.pipeline` | `WiseOwl.Cobol.Frontend` | the front-end orchestrator |
| 7 | `compiler.model` | `WiseOwl.Cobol.Compiler.Binding.Model` | the compile-time facts: items, places, files, options, the bound unit; after §8.3 (1) and (4), `DataBindResult` and `PlaceBuilder` |
| 8 | `compiler.bound` | `WiseOwl.Cobol.Compiler.Binding.Bound` | the bound tree (the seven `[BoundNode]` roots and their leaves) |
| 9 | `compiler.binding` | `WiseOwl.Cobol.Compiler.Binding`, `.Binding.Procedure`, `.Binding.Procedure.Verbs`, `.Binding.Passes`, `.Binding.Repository`, `.Binding.Validation`, `.Binding.NameTables`, `WiseOwl.Cobol.Compiler.Oo` | data and procedure binding (§2023:10.3's source units; §13, §14); the symbol table and its name tables (`Binding/NameTables/`, namespace `.Binding.NameTables` since §8.3 (10) step 1; the ownership unit of the name rules) |
| 10 | `compiler.validation` | `WiseOwl.Cobol.Compiler.Validation` | the pre-bind syntax screens (`ValidationSchedule.Screen`, over the raw tree before the group is bound), the post-bind passes and the one edition gate |
| 11 | `backend.csharp` | `WiseOwl.Cobol.Backend.CSharp`, `.DataDivision`, `.Emit`, `.Roslyn`, `.Verbs` (the assembly `WiseOwl.Cobol.Backend.CSharp`, kb/Work PB6832) | the C# back end behind `CodeGenBackend` (§2023:14.1's statements rendered) |
| 11a | `compiler.backend` | `WiseOwl.Cobol.Compiler.Backend` | the back-end contract (`CodeGenBackend`, `BackendOptions`, `BackendArtifact`) and the deployment every back end shares; in the compiler, which references no back end |
| 11b | `backend.cil` | `WiseOwl.Cobol.Backend.Cil`, `.Catalog`, `.Families`, `.Lowering`, `.Model` (the assembly `WiseOwl.Cobol.Backend.Cil`, kb/Work PB6834) | the CIL half the two writers share: the bound tree lowered to the writer-neutral `IlModule`, the writer seam, the coverage table and the refusal; reads the bound tree, references no writer library |
| 11c | `backend.cil.srm` | `WiseOwl.Cobol.Backend.Cil.Srm` | the System.Reflection.Metadata writer and its `CodeGenBackend`; reads only `backend.cil`'s seam and the contract |
| 11d | `backend.cil.cecil` | `WiseOwl.Cobol.Backend.Cil.Cecil` | the Mono.Cecil writer and its `CodeGenBackend`, the same shape; no edge to `backend.cil.srm` |
| 12 | `compiler.pipeline` | `WiseOwl.Cobol.Compiler` (root: `CompilerDriver`; `BinderDriver` and the host's `Backends.Create` after §8.3) | the driver, a composition root |
| 13 | `cli` | `WiseOwl.Cobol.Cli` | the command line, a composition root |
| — | (tool) | `WiseOwl.Cobol.Compiler.SourceGen` | a build-time generator with no product reference; outside the graph by rule, not by omission |

The ISO anchors are the seams the standard itself draws: §2023:7.1 names the "two logical stages of compilation group
processing — the text manipulation stage and the compilation stage" (layers 5 and 4); §2023:10.3's source units are what
layer 9 binds ("A source unit begins with an identification division and ends with an end marker or the end of the
compilation group"); §2023:14.1's statements are what layer 11 renders ("The procedure division in a function, a method,
or a program contains statements that are to be executed").

**The assembly rules (kb/Work PB6832).** The back ends are assemblies of their own, so the file also carries an `assemblies` object, and
`ArchitectureEdgesDriftTests.EveryProductAssemblyReference_KeepsTheCompilerFreeOfEveryBackEnd` reads each built product assembly's
AssemblyRef table and `InternalsVisibleTo` attributes against it (`Architecture/EdgesAssemblies.cs`): the compiler (`compiler`) references
no assembly of `backends` or `backendLibraries`; no back end references another; a back-end library (`WiseOwl.Cobol.Backend.Cil`, the CIL
lowering and writer seam the SRM and Cecil back ends share) references no back end and is referenced only by a back end or a host; each
`toolchains` entry's assemblies (`Microsoft.CodeAnalysis*`, `Mono.Cecil*`) are referenced by its `owners` alone; an assembly of `forbidden`
references none of the names listed for it (the CIL seam no `System.Reflection.Metadata`, which the compiler and the runtime also use);
only an assembly of `hosts` (the command line, `cobol`) references both the compiler and a back end; and the compiler's friend grants are
exactly `compilerFriends`. A new back end is a new entry of `backends` and, while the bound tree is internal, of `compilerFriends` when it
reads the tree itself (the CIL back ends read it through their library, the one friend among them).

**The allowed edges — the whole list, and the file that holds it.** The rule lives in ONE place,
`docs/rearchitecture/architecture-edges.json`, which the drift test reads and this section only explains; an edge
between two layers is allowed if and only if the pair is listed; an edge inside a layer is always allowed; a namespace
the assemblies contain that the file does not place fails the test. The file's content as proposed:

```json
{
  "schema": 1,
  "rule": "DESIGN-architecture-review.md §8.1: a cross-layer dependency is allowed iff its (from, to) pair is listed; intra-layer edges are free; every product namespace is placed; a tolerated row's uses never grow; its removedBy names the kb/Work notes that remove it",
  "layers": [
    { "id": "runtime", "namespaces": ["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime.*"] },
    { "id": "editions", "namespaces": ["WiseOwl.Cobol.Editions", "WiseOwl.Cobol.Editions.Diagnostics"] },
    { "id": "frontend.common", "namespaces": ["WiseOwl.Cobol.Frontend.Common", "WiseOwl.Cobol.Common"] },
    { "id": "frontend.diagnostics", "namespaces": ["WiseOwl.Cobol.Frontend.Diagnostics"] },
    { "id": "frontend.parse", "namespaces": ["WiseOwl.Cobol.Frontend.Generated", "WiseOwl.Cobol.Frontend.Cst", "WiseOwl.Cobol.Frontend.Parsing", "WiseOwl.Cobol.Frontend.Expressions"] },
    { "id": "frontend.preprocessor", "namespaces": ["WiseOwl.Cobol.Frontend.Preprocessor"] },
    { "id": "frontend.pipeline", "namespaces": ["WiseOwl.Cobol.Frontend"] },
    { "id": "compiler.model", "namespaces": ["WiseOwl.Cobol.Binding.Model"] },
    { "id": "compiler.bound", "namespaces": ["WiseOwl.Cobol.Binding.Bound"] },
    { "id": "compiler.binding", "namespaces": ["WiseOwl.Cobol.Binding", "WiseOwl.Cobol.Binding.Procedure", "WiseOwl.Cobol.Binding.Passes", "WiseOwl.Cobol.Binding.Validation", "WiseOwl.Cobol.Compiler.Oo"] },
    { "id": "compiler.validation", "namespaces": ["WiseOwl.Cobol.Validation"] },
    { "id": "compiler.codegen", "namespaces": ["WiseOwl.Cobol.CodeGen", "WiseOwl.Cobol.CodeGen.Emit"] },
    { "id": "compiler.pipeline", "namespaces": ["WiseOwl.Cobol"] },
    { "id": "cli", "namespaces": ["WiseOwl.Cobol.Cli"] }
  ],
  "compositionRoots": ["compiler.pipeline", "cli"],
  "excluded": [ { "assembly": "WiseOwl.Cobol.Compiler.SourceGen", "reason": "build-time generator; references no product assembly (census projects[].projectReferences = [])" } ],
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
    ["compiler.validation", "compiler.binding"], ["compiler.validation", "compiler.bound"], ["compiler.validation", "compiler.model"], ["compiler.validation", "frontend.preprocessor"], ["compiler.validation", "frontend.parse"], ["compiler.validation", "frontend.common"], ["compiler.validation", "editions"], ["compiler.validation", "runtime"],
    ["compiler.codegen", "compiler.bound"], ["compiler.codegen", "compiler.model"], ["compiler.codegen", "frontend.diagnostics"], ["compiler.codegen", "frontend.common"], ["compiler.codegen", "editions"], ["compiler.codegen", "runtime"],
    ["compiler.pipeline", "compiler.codegen"], ["compiler.pipeline", "compiler.validation"], ["compiler.pipeline", "compiler.binding"], ["compiler.pipeline", "compiler.bound"], ["compiler.pipeline", "compiler.model"], ["compiler.pipeline", "frontend.pipeline"], ["compiler.pipeline", "frontend.preprocessor"], ["compiler.pipeline", "frontend.parse"], ["compiler.pipeline", "frontend.diagnostics"], ["compiler.pipeline", "frontend.common"], ["compiler.pipeline", "editions"], ["compiler.pipeline", "runtime"],
    ["cli", "compiler.pipeline"], ["cli", "frontend.pipeline"], ["cli", "frontend.preprocessor"], ["cli", "frontend.diagnostics"], ["cli", "frontend.common"], ["cli", "editions"], ["cli", "runtime"]
  ],
  "tolerated": [
    { "from": "WiseOwl.Cobol.Binding", "to": "WiseOwl.Cobol.CodeGen", "uses": 3, "removedBy": "extract: the figurative-constant classification and FillChar to compiler.model — DataBinder.cs:2435,2470,2850,4855; DataBinder.ImpliedPicture.cs:212; and the numeric-edited VALUE image compose, DataBinder.cs:4792 -> ValueInitializer.EditedImageOfNumericValue, which also moves to compiler.model once the alphabet family is there" },
    { "from": "WiseOwl.Cobol.Binding", "to": "WiseOwl.Cobol.CodeGen.Emit", "uses": 1, "removedBy": "move: EmitText.RepeatToWidth to frontend.common — DataBinder.cs:2970" },
    { "from": "WiseOwl.Cobol.Binding.Procedure", "to": "WiseOwl.Cobol.CodeGen", "uses": 2, "removedBy": "the same extract — InitializeBinder.cs:869" },
    { "from": "WiseOwl.Cobol.Binding.Model", "to": "WiseOwl.Cobol.CodeGen", "uses": 1, "removedBy": "extract: the C# member chain leaves the model — BoundUnit.cs:67, RuntimeApi.OuterChain" },
    { "from": "WiseOwl.Cobol.Binding.Model", "to": "WiseOwl.Cobol.Binding", "uses": 20, "removedBy": "DataBindResult: BoundUnit.Data and .Refs, BoundCompilation.InterfaceData, OoClassUnit's binder; OoMethodDataScope and OptionsModel.cs's types move with the OO symbols; the rest: SymbolTable's binder, the binder statics the model calls, BoundCompilation.Turn, LinkageFormal, Table16Operand, the alphabet family (NationalAlphabetDef moves with it); the PlaceBuilder is built in this layer, so OdoModel.SearchDepending, DataItem, FileModel and RecordLayout name no resolver" },
    { "from": "WiseOwl.Cobol.Binding.Model", "to": "WiseOwl.Cobol.Binding.Bound", "uses": 2, "removedBy": "move: BoundUnit, OoClassUnit and BoundCompilation to compiler.bound, once they hold no binder, C# chain, parse context or OO-layer answer" },
    { "from": "WiseOwl.Cobol.Binding.Model", "to": "WiseOwl.Cobol.Compiler.Oo", "uses": 5, "removedBy": "move: the OO symbols with the closure they name, to compiler.model (5 -> 2); AdapterPair to compiler.model and the OoClassTable answers become BoundCompilation data (2 -> 0)" },
    { "from": "WiseOwl.Cobol.Binding.Model", "to": "WiseOwl.Cobol.Frontend.Generated", "uses": 4, "removedBy": "extract: BoundCompilation.Tree and BoundUnit.Ctx, BoundCompilation.cs:34, BoundUnit.cs:34, carry parse contexts across CodeGenBackend; each reader's fact becomes a bound-node fact, DESIGN-backend-abstraction §1.1 lists no parse context" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Binding", "uses": 33, "removedBy": "move: StatementBinder and its SubscriptSegments partial out of Bound/; the rule families the bound nodes read move into compiler.bound; EditionContext, SortCollation and IeeeSpecial move to compiler.model and BoundAllLiteral.Of leaves for ConcatFolder, ending the last nine pairs" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Binding.Procedure", "uses": 39, "removedBy": "the same move; MoveClassifier and MoveOverlap stay in compiler.bound; the walk reads 39 at 669e32aa9, two pairs more than at 79a4b6c58 (StatementBinder -> PlacementRules, UntilExitPlacement, added after the census)" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Binding.Validation", "uses": 1, "removedBy": "StatementBinder moves to Binding/Procedure, the same layer as StatementValidation; a row added after 79a4b6c58 by the fix lane, measured by the walk at 669e32aa9, StatementBinder.cs:446" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Compiler.Oo", "uses": 6, "removedBy": "the OO symbols to compiler.model (6 -> 1); StatementBinder -> OoClassTable leaves Bound/" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Frontend.Preprocessor", "uses": 1, "removedBy": "the StatementBinder move" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Frontend.Generated", "uses": 18, "removedBy": "StatementBinder, the parse-context reader, out of Bound/; BoundOo.cs's parse-context use becomes a bound-node fact" },
    { "from": "WiseOwl.Cobol.Binding.Bound", "to": "WiseOwl.Cobol.Frontend.Parsing", "uses": 1, "removedBy": "the StatementBinder move and the parse-context extract" },
    { "from": "WiseOwl.Cobol.Binding", "to": "WiseOwl.Cobol.Validation", "uses": 15, "removedBy": "move: BinderDriver, whose ten *Pass.Run calls are BinderDriver.cs:61-217, to compiler.pipeline; move: IntegerOperandRules with IntegerSlot and IntegerSlotKind, IntegerOperandPass.cs:14-89, called from DataBinder.Constants.cs:858, to compiler.binding; ReportSectionBinder -> VersionConformancePass ends separately (PictureConstructId to PicInfo, ReportSectionBinder.cs, the SUM clause PICTURE screen), the pair no move of BinderDriver removes" },
    { "from": "WiseOwl.Cobol.Binding.Passes", "to": "WiseOwl.Cobol.Validation", "uses": 1, "removedBy": "BindPipeline's VersionConformancePass row, BindPipeline.cs:163, goes with the driver's pass schedule" },
    { "from": "WiseOwl.Cobol.Binding.Procedure", "to": "WiseOwl.Cobol.Validation", "uses": 2, "removedBy": "the same moves" },
    { "from": "WiseOwl.Cobol.CodeGen", "to": "WiseOwl.Cobol.Binding", "uses": 93, "removedBy": "extract: the backend input stops carrying the binder — DataBindResult replaces EmitContext.Data, EmitCore.cs:19,34, and BoundUnit.Data/Refs, removing UnitEmitters.Refs and the emit-time ResolveItem calls; the BinderDriver calls of CSharpEmitter, ProgramEmitter and OoEmitter leave code generation; the OPTIONS, alphabet and linkage types move to compiler.model; the report-model, intrinsic-rule, class-rule and MOVE-rule families move to compiler.bound; OoEmitter -> BinderDriver: ExternalItemIdentity to DataItem; the value types (EditionContext, CallExternalBacking, ProgramSpecifier, RangeCollationCarrier, CellLifetime, IeeeSpecials, the report field sources) end the pairs onto types other than DataBinder and ReferenceResolver" },
    { "from": "WiseOwl.Cobol.CodeGen.Emit", "to": "WiseOwl.Cobol.Binding", "uses": 33, "removedBy": "the same extracts and moves; EditionContext, RangeCollationCarrier and RelationPair end separately" },
    { "from": "WiseOwl.Cobol.CodeGen", "to": "WiseOwl.Cobol.Binding.Procedure", "uses": 4, "removedBy": "the four cursor records of Binding/Procedure/PlaceCursor.cs and PlaceBuilder.BuildCellPath to compiler.model; StatementRaiseDeclarations.ExternalNames to the model, IntrinsicBinder.CompileClock read at bind time" },
    { "from": "WiseOwl.Cobol.CodeGen", "to": "WiseOwl.Cobol.Compiler.Oo", "uses": 19, "removedBy": "the OO symbols to compiler.model; AdapterPair to compiler.model, and the OoClassTable, ActivationDescriptions and OoStandardClasses answers reach the backend as BoundCompilation data (the sites include ProgramEmitter's OoClassTable read)" },
    { "from": "WiseOwl.Cobol.CodeGen", "to": "WiseOwl.Cobol.Frontend", "uses": 3, "removedBy": "move: CompilationInputs with the InputProbe and EnvironmentRead it names, Pipeline/CompilationInputs.cs, to frontend.common" },
    { "from": "WiseOwl.Cobol.CodeGen", "to": "WiseOwl.Cobol.Frontend.Generated", "uses": 2, "removedBy": "the two code-generation parse-context reads become bound-node facts" },
    { "from": "WiseOwl.Cobol.CodeGen", "to": "WiseOwl.Cobol.Frontend.Preprocessor", "uses": 1, "removedBy": "extract: the DirectiveResults read, CSharpEmitter.cs:32, moves to bind time" },
    { "from": "WiseOwl.Cobol.Frontend.Preprocessor", "to": "WiseOwl.Cobol.Frontend", "uses": 3, "removedBy": "the same move" },
    { "from": "WiseOwl.Cobol.Frontend.Parsing", "to": "WiseOwl.Cobol.Frontend.Preprocessor", "uses": 1, "removedBy": "move: ReferenceFormatProcessor.DebugLineCarrier to frontend.common — DebuggingLineRewriter.cs:95" }
  ]
}
```

Of the 207 measured edges, 48 are intra-layer, 132 are allowed and 27 cross a layer boundary the list does not admit
(the census's 26 plus the walk's `Binding.Bound → Binding.Validation`); the 27 total 314 uses, and every row's `removedBy` names exactly the kb/Work notes that remove part of it (each
note's "Removes" line names the rows back, both rendered from the targets file); a note a removal must wait for is in
the remover's `blocked_by`, never in `removedBy`.

**The file is keyed to the tree it lands on, not to `79a4b6c58`.** The census is a snapshot and the fix lane keeps
landing: later landings gave `StatementBinder` one pair onto `Binding.Validation` and two more onto `Binding.Procedure`,
so a file frozen at the census fails its own walk on the day it lands. The rows above are the census's values plus what
the walk measured at `669e32aa9` (the one new row, and the grown `Binding.Bound → Binding.Procedure` pairs inside its
cap); they are the proposal, not the landed file. The landed file was SEEDED by measuring it, ONCE, never by copying
this block: on its tree it recorded a census and wrote `uses` (census) and `walkUses` (walk) for every row, and listed
EVERY cross-layer type pair the file does not allow, the pairs inside an already-tolerated row included; it named the
remover of each pair from the planned Move/rename and Extract notes (the file-level image of their move maps, "The
ratchet and the removers" below); each tolerated row keeps its pairs with their removers (`pairs`), its `removedBy` is
their union, and a pair no note removes blocks the seed until a note is filed for it. Per row is not enough: a fix-lane
pair added inside a row the file already tolerates would raise only that row's count, which a seed rewrites, so it would
enter with no remover and "no tolerated pair is left at the end" would fail with no ratchet noticing. So the file only
RATCHETS: a landing that adds a cross-layer pair fails the drift test in that landing's own gate, because the file lists
the pairs and a pair it does not list fails even when its row's count does not grow, and no tool re-seeds it (a re-seed
admits exactly that pair); no hand refresh of this file is ever the mechanism that notices drift, and only a hand
decision admits a dependency.

**Where a moved type lands: its closure, measured before the wave.** A Move changes no reference; it changes only the
namespace a type is in. So the rows after a move are today's type pairs re-keyed by the move map, and that what-if is
computable before the wave from the same pairs the walk and the census already count. The rule: a type moves to the
lowest layer whose allowed list admits every type it names, and every type it names that is not admitted moves with
it in the same wave (its closure); a reference no move can carry (a parse context, the binder or resolver instance, a
validation pass, a preprocessor type) is cut by an Extract note first, and that note is in the move's `blocked_by`. A
wave's brief runs the what-if on its move map, and a row that would grow, or a pair on a row the file neither allows
nor tolerates, is a blocker found before dispatch, not by the ratchet after. A Move's type list must pass this what-if. The OO symbols alone would grow `Binding.Model → Compiler.Oo` 5 → 6 and
`Binding.Model → Binding` 20 → 22, because they name `NamingConvention`, `StandardMethod`, `OoMethodBinding`,
`OptionsModel` and `OoMethodDataScope`. The waves are therefore ordered so that each step's what-if shows no row growing:
the Extract that cuts what the symbols name that the model may not (the three `Ctx`, `OoMethodBinding`'s
`BoundDeclarative` list, `OptionsModel`'s two parse-context factories, and the class and interface `Expansion`, which go
into the bind session's `SourceMap`); the Move of the symbols with their closure (`NamingConvention`, `StandardMethod`,
`OoMethodBinding`, `OoFormal`, `OoMethodDataScope` and `OptionsModel.cs`'s types) to `Binding/Model` (`Binding.Model →
Compiler.Oo` 5 → 2, `Binding.Bound → Compiler.Oo` 6 → 1), after an Extract gives `OoMethodDataScope`'s binder working
state a binder-side home (its §2023:8.3.2.2 census is the class table's per method symbol,
`SourceElementScopes.CensusOf(OoMethodSymbol)`, its constant tables the class half's `ConstantEntryBinder` keeps per
method, and "does the method declare this word" is `MethodTiers.Declares` over the method's tables in the symbol
table), since moved with the scope they would add `Binding.Model → Binding` pairs. Five members the backend contract
(DESIGN-backend-abstraction §6) would read as C# by name are named for what they carry: `FactoryOrInstanceClrNames`,
`ImplementedClrNames`, `RunUnitKey`, `HalfKey` and `ImportedFrom.AssemblyFile`. `AdapterPair`, `OoStandardClasses` (its
closure is model types only) and the two crossing-form predicates (`ActivationCrossing.StringCarried` / `LeafCarried`,
out of `OoClassTable`) move to `Binding/Model` (`CodeGen → Compiler.Oo` 13 → 8, `Binding.Model → Compiler.Oo` 2 → 1), and
the remaining OO answers — the class lists, the imported types, the RAISING class names and the activation descriptions
— become data the bound compilation carries (`BoundCompilation.Interfaces` / `Imported`, and `BackendAnswers` writes the
descriptions, the resolved RAISING entries and an external file's entry identity onto the unit, method and file nodes at
the end of the bind; `CodeGen → Compiler.Oo` and `Binding.Model → Compiler.Oo` read zero). A later Extract ends the
model's other binder reads; another cuts the report models' parse contexts, so the four rule families the emitters read
can move into `compiler.bound` (they name bound nodes, so `compiler.model` cannot hold them); and `BoundUnit`,
`OoClassUnit` and `BoundCompilation` move last. **The measure is the walk, not a text scan.** A text scan cannot see
`Core.`-aliased parse contexts or qualified reads (`Binding.Bound → Frontend.Generated`: scan 0, census 18), so its "no
row grows" is no evidence. The per-row before and after of every Move/rename and Extract wave is the drift test's own
walk (below) over the built assemblies, re-keyed by the wave's move map and cut list, so a wave's "neutral" means "the
walk shows no row growing". The walk shapes the waves: one cuts `ReportModel`'s and `ReportCodeModel`'s parse contexts
and moves the two PICs `AlgebraicRanges` reads from the procedure binder to the model; `CobolClass` (an enum the model's
`RecordLayout` names) goes to `compiler.model`; only `BoundStores` moves from the bound-tree computations, because
`MoveClassifier` and `MoveOverlap` are the bound-tree computations of point (1) above, which a bound node calls and an
emitter reads; `IntegerOperandRules` with `IntegerSlot` go to `compiler.binding`, which may read the parse contexts its
table is keyed on; all four cursor records move with `PlaceBuilder.BuildCellPath` (`BuildCellPath` is already the model's,
the EC-EXTERNAL names are the model's `ExternalConditions` table, and the compile clock is
`CompilationInputs.CompileClock`, the ambient-input gateway's seam (a delegate is no fact the backend input may hold),
rather than a bind-time value on `BoundCompilation`, which would read the clock for every compilation where today only
one that renders WHEN-COMPILED reads it); `CompilationInputs` moves with `InputProbe` and `EnvironmentRead`, and with it
`SourceTextDecoder` (in `frontend.pipeline`) and the read's `DiagnosticBag` report, so the decoder moves to
`frontend.common` and the report is `Frontend.Diagnostics.SourceTextFindings.Read`, the one funnel the main source and
every library text are read by. The what-if also runs over EVERY note that moves a member across a layer: `BinderDriver`
moves to `compiler.pipeline` only after the three members other layers call (`BindProcedures`, `UserFunctionsOf` and
`ProgramPrototypesOf`, `ExternalItemIdentity`) are taken out; the extract of the figurative-constant classification waits
for the move of the alphabet family `FillChar` names (`NationalAlphabetDef` added to it); and every tolerated pair the
named removers leave has a remover of its own (the rows' `removedBy` say which). Over the whole sequence, in the order
the notes' `blocked_by` forces, no row grows at any step on the walk and no tolerated pair is left at the end (the union
observer adds one text-scan match, `ProgramSpecifier`'s property named `ExternalizedName`, which names no type). The
largest refusal is
`compiler.codegen → compiler.binding` (149 uses: `CodeGen → Binding` 93, `CodeGen.Emit → Binding` 33,
`CodeGen → Binding.Procedure` 4, `CodeGen → Compiler.Oo` 19), and it is what makes the backend-neutrality contract
(`DESIGN-backend-abstraction.md` §1) checkable: an emitter that can reach a binder reads binder state — today it does,
through the facts listed above — instead of the immutable `BoundCompilation`. Neither `compiler.model → frontend.parse`
nor `compiler.bound → frontend.parse` is allowed: a parse context is not on §1.1's list, so the 23 uses that cross those
pairs today are tolerated rows with an extract, and the walk fails the day a new one appears.

**Allowed pairs with no measured edge.** Seven allowed pairs measure zero today, all from the two composition roots:
`cli → editions`, `cli → frontend.common`, `cli → frontend.pipeline`, `compiler.pipeline → compiler.bound`,
`compiler.pipeline → compiler.validation`, `compiler.pipeline → editions` and `compiler.pipeline → frontend.common`. A
composition root may name every layer below it, because composing them is its one job (D7 threads the typed edition
carrier from the CLI to the driver; the driver hands `BoundCompilation` to the validation schedule of §8.3 once
`BinderDriver` moves to it); the file names them in `compositionRoots` so the reason is data, not prose. Every other
allowed pair is measured, and one that falls to zero is deleted (`frontend.pipeline → runtime`, at the census of `762a06a33`). The three unmeasured non-root pairs (`compiler.binding → frontend.diagnostics`,
`compiler.binding → frontend.pipeline`, `compiler.validation → frontend.diagnostics`) have no such reason and are
not listed: a binder that needs one adds it to this file in a reviewed change. `compiler.binding → frontend.diagnostics` and
`compiler.listing → frontend.diagnostics` were added that way by listing step 3 (DESIGN-listing.md section 6.3: the binder keeps
each diagnostic as the front end's `Diagnostic` record, and the listing's builder places those records). `compiler.codegen →
frontend.diagnostics` was added that way too: the seam reports the front end's `Diagnostic` (the compiler's one severity, `DiagnosticSeverity`, and the one
diagnostic line, `Diagnostic.Render`; its own `BackendDiagnostic` was folded into it by listing step 3), so no Roslyn type
crosses `CodeGenBackend` and no third severity or line format is written.

Two measured cycles are dissolved by placement rather than by refusal: `WiseOwl.Cobol.Compiler.Oo ↔ WiseOwl.Cobol.Binding` (34
and 40 uses) is one layer, and `WiseOwl.Cobol.Frontend.Generated ↔ WiseOwl.Cobol.Frontend.Parsing` (2 and 40) is one layer, for
the reasons given above. The runtime is one layer here because its root namespace is a bag (census `types`: every
file under `Control/`, `Values/`, `Intrinsics/` and `Verbs/` declares `namespace WiseOwl.Cobol.Runtime`; the census findings file lists them) and the measured cycles `Runtime ↔ Runtime.IO` (10 and 49), `Runtime ↔ Runtime.Exceptions` (44 and
8), `Runtime ↔ Runtime.Globalization` (8 and 9) cannot be read until that bag has namespaces; the Move waves of §8.2
give it them, and the first census after those waves writes the runtime's own layer table into the same file (values
← exceptions ← control ← I-O, verbs and intrinsics, the order `DESIGN-runtime-library.md` §2 already states), with
its own tolerated rows. The front end's internal order is in the file now because its namespaces exist.
The text subsystems' start-up hook is not one of those cycles: `CollationRuntime` (the cheap per-run-unit
initialization and the eager warm-up over the collation engine, the CLDR loader, the key cache, the normalizer, the
grapheme table and the run unit's default locale) lives in `Control/` in `WiseOwl.Cobol.Runtime`, beside `RunUnit`, its
one product caller, and its `RuntimeConfig` row. `WiseOwl.Cobol.Runtime.Collation` therefore names no
type of the root namespace, of `.Unicode`, `.Unicode.Segmentation` or `.Collation.Locale`, and sits below values in the
runtime's layer table. One edge remains to place: `.Collation.Locale` reads the run unit's locale state
(`LocaleManager` → `RunUnit.Current.Locale`), and the control layer's warm-up resolves
the default locale through `LocaleManager`, so `Runtime ↔ Runtime.Collation.Locale` is one layer, control, by
placement, as `Runtime ↔ Runtime.IO` is until the Move waves give `Control/` its namespace and the locale selector its
place in it. The locale resolution sits above the table and collator core too:
`Collation.Locale.LocaleCollationResolver` turns a tag or an `ORDER TABLE` name into a `ResolvedLocaleCollation` through
the CLDR loader and builder and asks `CollationEngine.For` for its collator, and the key cache is reached from above
(`CollationKeyCache.For(collator)`), so the collator core names neither `.Collation.Cache` nor the CLDR builder. One
`Collation → Cldr` edge remains: the `.tailor` lookup chain (`TailoringRules.Candidates` reads `CldrLocaleLoader.Chain`), which moves with the locale half of `TailoringRules` in a later wave.

**The drift test.** `ArchitectureEdgesDriftTests` (tests/WiseOwl.Cobol.Tests.Unit) is a metadata walk over the built
product assemblies, not a source scan and not an MSBuild workspace, so it costs about a second per gate:
- **Population, one rule for both observers:** it opens each product assembly the test project's build output contains
  (`WiseOwl.Cobol.Editions`, `WiseOwl.Cobol.Frontend`, `WiseOwl.Cobol.Compiler`, `WiseOwl.Cobol.Runtime`, `cobol`) with
  `System.Reflection.Metadata` and walks the AUTHORED type definitions only, by the census's rule: a type is generated
  only when every document that declares it is a generated output (a `Generated/` folder, a `*.g.cs` file, a source
  generator's output; `tools/ArchCensus/Program.cs:166`), so a partial with one hand-written document is authored. An
  attribute test is not that rule: at `79a4b6c58` the two populations differ by 12 types — the source generator's
  `BoundNodeAttribute`, `BoundVisitor`, `BoundStatementTree` and seven `I{Root}Visitor<T>` interfaces and the generated
  `WiseOwl.Cobol.Editions.Constructs` carry no `[GeneratedCode]` (the census marks them generated), and the census counts
  `WiseOwl.Cobol.Frontend.Generated.CobolParserCore` as authored (its hand partial `Parsing/CompilationUnitTokenRetypes.cs`)
  while the merged metadata type carries `[GeneratedCode("ANTLR", …)]`. So the walk (`TypeReferenceWalk`,
  `tests/WiseOwl.Cobol.Tests.Unit/Architecture/`) reads each type's documents from the portable PDB beside its assembly
  (the documents of its methods' sequence points, and the `TypeDefinitionDocuments` custom debug information the C#
  compiler writes for a type with no method body) and applies the census's rule. A type's documents include its nested
  types' (a nested type is declared inside a declaration of its container in the same document): `CobolParserCore`'s
  hand partial declares only a member of its nested `CompilationUnitContext`, so without that rule every document the PDB
  names for `CobolParserCore` itself is generated and the walk disagreed with the census on exactly that type
  (measured at `c83f88901`). The synthesized types are the census's too (`CompiledPopulation.cs`:
  a name beginning with `<`, which no source can declare, so `<Module>` and a collection expression's
  `<>y__InlineArrayN`, which carries no attribute; `[CompilerGenerated]`; and the types nested in them); a closure or state machine folds into the type it is
  nested in. Its population test asserts the rule, not the snapshot: every type both the walk and the newest census record
  name agrees on generated-ness, and the walk reads at least nine in ten of the record's types (a type a landing added
  or deleted since the record is the next census's drift, never a disagreement of rules; equality with the snapshot would
  fail every fix-lane landing that adds a type). Nested types fold into their outermost type, as the census's `fan` rule
  does; so the walk counts `Binding.Bound → Frontend.Generated` as 1 pair (every parse context is nested in
  `CobolParserCore`) where the census, which keys pairs by the nested types, counts 21.
- **What a reference is:** every type named by the base type, the interface implementations, the generic parameter
  constraints, the field, property, event and method signatures, each body's local-variable signature, each body's IL
  operand tokens (the opcode table is read from `System.Reflection.Emit.OpCodes`, in-box on net11.0, so the decoder is
  forty lines and owns no opcode list), each body's exception handlers' catch types, and each custom attribute's
  constructor and its `typeof` arguments (decoded from the blob's serialized type names); a generic instantiation
  contributes each of its arguments, and a member reference the type that declares the member (the census's
  `TargetType`), never the member's signature.
- **Two images, one file.** The walk reads the compiler's output, and the optimizer changes it: a Release build
  stack-schedules a local it reads only in sequence and drops its slot (`OoEmitter.PointerBackings`' `var
  lifetime`, a `CellLifetime` compared twice, has a slot in Debug and none in Release), and never builds the
  `ValueTuple` a tuple `switch` names, where Debug does (`FunctionDeviceText.CallField`). No choice of what to read
  makes the two images agree: without the local slots, Debug still names `FunctionDeviceForm` through the tuple and
  Release does not. So the walk names the image it read (`TypeReferenceWalk.Optimized`, from the assembly's
  `[Debuggable]` modes). The edges file is the UNOPTIMIZED image's measure, which every local gate and CI's Linux unit
  job build. On an optimized image the checker runs every growth check and no fall (a vanished pair, a dead allowance),
  and the ratchet refuses to run. CI's Windows unit job tests Release, so a pair only Debug's slot carries fails there; the
  Release image's pairs are the Debug image's less such pairs.
  `TheWalk_ReadsEitherImage_AndAnOptimizedOneOnlyForGrowth` compiles one source at both optimization levels and pins
  the rule.
- **"uses" is defined once:** the number of distinct (outermost source type, outermost target type) pairs between two
  namespaces — the census's unit (`RawEdge.Pairs`, `tools/ArchCensus/RawCensus.cs:64`), counted over the walk's own
  population.
- **Two observers, two ratchets, one file.** The `uses` column of a tolerated row is the census's count (the values
  in the block above are its measure at `79a4b6c58`; the landed file's are the record its `census` field names), and
  `ArchCensusDriftTests.TheNewestRecord_CrossesNoLayerTheEdgesFileDoesNotAllowOrTolerate` asserts that every cross-layer
  entry of the newest record's `namespaceEdges` is allowed, or tolerated by a row whose `uses` is that count, and that
  the file is keyed to the newest record: recording a census RATCHETS the file in the same change (its counts may
  fall, never grow). The walk cannot see what the compiler erased — an inlined `const` read
  (`ConditionRenderer.cs:830` reads `ClassConditionModel.Numeric`; `OoEmitter.cs:398` reads a `NamingConvention`
  const) and a `nameof` — so its count can sit below the census's; it therefore keeps its own column, `walkUses`, which
  the seed wrote once (the note that lands the test and the file as the program's first wave, on its
  own tree, above) and every later run ratchets. Every Move/rename and Extract note of the program waits for the edges file's landing, and
  `work.py check` fails one that does not. Each observer fails when its count for a row grows, and a row is deleted
  only when BOTH measure zero (a pair whose last uses are consts or `nameof`s is still a dependency). A row only the
  census sees (no walked pair: `Binding.Bound → Frontend.Parsing`, whose one use is `StatementBinder`'s read of the
  enum constant `ConditionalPhraseFamily.SizeError`) has no pair to carry a remover, so it names its own in the row's
  `removedBy`, which is the union of its pairs' only for a row that has pairs.
- **It fails when:** a product namespace is not placed by the file, or two layers place it; a cross-layer edge is
  neither allowed nor tolerated; a type pair inside a tolerated row is not listed in the row's `pairs` (a row never
  gains a pair, even when its count does not grow); a tolerated row's `walkUses` grows, or a listed pair is not
  measured (the ratchet only falls, so the file stays the code's current picture and a removed pair is deleted in the
  change that removes it); a listed pair names no remover, a row's `removedBy` is not the union of its pairs', or a
  row with no pair names no remover; a remover is not a kb/Work note, is terminal (`work.py`'s `TERMINAL_STATUSES`: a
  note that landed while its pair is still measured removes nothing), or has a `**Removes …**` line that does not name
  the row, or a row's plan names a note kb/Work does not hold; a census count grows past a row's `uses`, or names an
  edge no row tolerates; a tolerated row is an edge the layers allow, or measures zero in both observers; a namespace
  the file names exists in no assembly; an allowed pair that is not from a composition root measures zero in both observers (a dead allowance is
  deleted, never kept). The checker (`ArchitectureEdges`, beside the walk) holds every one of these rules once; the
  census observer calls the same file model.
- **The what-if.** The checker takes an optional move map (type → namespace) and cut list (type pairs an Extract
  ends) and re-keys the pairs by them before they aggregate (`WISEOWL_COBOL_ARCH_EDGES_WHATIF=<map.json>`, the file
  `{"moves": {type: namespace}, "cuts": [[from, to]]}`), so the same code that ratchets the rows answers "what would
  this move do to them": a pair re-keyed onto a row that does not list it, or onto a row the file neither allows nor
  tolerates, fails; a move wave's brief records that answer for its map. A rename wave (a folder-equals-namespace move
  or a root flip) re-keys the file in the same change: the new namespace joins its folder's layer, so no layer pair
  changes, and each tolerated row it splits is re-measured by the walk, the parts summing to the row (refute 4, lead 1).
- **The ratchet and the removers.** The file was SEEDED once and only RATCHETS after, as approved:
  `WISEOWL_COBOL_ARCH_EDGES_RATCHET=1` on the drift test (`ArchitectureEdges.Ratchet`) writes the falls the
  measurement shows — a listed pair the walk does not measure is deleted, `walkUses` becomes the pairs that remain,
  `uses` becomes the census's count when that is lower, a row both observers read zero is deleted, a row whose last
  walked pair goes keeps its removers as a census-only row, and the file is keyed to the newest census record — and
  then asserts as the gate does. It never adds a pair or a row, never raises a count and never names a remover, so a
  new pair, a new row or a grown count (in either observer) stays red after it. A routine re-seed would have admitted
  them: a move that deletes one pair and adds another in the same row changes no count, and a remover rule that
  reaches the new pair through its from type's file names a remover for it. Tolerating a new dependency is therefore a decision made by hand,
  in the change that files the kb/Work note removing it: that change adds the pair (or row) to the file with the note in
  its `removedBy`, raises the counts, and gives the note a `**Removes …**` line naming the row, so the edges file's diff
  shows the admission to the change's review. A rename wave (above) re-keys the file's names in the same change the
  same way, each re-keyed pair keeping its removers; a pair the rename does not carry over is new. The seed named the
  removers of its 359 pairs once, from the planned notes: the targets file carries no type → namespace move map (schema
  2: its steps list member moves, none a type move), so it used their file-level image — of the notes a
  row's `plan` (R1's account of the row) names, a note reached the pair A → B when its computed file set
  (`member_index.note_file_set`, §8.7) holds a file that declares A, and the reaching notes that name A or B among what
  they move or change were its removers (all reaching ones when none named either end), in `blocked_by` order. That
  rule was fit for the first seeding only (a pair it reaches through A's file need not be one the note removes), so its
  tool was deleted once the file was seeded. The register's audit checks the removers (`work.py check`,
  `edges_remover_problems`: the gate's WORK REGISTER audit, CI's audits job and the landing's merged-head check): each
  is an open kb/Work note whose `**Removes …**` line names the row as `` `From → To` ``, and every note a plan names
  exists. It is the register's, not the drift test's, because no test reads `kb/Work/` (`scripts/lane_classification.py`: a
  register-only change runs the audits and no test).
- **The landing of a remover.** A remover's landing flips its note terminal, so every row that
  still names it is refused by `work.py check`, and the landing leaves the file the one way its row allows. A walked
  pair the landing removed is gone from the walk, and the ratchet (`WISEOWL_COBOL_ARCH_EDGES_RATCHET=1` on the drift
  test) deletes it with its removers; a landed remover beside an open one is deleted from that `removedBy`. A
  CENSUS-ONLY row whose every remover landed (a row the census alone sees, or the shape in which the landing took the
  row's last walked pair, and the ratchet kept the row because the newest census, older than the landing, still counts
  it) cannot leave that way: deleting the remover leaves a row no note removes, which the drift test refuses, and the
  walk cannot see what the census counts. So **the remover's landing records a census**: `python scripts/arch/census.py`
  on its committed head, then the ratchet, which keys the file to the new record, lowers the row's `uses` to the
  census's count and deletes the row at zero, all in the landing's change. A row the new census still measures was not
  removed (its remaining uses are consts or `nameof`s the remover left): the row keeps its landed remover and stays
  refused until the note is reopened or the note that removes the rest is named in its place. The rule stays strict:
  no landed remover is ever accepted on a row, so a row is deleted only when an observer measures it gone. Both
  refusals name this path (`work.py`'s `EDGES_CENSUS_LANDING` and the checker's `ArchitectureEdges.CensusLanding`;
  `work.py` names the ratchet by the drift test's `RatchetCommand`, its one spelling, which the plan_wave cases check), and the drift test
  `TheRemoversLanding_RecordsACensus_TheOnlyWayACensusOnlyRowEnds` plants the shape.
- **The landing of a pair.** A change that adds a walked pair to a tolerated row (a class split re-counts an existing
  dependency once per new class) or adds a tolerated row keeps every gate green: the walk test holds the `pairs` it lists,
  and the census observer holds `uses` against the newest committed record, which the change did not re-measure. So the
  row's `uses` falls behind the code unseen, and the next change that records a census goes red for a growth it did not
  make. The landing knows both trees, so `scripts/arch/edges_landing.py` (an `enqueue.py checks` landing check, run from
  the merged head's own tree) refuses a change whose tolerated rows gain pairs, or which adds one, while the file's
  `census` key is unchanged. A rename keeps the pair count and passes; a fall passes (the ratchet's). The remedy, on the
  branch: record a census at the committed head, run the ratchet, and set each named row's `uses` to the census's count,
  which the census observer names; the ratchet never raises one. The check judges the walked pairs only: a census
  `uses` that grows while the pairs do not (a use only the census sees, such as a const or a `typeof`, or a listed pair
  the source starts to use where the census counts it) touches no edges file, and only a census measures it, so it
  still surfaces at the next change that records one.
- It is seen failing once, on a planted edge, before it lands (`brent-tools:architecture-audit` Phase 3), through
  self-tests that feed the checker a synthetic edge set: a planted edge, a planted pair inside a tolerated row (growth),
  a pair with no remover, a census-only row with no remover, an unplaced namespace, a dead allowance, a vanished pair, a
  what-if re-key and cut, and the census observer's growth and unadmitted edge
  (`TheChecker_FailsOnEveryPlantedViolation_AndPassesTheCleanInput`); the ratchet over an added pair, the review's
  swapped pair, a new row and a grown census count, each still red after it, and over every fall
  (`TheRatchet_OnlyFalls_AndNeverAdmitsAPairARowOrAGrownCount`); and, in the plan_wave cases (`scripts/selftests/orchestrator/plan_wave/`), a
  remover kb/Work lacks, a landed one (a pair's, a census-only row's last, and one beside an open remover), one whose
  Removes line omits the row or names only a longer row, and a plan's missing note (`edges_remover_problems`); and the
  landing of a remover whose landing took the row's last walked pair (`TheRemoversLanding_RecordsACensus_TheOnlyWayACensusOnlyRowEnds`, above);
  and both optimization levels of one compiled source (`TheWalk_ReadsEitherImage_AndAnOptimizedOneOnlyForGrowth`,
  "Two images, one file" above).
- **The file as measured (census `c83f88901`).** The walk and its checks take about half a second of
  the gate; the file places two namespaces R1 did not know — `WiseOwl.Cobol.Binding.Repository` (the external
  repository's reader, codec and records, `Binding/Repository/`, which reads the binder: compiler.binding) by its folder,
  and allows `cli → compiler.model` by the composition-root rule (the CLI parses `--numeric-display` into the
  option type `NumericDisplayForm`, `Binding/Model/NumericDisplayForm.cs`, beside the other OPTIONS types
  moved it out of compiler.binding, and with it the CLI's `cli → compiler.binding` allowance ended). It tolerates 28 rows holding 359 type pairs (and
  one census-only row, `Binding.Bound → Frontend.Parsing`); 330 name their removers from R1's notes, and the 29 pairs of the new row `WiseOwl.Cobol.CodeGen →
  WiseOwl.Cobol.Binding.Repository` (`HostEntryEmitter`, `OoEmitter` and `RepositoryAttributeRenderer` read the
  repository records and called its codec) are removed: the record family is in compiler.model
  (`Binding/Model/RepositoryRecord.cs`), and the encode left the backend (the binder writes each published unit's record
  at the end of the bind, `RepositoryPublication.Publish`, and `BoundUnit.RepositoryKind` replaced `RepositoryCodec.KindOf`);
  the codec stays in compiler.binding, because its encoder and decoder read the binder (`DataBinder`, `OoClassTable`,
  `PrototypeSignatures`).

One rule, one file, two observers at two cadences — the per-gate metadata walk and the per-wave census — which is the
oracle's own shape (§4.1: a hash manifest per gate, the battery per batch).

### 8.2 Layout and naming rules

The rules (each a drift assertion, listed with the measure that shows today's distance from it):
1. **Folder equals namespace**, the project's root namespace plus its folder path (the census's `folderNamespace`
   rule). Measured: 19 folder–namespace disagreements covering 187 authored files (*text scan,
   provisional*), of which 83 are the runtime's `Control/`, `Control/Signals/`, `Values/`, `Values/Numeric/`,
   `Values/Tables/`, `Values/Text/`, `Intrinsics/` and `Verbs/` folders declaring the root namespace, 74 are the
   compiler's `Binding/Procedure/Verbs/` (40), `Lowering/Verbs/` (20) and `Lowering/Roslyn/` and `Lowering/DataDivision/`
   (7 each) declaring their parent's namespace, 13 are `Oo/` declaring `WiseOwl.Cobol.Compiler.Oo` under a root of
   `WiseOwl.Cobol`, and the rest are the front end's `Common/` (2, in `WiseOwl.Cobol.Common`), `Parsing/` (3, in
   `WiseOwl.Cobol.Frontend.Generated`) and `Pipeline/` (2, in `WiseOwl.Cobol.Frontend`) and the runtime's `Collation/CLDR/`
   (4, `Cldr`), `IO/Sharing/` (3) and `Control/Signals/` (2, in `Runtime.Exceptions`) and `IO/` (1). The 19 notes are the first
   Move/rename waves. A folder whose name is not a namespace segment (`CLDR` versus `Cldr`) renames to the segment.
2. **One public type per file.** Measured by the census (rule 6, record `ea506a02d2de`): 186 of 1,075 authored files
   declare a second public top-level type outside their family (the census's `multi-type-file` finding; the text scan
   it replaced had counted 178 of 553 with more than one top-level type). The exception, stated once: **a closed node
   family is one file** — a `[BoundNode]` root (`closed`, §8.5) and the leaves that name it as a direct base, in the
   root's own file, or in a family file of the leaves of a root declared elsewhere (`BoundCall.cs` holds
   `BoundCallProgram`, `BoundCancel`, `BoundGoback`…, leaves of `BoundStatement`), whose root the census takes as the
   one `closed` direct base most of the file's public types share, at least two (`census.py` `file_layouts`, the one
   statement of the rule); and a small enum or record that exists only as a member of the type beside it (`PassPhase`
   with `IBindPass`), which no compiler fact tells apart, so the census reports it and the Move wave states it (the
   finding's target says so). `BoundCall.cs`'s `BoundCallArg` is that case.
3. **File name equals its type** (for a family file, its root; for a family file of a root declared elsewhere, the
   concern its leaves share, `BoundCall.cs`; for a partial, its type and the concern, rule 4). Measured by the census
   (record `ea506a02d2de`): 32 files are named for no type they declare (`CallAbi.cs` holds `CobolPassMode`,
   `CobolArg`, `BoundaryItem`…; `EmitCore.cs` holds `EmitContext`, `NumX`, `NumXCarrier`; `ReportWriter.cs` holds
   `CobolReport`; the text scan had counted 22).
4. **A partial type splits only along a named concern, and the partial is named for it.** Measured: 11 of the 52
   candidates are partial, with 45 named concerns between them (`DataBinder.Reports.cs`, `CobolIntrinsics.Dec.cs`);
   `DESIGN-module-topology.md` §2.15 goes further ("partial files are allowed only for source-generated halves") and
   that is the end state for a hand-maintained type: a concern that deserves a partial deserves a type (§8.3), so a
   partial is a transitional seam, allowed while the concern it names is on its way out.
5. **Names say the responsibility** (§5.3): no `Helper`, `Utils`, `Manager`, `Core` or `State` without the noun that
   says what; `EmitCore.cs` is the measured offender among the 32 of rule 3 (`ExceptionState.cs` now declares a type of
   that name, beside `ExceptionEngine`: a rule-2 finding).
6. **The census computes rules 1–3**: rule 1 by each partial's `folderNamespace`, rules 2 and 3 by
   three per-type columns of the record's type table (`files`, the files a type's authored declarations live in;
   `publicTypesInFile`, per file, the public top-level types it declares; `fileNameMatches`, whether one is named for
   the type), from the host's facts (each type's declared accessibility, direct bases and `closed` modifier). Each file
   that breaks rule 2 or 3 is one `multi-type-file` or `misnamed-file` finding, the kinds a designed record's `claims`
   name (`BoundTree.cs`'s family split), and `file_census_notes.py` files them one note per kind and
   folder, ONLY with `--targets` (without the claims a claimed file would be filed twice). The drift assertion
   (`ArchCensusDriftTests.TheNewestRecord_ComputesTheLayoutRules`) reads the newest record: the columns are there, and
   its summary's `multiTypeFiles` and `misnamedFiles` equal its findings of each kind.
7. **A schema-owned vocabulary has no hand-kept copy in `scripts/`.** The inventory schema
   (`tests/version-matrix/inventory-schema.json`) owns the verdicts and their `resolves` flags, the test-ref forms, the
   list separators and the retired-witness mark; a script reads them through `inventory_schema.load_schema()`
   (`Schema.resolving`, `Schema.defective`, `Schema.test_ref_forms`, `Schema.test_ref_sep`, `Schema.code_location_sep`,
   `Schema.editions_sep`) and the module's constants (`RETIRED_WITNESS_MARK`), splits a list field with `Schema.split`,
   and takes the raw entries (to plant in a self-test, or a history commit's) from `inventory_schema.raw_schema(tree)`,
   the one parse of the file; never by retyping them, by a second parse of the JSON or by a hand split on a separator.
  The drift assertion is `scripts/spec/schema_readers.py --check`, run over the tree
   by its self-test (`scripts/selftests/spec/schema_readers/`, every gate of a change that touches a script, and CI):
   outside `inventory_schema.py` no live Python file names the schema file as a path, parses it, or hands a schema
   separator to `str.split`. Measured: 11 findings in 6 scripts (`rename_diagnostic_prefix.py`'s parse of the
   mark, `normalize_batch.py`'s two inline splits, the conformance generator's four editions splits, `session_probe.py`'s
   probe of the file, `inventory_view.py`'s and `audit_witness_loss.py`'s parses), plus 11 parses through the former
   `SCHEMA_PATH` constant (deleted) or `docchecks/register.py`'s alias of the path, which the scan, reading one call at a
   time, does not see (its named residue); 0 of either after it. The form table's reader,
   `normalize_batch.py`, also plants a schema with a new form and a new separator and shows them carried through
   (`scripts/selftests/spec/normalize_batch/`).

**Names: what changes, what does not, and the one owner question.**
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
  rule 1 does not force a flip: the census's rule is the project's `RootNamespace` plus its folders, and the
  compiler's `RootNamespace` is `WiseOwl.Cobol` (`WiseOwl.Cobol.Compiler.csproj:16`); Draft 2 had decided the flip from R64 #3,
  which was the owner's to decide. The owner chose shape A of the two Draft 3 put:
  - **Shape A — the roots become the project names (CHOSEN):** `WiseOwl.Cobol` → `WiseOwl.Cobol.Compiler`; the front end's,
    the editions leaf's, the CLI's and the test roots already ARE their project names since the product rename (kb/Work
    the product rename), the generated parser through the single-sourced `<AntlrNamespace>`; it reverses PROJECT_ORG §1.1 and
    resolves the `Oo/` folder-namespace disagreement by itself (`Oo/` under `WiseOwl.Cobol.Compiler` is `WiseOwl.Cobol.Compiler.Oo`). Files (*text scan,
    provisional*): the editions flip edits the `using` lines of 117 binding, code-generation, validation and OO files
    and 48 test files, the front-end flip 113 and 152, the compiler flip every compiler file (288) and about 650 test
    files. So every flip is a wide wave: it runs between fix-lane trains only when no running train edits the same
    member of those files (the member partition, §8.7), which in practice means a quiet fix lane. The oracle: IDENTICAL for these four (no emitted `.g.cs` and no diagnostic stream names a
    compiler namespace, checked over the 14 characterization snapshots and the oracle blobs). Cut 3: the runtime root's
    flip to `WiseOwl.Cobol.Runtime` (given, v1.0) becomes the first of five flips to one spelling. The four waves:
    the editions, then the front end, then the CLI, then the compiler (last; it resolves the `Oo/` disagreement); `PROJECT_ORG_DESIGN.md` §1.1 and `DESIGN-module-topology.md` §2.2 record the
    reversal.
  - **Shape B — PROJECT_ORG §1.1 stands (not chosen):** the roots stay `WiseOwl.Cobol`, `WiseOwl.Cobol.Frontend`, `WiseOwl.Cobol.Editions`,
    `WiseOwl.Cobol.Cli`; rule 1 holds against each project's `RootNamespace` as the census already measures it
    (`Oo/` declaring `WiseOwl.Cobol.Compiler.Oo` under the root `WiseOwl.Cobol`) is a 13-file Move like the other 18
    disagreements (the namespace follows the folder, `WiseOwl.Cobol.Oo`, or the folder follows the namespace); and
    `DESIGN-module-topology.md` §2.2's `WiseOwl.Cobol.Compiler` row is corrected to the csproj's `WiseOwl.Cobol`. Files: none
    beyond the 19 Move notes. The oracle: unaffected. Cut 3: still flips the runtime to `WiseOwl.Cobol.Runtime` (given), so
    after v1.0 the runtime is the one root spelled with dots, which PROJECT_ORG §1.1 then records as its exception.
- *Cut 3 is more than a `using` line.* The emitted bodies name runtime types fully qualified inline — the oracle blobs
  carry `WiseOwl.Cobol.Runtime.Exceptions.ExceptionCatalog.IsFatalIoStatus` 6,249 times (from
  `Lowering/Verbs/IoStatusClass.cs`) and `WiseOwl.Cobol.Runtime.IO` 1,185 times — so Cut 3's oracle difference is every
  case that emits an I-O status check or a qualified runtime name, not one line per case; the plan's Cut 3 already
  routes every runtime reference through the `RuntimeApi` façade and takes ONE reviewed re-baseline, which §8.3 (9)
  keeps true by making that façade the `RuntimeMembers` catalogue first.
- *The emitted program's namespace is given*: `Cobol.<S>` per `DESIGN-external-repository.md` §4.5. The
  external-repository design's `WiseOwl.Cobol.Runtime.Repository` attribute family is spelled under the runtime root and
  follows Cut 3 mechanically; nothing in that design is reopened.
- *Two namespaces named `Validation` at two layers* (`WiseOwl.Cobol.Binding.Validation`, the statement rules a binder
  applies while binding, 4 types; `WiseOwl.Cobol.Validation`, the post-bind passes, 25 types) is a naming defect rule 5
  catches: the binding-layer one is renamed to say what it is (`StatementRules` is the shape; the Extract of that census finding is where it happens).

**Tests.** R64 puts `tests/` in scope and kept today's test layout "until zero GAP"; the owner dropped R69 §2's hold on binding and code-generation restructuring ("Drop it"), so the re-home is a wave like any other, between fix-lane trains under the file-set
partition (§8.7): a test file the in-flight train edits defers the wave that moves it. Measured: `WiseOwl.Cobol.Tests.Unit` holds 449 files, 435 of them in
the one flat namespace `WiseOwl.Cobol.Tests.Unit` (12 in `.Collation`, 2 in `.Unicode`); `WiseOwl.Cobol.Tests.Conformance` holds
200 files in one flat namespace. **The linked shared harness (`tests/_shared/`) has its own root**, because rule 1's
"project root plus folder" names a different namespace for each project that links one file and no declaration can
satisfy them all: `tests/Directory.Build.props` links the whole folder into every test project under its REPOSITORY
path (`_shared\%(RecursiveDir)`), and the folder is one namespace named for that path, `WiseOwl.Cobol.Tests.Shared`, each
subfolder extending it (the gate's test framework, shard and retry hooks, orderer and leg audit are
`tests/_shared/Gate/`, `WiseOwl.Cobol.Tests.Shared.Gate`). `SharedHarnessLayoutDriftTests` (RepoDrift)
holds rules 1-3 there: every file's namespace is the root plus its folders, every file is named for a type it declares,
and a file's second public type is allowed only as a member of its closed family (it names the file's type as its base,
as the slot ladder of `ITestPartitionSlot.cs` does). The census does not measure it, since it inventories the `src/` projects alone (its `folderNamespace` reads a
document's project-relative path, which for a linked file starts `..`); when rule 6's per-type columns extend to the
reader projects they resolve a linked document by its repository path, and the drift test's rule becomes the census's.
Rule 1 applies: a
test file lives in the folder of the subsystem it tests, mirroring `src/` (`tests/WiseOwl.Cobol.Tests.Unit/Binding/…` →
`WiseOwl.Cobol.Tests.Unit.Binding`), a drift test in the folder of the boundary it pins, and the 278 `*DriftTests.cs` are
the first population to re-home because their `<summary>` names the files they govern (`drift_rules.py` already reads
them). The gate is unaffected: `scripts/gate_plan.py` keys every case on its display name's class and method
(`name_key`, gate_plan.py:16), not its namespace, and a stale impact-map key only changes the order, never what runs
 (kb/Work PB1708). The oracle is unaffected: `ArchOracleDriftTests` enrolls row sources by attribute, not by name.

**Scripts: an artifact the tooling reads has ONE Python reader** (R2 findings at cd85e4901).
The rules above are written for C#; for `scripts/` the same "one rule in one place" reads: a script that needs a
fact about a shared artifact imports that artifact's reader and keeps no parser of its own. The ANTLR grammar under
`src/WiseOwl.Cobol.Frontend/Grammar` is read by `scripts/spec/grammar_source.py` (`read()` → `Rule(name, kind, file,
first_line, last_line, body, source, lead)`, comments and actions blanked, the population asserted), which replaced
three private readers that did not agree on which rules the grammar declares (the dossier's missed 78 of 1,205);
its self-test plants each trap they fell into and refuses
a script that declares one of their names again. The `docs/CONFORMANCE.md` register tables are read by
`conformance_source.Conformance.rows_at` (with each row's line, for a line-by-line reader such as the Phase-B
dossier), the rule catalog by `inventory_schema.Edition.rules` and the traceability inventory by
`inventory_view.inventory`.

### 8.3 Decomposition of each god class

**Method.** For each of the 52 candidates (census `godClasses`; the finding's `responsibilities` gives the partial
concerns and the member-name subjects, its `measure` the sizes and fan), the responsibilities are read from the
members and partials, the target types are named, and the seam each exposes is named. That is all this section holds.
The order of extraction and what blocks each one are register content: each candidate is one Extract note
(`census_ids:` naming its finding), and the note carries its sites, its measures, its order code and
its `blocked_by`. Where this section designs an extraction ORDER (the entries below), the candidate's note is
step 1 and every later step is its own note, blocked by the step before it, because `plan_wave.py` groups NOTES
(`plan_wave.py:217-221`): one note is one wave, so a decomposition the planner must run as eleven waves is eleven
notes. The steps, their sites and their blockers are records in the targets file and the notes it renders
(`file_census_notes.py --targets … --rerender` keeps the two equal), and a note claims only its own step: a class
note's target, seam and sites are step 1's, and it names the later steps by note id only. This section names each
entry's step notes and holds no measure, count or blocker of its own: the census record and the notes hold those. The
order codes, defined once: **A** a wave between fix-lane trains under the file-set partition (§8.7), whatever its
layer; **C** after a named prerequisite (an external-repository slice of §8.6, or another
Extract note), then the same. There is no B: the order that held binding and code generation for GAP near zero is
gone (the owner dropped R69 §2's hold on binding and code-generation restructuring: "Drop it"). "Leaves first" stays the planner's preferred order. "Which candidate is hot" is a query the dispatcher runs at wave time over the open notes that
name the type; this document keeps no count of it.

**(1) `WiseOwl.Cobol.Binding.DataBinder`**.
*Responsibilities, from the partials and the pass list.* The data-description pipeline whose pass BODIES were its
methods (at the census, `BindPipeline.Build` registered its `BindPass` rows as lambdas over the binder,
`d => d.ExpandTypes()`). Steps 2-4 made each row one `IBindPass` class,
`Binding/Passes/<Name>Pass.cs`, from `SynthesizeImpliedPicturesPass` to `MarkFileRecordImageLeavesPass`, listed in order by
`BindPipeline.Build`; a pass class holds its name, its phase contract, its `PassViews` and the rule code only it asks (its
exclusive call closure on the binder moved with it; the rule code another asker shares stays on the binder until that asker's
concern binder lands). No row keeps its rule code on `DataBinder`: four rows schedule a concern binder's entry
(`ResolveFilesPass` calls `FileControlBinder.ResolveFiles`, the post-build half of the FILE concern;
`ResolveReports`, `CallBindExternalAndGlobal` and `OoRouteMethodRedefinesBackings` call `ReportSectionBinder`,
`LinkageBinder` and `OoDataBinder`), and `BindPassBoundaryDriftTests` fails on any method of a row's name left on the binder. The rows run under the
`PassPhase` watermark (`Passes/IBindPass.cs:23`: None, TypesExpanded, UsageResolved, SignResolved,
RedefinesClassified, StrongTypeChecked, OccursResolved, FilesResolved, FileRecordsScreened, ReportsResolved,
ExternalAndGlobalBound, StorageCellsClaimed, StaticStorageRouted, FileRecordImageLeavesMarked, ProcedureBound, UsageCollected,
StorageComputed, PlacesBuilt, EditionConformanceChecked); §2023:12.3's configuration facts ("The configuration section specifies aspects of the data
processing system that are dependent on the specific system", §2023:12.3.1) in `Switches` (now `SpecialNamesBinder`) and the I-O-CONTROL
paragraph's (§2023:12.4.6, the input-output section, not §2023:12.3) in `IoControl` (now `FileControlBinder`); §2023:13.18's clauses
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
  (`StatementValidation.ResolveFileWord` / `ResolveRecordName`) and the report a report-name names
  (`ReportWriterBinder.BindReportNameSeries`) — each keyed by the parse node, and by the procedure drivers with each source
  element's procedure state (its files, configuration, effective OPTIONS and own USE declaratives; `BinderDriver.BindUnitProcedure`,
  `OoDriver.RecordMethodElements`). It is read whole after it by `FlagConformancePass`, which therefore resolves no name and enters
  no binder scope: it does not rebuild the unit and method scope maps, enter `ActiveMethodScope`, push the method's OPTIONS or
  resolve any operand a second time, which would make each scope rule it missed a defect of its own.
And procedure binding itself keeps state on the binder that is no fact at all, in three shapes the data pipeline has
no word for:
- a **scoped override**: `Options` is swapped, per METHOD, to the method's own OPTIONS model for that method's
  sentences and restored after (`Bound/StatementBinder.cs:350-374`; §2023:11.9.4 GR1), and read per
  statement (`ExpressionBinder.cs:703`, the default rounding; `IntrinsicBinder.cs:2598`, the arithmetic mode). Frozen
  as a value slice, a method's bare ROUNDED would take the class's mode: different emitted C#, and a wrong answer;
- an **ordered drain queue**: `PendingPreOps` and `PropertyOps` (`Binding/OoPendingPropertyOp.cs`, the queue's entry type) are
  statement-scoped, mark-on-entry and drain-own-suffix: a statement marks the count when it starts binding and takes
  only the entries registered after its mark, removing them (`ReferenceResolver.ObjectProperty.cs:266`, `RemoveRange`),
  so a reference in an IF condition belongs to the IF, not to an arm that binds later; neither append-only nor frozen;
- a **scope cursor**: `OperandEvaluations` is saved, zeroed and restored around each statement
  (`StatementBinder.cs:432-498`), and `ActiveMethodScope` is set per procedure-table entry (`Binding/Model/OoMethodDataScope.cs`, the scope it holds;
  `BinderContext.cs:150`).
And around a unit's data phases `BinderDriver` writes three more kinds of state, none of them an `IBindPass` (R1
Draft 6 re-modelled them from the code after the fifth refuter, G2):
- a **configuration seed** (`BinderDriver.cs` → `ConfigurationStep.Produce`, `Binding/ConfigurationStep.cs`, the one producer, over a `ConfigurationSource` of `Own | Contained | ClassHalf`):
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
  `OdoReferenceChecking`, `AutomaticPropagation`; `BindUnitData`, `BinderDriver.cs:667-683`, writes them after
  `data.Bind` for the outermost unit too; the class loop writes `ExternalDescribe` and `OdoReferenceChecking` on both
  halves and three flags on each method, `OoUniversalCheckingHere` (§2023:14.9.23.4 GR7c's method half, folded at the
  procedure division header), `ExternalCheckMaskHere` and `AutomaticPropagationHere`, `BinderDriver.cs:112-147`; code
  generation reads them, `ProgramEmitter.cs:255,396,747,753` and `OoEmitter.cs:504,539,1212,1322`);
- for a contained program, the **GLOBAL merge** (§2023:13.18.27.4 GR1: "A constant-name, data-name, file-name, report-name,
  or screen-name described using a GLOBAL clause is a global name"; §2023:8.4.6.2), which writes the child's state after its
  data phases have frozen (`BinderDriver.cs:685-751`): it adds the containers' GLOBAL files to `FilesByName` by
  `TryAdd` (a local declaration shadows) and their other files to `ContainerLocalFiles`; inherits their GLOBAL reports
  (`SymbolTable.InheritReport`, listing step 6b slice 5) and GLOBAL subtrees with their depth (`InheritGlobalSubtree`: `ByName`, `Conditions`,
  `IndexNames`, `_capacityRegisters`) and bridges; marks the formals' omitted-argument guards (`MarkFormals`);
  and drops the inherited constants a nearer name hides (`DropShadowedConstants`), nearest container first. Its seed
  half runs before `data.Bind` (`InheritGlobalConstants`, `InheritGlobalTypeDecls`, `ReserveInheritedMemberNames`,
  `BinderDriver.cs:640-654`), because the child's first phase reads it.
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
`StatementBinder.BindClassBody`); an **ordered drain queue** (`DrainQueue<T>`: `Add`, `Mark()` and `DrainFrom(mark)`,
which returns and removes the entries after the mark in registration order, plus the two operations the binders
proved they need: `InsertAt(position, …)`, the evaluation-order placement a freeze makes ahead of a later operand's
entries (`SendingValueTemp.Positioned`, `StatementBinder.FreezeOdoExtentBeforeRefMod`; §2023:14.6.4), and `Since(mark)`,
the read of an operand's entries without taking them (the reference resolver's enclosing-occurrence capture); it holds
`PendingPreOps` and `PropertyOps`, the former `OoPendingPropertyOps`, and the window protocol over the two, mark on
entry, drain the suffix, stamp each step an operand evaluation, hoist it or attach it per evaluation, has ONE owner,
`OperandEvaluationWindow` (`StatementBinder.Window`), never one of its four producers: every `DrainFrom` of
the two lists is the window's (`TakeOperandSteps`, `Capture`, `TakePropertyOps`, `PlacePropertyGetsAtArgument`), save two hand-offs that stamp nothing, `SendingValueTemp.Positioned`'s reorder (a `DrainFrom` put back with
`InsertAt`) and the property prelude (`ObjectPropertyResolver.ResolveObjectProperty` moves identifier-3's own pre-ops into the
`OoPendingPropertyOp` it registers, and they travel with that reference's GET), which
`OperandEvaluationWindowDriftTests` holds); and a **scope cursor** (`Cursor<T>`:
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
endianness, `BindEntry`; §2023:11.9.4 GR1), pinned by `EntryOptionsReaderDriftTests`. Code generation has its own scoped override,
`EmitContext.Options`: `OoEmitter.EmitMethod` pushes the method's OPTIONS model around the method's LOCAL-STORAGE
initializers, instead of assigning `DataBinder.Options` and restoring it. The three shapes hold no
binder type, so they live in compiler.model (`Binding/Model/RestoringScopes.cs`), below both of their users; so do
the checking slices' records (`UnitChecking`, `MethodChecking`, `Binding/Model/CheckingSlices.cs`) and the
visible-file view (`FileNameScope`), which code generation and the statement binder read. The three kinds `BinderDriver` writes around the data phases take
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
`OoRepositoryScope` in slice 8, which the `DataBinder` Extract waits for. The **checking fold** is two value slices with ONE producer, `CheckingFold`: `UnitChecking`
(the five unit flags) for every program unit and every class half, after the unit's data phases (where `BindUnitData`
writes them today) and before ProcedureBound; and `MethodChecking` (`OoUniversalChecking`, `ExternalCheckMask`,
`AutomaticPropagation`) for every method, folded from the group's `TurnState` at the method's own lines as
`BinderDriver.cs:112-135` does today, after `ResolveOverrides` and before any body binds, read through the method
symbol as today. `OoUniversalCheckingHere` is a binder-state kind of this shape, not a sixth one: a `TurnState` fold the
binder writes once and code generation reads (`OoEmitter.cs:539`). The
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
receiving chokepoint's (`ExpressionBinder.ConstantStoreProhibition`), and `DeclaredNearerThan` lives with the name classes (`DataBinder.NonDataNames.cs`).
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
EVERY unit (an outermost program and each class half included) is the driver's unit loop, and the oracle proves it,
because an outermost unit missing its flags changes the emitted checks. For the inheritance merge, `ValidateDag` checks
that `GlobalsSeeded` precedes every data phase and `GlobalsInherited` follows them and precedes ProcedureBound, that only
`InheritStep` produces `InheritedGlobals`, and that every reader declares it and runs after the phase that writes it; the
step and `ConfigurationStep` read the containers' slices through the containers' binders, and the drift tests pin their
writers (`DataBindStateBoundaryDriftTests`): *the estimate that they could receive the containers as `DataBindResult` was
wrong*, because a container's result is made after the group tail and its children bind before it. Neither checks the merge's order (nearest
container first, a local name shadowing), which stays the step's loop, as today, and the oracle proves it.
`ValidateDag` checks nothing about the three procedure-bind shapes, because they live inside ONE phase
(ProcedureBound), where order is the statement walk's, not the pass list's; what holds them is the type: no
`IBindPass` declares `ProcedureBindState` among its views, a scoped override and a cursor change only through a
restoring scope (a cursor's `Advance` moves it inside the open scope only), and a drain queue admits no removal but
`DrainFrom` its own mark. Who writes a value slice, which the types cannot say, is pinned by
`DataBindStateBoundaryDriftTests` (the checking slices are written only with `CheckingFold`'s answer;
`InheritedGlobals` only by `InheritStep`). That a statement drains exactly its own suffix stays the statement
walk's duty, as today, and the oracle proves it. Most of a data pass's output is mutation of the `DataItem` forest
(`UsageInheritancePass` writes `item.Pic`, `DataBinder.cs:6752,6775,6816`), which no slice declaration covers: those
writes stay ordered by the explicit pass list, exactly as today, and the oracle proves the order; the type system takes
over where binding ends, because `DataBindResult` hands out the forest with `DataItem` immutable. One
class per pass implements `IBindPass` (`BindPipeline.Build` is the explicit ordered list of those
classes; no reflection; a pass still takes the binder in `Run` until step 11 gives it only its views); one binder per non-pass concern: `SpecialNamesBinder` (the former `Switches` partial: SPECIAL-NAMES and the
OBJECT-COMPUTER alphabets and classification, §2023:12.3.6–§2023:12.3.7), `FileControlBinder` (FILE-CONTROL and I-O-CONTROL, §2023:12.4.5–§2023:12.4.6: the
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
(`SymbolTable.InheritConfigurationNames`), so the binder carries no `InheritFrom` and the data binder no `InheritConfiguration`. The REPOSITORY specifier
screens and the configuration-literal readings are `DataBinder.Configuration.cs`. The emitters read no slice: they read
`ConfigurationFacts`, the value the slice makes for `DataBindResult` (`ConfigurationSlice.Facts`; the Extract removed the
emitters' pairs onto `ConfigurationSlice`).
*`FileControlBinder`'s decomposition.* The built binder below is four binders that share no state, and each
becomes a type: `IoControlBinder` (the I-O-CONTROL partial, made once as `DataBinder.IoControl`), `FileSectionBinder` (the FD
and SD entries with the obsolete FD clauses, the PADDING reader and the written report-names the FD records),
`FileCollatingResolver` (the key-level and file-level COLLATING SEQUENCE clauses and their resolution) and `FileResolver` (the
post-build half, `ResolveFiles`, and the post-build screens it calls), which leaves `FileControlBinder` the SELECT entries with
one reader per clause family. Each takes the data binder as the carved binders do. A step that renames a file and leaves its
members untouched keeps the stored code reads that name them by a re-site (DESIGN-spec-conformance-review.md section 10.6.1); a
step that edits or re-homes a named member carries their re-read. Each type is one step, in the order written, and the
steps are notes of the register.
*`FileControlBinder` as built.* The same shape, `DataBinder.FileControl`, over four files: `FileControlBinder.cs` (the SELECT
entries, `BindFileControl`; the RECORD KEY and ALTERNATE RECORD KEY source phrase; the key-level and file-level COLLATING SEQUENCE
clauses and their post-build resolution, `ResolveFileCollating`; the ORGANIZATION, ACCESS MODE, SHARING and LOCK MODE mappers),
`FileControlBinder.IoControl.cs` (the I-O-CONTROL paragraph: the SAME clauses' membership model and syntax rules, APPLY COMMIT and the
record-area link), `FileControlBinder.FileSection.cs` (the FD and SD entries, §2023:13.4.5 and §2023:13.4.6: `BindFileSection`, the RECORD,
BLOCK CONTAINS, LINAGE and CODE-SET clauses, the implied record of a record-less FD, the implicit record-area link and the
SELECT-has-a-description screen, §2023:12.4.5.2 SR3) and `FileControlBinder.Resolve.cs` (the post-build half, `ResolveFiles`: FILE STATUS, LINAGE, ASSIGN USING and the
key resolutions with the clause syntax rules each applies over the resolved item). It owns `SelectedFiles` (the SELECT-declared files,
§2023:12.4.5.2 SR2/SR3), `SuppressWhenOperands` and `ApplyCommit`; the files themselves are the `FileSlice` of `DataBindState`
(`State.Files`), where the FD, the report section and the file resolution reach them. What stays on the data binder is what is not a file
concern: the clause-operand resolvers every section shares (`ResolveClauseOperand`, `ClauseDataName`, `KeyReference`), the entry
walk (`BindEntries`) and the VALUE-literal readers. The COLLATING SEQUENCE alphabet class test, shared by the file clause, PROGRAM COLLATING SEQUENCE and SORT/MERGE, is an alphabet
question and lives with the alphabets, `SpecialNamesBinder.CollatingAlphabetFault`. `ConfigurationBindersBoundaryDriftTests`
pins both binders: the data binder declares no member a binder declares (no forwarder), and each binder is made in one place. During
procedure binding the
binders read the value slices (frozen, but for the two late doors of `ForestSlice` and `StorageTierSlice` named below), append and early-read the fact sets, and use `ProcedureBindState`'s three
shapes, all through `BindSession`; after the group
tail (StorageComputed), when every slice is frozen and every fact set complete, the output is `DataBindResult`, the
immutable record that replaces `DataBinder` on `BoundUnit.Data`, `BoundCompilation.InterfaceData` and
`EmitContext.Data` (§8.1's largest refusal). *As built:* `DataBindResult` (`Binding/Model/DataBindResult.cs`) is
made once per element by `DataBinder.Result`, called by `ElementBinders.Freeze` after the group tail and the validation
passes (it refuses a binder whose watermark is not the tail's terminal phase, `EditionConformanceChecked`); it carries the
frozen `ForestSlice`, `FileSlice` and `StorageTierSlice` (moved to compiler.model, `Binding/Model/`, with them), the
`ReportScope` and `UnitChecking`, `ConfigurationFacts` (the six configuration facts the emitters read, made by
`ConfigurationSlice.Facts`), `LinkageFacts` (the linkage roots, formals, RETURNING item, suppressed root fields and EXTERNAL
backings), the range-collation carriers, APPLY COMMIT, the three edition facts, and the answers the emitters ask
the binder (`EmitsStaticReset`, `DeclaredCapacityRegisterTables`, the cell lifetimes `LifetimeOfCell` / `CellFieldsOf`).
The binders and resolvers are binder-side state, `ElementBinders` on `BindSession.Binders` (each program unit, each class
half, each interface): `BoundUnit.Refs` and `OoClassUnit.Refs` / `FactoryRefs` are gone, every binding phase that needs an
element's binder asks the table, and `BinderDriver.Session` hands a binder-side reader (a test of a binder rule) the
session after the bind. The parts of the result name value types that the alphabet-family Move (`LinkageFormal`) and
the report-model Move (`ReportScope`, `RangeCollationCarrier`, `NumericDisplayForm`, `CellLifetime`, `CallExternalBacking`) move to
compiler.model; until then those pairs are tolerated rows of `architecture-edges.json`. `DataItem` is not yet immutable
after binding: that is the seam which `DataBindResult` is now the place to enforce. `DataBinder` keeps only the orchestration that builds the state, runs the
pipeline and returns the result (`DESIGN-module-topology.md` §2.5's "thin orchestrator + named passes", with the
slices and fact sets as the seam it lacked).
**The members the extract widened (as built).** Steps 1–10 widened members of `DataBinder` from `private` to
`internal` so the binders and passes carved from it could reach them. The C# type system says no more than "the assembly",
so the boundary is a drift test: `BinderMemberReadersDriftTests` walks the built compiler (`TypeReferenceWalk.MemberReaders`,
the metadata walk §8.1's edges test uses, recording which outermost types name each member of an owner type) and holds it to
`tests/WiseOwl.Cobol.Tests.Unit/Architecture/binder-member-readers.json`, which lists every non-private member of
`DataBinder` and of the six binders carved from it (`ConstantEntryBinder`, `FileControlBinder`, `LinkageBinder`,
`OoDataBinder`, `ReportSectionBinder`, `SpecialNamesBinder`) and of the services carved from it since
(`ValueLiteralScreen`, `TypeExpansion`, `DescriptionInheritance`, `UserWordDeclarations`) with its readers. A member no other type reads is refused (make
it private), and so is a reader the file does not list, so a new reader of a binder's member is a decision written in the
change that adds it; a stale entry is refused too. A nested type is one member, and a test is not a reader. The landing made
the fifteen members no other type read private (among them the constant binder's `ConstantScope`, `DeclaredConstant` and `ConstantBindState`, the
file binder's `SelectedFiles`, `SuppressWhenOperands`, `ResolveApplyCommit` and `ResolveFileCollating`, and
`DataBinder.InheritGlobalSubtree`, `SymbolicRaw` and `ImpliedReportPicture`) and moved one to its final owner: the
§2023:13.18.38.3 SR20 byte-range test `DependingInsideTableRange` is `DependingAdmission`'s, the one admission of an OCCURS
DEPENDING ON object and its only reader.
**The data binder's own value slices, as built.** *The estimate above was wrong about what is left:* the usage facts,
the sign facts, the REDEFINES classes and the OCCURS facts are fields of the `DataItem` forest (`item.Pic`, `item.OwnSign`,
`item.Class`, `item.OccursSpec`), which the ordered pass list writes and which no binder field holds (the paragraph above); the
tables the binder DID hold were the type forest's roots and name tables, the file tables, the storage-tier channels, the clause
memories the entry walk leaves for the screening passes, and the two implicit registers. They are five more slices of
`DataBindState`, each field in exactly one, each with `internal` mutators and read-only views, and every reader reads them
through `State` (`DataBinder` keeps no forwarder; `DataBindStateBoundaryDriftTests` fails when `DataBinder` declares a
public or internal collection of its own and when a slice's mutator is called from a file that is not its writer):
- `ForestSlice` (`State.Forest`): `Roots`, `WorkingStorageRoots`, `LocalStorageRoots`, the name tables `ByName` and
  `Conditions`, the element's own index declarations (`OwnIndexes`) and type declarations (`TypeDeclarations`) in order, and
  `ScreenNames` (the index-names, CAPACITY register names and type-names are the symbol table's since listing step 6b, kb/Work
  PB5932, the register read gated: a lookup before `OccursResolved` throws), and the inheritance
  tier of a container's GLOBAL names (`DeclaringDepth`, `InheritsGlobalData`, `DeclaresOwnDataName`, which read the tier and
  so live beside it). Its writers are the declaration walk (`DataBinder.RegisterName`, `RegisterCondition`, `BindEntries`,
  `InheritGlobalSubtree`, the post-build TYPE copies through the same funnel) and `DynamicResolvePass`, and one LATE door,
  `AddTemporaryRoot`, which `CompilerTemps` uses for the temporaries the PROCEDURE binders mint (see below); every
  insert takes the method scope that owns the record (§2023:11.7.4 GR5), so a name still joins the index of the
  source element that owns it.
- `FileSlice` (`State.Files`): `Declared` and `FilesByName`, written by `Declare(name, file)` from the SELECT entry
  (`FileControlBinder`) and from an FD or SD that no SELECT specified (§2023:13.4.5.3 SR1, §2023:13.4.6.3 SR1); `DataBindState.VisibleFiles`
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
  These are the slices' two LATE doors, each a method of its own so a drift test pins it by member and by caller
  (`DataBindStateBoundaryDriftTests.TheDataBindersSlices_AreWrittenOnlyByTheirWriters`: `AddTemporaryRoot` from `CompilerTemps` only,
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
consult. What stays private to `DataBinder` is the entry walk's WORKING MEMORY (the VALUE-operand and report-description caches, the
once-reported sets; the not-yet-bound and bound-ahead entry maps, the open descriptions and the description-completion memos
are `DescriptionDemand`'s, the binder the walk reports each entry to and a constant's length phrase demands of):
no other phase can read a private field, so none of it is a fact, and it stays the walk's (step 11,
the final step froze the slices into `DataBindResult` and left the walk's working memory private; `BinderMemberReadersDriftTests`
holds every member another binder reads to its listed readers).
**The report section (step 7).** The `Reports` partial (5,341 lines, of which the first thousand were the report
model types) is three files and two classes. `ReportModel.cs` holds the model types, unchanged. `ReportSectionBinder`
(`Binding/ReportSectionBinder.cs`, `DataBinder.ReportSection`) is the binder: it binds the RD entries
(`BindReportSection`), resolves them after the data division is built (`ResolveReports`, the `FilesResolved` pass of that
name), makes a container's GLOBAL reports visible (`InheritContainerReports`) and answers the report-item refusal
(`ReportEntryReferenceRefused`, §2023:13.8.6.2.3); it reaches the data binder's shared helpers (the clause-operand resolvers,
the picture screens, the unique-id counter) through the `DataBinder` it is built with, which the later steps that extract
those helpers replace one by one. `ReportScope` (`Binding/ReportScope.cs`, `DataBindState.Reports`) is the read side the binder
writes: `Declared`, `Visible`, `Depth`, `NearestInScope` and the refused PRESENT WHEN conditions; it holds no binder, so it is
what `DataBindResult` carries at step 11. (Listing step 6b, slice 5, kb/Work PB5932:) its names are the symbol table's: the
report-names, the sum counters (their reference arm keeps the `FilesResolved` watermark gate) and the lookups over the report
entries (`EntriesNamed`, which the one name-set resolver `SymbolTable.NearestInNameSet` reads ) moved into `SymbolTable.Reports.cs`, and every reference to them is
`SymbolTable.Identify` (docs/rearchitecture/DESIGN-listing.md section 6.7.1).
The code generator, the symbol table and `StatementBinder` read `ReportScope`, a type in `WiseOwl.Cobol.Binding` beside
`ReportModel`, so their new pairs are tolerated in `architecture-edges.json`, and the report-model Move removes them: it names
`ReportScope.cs` in its Sites and moves the type to compiler.model with the report model types it holds (after the parse-context Extract cuts
the parse-context key of its refused PRESENT WHEN set into a verdict on the report model, and `DataBinder.QualifierWalk`, the one SR4 qualifier walk it called, out of the binder: since listing step 6b's remainder slice 3 it is `SymbolTable.QualifierWalk`, private to the table, and the report-entry lookups are the table's too), while the Extract makes `DataBindResult` the
carrier and leaves the type where it is; the `StatementBinder` pair is removed by the `StatementBinder` Extract beside the report-model Move. `ReportSectionBinder` replaces `DataBinder` as the owner of the two `Validation` pairs
(`VersionConformancePass`, `IntegerOperandRules`).
*`LinkageBinder` (step 9).* `Binding/LinkageBinder.cs`, reached as `DataBinder.Linkage`, owns the LINKAGE /
EXTERNAL / GLOBAL facts (the linkage roots, the USING formals, the RETURNING item, the EXTERNAL backings, the GLOBAL roots,
the root fields the emitter must not declare, and the §2023:13.7.3 SR4/SR5 referenceability sets) and every writer of them; it
hands them out as read-only views and the emitter and the repository read them there. It binds over the forest its
`DataBinder` owns, so it takes that binder as `SymbolTable` does (the name tables, `BindEntries` and the unit-kind facts
stay the binder's). The old partial also held two concerns that were never the linkage binder's, and each went where its
neighbours are: the inherited-depth tier of the name tables (`DeclaringDepth`, `InheritsGlobalData`, `DeclaresOwnDataName`,
`InheritGlobalSubtree`) is in `DataBinder.cs` beside `ByName`, `Conditions` and the capacity registers it orders, and
the cell-backing forcer (`ForceStringCanonical`, `CellCanCarry`, `AssignCellComponents`) is in `DataBinder.Ptr.cs`
beside the BASED / ADDRESS OF claims that are its other callers. `LinkageBinderBoundaryDriftTests` pins that the views
are read-only and that the data binder declares no member of a linkage fact type.
*`ValueLiteralScreen` (as built).* `Binding/ValueLiteralScreen.cs`, reached as `DataBinder.ValueLiterals`,
owns the VALUE-clause literal screen (§2023:13.18.63.3): the one funnel every VALUE format's literal passes
(`ScreenValueLiteral`), its category and range halves (`ValidateValueCategory`, `ValidateNumericValue`,
`ScreenNumericEditedNumericLiteral`), the THROUGH pair's one-finding merge (`ScreenRangeLiterals`), the format-2 per-occurrence
screen (`ScreenTableValueLiterals`), the PICTURE digit-capacity screen (`ScreenPictureDigitCapacity`) and the fixed-point
stored shape (`StoredShapeOf`, static, which the §2023:14.7.7 composite reads too). It reads only the `EditionContext`, so the
entry walk, the condition-name binder, `ReportSectionBinder` and the two VALUE passes share one instance and none of them
needs a `DataBinder` member for the rule. Reading a literal out of the parse tree (`RawValueOperandText`) and ordering a
condition-name's values against the collating sequence (`ConditionValueOf`) stay with the entry walk. `ValueLiteralScreen` is
an owner of `binder-member-readers.json`, so a new reader of the screen is a written decision.
*`TypeExpansion` (as built).* `Binding/TypeExpansion.cs`, reached as `DataBinder.Expansion`, owns the
composition of a data description from another: the TYPE clause (§2023:13.18.57.1) and the SAME AS clause (§2023:13.18.49.1).
It completes each type declaration as a declaration (`ExpandTemplate`, with its in-progress map that detects the
§2023:13.18.58.3 SR2 recursion), clones the source's subordinates, condition-names and RENAMES aliases onto a subject
(`ExpandType`, `ExpandSameAs`, `CloneItem`, `CloneConditionOnto`, `CloneRenamesOnto`) and holds the composed subject to
the restrictions the two clauses share through one screen each (`CompositionClause`;
`ScreenComposedBased`, `ScreenExternalRecordTypes`). It composes over the forest its binder owns, so it takes the binder as
`LinkageBinder` does; the description copy itself (`CopyEntryDescription`, which the compiler temporaries share), the
clause-copy wrapper and the late-binding entry points of the description completion stay with the binder, and
`InTypeDeclaration`, the model predicate a dozen readers ask, stays a static of `DataBinder`. `TypeExpansion` is an owner of
`binder-member-readers.json`.
*`DescriptionInheritance` (as built).* `Binding/DescriptionInheritance.cs`, reached as `DataBinder.Inheritance`,
owns the inheritance of a data description's USAGE and SIGN clauses: the §2023:13.18.60.4 GR1 usage walk
(`UsageInheritanceWalk` and its group and elementary arms, with the §2023:13.18.29.3 GROUP-USAGE screens and the one
`.Muted` scope a copied fact takes, `EditionMutedDriftTests`), the §2023:13.18.52.4 GR1 sign walk (`InheritSignWalk`), the
derivations both read (`DeclaredUsageOf`, `InheritedUsageAt`, `InheritedSignAt`) and the two appliers a TYPE or SAME AS
composition also asks (`ApplyEffectiveUsage`, `ApplyEffectiveSign` through the one `WithInheritedSign`). `UsageInheritancePass`,
`InheritSignClausesPass` and the description completion ahead of the pipeline (`CompleteDescriptionAhead`, which keeps only its
memo, asked through `DataBinder.CompletedAhead`) drive it. It takes the binder as `TypeExpansion` does, reading its `Edition`
and `State`; the §2023:13.16.3 SR8 picture-less verdict (`Sr8PicturelessVerdict`) stays the entry walk's, which asks it too.
`DescriptionInheritance` is an owner of `binder-member-readers.json`.
*`UserWordDeclarations` (as built).* `Binding/UserWordDeclarations.cs`, reached as `DataBinder.Words`, is
the one declaration funnel of a user-defined word (§2023:8.3.2.2): `DeclareUserWord` and the rules it asks of a word as
declared (one type per word, at least one letter, a second unqualifiable declaration, a REPOSITORY intrinsic-function-name
used as a user-defined word), the recorder of a configuration name's use, the unit's own name, the COPY words below 2002,
and the REPOSITORY intrinsic membership (`IsRepositoryIntrinsic`, `TryIntrinsicOfThisCompilation`). Every binder, pass and
driver that declares a word calls `Words.DeclareUserWord`. The census itself (`OwnWords`, `WordCensus`) and the COPY words
the driver hands over (`CopyWords`) are init-time facts of the binder and stay there. `UserWordDeclarations` is an owner of
`binder-member-readers.json`.
*Seam:* `IBindPass` over its declared views (value slices and fact sets), `ProcedureBindState`'s three shapes, and
`DataBindResult`; step 1 carries every field named above.
*Step 10, `OoDataBinder`, as built.* `DataBinder.Oo.cs` is gone. `Binding/OoDataBinder.cs` holds a class unit's
OO half, one per binder (`DataBinder.Oo`, made from the init-only `DataBinder.OoRole` the driver sets): the method roster
(`BoundMethods`), the method-scoped roots, the root-to-method owner map (`RootOwner`), the method declaration context
(`BindingMethodScope`, `BindingMethod`, `EnterMethodDeclarations`), `BindMethodData` (a method's LINKAGE and
LOCAL-STORAGE, its header formals), `BindPropertyClauses`, `BindObjectRefDescriptor` and the class-member-name
reservation. It asks the binder for the entry binding every element kind shares (`BindEntries`, `DeclareDataEntries`,
`BindRemainingConstants`, `CompleteDescriptionAhead`, `SealLinkageRules`, now `internal`). What the partial held that is
not OO went to its own home: `Binding/OoMethodDataScope.cs` (the per-method name scope; in `Binding/Model/`), `Binding/CompilerTemps.cs`
(`DataBinder.Temps`: THE ONE constructor of a compiler temporary, the object-reference families that go through it, and
the clone pairs `StorageFormPass` re-syncs), `Binding/OoPendingPropertyOp.cs` (the entry type of
`ProcedureBindState.PropertyOps`), `ProcedureBindState.ClaimInterleavedReceiver` and `MoveBinder.ReceiverOpensAtRunTime`
(the receiver claims, whose one asker is MOVE). The scope-aware resolver's four accessors (`Symbols`, `ActiveScope`,
`ScopeOf`, `NameScopeOf`), the four static-storage channels (`StaticRootFields` and its three siblings, with
`IsStaticMember`) and `IndexDeclarationsUnder` moved, text unchanged, into `DataBinder.cs`: the static channels are
written by `RouteStaticUnitStorage`, the StaticStorageRouted pass, which takes them with it.
`OoDataBinderBoundaryDriftTests` pins the boundary (no `DataBinder.Oo*` partial or member beyond the door; one maker of
the OO binder; one constructor of a compiler temporary). The tolerated edge row `Bound -> Binding` grew two pairs
(`StatementBinder -> OoDataBinder`, `-> CompilerTemps`), removed by the `StatementBinder` Extract with the rest of its pairs.

**(2) `WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog`**: `public static readonly DiagnosticDescriptor`
fields beside four string constants (`NotImplemented`, `StrongType`, `RecognizedNotImplemented`,
`DeclinedOptionalElement`); the census's own data-ize rule fires (its measures are on the note). And its twin: `WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptors` holds descriptors (`CBLnnnn`, `COBOLnnnn`, and twins
whose code is another constant) of a second `DiagnosticDescriptor` record, `(Code, MessageTemplate)` (it has no
severity column: every frontend descriptor is an error by its emit path, and its message is composed only by
`DiagnosticDescriptor.Format`; a frontend row's `severity` is therefore `error`); and `WiseOwl.Cobol.Editions.EditionCodes` holds the four edition-band codes that
`ConstructRegistry`, `CobolWordRule`, `VersionConformancePass` and the frontend's `CobolErrorListener` all read.
*Target: data plus a generator, keeping every identity.* One data file,
`src/WiseOwl.Cobol.Editions/Diagnostics/diagnostics.json`, holds every row of the three. The row schema is the union of the
records, so nothing a descriptor carries is lost: `catalog` (`DiagnosticCatalog`, `DiagnosticDescriptors` or
`EditionCodes`, the generated type the row lands in), `name` (the C# field name, the identity the callers use), `code`,
`id`, `severity`, `message` (the editions record's title, or the frontend record's message template), `citation`,
`suppressKey`, **`permissiveInert`** (`DiagnosticDescriptor.cs` declares it; catalog rows set it,
`DiagnosticCatalog.cs:3333,3344,3355`, and `EditionContext.cs:310` reads it to keep those declined optional elements
inert under `--permissive`, so a schema without it would silently change behaviour the default-mode oracle never
exercises), `annex`, `doc` (the XML summary), and **`twinOf`**: the frontend rows that are parse-layer twins of a
catalog row (the eight `COBOLnnnn` fields of `DiagnosticDescriptors`) carry no `code` of
their own but `twinOf: "<catalog>.<name>"`, and the generator emits the reference (`Code =
DiagnosticCatalog.GoToFormatShape.Code`), so the code is written once and a twin round-trips exactly as the source
spells it today. And **`family`**: catalog rows take their code from the private constant `NotImplemented`
(`COBOL0899`) or from `StrongType` (`COBOL1533`) (`DiagnosticCatalog.cs:44,47`) — the split-code families
the existing test exempts by name (`DiagnosticRegistryDriftTests.cs:44-57`, `SharedCodes`), and the reason `All`
sorts by code, then id. They are a `families` table in the same file (`{ "name": "NotImplemented", "code":
"COBOL0899" }` and `StrongType`'s), a member row carries `family: "<name>"` instead of a `code`, and the generator
emits the two private constants from the table and `Code = NotImplemented` in each member, so each family's code is
written once. **`suppressKeys`** is the same shape for the suppression keys: rows share the two PUBLIC constants
`RecognizedNotImplemented` (`"recognized-not-implemented"`) and `DeclinedOptionalElement`
(`"declined-optional-element"`) (`DiagnosticCatalog.cs:51,57`), which callers outside the catalog name
(`DeclinedFacilityDriftTests.cs:143`). They are a `suppressKeys` table in the same file (`{ "name":
"RecognizedNotImplemented", "key": "recognized-not-implemented" }` and its sibling), a row's `suppressKey` names a
table entry (never a literal), and the generator emits the two public constants under today's names and
`SuppressKey = RecognizedNotImplemented` in each row, so each key is written once and no caller changes. `EditionCodes` becomes generated from its four rows, so the edition band is single-sourced in the same
file. One generator, `scripts/gen-diagnostics.ps1`, on the pattern this repository already runs
(`gen-constructs.ps1` → `Constructs.g.cs` and `ConstructRegistry.g.cs`; `gen-cobol-words.ps1` → `CobolWords.g4`),
emits `DiagnosticCatalog.g.cs` (one generated partial per band: edition band, digit capacity, directives, §12, §13,
§14, §15, OO, report writer, declined), `DiagnosticDescriptors.g.cs` and `EditionCodes.g.cs` under today's names — so
no caller changes and the three identities (field name, user-visible code, stable `Id`) are preserved — with `All` as a
generated collection expression sorted as today (by code, then id: `DiagnosticCatalog.cs:6877-6878`), and renders
`docs/DIAGNOSTICS.md` from the same rows, so the renderer leaves `DiagnosticRegistryDriftTests` and that test keeps what
only a test can do: rows ↔ `.g.cs` ↔ `.md` agree, no two rows share a code except through `twinOf` or a `family`
(the two sanctioned sharings: a family's members are exempt exactly as `SharedCodes` exempts them today, and the
test reads the families table instead of its hand list), every `twinOf` names a row, every `family` names a
families entry, every `suppressKey` names a `suppressKeys` entry, and no `COBOLnnnn` literal is emitted outside the generated files. The two
descriptor records stay two types: they serve two reporting channels with different contracts (a positional message
template in the front end's bag; a title, a citation and the suppression and permissive behaviour in the edition
catalog), and the duplicated RULE — code allocation — is unified by the one file. PB1708's lesson is honored as stated
there: layer 1 ("modular, data-driven tables") is this change; an entry edit touches one row and the generated files;
each type still initializes in one static constructor, and under the ordered whole-population gate that coupling can
change the gate's order, never what runs. *Seam:* the generated fields under today's names, and the row schema.
*The message is part of the row.* A catalog descriptor states its rule text and its citation once, as one or
more ARMS: `{ name, template, citations }`. `template` is the message a site composes today, with a positional hole for each
name or value the site supplies and a hole for each citation; a citation is the four edition slots `EditionInfo.Cite` takes
(1985, later, 2002, 2014), so an arm renders the clause of the edition in force. The arms are a column of the descriptor record
(`DiagnosticDescriptor.Arms`), so the row schema above, the union of the records, carries them whichever of the two changes
lands first. The emit seam is `EditionContext.Error` and `EditionContext.Warning` over an arm and the site's arguments (and the
`Report` factories of the bound error nodes over the same pair): the seam renders the template, and a site supplies names and
values only. `IsoSection` is derived, the union of the arms' citations, and `Title` is the summary the rendered document
prints (a one-arm descriptor's is its template with the holes named). The checks that read a site's citation today (the
citation analyzers and the two-arm ratchet) read the arm's slots. `DiagnosticRegistryDriftTests` holds a ratchet of the emit
calls that still pass a descriptor with a composed string; each migration slice lowers it, and the last slice deletes the
string-taking overloads with it, after which no emit call outside the catalog can carry a citation. The migration is a
rewriter's, by file set, each slice byte-identical under the section 4 oracle. The arm, the seam, the rewriter and the first
slice are one step; the later slices and the deletion are steps after it, notes of the register.

**(3) `WiseOwl.Cobol.Runtime.CobolIntrinsics`** (its partials: `Dec`, `Exact`, `Float`, `NumvalLocale`,
`RealArgs`, `Select`, `Text`, `TwoPi`; `Intrinsics/` under the root namespace); its members are emitted text
(census reach `emitted-text`).
*Responsibilities.* The partials are ARMS, not families: `Dec`, `Float`, `Exact` and `RealArgs` are the two bodies
every numeric function has (`RenderNum` routes on `AnyRealArgument`), the measured defect shape: a rule corrected in one arm. The families are `Select` (MAX/MIN/ORD-*), `Text`, `NumvalLocale`
(the NUMVAL family), `TwoPi` (trigonometric argument reduction), the statistical and arithmetic functions, and
`CobolDate` (already its own type).
*Target types,* one per §15 family ("Each intrinsic function definition specifies: the name…, the type…, the
arguments…, the returned value", §2023:15.1): `NumericFunctions`, `TrigonometricFunctions`, `SelectionFunctions`,
`NumvalFunctions`, `TextFunctions`, `DateTimeFunctions` (from `CobolDate`), each owning BOTH arms of each function
adjacent behind one entry per function; the shared argument coercions become `NumericArguments`. *Seam:* one static
entry per function on its family type, reached by emitted code through a `RuntimeMembers` handle (9); every rename
lands as one explained oracle difference (§4 item 1).
*As built:* `FunctionValueField` and `IntrinsicArguments` (the `table(ALL)` argument-list ABI, `AllArgs`, `ArgConcat`, `With`,
and the one §2023:15.3 empty-list raise `RequireOccurrences`/`RequireArguments` share) are in `Intrinsics/`; `Values/` names no type of `Intrinsics/`.
*Not an intrinsic:* the arithmetic operator `**` is no §15 function. Its binary64 arm and the one §2023:8.8.1.2 rule-6 screen
every carrier's power asks are `CobolPower` in the value library (`Values/Numeric/`, beside `CobolDec.Pow` and
`CobolExact.Pow`), emitted through `RuntimeApi.Binary64Pow`.

**(4) `WiseOwl.Cobol.Binding.ReferenceResolver`** (its partial and nested types). *Responsibilities, from the members.* Qualification ("Qualification is the specification of superordinate names from the
hierarchy to which a user-defined name belongs", §2023:8.4.2.2.1); subscripts ("Subscripts are used when reference is made to an
individual element within a table of like elements", §2023:8.4.2.3.1) including ALL and index-name subscripts; reference
modification ("Reference modification defines a unique data item by specifying an identifier, a leftmost position, and a
length", §2023:8.4.3.3.1); the item-to-`Place` construction (the ONE builder, `RenamesPlaceBuilderDriftTests`), whose boundary with the code generator `PlaceTableBoundaryDriftTests` pins; the report
counters; object properties; and the closed answer `RefResolution` (`RefResolutionDriftTests`).
*Target types, as built* (each `internal sealed class X(ReferenceResolver refs, DataBinder data)`, composed lazily by the
funnel; the source-scan drift tests read the subsystem through `ResolverSources`, found by what a file declares):
`NameResolution` (`Binding/NameResolution.cs`: §2023:8.4.2.2 over `SymbolTable`, candidates in, uniqueness decided, the COBOL1639
report, the index-name lookup, the §2023:13.7.3 SR4 LINKAGE screens), `SubscriptBinder` (`Binding/SubscriptBinder.cs`: §2023:8.4.2.3, the
subscript list read into typed `Position`s with its SR2/SR3/SR4/SR5/SR6 screens, the subscript-shape screen and the SEARCH
enclosing-occurrence capture), `PositionBinder` (`Binding/PositionBinder.cs`: the ordinal-position binder a
subscript and a reference modifier's bounds both bind through, their landing place: the direct walk, the D18
materialization, the §2023:8.8.1.1 operand screens and the direct-read admission, decided from the item's description and
never from a backend carrier; the Roslyn carrier sets that read must find are `RuntimeApi.PositionReadCarriers`
and `PositionDigitsCarriers`, carrier kinds the C# printer spells, kb/Work PB6849), `WrittenListReader` (`Binding/WrittenListReader.cs`: the static reader of a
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
register views, and the per-resolution state `SegmentDeferred`). *What a resolution may do is fixed at construction*: the statement site is ONE immutable interface, `IStatementSite` (`Binding/IStatementSite.cs`:
the D18 materializer, the §2023:14.6.4 ODO pin, the EC-BOUND-REF-MOD checking query, the property object, the object view),
passed to the funnel's constructor by the statement binder that owns it (`StatementBinder.Refs`), absent for a data-division
resolver, so the two are two constructions and no part holds a settable delegate; a PROBE is a second construction of the
funnel over the same site (`ReferenceResolver.Prober`), so `Probing` is a constant every part reads and nothing saves, sets or
restores it (a commit asked while probing goes back to the committer); and one report per written reference is ONE ledger,
`ReferenceReports` (`Binding/ReferenceReports.cs`, keyed by the written node's identity and a `ReferenceReportRule`), asked
through `ReferenceResolver.ReportOnce`, which a probe is never granted — it replaced the resolver's `Diagnosed`, the three
index-name and LINKAGE-leg sets of `NameResolution` and the three condition-name sets of `ConditionBinder`. *Not built, by
decision:* returning a resolution's effects as data for one commit step to apply. The effects a commit causes are
not the resolver's to hand back: the D18 materializer binds a whole expression through the statement binder (its diagnostics,
its pre-ops, its compiler temps, whose names are numbered in allocation order), so a probe that ran it and discarded the
effects would renumber every later temporary and reorder the in-order diagnostic stream the §4.1 oracle compares; the probe
keeps its effect-free readings (the materializer's occurrence 1, `OoBinder.OoBindPropertyObject`'s descriptions) instead.
*Seams:* `RefResolution` and
`PlaceBuilder` / `PlaceTable`. The Format-2 table SORT of shared storage still asks `PlaceTable.Window` and
`.CurrentOccurrenceCount` at its comparator's run-time element numbers (three `SortEmitter` sites): bound-tree data when SortBinder
builds those windows over `StatementLocal` positions.
*The written reference is the funnel's input.* `ReferenceResolver.ReadWritten` is the one decomposition of a
written reference, and the funnel reads the suffix chain only through it: `WrittenReference` carries the head word, each
qualifier segment with its own subscript group and reference modifiers, the property object, and the node the programmer
wrote, which is the key of `ReferenceReports`. A reference the resolved symbols split (a THROUGH range's alphabet-name, the
subject of an object view, identifier-3 of a property reference, a function result's reference modifier) is a SLICE of that
value and never a new parse node: no binder constructs a generated context for a data reference, and a drift test holds it.
The steps, each a note of the register: the model complete and the funnel reading through it; the trailing-qualifier
slice; then the object-property slices, the report key and the ban.

**(5) `WiseOwl.Cobol.Binding.Procedure.IntrinsicBinder`** (one file; its hand `case Bound…` arms are counted
by its Extract note); with `IntrinsicArgumentRules` and `IntrinsicCatalog` (a table written as
code).
*Responsibilities.* FUNCTION-reference binding per §15 family: argument binding and the argument screens, result
typing (`IntrinsicResultType`), the catalog lookup, the keyword-omitted routing below 2002 (§2023:8.4.3.2.3 SR2, the
sanctioned behavioural read of `DESIGN-version-conformance-pipeline.md` §1.1 item 3), and the per-function windows
(TRIM's argument 2, the FORMATTED-* family, the NUMVAL family, RANDOM, LENGTH and BYTE-LENGTH, the EC-ARGUMENT
functions).
*Target types.* `IntrinsicBinder` keeps the name-to-family dispatch and the routing read; one family binder per
family of (3) (`DateTimeIntrinsicBinder`, `NumericIntrinsicBinder`, `TextIntrinsicBinder`, `NumvalIntrinsicBinder`,
`LocaleIntrinsicBinder`, `ExceptionIntrinsicBinder`); the catalog becomes data (`intrinsics.json` →
`IntrinsicCatalog.g.cs`, the pattern of (2)) carrying arity and domain, the edition windows
(`IntroducedIn`/`RemovedIn`) and the argument-schema rows `IntrinsicArgumentRules` screens — so a new function is a
row plus one family-binder arm. The row carries no runtime member name: the function's name is the key the carrier rules and
the backend's arms read, and the Roslyn backend names each body it emits through a `nameof`-anchored `RuntimeApi` constant
(`IntrinsicBody`, `DateBody`, `LocaleBody`, `EcBody`: the intrinsic entries of the catalogue (9) names). *Seams:* `IntrinsicSig` (the catalog row) and `IIntrinsicFamilyBinder.Bind(IntrinsicSig,
arguments) → BoundIntrinsicCall`, where a family binder READS its phrases and operands and the one dispatcher tail applies
the row arity, the §2023:15.3 class screen and the §15.x.1 result type and builds the node (today
`IntrinsicBinder.PhraseCall` and `RowArityRefused`), so the split moves no copy of the tail into six types.

**(6) `WiseOwl.Cobol.Validation.VersionConformancePass`** (the bound arm and the word checks) with its nested
`ParseArm` (the widest fan-out in the census).
*Responsibilities.* The ONE edition gate (D7, `DESIGN-version-conformance-pipeline.md`): the bound arm over
`BoundUnit` (STOP RUN status, CALL forms, prototypes), the parse arm (one `Visit` per construct family firing
`ConstructRegistry.Check` with its `constructs/` id), the word checks (`reservedWords` and `cobolWords` constructor
parameters; "A COBOL word is a character-string of not more than 63 characters", §2023:8.3.2.1, through `CobolWordRule`),
and the removed and obsolete flags.
*Target types.* The parse arm stays ONE tree walk, and the walk dispatches each context to the gate of the grammar
fragment that defines it — the modules of §8.4 (Identification, Environment with Special-Names, Data, Procedure,
Control flow, I-O, Expressions, OO, Report Writer, Screen, Declined), one `…ConstructGate` type per fragment (`IdentificationConstructGate`, `EnvironmentConstructGate`, `DataConstructGate`, `ProcedureConstructGate`, `ControlFlowConstructGate`, `IoConstructGate`, `ExpressionConstructGate`, `OoConstructGate`, `ReportWriterConstructGate`, `ScreenConstructGate`, `DeclinedConstructGate`), each
owning the checks for its fragment's contexts, plus `CompilationGroupConstructGate` for the core skeleton's; the bound
arm stays `VersionConformancePass`; the word checks (`CobolWords.g4`'s contexts) become `CobolWordGate`. *Why one walk and not eleven:* the diagnostic stream is compared IN ORDER by the oracle (§4.1) and
nothing sorts it (`DiagnosticBag.Diagnostics` returns the insertion list, `Frontend/Diagnostics/DiagnosticBag.cs:14`),
so eleven gates each walking the unit would report a program's diagnostics grouped by gate instead of in tree order,
and the oracle would print DIFFERENT; one walk in today's order, delegating per context, keeps the stream identical by
construction. *Seam:* `Descent IConstructGate<TContext>.Check(TContext context, ConformanceWalk walk)`, registered in
one explicit list. **`Descent`** is the gate's answer to the walk (descend into the children, or not, the gate having
visited what it wants through `walk.Visit(child)`), because the walk prunes today: `VisitDeclarativeSection` visits
ONLY the USE statement of a USE FOR DEBUGGING section compiled without WITH DEBUGGING MODE, never its body, which
keeps the reserved-word funnel off the DEBUG-* register references inside it (`VersionConformancePass.cs:921-937`;
DB103M is the corpus witness), so a seam with no descent decision would add diagnostics to DB103M's stream.
**`ConformanceWalk`** is the walk state, named once and created per walk (one per compilation's parse arm; the
gates are per-walk instances it creates and hold no state of their own, so nothing leaks across compilations): the
`EditionContext`; the debugging posture (`_debuggingModeDeclared`, set by the environment fragment's
`VisitDebuggingModeClause`, `:721-727`, read by the procedure fragment's declarative-section visit and by the word
check, `:2598`, and RESET at each program unit, `:627-630`); the flagged-word set that reports the reserved-word
diagnostic once per word (`_flaggedWords`, `:616`, read by both of the word gate's contexts, `:2600` and `:2639`); and
the over-long-word set that reports COBOL1567 once per word (`_overlongWords`, `:618`, `:2524-2544`). The core
skeleton keeps its own gate, `CompilationGroupConstructGate`, which owns the contexts the core still defines after the
regroup (`programUnit` and the §10 shells, `CobolParserCore.g4#programUnit`); its `ProgramUnitContext` check calls
`walk.BeginProgramUnit()`, the walk's one method that resets the per-unit posture, so the second program of a
compilation group never inherits the first one's WITH DEBUGGING MODE. The walk's context-type → gate map is total, pinned by a drift
test over the generated parser's context types (the chain's first step adds it), so a new grammar rule without a gate
fails the build's tests instead of passing unchecked; and `ConstructRegistry.Check` (existing, the one funnel) sits
underneath. **Which gate owns a context:** the gate of the fragment that DEFINES its rule. ANTLR generates one context
type per rule name, so a rule defined in two fragments makes the map ambiguous: `className` was defined in
`CobolExpressions.g4` and in `CobolOO.g4`, and ANTLR kept the first imported definition, so the OO class-name took the
class-condition keyword set. The two are now two rules — the class-condition operand
`classConditionName` (Expressions) and the OO class-name `className` (OO) — and `GrammarRuleUniquenessDriftTests`
asserts that no rule name is defined in two grammar files, which this map relies on. The map also needs the
identification, environment and procedure fragments the core-defined contexts belong to (§8.4's regroup); the notes'
`blocked_by` carry the order. Why
this partition: a construct's grammar rule (§8.4), its gate and its `constructs/` row then share one name, so a
§2023:14.9 GAP fix lands in the procedure gate's file only — the shape that makes the next case automatic. Then the bound arm and `CobolWordGate`.
*Amended:* the procedure-region rules the bound arm grew after the census — the SORT/MERGE/COMMIT/ROLLBACK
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
the extraction is the same wave as that change: this split and Cut 3 (which deletes the facade) are
ONE group in `plan_wave.py`'s plan (the notes carry what makes it so; the dry run of §8.7 shows it), and emitted calls name the owning type's member through its `RuntimeMembers` handle (9)
(`ExceptionState.Set(…)` becomes the engine's, `ExceptionState.LastName` the record's); the oracle lists ONE explained
difference — every case that raises, propagates or reads an exception changes its emitted call text, with identical
program output — which §4 item 1 allows and Cut 3's one reviewed re-baseline absorbs. Split after Cut 3, the engine
would rewrite the same emitted calls a second time (the second re-baseline item 4a was ratified to avoid), so neither
lands alone. *Seam:* the engine and its parts, reached from the captured `RunUnit` through `RuntimeMembers` handles.
*Steps:* one, grouped with Cut 3.
*Activation context.* The facts that belong to ONE activation are no engine state:
`ActivationContext` (`Runtime/Exceptions/ActivationContext.cs`: the nonfatal selector, the COBOL-85 edition answer, the
activator's EC-EXTERNAL mask and its EC-FLOW-APPLY-COMMIT checking) rides on the activation's `ModuleStack` frame, which the
engine reads through `IActivationIdentity.Running`. `ProgramTable.RunMain` and `CallProgram` push it with the frame, a method's
frame inherits it and its prologue installs its own selector (`ModuleStack.InstallSelector`), and the frame's pop restores
the activator's, so no boundary saves or restores a fact by hand. The one frameless writer is
`ExternalStore.DescribeAtMethodActivation` (§2023:14.9.23.4 GR7d precedes GR7e: the check runs before the method's frame
exists); `ActivationContextTests` adjudicates it and refuses any other writer. This split leaves the context where it is.
*The values layer's raise contract (decided in kb/Work's adjudication).* Deleting the facade leaves the value
kernels with no route to the engine: 16 files of `Values/` (54 uses) raise through `ExceptionState.…`, and
`LocaleCollation` reads `RunUnit.Current.Locale`, a value kernel three frames below any emitted call reaching up through
control. Neither alternative is taken: `RunUnit.Current.Exceptions` at each site is 54 edges from values up into control (and
the per-access AsyncLocal read on a raise path), and an ad hoc engine argument per kernel is no contract. The route: the
values layer declares the ONE condition-raising contract it needs, an interface in its own namespace holding exactly the
members its kernels call (the data, range, bound, subscript, float, storage and locale raises, the
`DataIncompatibleChecking` gate and `EditionRule`); `ExceptionEngine` implements it from above; a kernel that raises receives
it from its caller, and the emitted call passes the captured run unit's engine through its `RuntimeMembers` handle, the
handle Cut 3 introduces, which is why the threading lands with Cut 3 and not before it. `LocaleCollation` takes the current
LC_COLLATE locale from its caller (`Snapshot` and the current-locale resolve receive the `LocaleState`). Until then
`ValuesLayerRaiseDriftTests` holds the count: no `Values/` file names `ExceptionState` or `RunUnit` beyond its measured lines,
and a file's count may only fall.

**(8) `src/WiseOwl.Cobol.Compiler/Binding/Bound/BoundTree.cs`** — a god FILE, not a god type (its measures are on its Extract note's
census columns): the seven `[BoundNode]` roots (`BoundExpr`, `BoundOperand`, `BoundBoolExpr`, `BoundCondition`,
`BoundStatement`, `BoundPerformControl`, `BoundSetTarget`) and their records; the folder's other files already split by
verb family. Also in `Bound/` and not nodes: `StatementBinder` (whose parse-context mentions make most of
`Bound → Frontend.Generated`), `MoveClassifier`,
`MoveOverlap` and `BoundStores`' visitor — the §8.1 rows that tolerate `Bound → Binding*`.
*Target.* One family file per root, named for it (`BoundExpr.cs`, `BoundOperand.cs`, `BoundBoolExpr.cs`,
`BoundCondition.cs`, `BoundPerformControl.cs`, `BoundSetTarget.cs`), `BoundStatement`'s leaves absorbed by the
verb-family files that exist (`BoundCall.cs`, `BoundSort.cs`, …) plus the ones the arithmetic, MOVE, control-flow,
pointer and program-shell leaves need; the rule tables in the file (`ImplicitMovePhrase`, `IntoPhraseRules`,
`EcFeatures`) to `compiler.model`; the binders out to `Binding/Procedure` with `StatementBinder`'s fields as a
`StatementBindContext`. *Seam:* the node families themselves (the unit §8.5 converts) and
`StatementBindContext`. *Steps* (no census god-class finding names the file, so they are designed records):
`StatementBinder` out with `StatementBindContext`; `BoundStores` out (`MoveClassifier` and `MoveOverlap`
stay, §8.1's bound-tree computations); the rule tables; the six small families; and `BoundStatement`'s leaves. The
families step claims the file's §8.2 rule 2–3
findings, so when the census computes those rules the generator does not file a second claim on it.

**(9) `WiseOwl.Cobol.CodeGen.RuntimeApi`** (`Lowering/Roslyn/` under `WiseOwl.Cobol.CodeGen`);
`RuntimeApiGuardTests` forbids every bare runtime name outside it (step 1, routed the last three files,
`NumericRenderer`, `ConditionRenderer` and `OperandText`, and emptied the ratchet's table). That guard sees only the
`Cobol`-prefixed names; the measure is 236 spellings of 132 runtime members of other names (`ExceptionState`,
`DispatchResult`, `HostLanding`, `AcceptSource`, `ProgramRegistry` and more) in the string literals of 24 CodeGen files,
routed each through a `RuntimeApi.Access` constant (`Type.Member`, built from `nameof`), and widened the guard to the
runtime assembly's public type names, counted in every CodeGen file's string literals.
*Responsibilities.* Three member kinds under one name: `nameof` anchors for runtime types and members (`Access`); fragment composers
(`BoolNot(operand)`); and compile-time rule calls into the runtime (`CallEcIsProgramOrExternal`) — by subject the
runtime's own subsystems (`Adapt`, `Store`, `Format`, `Register`, `Group`, `Arg`, `Read`).
*Target: `DESIGN-backend-abstraction.md` §2.3's shape, its catalogue renamed* ("one runtime, one ABI catalogue"):
`RuntimeMembers`, the ONE catalogue of `RuntimeMember` descriptors (declaring type, member name, arity or overload
key, `nameof`-anchored, so a runtime rename is a compile error here for both backends), and `RoslynRuntimeApi`, the
Roslyn backend's renderer over it (today's fragment composers, now sourced from the catalogue); a CIL backend adds
`CilRuntimeApi` over the same catalogue. The compile-time rule calls leave the façade for the binder that asks them,
which §8.1 lets read the runtime directly. **One `RuntimeAbi`, and which given yields:** two givens use the name.
`DESIGN-backend-abstraction.md` §2.3 (an elevation pass, not an owner decision) names its compiler-side
catalogue `RuntimeAbi`; `DESIGN-external-repository.md` (owner-approved, the later decision) has the
runtime declare `RuntimeAbi.Version` and `RuntimeAbi.CallAbi`, its call-ABI integer, read by the runtime's
`ProgramTable.RegisterModule` — a type in `WiseOwl.Cobol.Runtime`, which references no project. With both, every emitter
that has `using WiseOwl.Cobol.Runtime` would see two `RuntimeAbi` types (CS0104) and the implementer would decide which
design yields. The later, owner-approved design keeps the name: `RuntimeAbi` is the runtime's version and call-ABI
type, and backend-abstraction §2.3 is amended in this change set to name its catalogue `RuntimeMembers`;
nothing else in §2.3 changes. Draft 1's split of the catalogue into one class per runtime namespace stays withdrawn: a
catalogue of descriptors is a table whose size is the runtime surface's size, not a second responsibility, and
grouping its members by runtime namespace inside the one type is enough to make the runtime's §8.2 Move waves read.
*Seam:* `RuntimeMember`. A runtime extract that renames emitted entries
(`CobolIntrinsics`, `CobolNum`, the `ExceptionEngine` split) needs the catalogue first, and one whose emitted names do
not change (`CobolDec`, `CobolEdit`, `CobolDate`) does not (the notes carry the blockers). The chain edits `RuntimeApi.cs`
and the binding and code-generation files that call it (the note carries the count), so it is not a leaf: it is B.

**(10) `WiseOwl.Cobol.Compiler.Binding.NameTables.SymbolTable`** — no candidate of the R0 record: listing step 6b gathered every name table
into it after R1 was approved (`DESIGN-listing.md` section 6.7.1), and the R2 review found it. **Designed (kb/Work PB6476, the decision record); built: step 1 (the namespace and the call-site rule), step 2 (
`NameKeys`, `ObjectClassNames`, `RepositoryScope`, the key half's call arm and the ratchet), step 3 (typed
identification), step 4 (the method tier), step 5 (the rest of the group tier), step 6 (the comparisons), step 7 (every report leaves the namespace), step 8 (`ElementEntries` and the leaf tables), step 9 (`ProcedureNames`, `PrototypeNames`, `FileNames`), step 10 (`ReportNames`, `ConstantNames`), step 11 (`TypeNames`, `IndexNames`, `CapacityRegisterNames`), step 12 (`DataNames`, `ConditionNames`, `QualifierChains`) and step 13 (`NameSet`, `Declarations`, `SymbolTable` one file): the decomposition is built.** Its notes are R2 findings and hand-filed step notes, not records of the targets file, so `file_census_notes.py --rerender`
does not own them.
*Responsibilities, from the partials and the members* (as the type stood before the decomposition; since step 13 it is one file, the composition of the tables below). One `partial class` in the files of `Binding/NameTables/`, which declare
`namespace WiseOwl.Cobol.Compiler.Binding.NameTables` (step 1). Seven things live in it:
- **The compilation group's tier**, one object per group and no member of an element's table: the object-class-names and
  interface-names with their import and their answers (`ObjectClassNames`), the REPOSITORY scope of one source element read
  from the parse tree (`RepositoryScope`), the function units by word (`FunctionUnitNames`; these are top-level types of the namespace since step 5), the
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

*The ownership unit is the namespace, and its name is `NameTables`.* `NameTableOwnershipDriftTests` rules (1), (2) and (5) define
"inside the one store" as lexically inside the type, so a table, a `CobolName` or a name comparison can only be a member or a
nested type of `SymbolTable`: the rule that keeps names in one place is also what makes the type grow. The unit becomes the
namespace `WiseOwl.Cobol.Compiler.Binding.NameTables`, folder `Binding/NameTables/` (§8.2 rule 1): a type of that namespace may
hold a name table, make a `CobolName` and compare names, and nothing outside it may. A type cannot be the unit, because every
sibling table would then need a second rule to admit it; a folder path cannot, because §8.2 rule 1 already makes the folder and
the namespace one fact. The folder cannot keep its name: a namespace `Binding.SymbolTable` beside the type `Binding.SymbolTable`
makes every `SymbolTable` in `Binding` bind to the namespace (CS0118). The type keeps its name, which every
caller and design document uses for the element's table; the folder takes the name of what it holds. `Symbols` is not
used: `WiseOwl.Cobol.Compiler.Symbols` is the snapshot's layer (`compiler.symbols`), and a second `Symbols` segment under
`Binding` would hide it from every partially qualified name there. The namespace joins `compiler.binding` (§8.1 row 9; the table
reads the binder and the binder reads the table, which one layer permits).
C# has no namespace-private access, so what the compiler enforced through `private` the drift rule enforces by symbol. Rule (1)
refuses a name-keyed table outside the namespace and rule (5) classifies a name comparison there. Rule (2) has two halves, and
the second cannot stay as it is written:
- *The key half.* Outside the namespace, no `CobolName` is constructed and no call takes a `string` and gives a `CobolName`
  (`NameKeys.Key`, below).
- *The lookup half is a CALL-SITE rule (built in step 1: `NameTableOwnership.LookupCalls`).* Before it, `NameTableOwnership.Lookups`
  read only DECLARATIONS: it refused every member that is not effectively private, takes a `CobolName` and gives a binder type. A nested table's lookups are effectively private
  because the nested type is; lifted to an `internal` top-level type, each one turns the rule red (`ConfigurationNames<T>`'s and
  `ProcedureNames<T>`'s lookups, `IndexNameTable.Candidates`, `TieredNames<T>`, the resolvers `NameClasses` calls). Exempting the
  declarations of the namespace and stopping there would be unsafe: code outside it can already hold a `CobolName`
  (`NameKeys.WordOf` answers one to `VersionConformancePass`), so it could call a table's `internal` lookup directly, skip the
  recording funnel, and the cross-reference listing would silently lose that reference. So the half reads CALLS: outside the
  namespace, every invocation, indexer access or method-group conversion of a member that takes a `CobolName` and gives a
  binder type (returned or `out`) is refused, wherever the member is declared; a DECLARATION of such a member is admitted inside
  the namespace and, when not effectively private, refused outside it (a private one outside is refused at its first use). The recording funnel is then the only door, whatever accessibility C# lets the
  tables have. Step 1 made this change and plants both cases (an `internal` lookup and indexer of a sibling type of the
  namespace, admitted; their invocation, indexer access and method-group conversion from another namespace with a key from
  `WordOf`, refused).

*Target types,* every one a top-level type of `Binding.NameTables` in a file of its own name (§8.2 rules 2 to 5; the `…Names`
suffix is the house form the nested tables already use, and each name is the name class the standard gives):
- *The keys.* `NameKeys` (static: `Key`, `WordOf`, the two `PositionOf`), the one maker of a `CobolName` from text.
- *The group tier.* `ObjectClassNames` (was `ClassNames`: the SPECIAL-NAMES class-names are a different class, `NameClass.ClassName`,
  and the two must not share a word), `RepositoryScope`, `FunctionUnitNames` (was `UnitNames`), `ExpansionNames` with
  `FormalSubstitution`, `EntryStore` with `NameEntry` (was `Entry`) and `NameDeclaration<T>`, in one file (its `Occurrences`
  partial folds in: one store, under the size bar), `UserWordCensus`, and `DeclarationRefusals` (the declaration funnel's
  report-once sets, `FirstRefusal`, with the `DeclarationRefusal` enum). `UserWordCensus.ConflictMessage` stays where it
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
and one row, and each of the three is refused by a test when it is missing.

*Order,* leaves first, the rename before the extractions and the two unifications before the tables they simplify. Each step is one
note and one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base (§4.1): steps 1, 2, 5, 6 and 8 to
13 move code and change no expression that reaches a bound node or a diagnostic; steps 3, 4 and 7 change how an answer is typed,
found or reported, and the oracle's diagnostic stream, in order, is the proof that they did not change which. A difference is a
`kind: defect` lead, never part of the wave. Fix-lane branches that touch these files land first (two of the files they change are `DeclarationFact.cs` and
`SymbolTable.UserWordCensus.cs`), so each step is cut from the main of its day and its sites are re-read there.
1. the ownership unit (move and rename): the folder and the namespace, `NameTableShape` and the inside test read the
   namespace, rule (2)'s lookup half becomes the call-site rule above, the keys of the two classification files
   (`string-parameter-members.json`, `name-comparisons.json`) follow the namespace, `architecture-edges.json` gains the namespace
   in `compiler.binding`. Pinned by `NameTableOwnershipDriftTests`: its planted compilation gains a sibling type
   with a name table and an `internal` lookup (admitted), the same table in another namespace (refused) and a call to the lookup
   from another namespace (refused); and it gains an assertion that EVERY type name of `NameTableShape` resolves in the
   compilation (the store's namespace, `CobolName`, `DeclarationFact`, `CobolNames`, each `Opaque` and each `MadeOnlyByTable`
   name), because the made-only-by-the-table check drops a name that does not resolve and a moved type would lose its check
   with the test still green. And `ArchitectureEdgesDriftTests`.
2. `ObjectClassNames`, `RepositoryScope` and `NameKeys`. Pinned by rule (2)'s key half (a planted `NameKeys.Key` call
   outside the namespace) and by the new
   `NameTableCompositionDriftTests`, a ratchet over `SymbolTable`'s nested types, name-keyed fields and static members that every
   later step lowers and none may raise. Built: the ratchet reads the built type by reflection and records 20 nested types, 36
   name-keyed fields (a dictionary, lookup or set keyed by `CobolName` or `string`) and 30 static members at this step; a count
   below its constant is red too, so the step that lowers it records the new count. The key half's call arm is
   `NameTableOwnership.LookupCalls`' KEY finding (a use outside the namespace of a member that takes a `string` and gives a
   `CobolName`). `RepositoryScope` reads `SymbolTable.IdentifyConstantBeforeBind` (an `internal static` member until step 6
   moves it to `PreBindConstants`).
3. typed identification. Pinned by the new `IdentificationAnswerDriftTests`: every `NameClass` member is the class of
   exactly one token or is listed with the typed funnel that answers it, and no member of the namespace answers an `object`
   symbol. Built: `NameClassOf` (the untyped base a list of classes of several answer types holds, with
   `Declares` for the configuration-section question) and `NameClassOf<T>`, 23 tokens in `NameClasses`, `NameReading` (one word,
   a configuration-section word that records its §2023:8.3.2.2 use, a function word, a REPORT SECTION context), `IdentifiedName<T>`
   and `IdentifiedEntry.Require` (the one no-entry refusal), `IdentifyProcedure` with `ProcedureIdentification`. Each class's
   lookup is the same expression it was, behind its token, and the callers' 49 type tests and casts are reads; none tested a type
   its class never answers, so no defect lead came of it. The configuration tables do not carry a `UserWordKind`: the token
   does. Two members of the namespace answer an `object` and are no identification, named with their reason in the test and
   owed to step 5: the entry store's `Entry.Symbol` (a declaration's identity) and `EntryStore.LinkedSince`.
4. `MethodTier`, `MethodTiers` and `TieredNames<T>`. Pinned by `GlobalNameClassDriftTests` (its reflection read moves
   to `MethodTier`: `Declares` asks every table the tier holds, the constant tier among them) and by
   `NameTableCompositionDriftTests`: `MethodTiers.Declares` is the only member that answers whether a method declares a word, and
   no type of the namespace but `TieredNames<T>` reads or writes a table of a `MethodTier`. Built: `MethodTier` (was the nested
   `MethodNames`, now holding the method's `ConstantTier`, was the nested `ConstantNames`), `MethodTiers` (`Of`, `Find`, the two
   `Declares` overloads) and `TieredNames<T>` with `NameTier`; the six lookups (data-names and condition-names through
   `SymbolTable.Nearest`, which replaces `TryNearestTable`, type-names, index-names, CAPACITY registers and the constant-name
   tier choice) each build one. *Correction, as built:* the second half of the composition pin is narrowed to the HIDE: no file of
   the namespace but `TieredNames`'s (and `MethodTiers`') asks `MethodTiers.Declares`. The declaring members still write a
   method's tables through `MethodTiers.Of`, and the sweeps (the visible type declarations, the CAPACITY register lists, a register's
   duplicate) read them through `MethodTiers.Find`, because neither is a precedence question; each moves into its class's table in
   the step that extracts the class (10 to 12), and the pin can then grow to the whole table.
5. the rest of the group tier (`EntryStore`, `FunctionUnitNames`, `ExpansionNames`, `UserWordCensus`,
   `DeclarationRefusals`). Built: `EntryStore.cs` holds `EntryStore` (its occurrence ledger folded in), `NameEntry`,
   `NameDeclaration<T>` and the store's ids `SymbolId`, `OccurrenceId` and `ICandidateEntries`; `FunctionUnitNames.cs`,
   `ExpansionNames.cs` (with `FormalSubstitution`), `UserWordCensus.cs` and `DeclarationRefusals.cs` (the enum and the two report-once
   sets, held by the element's table as `SymbolTable.Refusals`). The element's own entry and occurrence members (`Enter`, `EntryOf`,
   `GroupEntries`, the `Record` overloads) stay in `SymbolTable.Entries.cs` and `SymbolTable.Occurrences.cs` until step 8 moves them to
   `ElementEntries`. Of the two store members that answered `object`, `EntryStore.LinkedSince` is gone: the pairing check takes the
   statement and reads the sites linked since its mark inside the store (`EntryStore.VerifyPairing`). `NameEntry.Symbol` stays
   `object` *by decision*: it is the identity key of a heterogeneous store (a `FileModel`, a `DataItem`, a `NameDeclaration<T>`, a
   fresh object for a program outside the group), no reference reads it as a symbol, and typing it would need a base type over every
   declaration class of the model, which no reader would switch over; `IdentificationAnswerDriftTests.Unanswering` names it with that
   reason. The ratchet: nested types 18 to 10, name-keyed fields 36 to 34.
6. the comparisons (`CorrespondingMembers<T>`, `NamesakeCounts`, `LinkageNames`, `EndMarkerNames`, `PreBindConstants`).
   Built: `CorrespondingMembers.cs`, `NamesakeCounts.cs`, `LinkageNames.cs` (static `AddressedBy`, `RedefinedAmong`,
   `IsRedefinedAmong`, `NeedsQualificationAmong`, with `AddressedNames` beside it), `EndMarkerNames.cs` (static `Agrees`, `NamesAny`)
   and `PreBindConstants.cs` (static `Identify`, was `SymbolTable.IdentifyConstantBeforeBind`, with its private walk). The two
   files that kept their members' indentation (`PreBindConstants.cs`, `EndMarkerNames.cs`) keep git's rename record, so the two rows
   citing `PreBindConstants.cs#ValueOf` are re-spelled, not re-sited. `SymbolTable.IdentifyHeaderOperand` stays in
   `SymbolTable.Linkage.cs` until step 12. The ratchet: nested types 10 to 7, static members 28 to 16.
7. every report leaves the namespace: `RepositoryPrototypeBinder`, `OoNameResolution.Resolve`, the sum-counter
   ambiguity and the constant cycle. Pinned by the new `NameTablesReportNothingDriftTests`: no member of a type of the namespace
   calls a diagnostic sink or hands an `EditionContext` to a callee, with no classification file. Built:
   `RepositoryPrototypeBinder` (`Binding/`) with TWO entries, `ResolvePrograms` and `ResolveFunctions`, not the one `Resolve` of the
   seam: every caller interleaves the two with other work (`BinderDriver.BindUnitProcedure` resolves the functions, makes the
   statement binder, then the programs), so one entry would reorder the stream. The table's half is `ProgramSpecifiersInScope`,
   `FunctionSpecifiersInScope` (each specifier with the word that keys it, in declaration order), `NamesContainingDefinition`
   (the SR11 / SR15 "ignored" test, read off the containing definitions the table declared) and the one write per resolution,
   `ProgramPrototypesResolved` and `FunctionPrototypesResolved` (a null signature removes a word no provider answers). The SR1
   fact is `SymbolTable.RepeatOfRepositorySpecification`, which answers the first specification's externalized name and, when the
   repeat differs, the first as written (a text, so the fact gives no binder symbol to a string-taking member, rule (3)); its one
   reporter is the private `DataBinder.RepeatedRepositorySpecification`. `ObjectClassNames.WhyUnresolved` answers the closed
   `OoNameUnresolved` (`Oo/OoNameResult.cs`), which `OoNameResolution.Resolve` words. `ReportNames.SumCounterOperand85` answers
   the counters the reference names, the candidate set `ReportSectionBinder.SumCounterOperand85` (which `OdoResolvePass` asks)
   hands to the one §2023:8.4.2.2.3 SR1 verdict, `DataBinder.UniqueOrReportAmbiguous`. `SymbolTable.ReenteredConstant` answers the re-entered
   constant, and `ConstantEntryBinder`'s private `ClosesConstantCycle` reports it. *Two reporters the design did not list left too*,
   found by the pin: `SymbolTable.IsRefusedProgramReference` and `IsRefusedFunctionReference` called
   `EditionContext.NoteCauseReportedEarlier` (which counts an error recorded); the table now answers the fact
   (`ProgramSpecifierLiteralRefused`, and `FunctionPrototypeReference.LiteralRefused` as before) and the four call sites in
   `CallBinder`, `SetAddressBinder` and `UdfBinder` ask the sink. And `PreBindConstants` folded a concatenation into an
   `EditionContext` of its own; `ConcatFolder.FoldOrNull` now makes that sink, outside the namespace. The pin's rule is wider than
   the design's three members: no METHOD of `EditionContext` or `DiagnosticBag` is invoked (a property read is a fact), no sink is
   an argument, and none is made. 36 inventory rows (26 at 2023, 10 at 2002) re-sited their witnesses to the new members. The
   ratchet: static members 16 to 15.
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
   with `record_verdicts`. The ratchet: nested types 7 to 6, name-keyed fields 34 to 28, static members 15 to 11.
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
   other four files (7 at 2023, 1 at 2002, 3 at 1985) were re-sited with `record_verdicts`. The ratchet: nested types 6 to 4,
   name-keyed fields 28 to 14, static members 11 to 6.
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
    git's rename record (17 rows re-spelled). The ratchet: nested types 4 to 2, name-keyed fields 14 to 8, static members 6 to 5.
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
    symbol (rule (3)). §2023:13.18.38.3 SR30's duplicate stays the element's (`DuplicatesCapacityRegister`): its data-name half is
    another class's, its register half is `CapacityRegisterNames.DuplicatesRegister`. `GlobalNameClassDriftTests`' method-tier pin
    now reads every file of the namespace. The three files keep git's rename record (11 rows re-spelled); the row citing the nested
    `IndexNameTable` was re-sited with `record_verdicts`. The ratchet: nested types 2 to 1, name-keyed fields 8 to 4, static members
    5 to 2.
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
    `DataNames.TryResolve` and `ConditionNames.ConditionsUnderQualifiers`, not a `Candidates` on each table. The step-4 pin is widened
    as designed: `NameTableCompositionDriftTests.OnlyTheClassTables_ReachAMethodsTables` holds every reach of a method's table
    (`MethodTiers.Of`, `Find`, a `TieredNames<T>`) in the compiler to the six class tables and the tier's own files. `SymbolTable.DataNames.cs`
    loses git's rename record, so 18 rows (9 at 2023, 5 at 2002, 4 at 1985) were re-sited with `record_verdicts`. The ratchet:
    name-keyed fields 4 to 0, static members 2 to 1.
13. `NameSet`'s rows and `Declarations`; the ratchet reaches zero. Pinned by `GlobalNameClassDriftTests` (every
    `NameSetClass` flag has exactly one row) and rule (4). Built: `NameSet` (`NameSet.cs`, with `NameSetClass`): one ordered array of
    rows, each a `NameSetClass` flag and a static arm that offers its class's declarations from that class's table in both views;
    `NearestInNameSet` walks the rows in order with the one tie rule (`Offer`, strictly nearer wins), and `DeclaredNearerInNameSet`
    and `ReferenceableOtherThanData` are its own. The arms are today's, in today's order (data item, report entry, sum counter,
    constant-name, index-name, file-name, report-name, cd-name, condition-name, CAPACITY register); a row reads its table through the
    element's table it was made over and the forest, report and inheritance slices. `Declarations` (`Declarations.cs`) is top level,
    over the element's table and the binder it was nested beside. `SymbolTable` is one file, not `partial`: the composition, the
    recording funnel (`Identify<T>`, the typed funnels and the candidate sets they count), and the sweeps over several tables
    (`InheritGlobalItem`, `InheritConfigurationNames`, `DuplicatesCapacityRegister`, `ReportSectionOnlyNames`); the records the
    funnel answers (`IdentifiedName<T>`, `IdentifiedEntry`, `WrittenWord`, `WrittenQualifiedName`) are `IdentifiedName.cs`'s.
    *As built:* `NameTableOwnership` rule (4) reads `Declarations` as a type of the namespace; the ratchet's constants are 0, 0 and 0
    and `NameTableCompositionDriftTests.SymbolTable_IsOneFile_TheComposition` is the final pin (one file, not partial). Every file
    of the partials changed, so the rows citing them (6 at 2023, 5 at 2002, 13 at 1985, and the two that cite the bare file) were
    re-sited with `record_verdicts`.
Steps 5, 6 and 8 to 12 are pinned by the ratchet of step 2 and by the drift tests that read the moved file today
(`OoNameResolutionDriftTests`, `UserWordDeclarationDriftTests`, `DataBindStateBoundaryDriftTests`,
`ProcedureNameUniquenessDriftTests`, `CapacityRegisterReferenceDriftTests`, `QualifiedNameClassDriftTests`,
`ReferenceIdentificationDriftTests`, `GlobalNameClassDriftTests`), each moved to the new type in the step that moves its subject.
Step 13 keeps the one enumeration and its one tie rule.

**(11) `WiseOwl.Cobol.Frontend.Parsing.CobolErrorStrategy`** — no entry of the R0 record's nine; the R2 review found it, after its grammar facts were lifted into `ParserGrammarFacts`.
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
`UnitTailDiscard`; `ResimulationWalk` (with `Admitted`, `ResidueProbe`); `OffendingPosition`; `ParseErrorDiagnoses` (still in
`CobolErrorStrategy.cs`: stored 1985 code reads name its members at that file, so its file move carries their re-read, (21) step 1; the
`DiagnosticHint` record ranked by `HintRank`, the ordered `Arms` table whose runner applies the structural-hint rule once,
the sentence builders, `BuildMessage`); `StatementNames` and `ParseTreeTail` (the statement naming and tree-tail walks the
others share); `ParseError` and `IParseErrorSink` (the typed report, `CobolParserCoreBase.NotifyParseError`), and
`SyntaxErrorCauseNotes` (the listener's three cause readers, one location mapping, one once-per-cause set).
*Seams:* `ParseErrorDiagnoses.GuessCobolIntent(Parser, OffendingPosition)` and `BuildMessage`; `RecoveryLedger`'s
`NoteLeft`/`TakesTheTerminatorAhead`/`EndsAStatementTheRecoveryLeft`; `ResimulationWalk.To`/`After`/`AdmittedAt`;
`IParseErrorSink.ParseError`. `ErrorStrategyDecompositionDriftTests` pins them: the strategy nests no concern but its
verdict, every arm is one row of the table, no arm asks the structural rule itself, and every rank is a `HintRank`. (one wave); the file move of `ParseErrorDiagnoses` (and `UnownedScopeTerminator`
with it), which owes the 1985 re-read of the stored reads whose members changed since their pins, is step 1 of (21).

**(12) `WiseOwl.Cobol.Compiler.Binding.ReportSectionBinder`** — the binder step 7 of (1) carved whole out of
`DataBinder`'s `Reports` partial; the R2 review found it. Its notes are R2
findings and hand-filed step notes, not records of the targets file, so `file_census_notes.py --rerender` does not own them.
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
  `PresentWhenClausesOf`, `DifferentPresentWhen`, `EachDifferentPresentWhen`.
- **The NEXT GROUP binding and the layout screens over the bound groups**: `BindNextGroupClauses` (bind phase, after the walk),
  `ScreenReportGroupCensus`, `ScreenReportGroupLines` and `ScreenReportColumnArrangement` with `ColumnPresentWhenRule`
  (resolve phase).
- **The entry walk**: `BindReportSectionEntries`, `BindReportEntries` (the one replay of a repeating entry), `BindReportEntry`
  (495 lines), the repetition readers (`ReportRepetitionOf`, `ReportOccursOf`, `MultipleLineOperands`, `ReportEntryLineSpan`,
  `ReportEntryPictureWidth`, `RepeatedLine` with `BareNextPageInterval`, `RepeatedPlacements`, and `ReportOccursDependingRule`, an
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
  through `DataBinder.ReportSection` (`NameResolution`, `SymbolTable`, `ConditionBinder`, `OdoResolvePass`, `FileControlBinder`,
  `DataBinder` itself), so the symbol table and a procedure-phase binder call up into the declaration binder.
- **Static rule facts and words other phases ask**: `HasWord`, `ReportGroupTypeWords`, `ControlDataReferenceOf`,
  `ControlDataRuleWords` (with `SourceControlRelation`, `IsAncestorOf`), `IsReportGroupEntry`, `GroupKindOf`, `WrittenGroupKind`,
  `WrittenGroupType`, `SubordinateToLineClause`, `AbsoluteLineClauseIn`, `AbsoluteColumnClauseIn`, `GroupCombinationPermitted`;
  `ReportWriterBinder` (procedure phase) and `DataBinder.SignClause` call them as `ReportSectionBinder.X`.
- **The edition words every concern shares**: `Since2002`, `NotInCobol85`, `ExceedsThreeSignificantDigits85`.

*The unit is the folder `Binding/ReportSection/`, namespace `WiseOwl.Cobol.Compiler.Binding.ReportSection`* (§8.2 rule 1), in
`compiler.binding` (§8.1 row 9; the parts read the data binder and it reads them, which one layer permits). No type of the
compiler is named `ReportSection` (only `DataBinder.ReportSection`, a property, which member lookup finds before a namespace), so
the CS0118 trap of (10) does not arise. The model and the scope (`ReportModel.cs`, `ReportScope.cs`) do not move here: they are
the facts the code generator reads, and a later Move takes them to compiler.model; `ReportGroupResolution` and
`ReportValueWalk` stay where they are, read by the procedure phase. `ReportEntryClauseTable.cs`, read only by the flat screens,
joins the folder with them (step 6).
*Every instance part derives from one context, `ReportSectionPart`* (abstract, in the folder): the data binder `_d`, the report
scope `_scope`, `Edition`, and the three edition words. This is a decision, and its reason is the stored 1985 code reads: 87 of
them name this file in their `code-location`, every entry with its `#member` (the bare-file mentions are prose fields, which the
landing check never reads). `code_read_landing.py` refuses a landing after which a location a read
names does not resolve (`code_reads.moved_by`: the member left its file, or its file only mentions it now), unless the read is
redone or the move is pure (`code_reads.py resite`: the member's text unchanged); a member edited where it stands
still resolves and owes nothing. So every step keeps one rule: **a member either moves with its text unchanged or is edited where
it stands, never both in one step.** The context makes the first possible: a member moved into a part that has the same `_d`,
`_scope`, `Edition`, `Since2002`, `NotInCobol85` and `ExceedsThreeSignificantDigits85` keeps its text, where a composed context
object would turn each use into `_ctx.X` and owe every read of the moved member a reader and a refuter. The static parts are
imported with `using static`, so a call of a static member keeps its text. A call of an instance member another part took is
edited in its caller where the caller stands, in the step that moves the callee, through a field whose name is fixed once for the
whole design (`_controls`, `_description`, `_screens`, `_nextGroup`, `_layout`, `_operands`, `_entries`, `_names`, `_sums`; each
part takes the parts it calls as constructor arguments), so the caller's text is already final when a later step moves it. Kept,
the rule leaves no re-read in the decomposition, so every step is a plain implementer's.
*Three other records are keyed by this file's path, and each step that moves what they name keeps them* (rule 4: the move
changes every reference in the same change): the CITATIONS audit's debt baseline (`scripts/spec/data/cite-resolve-baseline/`, one file per source,
matched on file, citation and kind: 16 entries in members of steps 1, 6, 7, 12 and 13), whose entry is re-keyed to the new file
by hand, the count unchanged, because repairing the citation would change the moved member's text (that repair is a fix-lane
change of its own) and `--write-baseline` refuses to add an entry; semgrep's list of files its parser cannot read
(`scripts/semgrep/verify.py`, `WHOLE_FILE_UNREADABLE`, today naming this file at `MultipleLineOperands`), which
`python scripts/semgrep/verify.py` holds exact, so a part that inherits the unreadable construct gains the entry and the driver's
goes when it reads clean; and the classification files `name-comparisons.json` (keyed by file and member) and
`string-parameter-members.json` (keyed by member). Each is named in the sites of the step that moves its subject.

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
  its parts, the shape of `DataBinder` beside `Binding/Passes/`; its path is the one the census names, and keeping it keeps the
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
  element") by the resolver once the element is complete.
- **Geometry is pure and reports nothing.** The page-limit and minimum-last-line arithmetic (§2023:13.18.37.3 SR1, "Integer-1 and
  integer-2 shall not exceed the page limit") and the nominal placements the column screen judges (§2023:13.18.14.3 SR8, "they
  shall each be subject to a different PRESENT WHEN clause") are static over the model; the screens that report read them.
- **`ReportScope` has one writer family**, the binder's parts (`ReportScopeBoundaryDriftTests`, re-keyed to the folder in step 1).

*Order,* leaves first: the unit and the pure static leaf, then the two things other phases ask, then the one unification that is a
leaf, then the bind-phase parts from the clause rules inward to the walk (the presence unification before the two parts it
spans), then the resolve-phase parts from the name readers outward to the phase entry, which closes the pins. Each step
is one note and one wave, proven by `python scripts/arch/compare_oracle.py` IDENTICAL against its base (§4.1): emitted C#
byte-identical, and the diagnostic stream identical in content and order. Steps 1, 2, 4 to 7 and 9 to 13 move code; steps 3 and 8
change how an answer is found, and the oracle is the proof they did not change which. A difference is a `kind: defect` lead, never
part of the wave. Each step re-sites the inventory rows that cite a member it moves (`record_verdicts`, as (10) did) and keeps the
stored 1985 code reads that name one with `code_reads.py resite` (a pure move, by the rule above). The fix-lane branches that touch the file land first, so each step is cut from the main of its day and its sites are re-read there.
1. the unit, the context and the geometry: the folder and namespace (`architecture-edges.json`), `ReportSectionPart`
   with the driver deriving from it (its fields and three edition words move there, with their text), and `ReportPageGeometry`;
   every test that reads `ReportSectionBinder.cs` by path reads the report section's sources (the driver's file and every file of
   the folder) through one `TestRepo` helper (with `ReportItemOperandDriftTests`, whose `RawCallers` key becomes that set), so a
   later step edits a test only where it names a member or a type, never to follow a path. Pinned by the new
   `ReportSectionDecompositionDriftTests`: every type of the namespace is in a file of its name; `ReportPageGeometry` is static and
   names no `EditionContext`; and a ratchet over the members `ReportSectionBinder` declares (read by reflection) that every later
   step lowers and none may raise (a count below its constant is red too, so the step that lowers it records the new count).
   *As built:* the context, the folder, the namespace, the helper (`TestRepo.ReportSectionSources` and
   `ReportSectionText`) and the drift test as above, the ratchet at 123. `ReportPageGeometry` holds `RelativeFirstLineFloor`,
   `NominalPlacement(s)`, `PresentWhenClausesOf`, `DifferentPresentWhen` and `EachDifferentPresentWhen`. The vertical-limit chain
   (`MinimumLastLine`, `RelativeGroupLowerLimit`, `Cobol85FinalLineCounter`, which calls `MinimumLastLine`, and `GroupLimits`) stays
   in the driver, unchanged: nine stored 1985 reads (1985-GR-XIII.3.8.4-2, 3.8.4-4, 3.10.6-1, 3.10.6-4, 3.10.7-2, 3.10.9-1, 3.10.9-2,
   3.10.9-4, 3.10.10-2) name those members at pin d615406082, whose text main has since changed, so the move is no pure move and
   `code_read_landing.py` owes each a re-read. The chain moves into `ReportPageGeometry` in the change that redoes those reads (the
   1985 lane's), before step 7, which reads it. A move must also widen a member's access (a private member of the driver is
   `internal` in a static part, `private protected` in the context), so a member's text digest leaves out its accessibility
   (`code_location.member_digest`, DESIGN-spec-conformance-review.md 10.6.1); without that no step of this design could re-site.
2. `ReportGroupRules`, `ReportItemReferences` and `SymbolTable.ReportEntriesInTier`, and the
   `SumCounterOperand85` row of `QualifiedNameClasses` follows its member. Pinned by the decomposition test: outside the folder,
   the code (doc comments aside, which each step corrects with its members) that names `ReportSectionBinder` or a member of it is
   an explicit list, `DataBinder`, `QualifiedNameClasses` (its `ScreenRolledAddend` row, until step 12) and `ResolveReportsPass`
   (until step 13), and each later step deletes its entry;  `BinderMemberReadersDriftTests` (its owners gain the new types), `ReportItemReferenceTests` (the one reporter is
   `ReportItemReferences.cs`) and `NameTableOwnershipDriftTests` (the classification keys follow the members).
   *Built in two halves.* `ReportGroupRules` and `SymbolTable.ReportEntriesInTier` came first. Three stored
   1985 reads name `ReportItemOperandRefused`, `SumCounterOperand85` and `ReportEntryReferenceRefused` at pins whose text main
   has changed since (1985-GR-XIII.3.12.4-1, 1985-GR-XIII.3.19.4-5, 1985-SR-VII.2.5.3-2), so those reporters cannot be re-sited
   and stay in the driver until the reads are redone. Until then the decomposition test's list also carries their four askers:
   `NameResolution`, `ConditionBinder`, `OdoResolvePass` and `FileControlBinder`.
3. *built.* It added `SoleOperand.Unary`, the descent stopped at the unary tier, which the SET amount
   and the 1985 subscript's one-term arm ask. — the sole-operand descent: `BareReferenceOf` and `IsParenthesized` become `SoleOperand.DataRef` and
   `SoleOperand.Primary(…)?.LPAREN()`, with the two tier-by-tier copies in `SetIndexBinder` and `SearchAllFormat2Rules`. Pinned by
   `ReportValueOperandDriftTests`: the classifier is `SoleOperand`'s, and no file of the compiler but `SoleOperand.cs` walks
   `additiveExpression` down to `unaryExpression` tier by tier.
4. `ReportControlOperands`, and `ControlOperandShapeViolation` to `ReportGroupRules`.
5. `ReportDescriptionBinder`.
6. `ReportEntryScreens`, with `ReportEntryClauseTable.cs`.
7. `ReportNextGroupBinder` and `ReportLayoutScreens` (the two readers of the geometry).
8. the presence chain: `ReportGroupBuild` and `ReportRepetitionFrame` become top-level types, and
   `ReportGroupBuild.Present` writes the chain, the counters and the guards of a target the four model types expose through
   `IReportPresence` (public, `Binding/`, beside `ReportModel.cs`); `PresentCountersOf` and `VaryingUsesOf` move with it. Pinned by
   the decomposition test: no file but `ReportGroupBuild.cs` adds to `PresentWhenCtxs` or `RepetitionGuards` or sets
   `PresentCounters`.
9. `ReportOperandBinder`.
10. `ReportEntryBinder`.
11. `ReportOperandNames`.
12. `ReportSumResolver`; the `ScreenRolledAddend` row of `QualifiedNameClasses` follows it.
13. `ReportResolver`: `ResolveReports` leaves the driver, and `ResolveReportsPass` calls `DataBinder.ReportResolution`.
    Pinned by the decomposition test at its end state: no bind-phase part names a resolve-phase part, nor the other way round;
    outside the folder only `DataBinder` names `ReportSectionBinder`; the ratchet reaches its final constants (the driver's three
    members, its composition and `Screens`); and `ReportScopeBoundaryDriftTests` names the scope's writers by type.
Steps 4 to 7 and 9 to 12 are pinned by the ratchet of step 1 and by the drift tests that read the moved text, which step 1 made
read the folder (`ControlClauseCitationDriftTests`, `OccursOperandCaptureDriftTests`, `ReportGroupResolutionDriftTests`,
`ReportRepeatingEntryDriftTests`, `ReportSumOperandCaptureDriftTests`, `StrongGroupClassScreenDriftTests`,
`ClauseOperandCaptureDriftTests`, `ReferenceIdentificationDriftTests` and `ReportItemReferenceTests`), and by
`BinderMemberReadersDriftTests`, whose owners gain each new type in the step that makes it.

**(13) `WiseOwl.Cobol.Compiler.Oo.OoClassTable`** — the pass-1 class symbol table of a compilation group; the R2 review found it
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
`OoConformance` and `ActivationDescriptions` read.
*Seams:* each extracted type is static over the built table, or constructed over it, as `OoConformance` already is
(`OoConformance.ValidateInterfaceInheritance(table, sources, edition)`); no member of `OoClassTable` forwards to one. The group
tier is the one type made BEFORE the table: `BinderDriver.CollectUnits` makes `Binding/SourceElementScopes` (the
`EntryStore`, the memoized `RepositoryScopeFor`, the §2023:8.3.2.2 censuses `CensusOf` and the reference recorder
`RecordReferenceUse`) and hands it to `OoClassTableBuilder.Build`, whose name tier (`ObjectClassNames`) enters and resolves in it; the
table answers it the one OO question it has, which method symbol a method definition declares (`OoClassTable.MethodDefinedBy`,
registered once by the table's constructor through `SourceElementScopes.LocateMethodsBy`). The tier lives in `Binding/`, beside
`BindSession`, not in `Binding/NameTables/` as first designed: it reports §2023:8.3.2.2's conflict at a reference (COBOL2692,
`RecordReferenceUse`), and `NameTablesReportNothingDriftTests` keeps every reporting member out of that namespace. The bind session carries the tier
(`BindSession.Elements`) and seeds it into every binder (`DataBinder.Elements`), so `SymbolTable`'s entries and
`UserWordDeclarations.RecordConfigurationNameUse` reach it without the OO table. `RepositorySpecifierAnswers` is constructed over
the table and the tier, one per bind session (`BindSession.RepositoryAnswers`, seeded as `DataBinder.RepositoryAnswers`); its state
is the specifiers already asked and the PROPERTY specifiers deferred to SR16, which `BinderDriver.Bind` asks once every roster is
complete.
`OverrideResolver.ResolveOverrides(OoClassTable, SourceMap, EditionContext)` is called by `BinderDriver.Bind` once every class's
data has bound and before any body binds.
*Steps:* `OverrideResolver`; `ObjectReferenceFacts` (`ImplementsClosure`, `SetOperand`,
`DescribedOperand`, `SetOperands` and their one derivation `Facts`, static over the table; ); the group-tier
move, `SourceElementScopes`; `RepositorySpecifierAnswers`; `OoClassTableBuilder`
(`Build`, its local functions and `ScreenInheritsNames`, static). The table now holds the group lists, the
name tier, the importer, the BASE symbol, `MethodDefinedBy` and the §2023:11.6.3 SR5 inherited-prototype choice
(`ResolveInheritedPrototypes`, `InheritedPrototypeConflicts`), and the builder appends through `AddClass`, `AddInterface` and
`AddParameterized`.

**(14)–(21): candidates of later census records.** The census re-run lists god-class candidates the R0 record does not hold:
types that grew, or were made, after it. Their steps are `designed` records of a second targets file,
`docs/rearchitecture/evidence/arch-census/targets/ea506a02d2dedbc580a3fab85b1a6eee211ac680.json`, rendered by the same tool with
the R0 findings file (a later record numbers its findings anew, and a note's `census_ids` are the R0 record's; that file's
`source` states the command). Each entry below was read from the members at the tree its records name. A verdict of *not a god
class* files no note: the census lists candidates by size, and this section is where a candidate is judged. The decision
record kb/Work PB7051 lists each entry's step notes.

**(14) `WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs.ControlFlowBinder`** (its partial: `PerformVarying`).
*Responsibilities, from the members.* Six statements behind one constructor (`BinderContext`, `StatementBinder`), in three
concerns that share no member: the statements that end or transfer control, one short entry each (`BindStop` with
`BindStopWord` and `ScreenStopLiteral`, `BindContinue`, `BindGoTo`, `BindExit` with `BindExitFunction` and `ElementNoun`,
`BindIf`); the termination status of STOP RUN and GOBACK (`BindTerminationStatus`, `StatusOperand`, `ScreenStatusOperand`,
`AdmittedStatusItem`, `IsIntegerLiteralText`, `StatusError`, and `ReturningAsStatus`, the GOBACK RETURNING extension's implicit
status), whose rules are two statements' ("If literal-1 is numeric, it shall be an integer", §2023:14.9.42.3 SR3; "Identifier-2
shall reference an integer data item or a data item with usage display or usage national", §2023:14.9.18.3 SR6) and whose second
asker is `CallBinder`, which binds GOBACK; and the PERFORM statement (`BindPerform`, `PerformNameRule`,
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
`StatementBinder`) as every verb binder is, and no member of `ControlFlowBinder` forwards to one.
*Order:* the VARYING phrase, then the termination status, then the statement. The first two are composed by
`ControlFlowBinder` (the `ConditionBinder` shape: a part is reached through the binder that composes it), because the statement
dispatch is `StatementBinder`'s, in `compiler.bound`, and a new collaborator there would add a pair to a tolerated row
(§8.1). The third waits for `StatementBinder`'s move out of `Binding/Bound/`, as `MergeBinder` does: then
`StatementBinder` composes `PerformBinder` and `TerminationStatusBinder`, its PERFORM arm calls the first, and `CallBinder` asks
the second directly. Every moved member keeps its name. *The stored code reads:* a stored 1985 read that names a moved
member is re-pointed without a re-read (`code_reads.py resite`) only where the member's text equals the text at the read's pin;
the PERFORM members were edited after their pins and step 1 changes `BindPerformControl`'s call, so steps 1 and 3 owe the
re-read of the rows that name them, on the wave's branch, and the inventory code-locations that name a moved member are
re-pointed with it. The termination-status members read only `ctx`, `host` and each other.

**(15) `WiseOwl.Cobol.Listing.Html.HtmlListingRenderer`** (one file, a static class with two nested types).
*Responsibilities, from the members* (`DESIGN-listing.md` section 7.2 describes the page). Five: the page frame (`Write`,
`Identification`, `Navigation`, and the inline `Style` and `Script`); the link vocabulary, public because the tests address
the page by it (`SectionId`, `LineId`, `RangeId`, `DiagnosticId`, `InclusionId`, `DataItemId`, `FileEntryId`, `ProgramId`,
`MethodId`, `SymbolId`, and `NameHref`, where a name's link leads); the markup primitives (`Escape`, `Head`, `Term`, `Cell`,
`Indented`, `Note`, `Link`, the number writers, and the class-name tables `SpanClass`, `KindClass`, `SeverityClass`); the
sections, one method per `ListingSection` on the nested visitor `Sections`; and the source section, the nested `SourceWriter`,
which has state no other section has (the open inclusion blocks, the link memo) and is as long as the other sections together.
The text listing already has this shape: `TextListingRenderer` beside one type per section (`Listing/Text/`).
*Target types,* all in `Listing/Html/` (`listing`, which reads no other layer): `HtmlAnchors` (the ids and `NameHref`);
`HtmlMarkup` (the primitives and the class tables); `HtmlSourceSection` (the nested `SourceWriter`, with `HiddenReason`);
`HtmlObjectCodeBlock` (`Instructions` and `StretchHeading`, which the object-code section and the source section both print);
`HtmlListingRenderer` keeps the frame and the section visitor.
*Seams:* `HtmlAnchors.<Record>Id(int)`, its three prefixes (internal: the section visitor and the source section write them)
and `HtmlMarkup.<Writer>(TextWriter, …)`, static; `new HtmlSourceSection(document, page, items, methods, lines).Write()`, the
nested writer's constructor unchanged, which takes what it reads at construction and holds no reference to the renderer.
*Order:* the vocabulary and the primitives first (leaves: every other part calls them), then the source section and the
object-code block. *Proof:* the §4.1 oracle captures no listing, so each wave compares the page itself: the HTML of every
document the Unit and Conformance listing tests render, byte-identical at the wave's base and head.

**(16) `WiseOwl.Cobol.Runtime.DialectBehavior`** (`Control/DialectBehavior.cs`, with `DialectBehaviors`). **Not a god class.**
The candidate is an `enum`: one member per behaviour change between editions, and its length is the members' documentation,
each stating the rule of both editions it is written against. `DialectBehaviors` beside it is the table the enum indexes (one
`Row` per member, checked at type initialization), its enumeration (`All`, `Of`, which the drift tests and the documentation
generators read) and one predicate, `IsActive(behavior, editionYear)`. It has one responsibility and nothing to extract: a
split would cut a table by size. Two
things about it are work, and neither is an Extract of this section: the hand-allocated member values and
`VERSION_CHANGE_REFERENCE.md` rows that collide between branches are a Data-ize the work register holds, and the file's second public type is a §8.2 rule-2 finding the census reports for the Move wave of its folder.

**(17) `WiseOwl.Cobol.Lowering.PublishedRecordEmitter`** (one file; `DESIGN-external-repository` §4.3 describes the record it
emits). *Responsibilities, from the members.* The emitter of ONE emitted type, the record struct a host entry publishes for a
group, and three things that are not emission: the shape facts of a published group (`Renders`, `HoldsComponents`,
`HoldsSlots`, `ComponentsOf`, `OrdinalWithin`, `MinimumCapacity`, `DependingInRecord`, `RelativeBits`, `Occupies`, `MembersOf`,
`Width`, `HostTreeType`), static over the description, which `HostEntryEmitter` reads as often as the emitter does; the
emitted record's method surface (`RecordMethods`: `__Land`, `__Put`, `__PutSlots`, `__TryGet`, `__TryGetDyn`, `__PutDyn`,
`__Var`, `__Area`, `__TryGetArea`, the accessors and the two fields), which `HostEntryEmitter` constructs to call what this
emitter declares; and the tree shorthand of its bodies.
*Target types,* in `Lowering/` (`lowering`): `PublishedRecordShape` (the facts); `PublishedRecordMethods` (the surface, one
statement of it for the declarer and the caller); `PublishedRecordEmitter` keeps the declaration and its bodies.
*Seam:* `PublishedRecordShape.Renders` / `HoldsComponents` / `HoldsSlots` / `HostTreeType(…)` and `new
PublishedRecordMethods(ModuleType self)`, which also declares the emit-type constants the surface is built from; the two
emitters read both types, and neither new type reads an emitter. `EmitFamilies` assigns the emitter's file to the Repository
family, and the two new files join that row.
*Not cut further.* The record crosses in three forms (its image, the variable-length carrier, the cell area), and the members
that emit them (`LandMethod`, `TryGetMethod`, `PutMember`, `GetMember`; `EmitVar`, `PutDyn`, `GetDyn`; `EmitArea`, `PutSlots`)
are methods of the one declaration over one member walk (`Member`, `Position`, `PutLeaf`, `GetLeaf`, `Loop`, `Each`): a type
per form would hand each the other's leaf codec. A new crossing form would be the reason to revisit that. One wave.
*In flight:* the emit-tree conversion adds members to the emitted record; a new one is a row of `PublishedRecordMethods` and a
method of the emitter.

**(18) `WiseOwl.Cobol.Lowering.DispatchEmitter`** (one file). *Responsibilities, from the members.* Three: the pc dispatcher of
a program class or an OO method (`EmitDispatcher` with `Dispatcher`, `EmitDispatchMethod` with `DispatchBody`, and the helpers
`DispatchMethod`, `BoundedDispatch`, `SegmentOf`, `LastElementPc`); the USE machinery (`EmitUseMachinery` with `UseMachinery`,
`UseProcedureExitFilter`); and the debugging members of a debug-active program class (`DebugFields`, `EmitDebugRunner`,
`RunDebugMethod` and the field names). The door records (`ProgramDoors`, `BodyDoors`, `UseDoors`; `LocalUse`, an OO method's body the machinery joins) are no
fourth: each is how a member takes what a producer still writes as text, and it goes when that producer is nodes.
*Target types:* the USE machinery is already designed out: `DeclarativeDispatchEmitter` (the `CodeGen.EcEmitter` row below,
as its R2 finding amended it) takes it with the EC selectors, and this entry files it no second note.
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
members, and the `CodeGen.EcEmitter` row's wave, in either order. A stored 1985 read that names a moved member is re-sited only where the member's
text equals its pin, and is otherwise owed its re-read in the wave.
*In flight:* the emit-tree conversion of the dispatcher (kb/Work PB6906, PB6907). It closes doors and moves no responsibility
named here; if it lands the debug members' statement-level half (`DebugTriggerEmitter`) and this half in one family, the
target is that family's type and the wave's brief says so.

**(19) `WiseOwl.Cobol.Lowering.Tree.EmitBodyChecker`** (one file; the per-body half of `EmitTreeChecker`).
*Responsibilities, from the members.* The four visitors of one body (statements, expressions, places, member initializers),
exhaustive by construction, and three things the arms use that are not a walk: static predicates over types and constants
(`ConstantProblem`, `PrimitiveHolds`, `IsEnumUnderlying`, `ParamsElement`, `FoldsToConstant`, `IsIntegral`, `IsNumeric`,
`IsOperand`, `IsRuntimeEnum`); the checks of a reference to a member the module declares (`ModuleField`, `ModuleMethod`,
`ModuleProperty`, `ModuleCtor`, `ModuleDeclOf`, `Instance`, `OwnConstructorStore`, and the readonly-`this` rules
`ReadOnlyThisWrite`, `ThroughThis`, `ReadOnlyThisCall`); and the flow state, ten fields the statement arms edit in place (the
assigned set with its dead state, the declared locals and the open blocks' locals, the labels seen, declared and named, the
forward flow into a label, the enclosing blocks' labels, the finally depth marks, the enclosing handlers).
*Target types,* in `Lowering/Tree/` (`lowering`): `EmitTypeRules` (static, pure); `ModuleMemberChecks` (constructed over the
module's declarations, the body's own type and method, whether the body is a lambda's, and the report); `BodyFlow` (constructed
over the body's parameters and whether it is a lambda's or an open fragment; the state and its operations: fork and
join at a branch, enter and leave a block, declare and assign a local, pass a label, take a goto, enter and leave a handler);
`EmitBodyChecker` keeps the visitors, each arm stating its node's rule and asking the three.
*Seams:* `EmitTypeRules.ConstantProblem(Constant, types)` and its predicates; `ModuleMemberChecks.Field` / `Method` /
`Property` / `Ctor` / `Instance(at, …)`, reporting through the delegate the visitor hands it; `BodyFlow`'s operations, each
returning the problem it finds for the arm to report at its node. A lambda's body gets a `BodyFlow` of its own, as it gets a
checker of its own.
*The visitor stays one type through these steps:* definite assignment threads statements and expressions alike, and while the
flow is fields of the visitor no cut by root can share it. Once it is `BodyFlow`, the cut (20) makes is possible here too, and
it is judged on the type as it then is.
*Order:* the predicates (a move of static members), then the member checks (a move with one constructor), then the flow, the
one step that rewrites arms. *Proof:* the checker's findings, by text and origin, on its rule tests, and no finding on any
oracle compile.
*In flight:* the conversion adds a node kind or a rule to this file most days. A new rule lands by its subject (a predicate
over a type, a member reference, a flow fact, or an arm), and the file-set partition holds each step while a conversion
branch edits the checker.

**(20) `WiseOwl.Cobol.Backend.Cil.Printing.IlBodyPrinter`** (one file; `DESIGN-emit-tree.md` section 2). *Responsibilities, from
the members.* One body of the emit tree printed as IL through `IlBodyBuilder`, which already owns the instruction-level
choices (short forms, branch sizes, the stack). Inside the printer: the statement visitor (structured control as branches,
labels and their regions, `leave` and the one return block, the unreachable-statement rule, the sequence points); the
expression visitor (constants, calls, creation, the conversions and their numeric table, the operators, the tests, string
concatenation, lambdas, method groups); the place operations (`LoadFrom`, `AddressOfPlace`, `StoreTo`, and the typed indirect
and element instructions), three hand switches over `EmitPlace` that each end in a `default` arm throwing at run time; and the
frame the three share (the references, the builder, the parameters, the locals). The C# back end prints the same tree with
two types at the same roots, `CSharpStmtPrinter` and `CSharpExprPrinter`, the second implementing `IEmitPlaceVisitor`.
*Target types,* in `Backend.Cil/Printing/` (`backend.cil`): `IlBodyFrame` (what one body's printers share and none owns);
`IlPlacePrinter` (load, address and store, each an `IEmitPlaceVisitor`, so a place kind added to the tree fails to compile
here; a kind an operation does not print keeps its refusal as an explicit arm); `IlExprPrinter` (the expression visitor; it
owns the place printer); `IlBodyPrinter` keeps the statement visitor.
*Seams:* `IlPlacePrinter.Load(EmitPlace)`, `AddressOf(EmitPlace)`, `Store(EmitPlace, EmitExpr, bool keep)`;
`IlExprPrinter.Push(EmitExpr)` and `PushDiscarded(EmitExpr)`. The dependency runs one way, statements to expressions to
places; a place's operands (an array, an index, an instance) are expressions, so the place printer is constructed by the
expression printer over it, the one back edge, inside one owner.
*Order:* the frame and the places, then the expressions. *Proof:* the printed IL: `IlDecodedView` of every module the CIL
printer tests print, identical at the wave's base and head, beside the ILVerify and run comparisons those tests make.
*In flight:* the printer does not yet print every node (`SpanInit`, `CloneWith`, the patterns, the closure environment); each
arm lands in the type its root names, and a lowering that is more than an arm (a pattern's decision tree) is a type of its own
from the start.

**(21) `WiseOwl.Cobol.Frontend.Parsing.ParseErrorDiagnoses`** (in `CobolErrorStrategy.cs`; a target type of (11), grown past the
line). *Responsibilities, from the members.* The hint catalogue (`Fault`, the ordered `Arms` table, its runner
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
*Order:* the file move (11) left, then the report, the two readers and the shared helpers. Neither is free of the stored 1985
code reads: `code_reads.py resite` re-points a read only where the member's text equals the text at its pin, and
`UnownedScopeTerminator`, `GuessCobolIntent`, `FigurativeSpellingMessage` and `ClosedFormatResidue` were edited after theirs, so
step 1 owes the re-read of the rows that name them and step 2 of the rows whose members' calls it changes. *Proof:* §4 item 2, the diagnostic stream of every negative fixture, and `ErrorStrategyDecompositionDriftTests`.

**(22)–(24): types the review found.** The R2 review (§3) found three types of more than one responsibility that no entry
above designs: `ArithmeticEmitter` and `KeyedConnector`, which the census lists by size, and `MetadataRepositoryProvider`,
which is under its line. Their steps are `designed` records of the same second targets file, and each entry was read from
the members at the tree its records name. The decision record kb/Work PB7106 lists each entry's step notes.

**(22) `WiseOwl.Cobol.Lowering.Verbs.ArithmeticEmitter`** (one file, with the enum `StoreNarrowing` beside it).
*Responsibilities, from the members.* Four, layered, and the standard draws the same lines (§2023:14.7.5, the SIZE ERROR
phrase and the size error condition; §2023:14.7.7, the arithmetic statements; then one clause per statement): the
statements' bodies (`EmitInPlace`, `StoreInPlace`, `EmitGiving`, `EmitMultiplyGiving`, `EmitDivide`, `EmitCompute`,
`EmitComputeBoolean` with `ReplicateBits`, `EmitPositionValue`, over `FinalQuotient`, `MaterializesInitialEvaluation`,
`Snapshot`, `SetRcv` and `RcvFor`: "The initial evaluation of the statement is done and the result of this operation is
placed in an intermediate data item", §2023:14.7.7 GR4); DIVIDE REMAINDER with its subsidiary quotient
(`EmitDivideRemainder`, `SubsidiaryForm`, `SubsidiaryShape`, `SubsidiaryShapeOf`, `UnsignedSubsidiary`,
`NativeSubsidiaryQuotient`, `CarriedSubsidiaryQuotient`, `TakesExactSubsidiary`, `FixedPointSubsidiary`,
`FloatEditedSubsidiary`, `BinaryFloatSubsidiary`: §2023:14.9.12.4 GR6), the one body with carrier lanes and an edition
switch of its own; the size-error scope (both `EmitArith`, `WriteSizeCatches`, `GuardedStore`, `ReceiverStore`,
`KeepsOnProhibitedInexact`, `EmitProhibitedInexactKeep`, `TakenBy`), which writes the statement scratch of `EcState`; and
the numeric store (`StoreArith`, `Narrow`, `NarrowingOf`, `LongDigits`, `BwzFlag`, `ScaleOf`), which reads that scratch and
nothing else of the scope. Nine emitters that are no arithmetic statement take the whole type only to call `StoreArith`,
the MOVE path reads the statics, and the report writer calls the keep. `EditCfg` is a private forwarder of
`EmitContext.EditCfg`.
*Target types,* in `Lowering/Verbs/` (`lowering`): `NumericStoreEmitter` (the store and its facts; over `EmitContext`,
`NumericRenderer`, `EcState`), with `StoreNarrowing` in a file of its own; `SizeErrorScope` (the two-phase shape, the
guarded receiver store, the unchecked PROHIBITED keep and the REMAINDER store gated on the statement's flag; over
`EmitContext`, `EcState`, `EcEmitter`, `ReceiverBracketEmitter`, `DebugTriggerEmitter`, `IStatementSink`);
`DivideRemainderEmitter` (the statement and the subsidiary family); `ArithmeticEmitter` keeps ADD, SUBTRACT, MULTIPLY,
DIVIDE and COMPUTE and holds none of the scope's five collaborators. `EditCfg` is deleted: its callers ask the context.
*Seams:* `NumericStoreEmitter.StoreArith(Place, NumX, CobolRounding)` and its statics; `SizeErrorScope.EmitArith(…)`,
`GuardedStore(…)`, `GatedStore(…)`, `TakenBy(bool)` and the static `EmitProhibitedInexactKeep(…)`, the scope taking each
store as a delegate and naming neither the store nor the statements' emitter;
`DivideRemainderEmitter.EmitDivideRemainder(BoundDivideRemainder)`, which asks `ArithmeticEmitter.FinalQuotient` and
`Snapshot` as `CorrespondingEmitter` asks `StoreInPlace`: one former of a quotient, one materialization, and no reference
from the statements' emitter back. `UnitEmitters` builds the store, then the scope, then the statements, then the two
format emitters (the codegen seam below); `EmitFamilies` assigns files to the Arithmetic family, and each new file joins
that row.
*Order:* the store (a leaf: every other part calls it and it calls none), then the scope, then DIVIDE REMAINDER.
*Not cut further.* `EmitComputeBoolean` shares no member with the numeric bodies, but it is one format of COMPUTE, two
members with no state; a second statement that stores a boolean expression would be the reason to give them a type.
*Proof:* §4.1, the emitted C# and the tree hash of every compiled program, identical at each wave's base and head.
*The stored code reads:* a member that stays changes its calls in place and its reads stand. Of the members that move,
`StoreArith`, `EmitArith` (for most of its rows), `EmitDivideRemainder`, `CarriedSubsidiaryQuotient`,
`NativeSubsidiaryQuotient` and `UnsignedSubsidiary` were edited after their 1985 reads' pins, so each step owes the re-read
of the rows that name what it moves; `BwzFlag`, `GuardedStore`, `ReceiverStore` and `WriteSizeCatches` are re-sited, since
each new type keeps the constructor parameter names its members read.
*In flight:* the NumX re-model of §8.5 rewrites `Snapshot`'s carrier switch and the store's landings, and the emit-tree
conversion of the numeric MOVE (kb/Work PB6886) reads `NarrowingOf`; each lands in the type its subject names.

**(23) `WiseOwl.Cobol.Runtime.IO.KeyedConnector`** (one file, with the enum `KeyedAccess`; the abstract base of
`RelativeConnector` and `IndexedConnector`). *Responsibilities, from the members.* The access mode and the record rules
both organizations ask (`Access`, `RecordRulesFailure`, `AccessedRecordRefusal`, `MutationGate`, `HoldingsGate`,
`ReadHoldingsGate`, `TransactionFor`, `Failed`, `RecordWriteFailed`, `StartFail`, `FpiValid`); the connector's hold on its
file, which is its own handle, the handle a CLOSE under commit control kept, and the attachment to the store
(`TakeFileLock`, `ReleaseFileLock`, `Lock`, `HandleAccess`, `Attach`, `Recreate`, `Detach`, `RetakeKeptHandle`,
`CarryKeptHoldings`, `CarryKeptOver`, `ReleaseKept`, `RetireKept`, `InheritKept`, the nested `KeptGivenBack`, and the hooks
an organization fills); the OPEN and CLOSE arms that move the hold (`FixedAttributeConflict`, `OpenCore`, `AbandonOpen`,
`CloseCore`, `SettleDeadOwnersOfTheOpen`); the arms of the whole-file journal under commit control (`JournalCreation`,
`JournalCapture`, `LeaveTheRemovedFile`, `CreateTheFileAgain`, `AdoptRestored`, `CommitTransaction`,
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
*Proof:* none is owed, since no step is filed. `KeyedConnectorBoundaryDriftTests` holds the file's line ceiling and the
homes of `StoreHandle.Take`, so growth is a finding.

**(24) `WiseOwl.Cobol.Compiler.Binding.MetadataRepositoryProvider`** (one file in `Binding/`, with
`RepositorySearchSpace`, `RepositoryFamily` and `RepositoryEntryOrigin`; `DESIGN-external-repository` §8 describes the
search). *Responsibilities, from the members.* Three askers, two interfaces. The search, which `RepositoryResolver` asks
through `IRepositoryProvider`: the locations (`Location`, the REPO-10 probe of the constructor), the caches (`Loaded`,
`Hit`, `Answer`, `Load` with its re-locate), the answers by name and by word with their refusals (`Program`, `Function`,
`FunctionsByWord`, `ByName`, `ByWord`, `Refused`, `Searched`, `OpenedRecords`), the decode against the group's class table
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
*Proof:* §4.1, items 1 and 2: every REPO finding's code, position and message, and the emitted C# of every program that
imports a class. *The stored code reads:* none names the file, since the external repository is no 1985 facility; the
2002 and 2023 inventory code-locations that name a moved member are re-pointed with it.
*The types the code has:* the three askers are three types in `Binding/Repository/`, one per file, with the
same cut under other names. `RepositoryIndexCache` is the search and implements `IRepositoryProvider` alone.
`ImportedOoSymbols` is the `IOoImporter`, built over the search; the search never names it. `ExpansionFileInspector`
holds what `ExpansionPlacementPass` alone asks (`ExpansionsNamed`, `ReferencersOf`, `StateOfExpansionFile` with its
`TargetFile`, `OutputDirectory`, `PublishedExpansion`); it is built over the search, and only the placement pass makes
and reads it. `RepositorySearchSpace` carries `OutputAssemblyName`, and `ModuleNamespace.OfRegistrar` is the one
reading of a registrar's namespace. The placement pass's questions have one type of their own, where the target above
spread them over the provider, the search space and a static `ExpansionTargetFile`. That type is the R2 finding's cut,
and it leaves no step owed: the target's two steps are retired.

**The codegen seam, as wired.** A renderer or emitter row below that names its seam as `Render(leaf, EmitContext)` or
`Emit(leaf, EmitContext)` means `Render(leaf, EmitContext, the declared collaborators)`: each collaborator is a primary-constructor
parameter that `UnitEmitters` builds before its consumer, and the graph's one cycle, nested statement emission, crosses one seam,
`IStatementSink` (`EmitStatement`, `EmitStatementList`, `EmitProcedureRange`), which `StatementEmitter` implements. `StatementEmitter`
is built first over the composition root and reads its own collaborators from it when it emits, so every other collaborator takes the
sink at construction. `KeyedIoEmitter` takes `SequentialIoEmitter` at construction, and the file registration sweep
(`FileRegistrationEmitter.EmitFileRegistration`), which reaches the keyed registrations, takes `KeyedIoEmitter` as an argument of
the call, so neither holds a back-reference to the other. An extraction below (`MembershipRenderer` and `ClassConditionRenderer`, the
verb emitters') takes its siblings the same way. `EmitterWiringDriftTests` refuses a settable `= null!` reference, or any settable
collaborator, under `CodeGen`.

**The other 45**, from the same record (responsibilities from the finding's subjects and concerns; each row's note
carries its order and blockers):

| Type (R0 id) | Responsibilities today | Target types | Seam each exposes |
|---|---|---|---|
| `Binding.Procedure.OoBinder` | inline invocation, object view, OO identifier, property object (the four partials) | `InlineInvocationBinder`; `ObjectViewBinder`; `OoIdentifierBinder`; `PropertyObjectBinder` | OoBinder keeps the dispatch over the OO operand forms; each extracted binder exposes its partial's entry Bind(context, BindSession) → Bound… node, unchanged |
| `CodeGen.OoEmitter` | class units, methods, universal object references (`Univ`), object cells, external classes | `ClassUnitEmitter`; `MethodEmitter`; `UniversalObjectEmitter`; `ObjectCellEmitter` | ClassUnitEmitter.Emit(OoClassUnit, EmitContext) and MethodEmitter.Emit(OoMethodSymbol, EmitContext); the universal object and object-cell renderers are called by both. **The element seam (landed):** what a class half, its class members and a method are, for the emitters below them (declaratives, handlers, debugging, EC facts, the formals of the GR1c recognition), is one immutable `ElementEmissionScope` made by its factories (`OfProgram`, `OfClassHalf`, `OfClassMembers`, `OfMethod`); a unit's is the root of its `EmitContext` (`ProgramEmitter.BeginUnit`), a method's is pushed over the half's by `EmitContext.EnterElement` and ends with the method, and every emitter reads `EmitContext.Element`. `ElementEmissionScopeDriftTests` keeps the facts off the run-unit `DispatchState` and `EcState` and the scope made by its factories alone |
| `Runtime.IO.SequentialConnector` | record I-O (`Record`), the §2023:9.1.13 status machine; LINAGE and page control moved to `LinageControl` (`IO/LinageControl.cs`: the page model, LINAGE-COUNTER, the end-of-page condition and the page travel, reaching the medium only through the connector's `LinageControl.IDevice`; pinned by `LinageControlBoundaryDriftTests`); the record forms on the read channel moved to `RecordCodec` (`IO/RecordCodec.cs`: the walk of one physical record, the read position, the anchors of the record a REWRITE replaces, where an ordinal's record starts and the record count, holding no reader and setting no status; pinned by `SharedReadCoherenceDriftTests` and `FrameDecoderDriftTests`) | `LinageControl` (landed); `RecordCodec` (`LineRecordCodec`, `FixedRecordCodec`, `VaryingRecordCodec`, the last two over `BlockRecordCodec`) | RecordCodec, one implementation per record form, chosen when the connector is made (the organization first, then RECORD VARYING) and started again by each OPEN; the connector hands it its reader from `NextFrame` alone, after the coherence check; the write side's framing (`EmitRecord`, `EmitFrameHead`, `EmitRecordLine`) stays on the connector, because it shares the device-line state with the print stream; LinageControl exposes the LINAGE counters and the page advance; the connector keeps position and the §2023:9.1.13 status |
| `Runtime.IO.SequentialConnector` | record I-O (`Record`), LINAGE and page control (`Linage`), the §2023:9.1.13 status machine | `LinageControl`; RecordCodec (fixed, variable, line-sequential) | RecordCodec, one implementation per record form, chosen at open; LinageControl exposes the LINAGE counters and the page advance; the connector keeps position and the §2023:9.1.13 status |
| `CodeGen.Emit.IntrinsicRenderer` | argument rendering per family (`Arg`, `Int`, `Dec`) | one renderer per intrinsic family | IIntrinsicFamilyRenderer.Render(BoundIntrinsicCall, EmitContext), mirroring the family binders |
| `Runtime.IO.FileRegistry` | the open-file table, keyed and relative access, sharing (`Shared`), COMMIT/ROLLBACK coordination | FileRegistry (the open-file table); SharingPolicy (the OPEN Table 19 rows as data); the keyed and relative access helpers move to their connector types; TransactionCoordinator (the transactions, what a CLOSE under commit control kept, the owed rollbacks: extracted); SharingPolicy covers OPEN admission only, and the record-lock protocol of a governed statement is written once in the registry (GovernedRead for both READ formats, EnterGoverned the one preamble of the five governed entries) | SharingPolicy.Admit(open mode, sharing mode, the file's current opens) → I-O status; FileRegistry.Transactions (Commit, Rollback, EndTransactions), reading the table through FileRegistry.Connectors |
| `Binding.Validation.StatementValidation` | per-verb statement rules (`Inspect`, `Initialize`, `Write`, `Open`, `Search`) | `InspectRules`; `InitializeRules`; `WriteRules`; `OpenRules`; SearchRules (one per verb family) | each rule type a static Check(the statement's bound node, diagnostics) called by the verb binder that applies it |
| `Runtime.CobolNum` | the Int128 carrier arithmetic; the `Image` partial (display, binary, checked store) | CobolNum (the Int128 carrier arithmetic); NumericImage (display, binary, checked store) | NumericImage's static image entries over CobolNum's carrier, reached by emitted code through RuntimeMembers |
| `Binding.Procedure.EcBinder` | exception-name sets and checking state, EXCEPTION PERFORM, omitted arguments (the partials); its hand arms. The statement raise-declaration tables, once a fourth partial, are their own static type, `Binding.StatementRaiseDeclarations` (a rule table every asker reads, `EcNameSetBinder.EcWrap` among them; the fifth target the R2 finding procedure-binding-3--architecture--f2#1 added), and the EC-EXTERNAL trio is the model's `ExternalConditions` | `EcNameSetBinder`; `ExceptionPerformBinder`; `OmittedArgumentBinder`; `RaisingBinder` | the bound exception-name set (EcNameSetBinder's result) that the other three consume; each Bind(ctx, BindSession) — **extracted:** `EcNameSetBinder` (the per-statement `EcWrap` fold, the activator stamps and the one RV2 location string `EcLocation`), `RaisingBinder` (RAISE, the GOBACK / EXIT RAISING phrase, the header RAISING phrase), `ExceptionPerformBinder` (PERFORM Format 3), `OmittedArgumentBinder` (static: `ElementKindOf`, `MarkFormals`); `EcBinder` keeps the unit's EC configuration, RESUME and SET LAST EXCEPTION. The binders take `(BinderContext, StatementBinder)` like every verb binder and `StatementBinder` composes them (`EcNames`, `Raising`, `ExceptionPerform`): the group's `BindSession` reaches them as `BinderContext.EcState`, which `EcBinder.ConfigureEc` loads per unit; `ExtractBoundaryDriftTests` keeps each one type in one file under the R0 line, the raise tables in `StatementRaiseDeclarations` and the checked wrapper in `EcNameSetBinder` |
| `Binding.Procedure.ConditionBinder` | relation, class, boolean (`Bool`, `Boolean`) and abbreviated (`Partial`) conditions | `RelationConditionBinder`; `ClassConditionBinder`; `BooleanExpressionBinder`; `AbbreviatedConditionBinder` | each returns a BoundCondition leaf (the `closed` root, §8.5); ConditionBinder keeps the dispatch — **extracted:** the four parts are composed lazily by `ConditionBinder` (`Relation`, `Class`, `Boolean`, `Abbreviated`) and a part reaches another only through it; `AbbrevCarry` is top-level, threaded by the dispatch; the bound tree carries the relation as the `RelationalOperator` enum (the Roslyn backend spells it), and the subject §2023:8.8.4.12.4 GR1 inserts (`RecordInsertedSubject`, `BindObjectOfRelation`) the abbreviated part's. `ConditionBinder` also keeps what every part shares: the sign and condition-name conditions, the bare-operand analysis and the non-condition refusals; the sole-operand shape readers are the frontend's `SoleOperand` and the activation-argument reduction its `ActivationArguments`. `ExtractBoundaryDriftTests` pins `BindCondition` to `ConditionBinder` and each leaf's construction to its part |
| `Binding.Procedure.SetBinder` | the SET format dispatch (the formats are in their family binders; the clone pair is one body) | `SetContentBinder`; `SetLocaleBinder`; `SetPointerBinder`; `SetAddressBinder`; `SetIndexBinder`; `SetCapacityBinder`; `SetConditionBinder` | SetFormatSelection selects the SetFormat; SetBinder calls the family binder's entry for it (`SetBinderFamilyDriftTests` keeps the dispatch the only thing SetBinder declares). The family binders hold SET rules only: the three address-identifier formats (§2023:8.4.3.11, §2023:8.4.3.12, §2023:8.4.3.13) are bound by `Binding.Procedure.Verbs.AddressIdentifierBinder` (`BindDataAddress`, `BindFunctionAddress`, `BindProgramAddress`, `BindAddressIdentifier`), which the SET Format 7, 8 and 9 binders, CALL, INVOKE, the relation, EVALUATE and the function argument ask through `StatementBinder.AddressId`; the restriction verdict of one pointer store (§2023:14.9.39.3 SR19, SR20, SR22) is `Binding.Procedure.Verbs.PointerStoreScreen`, which the SET pointer binders and INITIALIZE … REPLACING's implicit SET ask through `StatementBinder.PointerStore`; the Format 1/2 receiver that PERFORM VARYING shares is `ExpressionBinder.SetTargetOf`, beside `IndexTargetOf` |
| `Binding.IntrinsicArgumentRules` | the §2023:15.3 argument screens | the argument schema rows join intrinsics.json as the row's ONE argument column, an `ArgClass` per written position (the catalog has no second, char-coded `ArgKinds` column); the argument screens stay one type, and the class, category and integer law every operand answers is `Binding.OperandClass`, which the screens, `OperandClassScreen` and every statement binder ask | the generated IntrinsicArgumentSchema row of IntrinsicCatalog.g.cs |
| `Runtime.IO.CobolReport` (`ReportWriter.cs`) | control breaks (`Control`), page advance (`Page`), group presentation, SUM counters | `ReportControlBreaks`; `PageAdvance`; `ReportGroupPresentation`; `SumCounters` (one file each in `Runtime/IO/`, pinned by `ReportEngineCollaboratorDriftTests`) | CobolReport keeps the INITIATE / GENERATE / TERMINATE entries the emitted code calls; the four are its owned collaborators (no emitted name changes) |
| `Compiler.Oo.OoConformance` | §2023:9.3.8 conformance (`Mismatch`): prototypes, returning items, interfaces | `PrototypeConformance`; `ReturnConformance`; `InterfaceImplementationConformance` | one Conforms(left, right) → ConformanceResult per §2023:9.3.8 rule family; every family is side-effect free: a resolution fact one of them decides, the §2023:11.6.3 SR5 presented prototype, is written by the class table's resolver (`OoClassTable.ResolveInheritedPrototypes`), which asks the pure comparison, and the validation only reports — not split: the description relations are in `Oo/ActivationDescriptions.cs`, and `OoConformance.cs` is under the R0 line |
| `Binding.PictureAnalyzer` | the PICTURE string parse, editing phrases, the per-edition symbol rows | `PictureParser`; `EditingPhraseAnalyzer`; the per-edition PICTURE symbol rows as data | PicInfo (existing, the parse result) |
| `CodeGen.CallEmitter` | the one argument renderer (`ArgText`), call crossings, call sites | `CallArgumentRenderer`; `CallSiteEmitter` | CallArgumentRenderer.Render(argument, CallCrossing) (ArgText's successor; CallCrossing exists) |
| `CodeGen.ProgramEmitter` | the run-unit module (preamble, usings, unit order, host entries, atom table), the program class and its ICobolProgram surface, the ACTIVATED half of the §2023:14.2.3 argument boundary, the module registrar and Main | ProgramEmitter keeps the orchestration (`Emit`, `BeginUnit`, `Current`); `ProgramClassEmitter` (EmitProgramClass, EmitRunGlobalUse, ChainHasGlobalUse); `ActivatedFormalEmitter` (FormalAdopt, FormalCarrierType, FormalTextCarrier, GroupFormalAtoms, UnboundFactory, EmitCallMethod, ReturningDelivery, FormalAtoms), the twin of CallArgumentRenderer, both halves reading ActivationCrossing; `ModuleRegistrarEmitter` (EmitEntryWrapper, EmitModuleRegistrar, EmitMain, MainUnit) | ProgramClassEmitter.EmitProgramClass(BoundUnit, CodeWriter); ActivatedFormalEmitter.EmitCallMethod(unit, formals, seeds, EmitContext, CodeWriter); ModuleRegistrarEmitter.EmitEntryWrapper(units, CodeWriter, anyFiles, ModuleNamespace, CallEmitter?) and MainUnit(units), the backend's output kind |
| `Runtime.ActivationRelations` | four relations over a pair of `ActivationDescription`s: the §2023:9.3.6 MATCH, the §2023:9.3.8.2.3 pair-mode identity, the §2023:14.8.2 argument conformance and the §2023:14.8.3 returning conformance with the SET-class relation, all reaching one set of private helpers | `ActivationMatch` (Matches, MatchViolation, ReturningMatches); `ActivationSignature` (SignatureDifference, TurnsOnParameterName); `ArgumentConformance` (ParameterViolation, CallArgumentViolation, IsLengthRulePair, ActiveClassFormalViolation and the BY REFERENCE / BY CONTENT arms; named so beside the compiler's bind-time `ParameterConformance`, which asks it); `ReturningConformance` (CallReturningViolation, ReturningViolation, ActiveClassReturningViolation, PairViolation); the helpers more than one reads in the internal `ActivationClauses` (the clause and object-reference identities, SetClass / MaySet / MoveViolation, the §2023:8.5.1.12 walk) | ActivationMatch.Matches / MatchViolation / ReturningMatches; ActivationSignature.SignatureDifference; ArgumentConformance.ParameterViolation / CallArgumentViolation; ReturningConformance.ReturningViolation / CallReturningViolation — each one relation read at two times |
| `Runtime.ProgramTable` | the program catalog and module registration; the sibling-module probe; the §2023:14.9.4.4 GR3 activation with GR3d's argument admission; the run-unit entries; CANCEL; the program and function pointer entries | `ProgramCatalog` (the registered units by path, the outermost ones by externalized name, the module-registration set; `Register`, `RegisterModule`, `Stage`, `Commit`, `Outermost`, `Find`, `ParentOf`, `OutermostName`), `ProgramNode` (the unit, its own file), `SiblingModuleProbe` (the memo, the one reader of `RuntimeFeatures.DynamicProbe`, the one reflection, `ProbeFaultReason`, `NotLocatedReason`, `AddressNotLocated`), `ActivationConformance` (GR3d's count, argument and RETURNING checks and GR9/GR10's landing), `CodeLoadFaults`. ProgramTable keeps the activation boundary (`Activate`, `Create`, `EndInitialActivation`), CANCEL (`Cancel`, `CancelNode`, `CancelContained`, `InstanceForClose`), the run-unit entries (`RunMain`, `RunModule`, `RunOnThisThread`, `ActivateMain`, `CallFromHost`) and `ResolveVisible`: stored 1985 code reads name those members in `ProgramTable.cs`, and moving one is refused at the landing until the read is redone (`code_read_landing.py`), so their extraction into ProgramActivation, RunUnitEntry and ProgramCancel waits for that re-read | `Register` and `RegisterModule` stay ProgramTable's public entries (shipped surface; the catalog is internal); `ProbeSiblingModule` answers the unit the probe registered; `ActivationConformance.Admit(node, args, returning, …)` → the arguments the activation passes |
| `Runtime.CobolVarGroup` | the §2023:8.5.1.12 activation-boundary carrier record; the conversion between two compatible layouts; the §2023:8.8.4.2.17 comparison; the cell-window run codec; national-unit padding; the layout kind constants | `CobolVarGroup` keeps the carrier record (`Fixed`, `Components`), its accessors, the component stores and the structural operations (`Slice`, `Concat`, `SplitTail`, `JoinTail`, `OfImage`, `Occurrences`); `VarComponent` is one component whole (its content, a nested table's occurrence carriers, a table of storage's element creation), so the carrier is ONE list and a structural operation moves each component once (where three parallel arrays were rebuilt in lockstep); `VarGroupConversion` (`Reshape`, `Overlay`, `FromImage`, `ToImage`, `OverlayImage`, `OverlaidImage` and their helpers, `TableReferences`); `VarGroupComparison` (`Compare`); `VarGroupRunCodec` (`RunOf`, `WindowOf`); the internal `VarGroupGeometry` (where an atom lies in a carrier, the pair-plan and geometry caches, `Correspondence`, `IsNested`, `ElementShape`), which the conversion and the comparison read; the layout kinds are `GroupLayoutKind` beside `GroupCompatibility`; `SpacesFor` and `TrimTrailingSpaces` are `NationalImage`'s. The dependency runs one way: conversion and comparison, then geometry, then `GroupCompatibility`, then `GroupAtom` | the emitted code calls `VarGroupConversion`, `VarGroupComparison.Compare` and `VarGroupRunCodec` through `RuntimeApi`, and composes a carrier as `new CobolVarGroup(fixed, [components])` |
| `Runtime.IO.Store.PagedFile` | page I/O and the cache; creation and the OPEN's adoption rule; the coherent entry, promotion, retirement, COMMIT and the UNACKNOWLEDGED rollback; the mints; the reservation and the changing statement | `PageIo` (the medium, the cache, the counters, every refusal), `StoreMints` (the generation last seen and the three mints), `StorePromotion` (the entry and R5's restart rule, `PromoteAt`, `Retire`, CHECKPOINT, CLOSE, `Commit`, `RollBackUnacknowledged`: the one part that knows the transaction trees), `StoreOpening` (`Create` with its undo, `Open` with the adoption rule and the fence); `StoreStatus`, `WorkSlotClass`, `Adoption`, `IoCounters`, `BoundaryAt`, `PageOrigin`, `Reservation`, `StatementBound`, `PageStatement` and `RejectedDescendant` one file each. PagedFile keeps the state (meta, ledger, active statement), the changing statement (`Begin`, `Complete`, `WriteBookkeeping`) and the reservation (`Reserve`, `TakeLowest`; a stored 1985 code read names `PagedFile.cs#Reserve`) | PagedFile's public operations are the entries its callers use, unchanged; the engines reach the store's state through its internal `Pages`, `Mints`, `Promotion`, `Meta` and `SetState` |
| `Binding.BinderDriver` | the unit forest and scopes, the ordered pass schedule (the `Validation.*Pass.Run` calls) | `CompilationGroupBinder`; ValidationSchedule in two phases in today's order: `ValidationSchedule.Screen` (the six pre-bind syntax screens over the raw tree, which exists in `compiler.validation`), called by the driver before `CompilationGroupBinder.Bind`, then `ValidationSchedule.Run` (the post-bind passes); the screens run first so the diagnostic stream is unchanged | ValidationSchedule.Screen(tree, edition, directive sites); CompilationGroupBinder.Bind(tree, edition, directives) → BoundCompilation; ValidationSchedule.Run(BoundCompilation) |
| `CodeGen.Emit.NumericRenderer` | the numeric visitor; the Dec/Real/Int128 arm choice (`Power` → `CobolDec.Pow` vs `Math.Pow`) | the carrier law lives in `Binding.Bound.NumericLanes`, not a CodeGen type: `Combine` and `Power` choose the lane and `Additive`, `Product`, `NestedQuotient` and `LiteralPower` the exact carrier with its scale, digit bound and precision, read by the bound lane walk and by the visitor, which only spells the answer; the visitor stays | NumericLanes.Combine / Power / Additive / Product / NestedQuotient / LiteralPower(…) → the NumericLane (the NumX re-model of §8.5, then makes it the closed carrier). The windowed decode is already one: `WindowedNum(image, item, pic, sending, WindowedRead)`, whose intent picks a float window's carrier, serves the arithmetic read, the SORT key, the float content copy and the operand text |
| `Binding.Procedure.ExpressionBinder` | operands (`Operand`), arithmetic expressions, index and literal operands | OperandContextRules to its own file; `ArithmeticExpressionBinder`; `OperandBinder` | OperandBinder.Bind(ctx, operand context) → BoundOperand (the one operand funnel of DESIGN-binder-bound-tree §3.6); it takes `ClassifyBareReference` (the one classifier of a bare data reference, `BareDataReference`), and `FieldOperand` and the arithmetic binder's `RefExpr` stay its two projections |
| `Binding.Model.DataItem` | a record that grew methods; the most-depended-on type | DataItem (data only); DataItemQueries (category, usage, class); DataItemLayout (sizes, offsets) | DataItem's fields, immutable after binding; the queries and layout as types over it |
| `Binding.Model.FileModel` | the file control entry's and the file description entry's clauses (SELECT, ASSIGN, keys, collating, RECORD, LINAGE), the record area's width and size bounds, the SAME-area peers; it also held record geometry about one `DataItem` that reads no file state | the record geometry is `RecordLayout`'s: the variable-length extent law (`IsVariableLengthRecord`, `MaxDynamicExtent`, the dynamic-leaf walk, `StructureOf`, `LayoutCodeOf`, `StructureOverhead`, `CarriesStructure`), the GR8 record sizes (`MaxRecordSize`, `MinRecordSize` and its `MinExtent` walk) and the out-of-line predicate (`IsOutOfLineRecord`); `RecordGeometryHomeDriftTests` keeps them declared there alone and `RecordLayout` calling no `FileModel` member. Next seam: the area-sharing queries (`AreaFiles`, `SameRecordAreaPeers`, `StorageSharingFiles`, `OutOfLineRecordsOfArea`) apart from the clause facts, and the nested key and clause types to files of their own | FileModel's per-file facts (`RecordWidth`, `VaryMin` / `VaryMax`, `RecordSizeRange`, `RecordMax`) ask `RecordLayout` for each record's geometry |
| `Frontend.Preprocessor.CopyProcessor` (landed) | text location and case probing, REPLACING matching (§2023:7.2.3; R36), nesting | `CopyTextLocator`; `ReplacingMatcher`; CopyProcessor keeps the COPY statement and the nesting driver. The estimate was three types; the type had grown to 1,874 lines by the wave (1,164 at the census), and the REPLACE statement and the operand reader it held were concerns of their own, so the wave made five: `ReplacingOperandReader` (the one reader and screen of both statements' operand pairs), `ReplaceStatementProcessor` (the REPLACE statement: its states, scope and line map) and `StatementCursor` (the text-word cursor of both statements, with `FindStatementKeyword` and `OpenStatementAt`); pinned by `CopyProcessorBoundaryDriftTests` | CopyTextLocator.FindCopybook(text-name, library-name, out library available) → the library text's path, and CopyTextLocator.ReadLibraryText(path) → its text; ReplacingMatcher.ApplyReplacements(text, operand pairs, result rule, edition, …); ReplacingOperandReader.ParseReplacingOperands(cursor, into, screen, …) |
| `Binding.Procedure.CallBinder` | arguments, the target (resolver-driven after slice 7), the statement | `CallArgumentBinder`; `CallTargetResolver`; `CallBinder` | CallTargetResolver.Resolve(ctx) → the call target (the slice-7 resolver's result) |
| `CodeGen.SequentialIoEmitter` | READ, WRITE, OPEN/CLOSE, RELEASE/RETURN (`Record`, `Read`, `Released`) | `ReadEmitter`; `WriteEmitter`; `OpenCloseEmitter`; `ReleaseReturnEmitter` | Emit(the statement's BoundStatement leaf, EmitContext), one emitter per leaf — **extracted:** `OpenCloseEmitter`, `ReadEmitter`, `WriteEmitter` (WRITE and REWRITE), and two corrections to the plan: the `Released` family is the released record of WRITE, REWRITE and RELEASE and its SAME RECORD AREA availability (§2023:14.9.51.4 GR4), not RELEASE/RETURN (those are `SortEmitter`'s), so it is `ReleasedRecordEmitter`; and the connector registration (~320 lines) is a fifth part, `FileRegistrationEmitter`, without which the base stays over the R0 line. `SequentialIoEmitter` (now in the Lowering assembly) keeps the I-O services every verb shares (the USE hook, the FILE STATUS store, RETRY and lock renders, the record-area store, the format-3 floor length); `ExtractBoundaryDriftTests` pins each verb's entry to its part. `ReadEmitter` owns the ONE READ record-landing protocol (`EmitRecordLanding`: the area store, then §2023:9.1.13.6 GR4b's '34' verdict held the way the arm's `ReadVerdict` says; `EmitSuccessfulLanding`: the DEPENDING length and §2023:14.9.30.4 GR25's RELATIVE KEY store), which the sequential READ, the keyed READ and WRITE, and the SORT/MERGE USING and GIVING transfers call (`ExtractBoundaryDriftTests.TheReadRecordLanding_IsWrittenOnlyByTheReadEmitter`) |
| `Runtime.CobolEdit` | §2023:13.18.40 editing; the `Float` partial | `CobolEdit`; `FloatEdit` | CobolEdit keeps the emitted entries; FloatEdit is its owned floating-insertion editor |
| `Frontend.Preprocessor.ReferenceFormatProcessor` | the §2023:6.5 logical conversion (one pass) and the line builder (the partials) | `LogicalLineConverter`; `LogicalLineBuilder` | LogicalLineConverter.Convert(source text, reference format) → logical lines (§2023:6.5, one pass). Landed: the static `LogicalLineConverter` is the entry (the `NormalizeToFreeForm` family keeps its names: the mapped overload is the seam, and its callers did not change shape), the format segments and the comment-entry paragraph helpers; it hands each segment to its format's classifier, `FixedFormConverter` or `FreeFormConverter`, each in its own file, and both feed the one `LogicalLineBuilder`, which owns the resultant lines, the latest logical line, the literal state and the program-text scan (`LiteralState`, `ScanProgramText`). `TextSite` and `CommentEntryText` are their own files; `LogicalLineConversionBoundaryDriftTests` keeps the one entry, the one state owner and the one scan |
| `Runtime.CobolArgAdapt` (`CallAbi.cs`) | one file holds the whole CALL ABI (`CobolPassMode`, `CobolArg`, `BoundaryItem`, `ICobolProgram`); adapters by boundary class | CallAbi.cs split one type per file (CobolPassMode, CobolArg, BoundaryItem, ICobolProgram); ArgumentAdapters, one per boundary class | a boundary-class selector picks an IArgumentAdapter (`BoundaryClass`, a §2023:14.8.2.2 conformance class, does not exist: `BoundaryItem.Description` carries those facts) |
| `CodeGen.Emit.ConditionRenderer` | the condition visitor; range membership (`Membership` 4), class conditions | `MembershipRenderer`; `ClassConditionRenderer` | Render(a BoundCondition leaf, EmitContext), ConditionRenderer keeping the dispatch — **extracted:** `MembershipRenderer` (the level-88 test and the through-range tests) and `ClassConditionRenderer` (the class condition), composed lazily by `ConditionRenderer` (`Membership`, `Class`), which keeps the generated visitor dispatch, the relation and the sign condition; `ExtractBoundaryDriftTests` pins the visitor to `ConditionRenderer` and each leaf's rendering to its part |
| `Runtime.CobolDec` | standard-decimal arithmetic; the unscaled helpers | `CobolDec`; `DecUnscaled` | DecUnscaled, the unscaled-Int128 helpers CobolDec owns (its digit count and trailing-zero strip landed first); emitted names unchanged |
| `Frontend.Preprocessor.ConditionalCompilationProcessor` | `>>IF`/`>>EVALUATE` evaluation, `>>DISPLAY` (the partial), the line walk | `DirectiveEvaluator`; `DisplayDirective` | DirectiveEvaluator.Evaluate(expression, compilation variables) → value |
| `Frontend.Generated.CobolParserCoreBase` | the ANTLR superclass: the lookahead predicates (`…Ahead`, `Locale`) | `LookaheadPredicates`; `LocalePredicates`; EditionWordPredicates (every member that reads the compile edition, §8.4's pin, as one set); the type's namespace becomes its folder's | static predicate types the grammar's predicate actions call directly (no forwarding member on the superclass); a grammar wave, so after the §4 item 3 token and parse-tree differential exists, and after the edition-read verdict decides which edition reads stay |
| `CodeGen.EcEmitter` | per-statement checking state, declarative dispatch (`Dispatch`) | `EcCheckingEmitter`; `DeclarativeDispatchEmitter` | EcCheckingEmitter.Emit(EcStatementInfo, EmitContext); DeclarativeDispatchEmitter.Emit(the unit's declaratives); both read the element's declaratives and EC facts from `EmitContext.Element` (the `ElementEmissionScope` seam), and `EcState` keeps only the run-unit `Active` and the statement's checking state (`Info`, the size-error interlock, `ComposeSizeChecking` as a `Scoped<bool>`) |
| `Runtime.IO.FileConnector` | the base of the three organizations: the OPEN and CLOSE flow, the §2023:9.1.13 status register, the read-position guards, the file lock and sharing posture, the medium's coded character set; the open mode moved to `OpenModeMachine` (`IO/OpenModeMachine.cs`: whether the connector is open, the mode it is open in or an OPEN attempts, the USE-declarative statement mode, and the one §2023:9.1.13.7 logic-error table that every organization's READ, START, WRITE, REWRITE and DELETE guard, the base's OPEN and CLOSE and the registry's CLOSE, UNLOCK and DELETE FILE ask; pinned by `OpenModeMachineBoundaryDriftTests`); the record area moved to `RecordArea` (`IO/RecordArea.cs`: the width, the RECORD VARYING bounds, the maximum size, the national category and the DEPENDING phrase, the current record, and the one fit, trim, fixed form and stored image; pinned by `RecordAreaBoundaryDriftTests`) | `OpenModeMachine` (landed); `RecordArea` (landed) | `OpenModeMachine.Transition(FileOperation)` → the I-O status the operation is unsuccessful with, or null (the open mode is the machine's own state; a permanent error in effect answers first, the connector's); the connector owns one of each (`Modes`, `Area`), and neither sets an I-O status nor reaches the medium |
| `CodeGen.PlaceRenderer` | rendering per `Place` kind (`Group`, `Image`); its `_ => throw` arms | one renderer per Place kind family | one exhaustive switch over the `closed` Place hierarchy (§8.5 wave 2); each family renderer Render(a Place kind, EmitContext) |
| `CodeGen.GroupImageCodec` | AsImage/FromImage (`Image`), bit images, image initialization; the variable-length carrier (AsVarImage/FromVarImage, the record layout) | `GroupImageCodec`; `BitImageCodec`; `ImageInitializer`. The carrier's rules are runtime operations both lanes call (landed): the component stores `CobolVarGroup.ReceivedDyn` / `StoreTableComponent` / `StoreGroupTableComponent` and the layout builder `CobolContiguousLayout.Of`, which the emitted `FromVarImage` and layout field and the cell-backed `StorageCell.StoreVarGroupAt` and layout share | the AsImage / FromImage entries (existing). Landed: `GroupImageCodec` keeps the run-time faces and the variable-length carrier; `ImageInitializer` is the compile-time seed (`ImageInitOf`, `BackingSeedOver`, `CellDynSeeds`), reached through `FieldInitializer` (the layout holds no `Images` back-edge), `GroupValueSlicer` and the `DataEmitter` facade; the static `BitImageCodec` is the USAGE BIT faces (`EmitBitGroupFaces`, `EmitBitMethods`) and a run's slice (`PackedRunOf`, `EmitRunFromImage`), and `BitAreaOf` is the one §2023:8.5.1.6.3 placement both the face and the seed compose over; `GroupImageCodecBoundaryDriftTests` keeps the three seams |
| `Binding.Procedure.EvaluateBinder` | subjects and objects (`Subject`), WHEN phrases | `EvaluateSubjectBinder`; `WhenPhraseBinder` (`EvaluateBinder` keeps the statement, `EvaluateOperands` the one bare-operand classification and operand bind both sides share; `EvaluateBinderBoundaryDriftTests`) | EvaluateOperandCombinations (existing) pairs subjects and objects |
| `CodeGen.SortEmitter` | keys, INPUT/OUTPUT PROCEDURE ranges, MERGE | `SortKeyEmitter`; `SortProcedureEmitter`; `MergeEmitter` | Emit(BoundSort or BoundMerge, EmitContext); SortKeyEmitter.Render(keys) |
| `Validation.FlagConformancePass` | the directive-axis flags; the `FileStatus` partial | `FlagConformancePass`; `FileStatusFlagRules` | FlagState (existing) |
| `Binding.Procedure.SortBinder` | SORT and MERGE (`Sort`) | `SortBinder`; `MergeBinder` (`SortMergePhraseBinder` binds the KEY, COLLATING, USING, GIVING and procedure phrases and the file screens both verbs state, once; `SortBinderBoundaryDriftTests`. `MergeBinder` waits on the `StatementBinder` Extract: the statement dispatch is `StatementBinder`'s, in `compiler.bound`, whose tolerated row into `compiler.binding` may not grow a pair, and a `SortBinder.BindMerge` that only forwarded would be a forwarder) | SortKeyAdmission (existing) |
| `Runtime.IO.IndexedConnector` | random and sequential access over an unindexed store  | KeyIndex; the connector keeps the access modes | KeyIndex: find, insert, remove and ordered scan by key |
| `CodeGen.ReportWriterEmitter` | groups, controls | `ReportGroupEmitter`; `ReportControlEmitter` | Emit(ReportGroupModel, EmitContext) |
| `CodeGen.MoveEmitter` | the MOVE statement (receivers, overlap stores, zero-length routing, the GR9 group move, element moves); the one elementary MOVE conversion (`ConvertSource`) that INITIALIZE, Report Writer, INVOKE and CALL share; the §2023:14.2.3 GR9 record a MOVE fills at the activation boundary | `MoveEmitter` (the statement; it takes the converter by constructor); `ElementaryMoveConverter` (ConvertSource, CharacterStore, AllLiteralNumber, SendersSign, RaisingImage, SenderContext, GroupSenderImage, SendingCharacters, FillNumber, IsNumericOperand; its `ctx` and `NumericRenderer` the only collaborators, and the implicit COMPUTE's rounding and raising an explicit option of `ConvertSource`); `MovedRecordBuilder` (RecordValue, MovedRecord, EditedValue, GroupRecord) | ElementaryMoveConverter.ConvertSource(source, receiver description, width, transfer options); MovedRecordBuilder.RecordValue / MovedRecord(record, sending) |
| `Binding.Procedure.InitializeBinder` | categories (`InitializeCategories` in `Bound/` is a rule table), REPLACING | the INITIALIZE category rows as data; `ReplacingPhraseBinder` (`InitializeCategories` holds the item and slice category rows, `ReplacingPhraseBinder` the REPLACING phrase and its SR3/SR4/SR6 screens; `InitializeBinderBoundaryDriftTests`) | InitializeCategories (existing rows) and ReplacingPhraseBinder.Bind(ctx) → the REPLACING phrase node |
| `Binding.Procedure.ProcedureTableBuilder` | pc indices and ranges; the procedure-name scope (`ProcedureNameUniquenessDriftTests`) | `ProcedureTableBuilder`; `ProcedureScopeRecorder` (landed, as two named by what they record: `UseStatementBinder`, a USE statement's trigger scope with the SR7/SR8/SR9/SR14 repeat screens, and `DebugDeclarativeResolver`, the USE FOR DEBUGGING subjects and targets; the table keeps the pc space, sections, declarative scopes and procedure-name resolution; `ProcedureTableBoundaryDriftTests`) | the procedure table it returns (pc index → range), unchanged |
| `Runtime.CobolDate` | calendar arithmetic (`Of`, `To`), FORMATTED-* rendering (`Datetime`), parsing | `CobolDate`; `DateTimeFormatter`; `DateTimeParser` | emitted entries unchanged; the formatter and parser are owned collaborators |
| `Binding.Bound.StatementBinder` | dispatch and composition root; its fields; the `SubscriptSegments` partial dies with the D10 binding wave | StatementBinder moves to Binding/Procedure; StatementBindContext (its fields) | StatementBindContext, passed to the verb binders in place of StatementBinder's fields |
| `CodeGen.Emit.OperandText` | the operand character text (`AsString` and its two visitors, `AsTransferString`, the 1985 comparison temporaries); the record-area channel; the storage-representation codec; DISPLAY's device form | `OperandText` (the character text); `RecordAreaImage` (with `AreaUse`) beside the input-output, sort, messaging, communication and debug emitters; `StorageImage` (the storage bytes, the group-move sender, the representation-by-usage codec); `DisplayDeviceText` beside `FunctionDeviceText`, the one home of DISPLAY's §2023:14.9.11.4 GR1 device form | RecordAreaImage.Of / Extents / SendImage / SendExtents / CurrentRecord (a Place or the bound current record, an `AreaUse`); StorageImage.Of(Place, context, transfer) and StorageImage.GroupMoveSender(BoundOperand, NumericRenderer, context); DisplayDeviceText.Of(operand, renderer, form, context), which reaches the field text through the one entry `OperandText.FieldDeviceImage`. Landed; a non-zoned windowed leaf's text decodes through NumericRenderer.WindowedNum, the one windowed reader |
| `Frontend.Pipeline.FrontendDriver` (landed: `FrontendResult`, `FrontendOptions`, `ImplicitOpFixedPoint`, `TextStages`, `GroupParse`, `DebuggingLineSyntax`) | six concerns, each now its own type: the §2023:14.9.28.4 GR14 implicit-op fixed point (`ImplicitOpFixedPoint`: `Run`, `SpeculationBound`, `LocateEndPerform`), the comment-entry fixed point and the text stages (`TextStages`: `Run`, `Normalize`, `Preprocess`, `LeftDirectives`), the lex-and-parse stage with the post-lex screens (`GroupParse`: `LexAndParse`, `LexAndParseOnce`, `NewParser`, `ParseCopyOf`, `ReportTokenScreens`), the §1985:VI.7.3 debugging-line both-ways rules (`DebuggingLineSyntax`: `ReportMisplaced`, `ReportBreakingTheProgram`, `ReportBreakingTheProgramAsSource`), the options (`FrontendOptions`) and the listing capture; its output was eleven mutable last-parsed-source properties set unevenly on three exit arms | step 1 (landed): `FrontendResult` (Tree or null, `LineMap`, `Directives`, `Areas`, `CopyNames`, `ListedPass`) returned from every exit of `Parse`, beside the one decision `DebuggingModeUnits` the tree carries (`DebuggingLineRewriter` decides WITH DEBUGGING MODE once, the binder's slice and `ProcedureTableBuilder.DeclCollectSection` read it); step 2 (landed, one extraction per commit, the §4 oracle IDENTICAL, 24698 cases, after each): `FrontendOptions` (the one immutable options record: the six former init properties and `CopySearchPaths`, replacing `AddCopySearchPath`), then `DebuggingLineSyntax`, `GroupParse`, `TextStages`, `ImplicitOpFixedPoint` (in dependency order, so no forwarder stood between them); `FrontendDriver` keeps only the composition | `FrontendDriver(FrontendOptions).Parse(path, diagnostics)` returns `FrontendResult`; `ImplicitOpFixedPoint` is constructed over the options, a `TextStages` and a `GroupParse` and called by `Parse`, with no member of `FrontendDriver` forwarding to any of them |

### 8.4 Grammar structure

**Measured.** One lexer grammar, `Grammar/Core/CobolLexer.g4` (1,301 lines, 548 token rules, the modes `PICMODE` and
`COMMENT_MODE` beside the default, the channel `ABSENT_DEBUG_LINE`); one parser grammar, `Grammar/CobolParserCore.g4`
(2,001 lines, 185 rules), importing ten fragments under `Grammar/Core/`: `CobolExpressions` (81 rules), `CobolData`
(87), `CobolSpecialNames` (32), `CobolReportWriter` (36), `CobolIO` (115), `CobolControlFlow` (41), `CobolOO` (23),
`CobolScreen` (31), `CobolDeclined` (13) and `CobolWords` (2, generated from `tests/version-matrix/cobol-words.json`
by `scripts/gen-cobol-words.ps1` and committed as a build INPUT, single-sourced with the lexer word set by
`CobolWordsDriftTests`). The core's own sections, by its headers: the identification division (lines 85–428), the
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
rule whole with its comments and changed no body; the parse oracle compared 23,835 cases IDENTICAL.

**Edition reads in the grammar: a rule over bodies, not a list of spellings.** Most semantic predicates are lookahead
disambiguation (`{boolExprAhead()}?`, `{!numericLiteralIsLeftOperand()}?` …). **The rule:** EDITION STATE is the
parser's `Edition` (`Parsing/CobolParserCoreBase.cs:26`, whose getter is `protected` so that nothing outside the
parser can read it, and which the front end sets, `Pipeline/GroupParse.cs` (`NewParser`), to the
compile edition for the program and to whatever edition a fragment parse is given), any `EditionInfo` value (a
parameter, or a fixed one: `DirectiveExpressionFragment.cs:45` parses every directive expression at
`EditionInfo.Latest` on purpose and gates the `>>` facility separately, so "the compile edition" is not what every
parse reads), and every lexer field the front end primes from one
(`_caseMappingEdition` and `_reservedNonNames`, set by `TokenRetypes.PrimeLexer` from `edition.Year` and from
`ReservedNonDataNames(edition, …)`, `TokenRetypes.cs:47-51`). An EDITION READ is a member of `CobolParserCoreBase`, of a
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
caught the day it is written. Applied to the parser at `3d44e5f22` (*text scan, provisional*: the third refuter's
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
Draft 1's "zero" and its correction of §3 R1 stay withdrawn; the `architecture-review` skill's grammar rule now
states the verdict too.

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
`GrammarRuleUniquenessDriftTests` asserts that no rule name is defined in two grammar files — so the next duplicate fails at the gate
instead of being decided by file order. A lexer grammar's import appends the imported rules after the importing
grammar's own, and the lexer's precedence among equal-length matches follows rule order, so a split lexer would move
token precedence with the import order; **the lexer stays one grammar**, its modes' DFA start states pinned by
`LexerDfaCacheDriftTests`.

**Kept, each with its pin:** no left-edge semantic predicate in a lexer mode (`LexerDfaCacheDriftTests`); the edition
reads are what the rule above computes — `EditionReadDriftTests` APPLIES the rule (it computes the members' fixpoint
from the syntax of the parser superclass, its committed partials and parser `@members`, the lexer superclass, any lexer
`@members` and partials and the retype stage, nested and derived types included, derives the primed lexer fields from the retype stage's setter
calls, and finds the call sites in every predicate and action body of every grammar and in every C# member of `src/`
outside the read's own stage (a second top-level type in a stage's file included), every front-end hand-off of the edition to a parser and every
caller that passes one on) and compares the result with the set the edition-read verdict records,
per file and per rule, each site with its verdict (§2023:8.9 word status, or a construct gate), so a new read under any
name (a new spelling, a new `reservedHere` site, a new member, a new action or listener call) fails until it is
adjudicated and recorded (recorded with the verdict; the Move takes those members as one set, so the pin names one
type). The verdict: every read is word status except three construct gates on the declined A.4 surface
(`validationClause`, `validateValidPhrase`'s INVALID arm, `applyCommitClause`), recorded as D7 defects and since
removed (the union grammar, VersionConformancePass naming the edition), so the recorded set
holds none (`ConstructGates_AreNone`); `Generated/` is a build output,
never committed, regenerated by the csproj's `EnsureGeneratedFiles` target whenever any generation input is newer
(`AntlrGenerationDriftTests`); the generated `CobolWords.g4` is committed because it is an input,
single-sourced from its JSON; the token-stream and parse-tree differential (§4 item 3, §4.2, `compare_oracle.py --parse`) is the oracle of
EVERY grammar wave, so no grammar wave runs before it exists (one owner exemption, below). **The grammar leads, placed:** the DISPLAY inline sending set (blocked by differing error trees) is the differential's first customer and lands only with it (its `blocked_by` names the differential, as the next two leads' do)
(the arithmetic Format-2 shape error diagnosed two ways) is a Unify inside the shared arithmetic rules, the ONE grammar
lead exempt from the differential (owner decision; its oracle is the whole gate and the four verbs' error-form goldens); the `invokeArgument` lead (`invokeArgument` copies the `callBy*` bodies) makes `CobolOO` reference `CobolProcedure`'s
one argument rule; the identifier-only sending shape (written three times) is one rule in `CobolExpressions`;
the removed-spelling sweep against the corpus becomes a step of the grammar-wave template, whose input
population is the differential's; the D10 second half is a binding wave, the prerequisite of §8.3 (4), not a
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
`VersionConformancePass`; and between 48 and 74 `_ => throw` or `default: throw` arms by the same two scans
(`PlaceRenderer` 4 in both). The ratchet below makes the census count them once, so the number stops depending on a
regex. Other closed hierarchies, each pinned today by a drift test or a `throw`: `Place` (18 sealed kinds and three
abstract decorators; `PlaceDenotedItemDriftTests` says every kind has an answer), `RefResolution` with `RefOutcome` and
`DeferredShape` (`RefResolutionDriftTests`), `AccessSegment` (fixed, dynamic, cell), `WindowCoding` and
`CellWindowCoding`, `AllCount`, `BoundEoOperand` (2), `MoveKind` and `MoveStore`, `SetFormat` and `IntrinsicDomain`.
**The numeric carrier is not a hierarchy today**: `NumXCarrier` is an enum
(`internal enum NumXCarrier { Scaled, UnsignedWide, Sdidi, Binary64 }`, `Lowering/Emit/EmitCore.cs:188`) computed from
three mutually exclusive bools on the record struct `NumX(string Expr, int Scale, bool Dec, bool Real, bool U, bool
Approximate, int Digits)` (`EmitCore.cs:178-183`), and the enum's totality is already pinned by
`IntrinsicCarrierAgreementDriftTests`.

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
SR4), so `StatementChildren` does not enter it and no walker gates an expanded receiver as a written MOVE
(`EcArgumentFunctionGateDriftTests.StatementChildren_DoesNotEnterTheInitializeExpansion`). A derived answer over an
expansion is an abstract method every leaf overrides (`InitializeAction.Receivers`, `ValidateStep.Elements`), a method
so that no walk reads it as state. Beside them is `ValueChildren` (the value nodes a
value node holds directly, the same read of every property, through lists, helper records and value tuples), which
`BoundValueWalk.SelfAndDescendants` recurses over: the ONE walk the EC operand declarations ask. The report
description a GENERATE or TERMINATE holds by reference is a cyclic model the generator does not enter; `ReportValueWalk` walks it once per node
and `StatementRaiseDeclarations.OperandRaisableNames` reads it beside `OwnValueParts`.
The third part of (b) is `BoundOperandWalk.Members`: the STATE of every node of the operand model (the
bound namespace's types and the kinds of the bases marked `[OperandModel]`: `Place`, `AccessPath`, `AccessSegment`,
`Position`, `WindowCoding`, `AllCount`, `OffsetTerm`), every instance field over the base chain, own type first, an
auto-property's backing field read through its property, handed one value at a time to a caller's policy (a struct
`IBoundMemberVisitor`) with the type its position declares, the policy asked before each held list is entered (an
implicit-operand node names a whole list, MOVE CORRESPONDING's pairs). Its shape rule is decided from the declared types, once: a value tuple's elements, a list's
elements (`TryListElement`, the one collection rule the three walks share), never a scalar or a value no model type can
stand in; a field the walk cannot read that can hold a model value, or a collection of another shape, is an `#error`.
`BoundReferences` (the USE FOR DEBUGGING, USE BEFORE REPORTING and listing reference reach) is the reference POLICY over it
and holds no walk of its own; it does not read the fields by reflection, which would enter shapes the generated walks do not. `BoundOperandWalkDriftTests` holds the generated walk to the runtime's own field list, order and
reachable types.
`EcBinder` builds the ambient
EC-ARGUMENT-FUNCTION gate on it (`EcBinder.cs:1000,1034`; §2023:15.3 AR14), and it is generated because of kb/Work 
a landed wrong-answer, silent defect: the gate was a hand-maintained switch over statement kinds, so the same FUNCTION
reference raised in COMPUTE and was silent in STRING. A switch is total over CASES, not over a case's FIELDS: the day a
statement record gains an operand property, a hand switch misses it and `FUNCTION LOG10(0)` there raises nothing —
a rule corrected in one arm again. So (b) is never hand-written: it stays generated from the type structure for every root,
and `[BoundNode]` stays as the marker of the walk's roots (the partition `EcArgumentFunctionGateDriftTests:96-115`
pins, `BoundNodeRootPartition_IsExplicit`), whatever mechanism dispatches over that root.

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
  (b), `BoundNodeRootPartition_IsExplicit` and the `IsDerivedFrom` classification all read a `closed` root exactly as
  they read an abstract one. Measured: closing the 20 abstract records below left all 95 generated files
  byte-identical, and the unit suite passed (43,099 tests).
- A union is a wrapper struct that boxes its case and whose `default` holds null, and adopting one for a `[BoundNode]`
  root would have changed the generator and the partition test. Unions stay a candidate only for a sum whose cases share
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
   back wherever the build then reported CS8509, CS8524, CS8655 or CS8846. Eight arms stayed out (`PlaceRenderer` 5,
   `PositionRenderer`, `CallEmitter`'s `OmittedProbe` render, `SendingValueTemp.Model`), so a forgotten
   case there is now a compile error. The rest are over a partial function, an enum (whose unnamed values a switch
   cannot exclude) or a guarded arm, and a `default: throw` section of a switch statement, which C# never checks for
   exhaustiveness, stays. Closed in the same change, each measured by the build: in the compiler `ConfigurationSource`,
   `FormalCarrier`, `KeyNameReading`, `OmittedProbe`, `Position`, `StorageForm`, `PlaceCursor`,
   `ReportFieldSource`, `ReportEntryFamily`, `RepositoryOrigin`, `SymbolAttributes` and `CursorFollowingVisitor`; in the
   front end `CompileTimeArithmetic`, `CobolLexerBase` and `CobolParserCoreBase`; in the runtime the internal
   `MessageEndpoint`, `PointerImage.ImagedEntry`, `KeptHandleGiveBack`, `KeyedStore`, `TransportEvent`, `PeerFrame`,
   `ProtocolAction` and `ProtocolEvent`. Left open on purpose: `NameClassOf` (its case `NameClassOf<T>` is generic, and a
   closed base must name the type parameter, CS9383), `MethodLocal` (a backend derives its own kind, `CSharpLocal` in
   compiler.codegen, and a closed root in compiler.model would name it, an edge the layers forbid:
   `ArchitectureEdgesDriftTests`, so `LocalNames` keeps its arm), `RegionLocks` (the unit tests derive host seams from it, CS9382),
   and every public runtime type (the runtime ABI: emitted programs derive from `CobolObject`, and the connectors and
   collations are its surface). The oracle was IDENTICAL over 24,062 cases. The ratchet below is
   `ThrowArmRatchetDriftTests`.
   A SILENT default over a `closed` root (`_ => place`, `_ => false`, `_ => null`) is the same defect with no throw to
   show it: a dispatch whose answer is a question about the run-time ADDRESS (what to freeze, what evaluates, which guard
   applies) names every kind, so `ItemIdentification.Freeze`, `ItemIdentification.EvaluatesBesidesItsAddress` and
   `PlaceRenderer.RootGuard` name the decorators and the kinds with no run-time address (the special registers, the report
   counters, a level-66 alias) by name, and a new `Place` kind fails to compile in all three at once.
3. The `[BoundNode]` visitors stay. Their dispatch (a) is already exhaustive by generation, and converting the visitors
   to switches is a separate change that a measured need must justify.

**The numeric carrier is a re-model, not a conversion, and it is not an R4 step.** The defect class (one rule
corrected in one arm: PB2) lives in the flag record, so the target is `NumX` itself: a
closed carrier replacing the exclusive `Dec`, `Real`, `Wide`, `Exact` and `U` flags, so an illegal flag combination
stops being representable and a missing arm is a compile error. ⛔ The closed carrier's cases ARE the bound layer's
`NumericLane`: `NumX` carries the lane the bound layer decided (Int128, wide, run-time exact,
SDIDI, binary64, an engine's approximation, with the unsigned-wide form as the Int128 lane's unsigned container), never a
third carrier vocabulary of its own. The bound layer has one: `FunctionValueLane` has no second walk and no
`CarrierKind` enum, so the walk of `NumericLanes.LaneOf` states every node's lanes and the carrier the intrinsic intake reads
it on (`NodeLane.Intake`, an `IntakeCarrier` over `NumericLane`). `NumX` carries C# text (`Expr`) through every renderer, so the
change re-types every numeric path that builds or reads a `NumX` (`EmitCore.cs:178-188`, `NumericRenderer`,
`IntrinsicRenderer`, `ConditionRenderer`, `OperandText`, `RuntimeApi`, `StatementEmitter` and thirteen verb emitters).
It is its own note, after the carrier law is in the bound layer (`NumericLanes`: `NumericCarrierRules` is that type, which keeps the visitor and only gathers the arm choice into one place): a code-generation wave between trains under the partition, done before the SDK with a
sealed record family under a `closed` base and a total switch.

**The ratchet:** a drift test over the hand arms per file (the `RuntimeApiGuardTests`
shape), failing on any increase, so a new consumer of a visitor-covered root is a visitor; it drives the hand arms
toward zero as consumers convert. *As built:* `ThrowArmRatchetDriftTests` counts, per file of the compiler and
the front end, the discard arms whose expression is a `throw` and the `default:` sections whose first statement is one
(323 in 95 files when it landed), and fails when a file rises above its pin or falls below it (so the pin follows the
count down).

### 8.6 What is given

Not reopened by §8 or by any wave: the owner-approved `DESIGN-external-repository.md` — its slices
and the legacy delete have all landed, so the file set below is released; its §12 table (all three columns: the type changed, the change, and the callers updated
in the same change) is the in-flight file set a wave never touches until the slice lands (`ProgramEmitter`, `ProgramTable`, `ProgramRegistry`, `DataBinder.Unique` and `DataItem.Sanitize`,
`CallEmitter.ArgText`, `RecordStructEmitter`, `GroupImageCodec`, `BindSession.Repository`, `BinderDriver.Bind` and
`BindUnitData`, the program and function tables, `PrototypeSignatures`, `ObjectRefDescriptor`,
`PicInfo.RestrictedPrototypeName`, `OoClassTable`, `OoClassSymbol`, `OoRepositoryScope`, `OoExpansion`,
`OoNameResolution`, `RoslynBackend.Compile`, `BackendOptions`, `CompilerDriver.Options`, `Directory.Build.props`,
`WiseOwl.Cobol.Runtime.csproj`, the 14 characterization snapshots); the text model (R51, R52, R53; `FILES_DESIGN`
D29); P15 Cut 3 (the runtime namespace flip, done by the product rename, kb/Work PB3837, and its item 4a: the static runtime facades deleted, emitted code
reaching the instances through the captured `RunUnit`, one reviewed re-baseline); the §0.5 deep dives as the subsystem
SSOTs whose seams §8.1 formalizes (`PIPELINE_DESIGN` D1 and D7; `DESIGN-codegen-backend` §2.2 and §2.3;
`DESIGN-backend-abstraction` §1 and §2.3 — §8.3 (9) implements §2.3 with its catalogue named `RuntimeMembers`, and
§1.3's table gains the L6 row (the leak), the two amendments §8 makes to a given; the first because the owner-approved external-repository design, the later decision, owns
`RuntimeAbi`; `DESIGN-binder-bound-tree` §3.1;
`DESIGN-runtime-library` §2; `DESIGN-edition-framework` §2.1; `DESIGN-version-conformance-pipeline` §1.1); every
landed owner decision R00–R69; the oracle and the baseline as the measures; the four-edition mission (D13) and
typed-native data (no byte substrate). The `CodeGenBackend` seam stays (`Compiler/Backend/CodeGenBackend.cs:54`), so a CIL
backend drops in behind it; §8.1's refusal of `codegen → binding` and §8.3 (1), (4) and (9) are what make that true for
the backend's input and for the runtime surface.

### 8.7 The wave plan's shape

**Shape** (a wave is one mechanism, one kind, proven by §4). **The orders collapse** (owner decision, "Drop it"): every
wave is "between fix-lane trains under the file-set partition" unless a NAMED gate holds it, and the named gates are the
only ones there are: the approval of §8 (satisfied) and the drift test with the edges file, which land before any
Move/rename or Extract; the grammar differential, before any grammar wave; an external-repository slice whose RESULT a note
needs (by note: the note names the slice in `blocked_by`; a slice that only edits a file the wave's files share is no
gate); the subscript binding wave and the indexed-connector measure where a note's sites need them; and v1.0 for Cut 3
(with the `ExceptionEngine` split; R69 §1). "Leaves first" stays as the ORDER the planner prefers, never a gate:
1. **Delete** — the census-measured items already filed (the test-only judgment below).
2. **Move and rename** — the edges file first; then the runtime's folder-equals-namespace waves (after them the runtime's
   layer table is measured and written into the edges file), the front end's three folders, the editions' multi-type
   files, the CLI root flip, the runtime control and I-O folder moves, the binding and code-generation folder renames,
   and the editions, front-end and compiler root flips, each when its file set is free.
3. **Extract, Unify and data-ize** — the leaves' (`CobolDec`, `CobolEdit`, `CobolDate`; `DebugLineCarrier`;
   `DiagnosticCatalog`, the frontend catalog and `EditionCodes` as one data file; the runtime I-O, control and
   report-writer extracts; the preprocessor and parser-superclass extracts), then binding's and code generation's by
   the notes' `blocked_by` order: the moves out of `Bound/` and the `BoundTree.cs` family split, the parse-arm split of
   §8.3 (6) after the grammar regroup, the `ReferenceResolver` → `DataBinder` hand-off that removes §8.1's largest
   refusal, `RuntimeApi` to `RoslynRuntimeApi` over `RuntimeMembers` (ratchet to zero first) and then the runtime
   extracts that rename emitted entries (`CobolIntrinsics`, `CobolNum`), Cut 3 with the `ExceptionEngine` split at
   v1.0, the rest. The tests re-home is a wave of this kind too, under the partition.
4. **R4**: the SDK decision, then §8.5's order, then §5.5's analyzer waves one rule each.

**The file-set partition** (owner decision; R69 §2; mechanical, one rule in one place). A wave's file set is COMPUTED,
never listed. It is the union of its notes' DECLARED sets plus the group's primary file (`inflight.collision_set`, the
fix lane's groups and a campaign's alike; the primary file adds the file and never a member), and it is a set of MEMBERS,
not only of files (the owner's rule: "Non overlapping edits to the same file typically will merge without conflict"): a
`inflight.Claim` holds each file and the members claimed in it (a C# member, a Python function, a Markdown section,
`scripts/arch/source_units.py`), a file with none named being claimed whole. A note's declared set is its STRUCTURED
sites only, read by ONE reader, the register's `work.note_sites`, which the planner, the member index, the spec renderer
and the landing check all call: the paths of its Code site / Site / Sites blocks (a bold label's paragraph and the list
under it, or a heading's section; a `:line` suffix dropped, and the members a `#member` suffix or a parenthesis opening
with a code span names, after the path or its `:line`, kept as that file's claim, `work.NoteSites.members`, when the file
declares a unit each of them matches, and the file claimed whole otherwise) and of the `**The files this step edits**` line
`file_census_notes` writes into a multi-step note (`work.STEP_FILES_LABEL`: a step's files can lie outside the census
finding's Sites) under the campaign roots of `model_rules.json` (never a literal list), plus, for a restructuring note,
every tracked code file under a folder its sites name, on the current tree (a fix-lane note's folder site reserves
nothing: it names where to look), plus every file the MEMBER INDEX finds using or emitting what the note MOVES, RENAMES
or RE-SIGNS, each caller file whole (a body-only edit is a site member and reserves no caller): the names on its
`**Moves or changes:**` and `r2_members:` lines, the documentation ids in its site blocks, and every word of its target
paragraph that is a member of a type the note names or its sites declare, else, for a restructuring note (one with a
`**Wave kind:**`), every type its sites declare (a folder, a class's files); a fix-lane note declares its sites only: one
that names no member, and an R2 defect routed to the fix lane (`**Wave kind:** defect-for-fix-lane`, `work.FIX_LANE_WAVE`)
whatever its `r2_members:` line names, since those say where the defect lives, not what a restructuring moves. A path its
prose mentions, a `Gate:` line, a tool command and a bare type name declare NOTHING. `fix_clusters`' scored prose sites
still rank and group the fix lane's notes, which carry no site block, and never enter a declared set; a campaign clusters
on the declared sites. The index is the census's own Roslyn walk (`tools/ArchCensus --member-index`, recorded by
`scripts/arch/member_index.py --record` as frozen evidence `<sha>.members.json.gz`: per symbol, the authored product and
test files that use it; per type and member, the files that declare it; and, for every type and member of the EMITTED
SURFACE, the authored files whose string or interpolated text writes its name, because `catch (ProgramReturn)` in
`DispatchEmitter.cs` is C# text and binds no symbol). The walk reads the solution's projects and nothing else, so the
census and the member index both take their scope from ONE function, `census.walk_scope`, which REFUSES a tree that
compiles C# outside them (THE WALK BOUNDARY): a tracked C# project that is not a solution project, the host or frozen
evidence; a host that references a project; and a `<Compile Include>` naming sources outside `src/` and `tests/` or a path
it cannot resolve. A consumer the walk cannot see is otherwise outside every rename's file set and breaks far from the
change. The host's own name for a solution type (the drift tests' path locator, `TestArtifacts.LocatorMetadataName`) is a
symbol it resolves or refuses, pinned to the type by `ArchCensusDriftTests`. Every index carries `treeKey`, the hash of
what the walk read (the tracked C#, project and solution files of `src/` and `tests/`, the host's sources, and every
tracked MSBuild file, which the walk boundary reads), and the planner plans only on THE index of its own tree
(`member_index.current`: a committed or cached record with that key, else one regenerated into `<coord>/member-index/`,
else a refusal with `--no-index-regenerate`): a stale index cannot see a type or file a landing added. ONE function
computes a declared set, `inflight.declared_sets`, on ONE explicit index policy (`inflight.IndexPolicy`: THE index of the
tree, cached in `<coord>/member-index/`), and the planner, the spec renderer (`computed_file_set`, for a groups file that
carries no file set) and the landing check (the same, for unrecorded R3 work) all pass it, so the admission and the
guarantee are one quantity. Regenerating costs a solution build plus the census host, paid once per tree and, at a
landing, only for R3 work no ledger entry records; the index is read at all only for a note that names what it moves or
changes, or a restructuring note, never a fix-lane note (`member_index.needs_index`), so a fix-lane plan never builds one.
Only `work.py check`'s unknown-name rule, bounded by time, reads the newest committed record plus a text re-scan of every
file changed since it. The dispatcher, `scripts/orchestrator/plan_wave.py` (`hold`, the one meeting rule of grouping and
of a hold; for EVERY plan, the fix lane's too), checks the set against the in-flight work, read from sources a branch
classification cannot drop (`inflight_file_sets`): every worktree's changed files, committed or not, and every unlanded
branch's, each counted only while it still differs from `origin/main`, plus every group of the dispatch ledger
(`<coord>/inflight-groups.json`, read through `coord.ledger_groups`) whose notes are still open. The ledger has
STRUCTURED writers only: `dispatch_ledger.record_dispatch`, an upsert keyed on (wave, letter), called by
`make_dispatch_specs.py` for every group it renders, the planner's waves and a hand-planned wave alike, with the group's
exact file set, so a dispatched group is in flight before its first edit; and `--release`. An entry with `hand: true` or
a wave that is not a number is ignored by every reader and dropped by the next record, and an attended dispatch made
without a rendered group is in flight from its worktree's first edit, the landing check behind it. The planner reads each
in-flight owner through the branch survey's lifecycle state (`inflight.classify_inflight`): work WAITING FOR REVIEW,
WAITING TO LAND or ENQUEUED is finished, and a group meeting it is planned as its CONTINUATION (its pred merges that
branch first, no `after:`); a dispatched group with no report, and a branch IN FLIGHT, STOPPED, BOUNCED or undecided
(DECISION) is running, and a group HOLDING against it waits, the hold named; a group's own work (the branch its pred
continues, a dispatch or branch on its own notes) never collides. A group is HELD by running work only where a member of
one matches a member of the other (`inflight.hold`), with the hold named as `file#member`: a file both only SHARE, or that
either side claims WHOLE (no member list: a caller the member index found, a site named whole, a diff the unit reader could
not read), holds nothing, and no open note reserves a file. The same rule GROUPS work: within a wave, and against a
FINISHED branch, two claims are one step only on a shared member; sharing a file is a packing preference
(`clusters.pack_by_cost`). Two groups on different members of one file run side by side, and git's three-way merge combines
their branches. An in-flight worktree's or branch's members are the units its ACTUAL diff touches in each file another
claim shares (`inflight.inflight_units`, batched git reads); a ledger group's are the members it recorded. An EMPTY set
meets NOTHING: the group is named UNPARTITIONED and holds nothing, and its implementer adds the notes' site blocks. No
partition removes every conflict (a declared set is a prediction), so a conflict at the landing is repaired by a conflict
finisher (MANDATORY-PRACTICES L12).

**The planner's set is the ADMISSION estimate; git's merge judges a conflict, and the landing check names it.** Because
the first ready branch lands (owner decision), a miss in the computed set is git's merge to judge, and the check stops a
landing only for a path no landing carries (`coord.NEVER_WORK`, above all the harness's tracked
`.claude/settings.local.json`) or a public-API baseline that lists a symbol twice (RS0025).
`scripts/orchestrator/landing_check.py` runs in `enqueue.py land` (its `checks` step), the one way a commit reaches
`main`, before a CI run is spent. It reads the notes a landing WORKS ON (the ids leading its commit subjects, ranges
expanded, and the notes whose `status` it changes; a commit that only mentions a note does not work on it) and compares the
landing's ACTUAL diff (`git diff --name-only --no-renames origin/main...<rev>`: a moved file counts at its old path too, and
the planner's admission reads diffs the same way, through one reader, `inflight.changed_files`) with every other in-flight
branch's actual diff and every dispatched group's declared set, started or not, until its notes are terminal or its report
answers it (`inflight_file_sets`; a returned group is read through its branch): a shared file NAMES the other branch in a
warning only when it is R3 work on either side and the two EDITS MEET, a member of one matching a member of the other
(`inflight.hold`, on the units each diff touches, `inflight.inflight_units`; a dispatch's are the members its ledger entry
recorded). The check does not compare the landing with its declared file set: a file outside it is the planner's estimate
missing a caller, and git's merge is the authority on a conflict, so a landing that edits a file nobody else edits lands.
R3 work is attributed PER COMMIT: a landing can be mixed (a branch that merged a predecessor), so the landing's R3 work is
the commits that work on an R3 note and the files those commits change; its fix-lane commits do not make a shared file R3,
and a squashed commit naming both kinds is R3 whole. Each commit is charged only with what it introduced: a non-merge
commit with its diff against its parent, a MERGE commit with the files and note statuses that differ from EVERY parent (its
conflict resolutions and evil-merge edits, the combined-diff set) and the ids leading its own subject, never with its
first-parent diff, which carries the other parent's whole history (a merged predecessor's commits, which the walk
attributes one by one, or `main`'s own landings in a `Merge origin/main`). A meeting stops neither landing: the landing
proceeds with a warning naming the other branch, which merges main after it lands, and a real conflict is that branch's
finisher's (MANDATORY-PRACTICES L12); ordering by dispatch time would let an idle, unfinished branch hold a finished,
reviewed one. An in-flight branch is R3 work because its DISPATCH says so, never by its commit wording alone (implementers
commit `WIP checkpoint: …`), and it is bound to ONE dispatch (`identity`): its fix-lane REPORT (the newest whose branch
field names it) and that report's ledger group (its slug), else the ids leading its subjects or whose status it flips, else
the ONE ledger group that best covers its actual diff (`best_group`: most of its files, then the smallest declared set,
then the latest); binding it to the union of every ledger group its diff met would read a fix-lane worktree as R3 work
whenever one R3 group declared the same file. A branch whose commits the landing contains (a predecessor it merged) is the
landing itself, and a file whose version on another branch IS the landing's is the landing's content. Two kinds of
in-flight work never stop a landing (`depends`): a branch that DESCENDS from the landing branch (their merge-base lies
beyond `origin/main`: a successor, a review finisher or a carrier that merged some head of it, and lands on top of it), and
a worktree with no commit beyond `origin/main` (its loose files are work in progress, a merge or a first edit; its
dispatch, when the ledger records one, is read through its declared set). Anything else whose edits meet the landing's is
named in a warning and never stops it. An aborted dispatch's entry never expires on a clock; it is released by hand
(`plan_wave.py --release <wave|group|note>`). Fix-lane work against fix-lane work is never stopped: the merge queue merges
it, at worst through a conflict finisher. The per-worktree reads run on a thread pool, and a branch's register changes are
one patch, not two reads per note. A STOP is `enqueue.py land`'s exit 3. It is enforced where every landing passes, not by
the server: CI has no worktrees and no dispatch ledger to compare with, so the server-side check is `ci-gate` on the merge
group, and the ruleset refuses a direct push to `main`. The domain is the campaign's code roots and extensions
(`model_rules.json` `campaign`) without `.md`: a document both sides edit is a text merge the rebase resolves. Its
self-test (`--self-test`, a CI step) plants a two-branch overlap on one member and on two members of one file, a rename
(read whole), a dispatch that recorded no members, a `WIP checkpoint:`-only R3 worktree, a landing against its own
implementer (recorded, unrecorded, re-resolved unbound and merged, and beside a stranger), a fix-lane worktree on a file an
R3 group also declares (bound to the group covering its diff, by coverage and by its report), a started wave's untouched
declared member, and a mixed landing (a fix-lane commit sharing a member with earlier fix-lane work, an R3 commit sharing
one with earlier work, an R3 commit that lands its own note, and a squashed commit of both kinds), in a scratch repository,
and fails with the check disabled.

The register verifies alone what it can (`python scripts/spec/work.py check`): every path an open restructuring-program
note names exists in the COMMITTED tree, read from the git index and never the filesystem, so a built checkout and CI's
decide alike (a file the wave creates is marked `(new)`; a generated parser file under `Generated/` is a build output no
wave edits, and a note naming one must also name the `.g4` it comes from), every name it moves or changes is one the member
index knows (a typo or a deleted member fails), an open note of the program whose declared sites name a file of set (b)
reaches an open slice note through `blocked_by`, and every Move/rename and Extract note reaches the edges-file landing. The
CALLERS' collision with set (b) is the planner's alone, recomputed at every plan: callers change with every landing, so a
`blocked_by` written from them would be a hand list that drifts; the planner defers each such note while its slice is open.
No folder allow-list exists (CLAUDE.md rule 4). The plan_wave cases' sections 9d and 11 hold both readers. A grammar wave
needs §4 item 3 (§4.2: `compare_oracle.py --parse` IDENTICAL or every case explained); a runtime wave that renames an
emitted member lists its oracle differences in the brief before it runs.

**The test-only judgment.** A product member only tests
use is one of three things, and the Delete program decides each family by this rule: (a) **a table's enumeration**
(`All`, `Rows`, `Catalog`, `Owners`, `Level3Rows`, `StandardModes`, `LiteralOnlySlots`, `MixedRules`, `TableCount`,
`RangeCount`, `MappingCount`, about twenty of the 67 by name) is the drift tests' observation surface over data and
KEEPS — the census reports such a member `table-enumeration`, never `test-only` (`tools/ArchCensus/TableEnumeration.cs`, judged only once a test is confirmed its one user: a STATIC read-only collection
field or property, never a string, is a table's rows; a get-only `*Count` whose whole getter is the `Count`, `Length` or
`*Count` of its own type's field or property is its size; an instance collection, a counter field and a computed count
stay `test-only` for (b) and (c); `ArchCensus --self-test` pins each arm on planted source, and the census runs it
before it measures); (b) **a seam that exists for
observation** (`ResetForTests`, `ClearCache`; `RunUnit.HostConfiguration`, once one, is today a static table of member names and so item (a)) moves to the test project as a helper over product
state where the product allows it, and is otherwise renamed to say it is a seam; (c) **the rest is dead product code a
test keeps alive** and is deleted with the tests that test only it, as the findings' own target says. R2's Opus
reviewer applies the rule; a Sonnet wave executes (c).

**Routing.** The planner routes area `architecture` to Opus; R69 §4 says Sonnet for census-measured deletions and
rewriter-driven moves (the Move notes say so in their Model line).

**The calendar is the gates, not the chains.** The planner chains each note's successors inside one wave (`after:`) and
only a blocker in another successor chain costs a wave (`BoundCompilation`'s move waits for the OO, rule-family and
`DataBinder` chains); the calendar is therefore set by the named gates: the approval, the external-repository slices (2, 3,
7 and 8 gate `DataBinder`; 8 gates the OO symbols; the slices' §12 file set defers whatever else meets it), the subscript
binding wave (the subscript step and `StatementBinder`), the grammar differential (the grammar regroup and every grammar
wave) and v1.0 (Cut 3 with the `ExceptionEngine` split). Two groups of one wave can still share a computed caller, because
the partition checks in-flight work and not the wave's own other groups.

What this section does not contain, by design: R2's findings (17 subsystems in shards × 5 dimensions, §3), which set R3's real
size; the R4 waves (§8.5's `closed` waves plus §5.5's analyzer rules); and any wave list.
