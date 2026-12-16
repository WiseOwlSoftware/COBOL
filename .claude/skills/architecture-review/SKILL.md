---
name: architecture-review
description: Use when running or preparing the whole-codebase architecture review and restructuring of the WiseOwl COBOL compiler (grammar, preprocessor, parser drivers, binding, validation, lowering, code generation, runtime, editions, diagnostics) - the PROMPT.md §4 comprehensive pass. Carries the plan's location, the behavior-neutrality oracle, the subsystem map, the known god classes and the COBOL-specific rules a restructure must keep.
---

> **Base skill:** `brent-tools:architecture-audit` (or `tools/claude-skills/skills/architecture-audit/SKILL.md` when
> the plugin is not loaded) holds the phases and wave kinds. This overlay carries what is specific to WiseOwl COBOL.

# Architecture review (WiseOwl COBOL)

**The plan is `docs/rearchitecture/DESIGN-architecture-review.md`.** Phases: R0 baseline and oracle · R1 target
architecture (§8, approved) · R2 review · R3 restructuring waves · R4 modernization · R5 close. The work items are the
`PB1754` cluster in `kb/Work` (`python scripts/spec/work.py next --cluster PB1754` lists them in `blocked_by` order);
the owner decisions are kb/Work R64 and R69. Project and assembly names may change, and the `tests/` layout is in
scope. When the work proves the design wrong, the design is corrected in the same change.

## Facts that shape the work

- There is no legacy engine to refactor: it is not on `main` (`docs/rearchitecture/LEGACY-ARCHIVE.md` names the tag).
  The census and every wave cover `src/WiseOwl.Cobol.*`.
- The approved `DESIGN-external-repository.md` is given, not reopened.
- Review items are `process_only: true`, so `work.py next` does not rank them.
- A Mythos or Fable dispatch (R1's author, or a second adversarial round) needs the owner's approval for that dispatch.
  Opus suits the refuter, reviewers and extract or unify waves; Sonnet suits census re-runs, prose sweeps and
  mechanical move, rename and delete waves driven by a Roslyn rewriter or code fix.
- R2 tooling lives in `scripts/arch/` (`r2_inputs.py` sizes a batch, `r2_collect.py` checks and collects each
  reviewer's JSON-line records, `r2_cost.py` measures it).

## The oracle (design §4): what behavior-neutral means

1. **Emitted C#.** For every program the suites compile (corpus goldens, NIST CCVS, version-matrix construct samples, at
   every edition), the emitted C# is byte-identical to the capture of the wave's base commit, or each difference is
   listed and explained. `python scripts/arch/compare_oracle.py` compares a tree with its base's capture; nothing is
   committed.
2. **Diagnostics.** Every negative fixture and diagnostic golden gives the same codes, severities, positions and
   messages.
3. **Grammar or lexer changes:** the token-stream differential (type, channel, offsets, line, column, text, final
   mode) over every lexer input the suites use, plus a parse-tree shape differential.
4. **Program output.** The local gate, CI's merge group (Linux and Release), and the GnuCOBOL differential at close.
5. **Performance** against the R0 baseline: whole-population gate time and the compile-throughput benchmark
   (`brent-tools:performance-diagnosis`).

## Subsystems (one reviewer per subsystem and dimension)

Preprocessor (`WiseOwl.Cobol.Frontend/Preprocessor`) · lexer and grammar (`**/*.g4` and lexer actions) · parser drivers
and the syntax tree · data binding (`DataBinder*`) · procedure binding (`Binding/Procedure`) · reference resolution
(`ReferenceResolver`) · validation and edition gating (`Validation`, `VersionConformancePass`) · lowering and the bound
tree (`BoundTree`) · Roslyn code generation (`CodeGen`) · OO (`Oo`, `OoBinder`, `OoEmitter`) · runtime values and
numerics · runtime I/O · runtime control and exceptions (`ExceptionState`) · editions and diagnostics
(`WiseOwl.Cobol.Editions`, `DiagnosticCatalog`) · CLI · tests, scripts and CI (layout and duplication only).

Dimensions: the four of `PROMPT.md` §4 plus modern-C# conformance, each with the project review overlay
(`.claude/skills/review`).

## Known god-class candidates (R0 re-measures; the Roslyn census is the authority)

`DataBinder` (8,322 lines in `DataBinder.cs`, plus `.Reports` 5,122, `.Switches` 2,146, `.Odo` and `.Linkage` partials)
· `DiagnosticCatalog` (6,881, a data table written as code) · `ReferenceResolver` (3,074) · `IntrinsicBinder` (3,014) ·
`VersionConformancePass` (2,643) · `ExceptionState` (2,359) · `RuntimeApi` (2,249) · `BoundTree` (2,087) · `OoEmitter`
(1,981) · `OoBinder` (1,841) · `IntrinsicArgumentRules` (1,841).

## Rules a restructure keeps

- **Typed-native only.** No byte `ProgramState` substrate; bytes only at the file boundary or a mixed-USAGE REDEFINES
  codec.
- **Phase seams.** No C# text in a bound node; semantics live in binding, not renderers. The `CodeGenBackend` seam
  stays (an abstract class in the compiler; each back end its own assembly, composed by the host: kb/Work PB6832).
- **Grammar.** No left-edge semantic predicate in a lexer mode (`LexerDfaCacheDriftTests`); post-1985 features stay in
  `Core/*.g4` and parse at every edition; a parse-time edition read is §2023:8.9 word status, held by
  `EditionReadDriftTests`; the generated parser is a build output.
- **Registries.** Explicit registration over reflection discovery; static state couples tests. A `DiagnosticCatalog`
  restructure keeps the catalog → `docs/DIAGNOSTICS.md` generation and every code's identity.
- **Citations travel with the code.** A moved rule keeps its `§`/rule comment; `python
  scripts/spec/audit_code_citations.py --check` stays at zero.
- **No wrappers, shims, forwarders or aliases.** A rename or delete changes every caller in the same change, including
  `docs/`, `kb/Work` code sites and drift-test path literals (`scripts/spec/where.py`, then grep the old name).
- **Deletions are measured.** A Delete wave's note records how the item was measured dead; a deletion that changes
  behavior is a `kind: defect` note.
- **The drift tests are the inherited architecture tests.** `python scripts/spec/drift_rules.py <files>` lists the
  ones that govern a file. A new boundary has its own drift test, one that has been seen to fail on a violation.

## Findings and waves

- R2 findings are `kb/Work` notes of `kind: analysis`, `area: architecture`, `cluster: ["PB1754"]`, each with its code
  site, the rule it breaks, a scenario, the target (consistent with §8) and the wave kind (extract · unify · move and
  rename · data-ize · delete).
- A defect against the spec found during a restructure is a separate `kind: defect` note and its own fix, so the
  restructure stays behavior-neutral under the oracle.

## .NET and C#

Today: `net11.0`, C# 15, `global.json` pins SDK 11.0.100 (`latestMinor`). R4 targets the latest stable .NET when it runs
(`brent-tools:dotnet-engineering`, `references/modernization.md`). `WiseOwl.Cobol.Compiler.SourceGen` stays
`netstandard2.0` because Roslyn hosts generators there. C# 15 `closed` is used for the closed hierarchies (the bound
tree and `Place`), so a switch over them is exhaustive with no `default: throw`. JIT gains are adopted only when
measured against the R0 baseline. Set aside: runtime async, NativeAOT for the CLI, and SIMD for packed/zoned decimal.
