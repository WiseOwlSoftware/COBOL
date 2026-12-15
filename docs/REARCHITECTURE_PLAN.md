# WiseOwl COBOL — THE PLAN (the ONE rearchitecture + 100%-ISO roadmap · live resume state · phase execution detail)

> **⛔ THIS IS THE ONLY PLANNING DOCUMENT.** Part II holds live-phase execution detail
> and §8 the consolidated residue ledger.
> **Every session: read §0 FIRST; update §0 + the affected worklists BEFORE ending.** History lives ONLY in
> `DEVLOG/`. Design SSOTs stay separate (`docs/DESIGN.md` + the `DESIGN-*.md` deep-dives) — this doc
> plans work; those specify design. Evidence ledgers stay separate (the P13 review ledger, `PHASE-*-scout-notes`).

## §0 — LIVE RESUME STATE (the ONLY live-state SSOT; keep it current every session)

**THE SINGLE-WRITE RULE:** live state is written ONLY here — every other section POINTS here, never duplicates.
Two registers own their own tally and are likewise never restated here: **`kb/Work/`** (one note per item —
its `status` and its `closes_rows` are the tally) and `DEVLOG/`. If you find live state written twice, fixing that is part of the session. **§0 states WHERE WE ARE,
never how we got here — narrative belongs in `DEVLOG/`.**

**SESSION BOOTSTRAP (a new session does exactly this):** ① read `CLAUDE.md` (the non-negotiable rules) → ② this §0
→ ③ run **`python scripts/session_probe.py`** (the mechanical state check: branch ·
dirty/unpushed · next-free diagnostic · VCR todos · corpus counts · inventory GAP) → ④ work the top of **`python scripts/spec/work.py next`**
— spec-first, § cited, complete-not-test-scoped; design questions → the `docs/DESIGN.md` §0.5
deep-dives; fixes → the queue entry, which carries the exact verified fix → ⑤ before ending: update THIS §0 and add
a DEVLOG entry per landing on main; commit AND push every checkpoint.

### Where we are

State is computed, never written here. The figures come from the tools; this section carries the rules and the pointers.

- **The measure.** Done is every edition's traceability inventory at zero GAP (D13, §2023:4.2.1). `python scripts/spec/edition_status.py
  --edition <1985|2002|2014|2023>` prints an edition's verdict line, and `python scripts/spec/inventory_view.py --summary` prints the
  inventory counts. A hand-written figure in a doc goes stale at the next landing, so this document quotes none. No edition is called
  complete except by quoting its `edition_status.py` line.
- **The worklist is `kb/Work/`.** `python scripts/spec/work.py next` names what is ready. One note per item; its `status` and `closes_rows`
  are the tally. A landed fix flips its note in the same change. A note's own statement of its defect or root cause is a claim: measure
  it before building on it.
- **Priority: the compiler and zero GAP come first** (kb/Work PB2911). The fix lane's defect waves run before the review and restructuring
  waves, which run between fix-lane trains under the file-set partition.
- **One own-edition rule for every older edition** (kb/Work PB5675). A KEPT row of 1985 or 2002 closes only on its chain and a witness of
  its own, a suite case that runs at its own edition (`DESIGN-spec-conformance-review.md`). A verdict shared with a later edition does not
  close an older edition's row; each KEPT row owes a code adjudication at its own `--std`.
- **Quota plan.** `CLAUDE.md` holds the plan in force (kb/Work PB5357): no borrowed days, `python scripts/orchestrator/budget.py` at
  borrow 0 is the line, and a Mythos or Fable dispatch needs the owner's explicit approval. The one statement of borrowed days is the
  owner's grant, the owner's words recorded with an expiry by `landing_driver.py grant` and read by `budget.py`
  (`DESIGN-landing-pipeline.md` section 9.5).
- **Tool versions.** CI and every host run the same, latest tool versions. `toolchain.env` is the one place a version is written: CI installs
  from it (`.github/actions/setup-toolchain`), and so do the hosts (`scripts/install-tool.sh`, `setup-wsl.sh`, the cloud `setup-env.sh`).
  `nightly.yml` is red while a publisher has a newer stable release, and the local gate stops `NOT RUN [toolchain]` on a host whose tools
  differ (and `NOT RUN [toolchain-unread]`, with no install advice, when a tool's version could not be read just now). On Windows, install
  with winget and uninstall the older version when the manifest moves.
- **Specs.** `specs/ISO_COBOL_2023.md` is an ordinary public file; the private submodule `specs-private/` holds only the licensed PDFs.
  Tools that measure the printed page resolve `specs-private/` and say so if it is absent (`git submodule update --init specs-private`).
  Page citations in a transcription are PRINTED FOLIOS; the `#page-N` anchors are PDF sequence, which runs folio + 30. A clause reference
  (14.9.41.2) is unambiguous either way and is the better citation.
- **The GnuCOBOL differential compares compile-time accept/reject verdicts.** It is blind to a change in run-time output, though not to a
  run-time-shaped defect that stops the program compiling. A change that leaves compilability unaltered is invisible to it.
  `tests/external/gnucobol-differential-report.json` is gitignored (a per-machine artifact), so a fresh clone can only establish a baseline,
  never diff against one.
- **Batch mechanics.** Merge a batch's own output files by name, never by an `out-*.json` glob: the glob sweeps every earlier batch's output
  into the merge and re-adjudicates closed rows backwards. The tell is the GAP going UP in a `--dry-run`. Read a two-stage workflow's output
  only after its completion notification: an early read biases the result upward, because every refuter overturn is a downgrade. Do not
  start a measurement fleet and then edit its subject. Run the long gate legs one at a time: `guard-fast.sh` rebuilds, so starting it
  beside a `--no-build` Conformance run leaves that run without a verdict.

### ⛔ THE LANDING GATE — `main` REQUIRES `ci-gate`, AND THE LANDING COMMAND IS A SCRIPT

The ruleset `main: merge queue` (id 24904083, kb/Work PB3024, PB3078) is ACTIVE on `WiseOwlSoftware/COBOL`: a pull request is required,
every merge goes through GitHub's merge queue as a merge commit, the REQUIRED status check is **`ci-gate`** (the terminal job of
`.github/workflows/build-and-test.yml`) evaluated on the merge group, non-fast-forward pushes and deletions are blocked, and the bypass list
is empty. Every push to this repository is made with the owner's credentials, so a rule that spares administrators spares every actor
there is, the orchestrator's own pushes included. ⛔ **A bare `git push origin HEAD:main` is refused by the server.**

**LAND WITH `python scripts/orchestrator/enqueue.py land <branch>` (kb/Work PB3023, PB3024): it merges origin/main in, gates, stamps the
DEVLOG entry and queues one pull request into GitHub's merge queue, whose merge group runs the matrix. `land` refuses with exit 8 while
`ruleset.py check` does not report the queue ACTIVE. There is no other landing path.** The queue advances main to the merge-group commit
its `merge_group` run tested, so main's own `push` run finds that green run on the same sha and skips the matrix (the already-verified
short-circuit in `changes`; it counts only runs from an event other than `pull_request`, whose run is the cheap jobs only).
`enqueue.py land` is idempotent: a re-run on the commit already gated GREEN does not gate again and reuses the branch's open pull request,
so a caller cut off by a command timeout re-runs it, or runs it with `run_in_background` and blocks on its `=== ENQUEUE: ` line.

The workflow has no `paths-ignore`: a workflow that declines to START leaves a required per-commit check unsatisfiable. The doc-only
path list lives in the first job, `changes`, where it decides whether the MATRIX runs, so a docs-only push still produces a run (`changes` +
`ci-gate`, about 20 s). `cancel-in-progress` is `pull_request` only: a cancelled push run would leave its sha permanently unlandable, and a
`cancelled` row is what a skim reads as "not a failure". A pull_request run is superseded the moment its head moves, so cancelling it costs no
coverage, and a merge group's ref is unique to the group (`gh-readonly-queue/main/pr-<n>-<sha>`). When per-commit attribution matters (a
version bump, a shared-grammar change), let the run finish before pushing again. `scripts/session_probe.py` prints the protection state
every session: the rule lives on the server, where no test in this tree can read it.

**Re-enabling CI after an outage** is an owner decision, taken in this order: (1) `gh workflow enable "Build and Test"`; (2) dispatch ONE run (`workflow_dispatch`, not a push); (3) confirm every job gets a RUNNER, not merely that the run exists; (4) only then land anything else, so a red is attributable to the change rather than to outage residue.

⛔ **`bash scripts/battery.sh` is not a superset of CI.** The battery covers Conformance, Unit, characterization, `guard-fast` (NIST) and the
GnuCOBOL differential, but it runs on Windows in Debug. Three of the five CI jobs are `ubuntu-latest` and the guard leg is Linux-only bash,
so the Linux legs and the Release configuration are verified by CI and by nothing else. The battery is the per-batch local gate; CI owns the
cross-platform axis.

**Gate policy: the population is the selection** (kb/Work PB3022). Every gate of a change a test can read runs on Windows the WHOLE
population of every test target (`scripts/build_targets.json`), through `scripts/gate.py`: the classes red at its previous run or in the
bouncing merge-group run first, then longest first by the committed weights. Each population is a TARGET keyed by its declared inputs, and
one up to date at its key runs nothing. The repository drift tests are their own assembly and target (`repo-drift`), so Unit keys on the
compiler, its own data and the generated suite's output digest only. xunit's default thread count and the cap of 2 (`capacity.py`'s coded
`DEFAULT_SLOTS`, kb/Work PB7002) were set from measurement: a gate's test legs cost about 5,000 CPU s, so N gates on the 32 processors take at least N x 156 s, and only 2 fit the 360 s test-phase limit. CI's merge group is the first
run of the merged tree, Linux and Release; every merge-queue red is classified before anything changes, and every landing is recorded with
`scripts/orchestrator/landing_measure.py`. Design: `docs/rearchitecture/DESIGN-test-build-ci.md` §3.17.

### Gates — what to run, and when

- **PER CHANGE — the one ordered gate (kb/Work PB3022; `DESIGN-test-build-ci.md` §3.14 and §3.17.3):**
  `pwsh scripts/build-local.ps1 -Priority BelowNormal` (bash: `scripts/build-local.sh`), the same for an implementer's commit, a re-gate and
  a landing (at Normal priority). ORDER, DON'T SKIP: its driver `scripts/gate.py` holds the worktree's gate lock, runs the audits (beside the
  build and the legs, outside the slot), takes a gate slot (`scripts/pipeline/capacity.py`, at most N gates at once), builds the SOLUTION and runs
  the WHOLE population of every test target (`scripts/build_targets.json`) not up to date at its key, one host each at once (the classes red
  at its previous run first, then longest first by the committed weights), then checks each assembly's population by name against
  `--list-tests`; GREEN only when every host is green and every population exact. The gate has no filters: a filter chosen from where the
  goldens sit misses the tests a change breaks, and a filter derived per cluster is the whole assembly anyway. There is no lander form: CI's
  merge-group run is the whole-population net. The box is saturated, so the next lever on the Conformance leg is less WORK, never more
  partitions (`DESIGN-test-build-ci.md` §3.11). Every OTHER filtered `dotnet test` in the repo (the two doc regenerators, the verdict
  recorder, the two single-purpose CI legs) puts each term back to vstest first (`scripts/filter_population.py`), and `test_population.py`'s
  self-test (`audit_filtered_runs`, over the real tree) fails if a new one does not. It is NOT the comprehensive gate.
- **PER ACCUMULATED BATCH / PRE-MERGE — the comprehensive gate:** full greenfield Conformance + characterization + the GnuCOBOL differential,
  plus `scripts/guard-fast.sh` (the CLI-level NIST leg through `cobol`, every program in its own directory, in parallel).
  ⛔ **The CI run on the pushed head is part of it.** The battery is one host (Windows, Debug) and does not contain the workflow's
  `ubuntu-latest` jobs or its Release build, so a test keyed on host ACL or file-lock semantics can be green locally and red there. Read it:
  `gh run list --branch main --commit <sha> --json databaseId,status,conclusion`, then `gh run view <id> --log-failed` on a red;
  `scripts/session_probe.py` prints the latest conclusion every session.
  ⛔ **`ci-gate` is a required status check on `main`** (see THE LANDING GATE above): the workflow's terminal job (`if: always()`, `needs:`
  every other job, PASS only when each is `success` or `skipped`), and the only stable check name in the file, because every matrix job's
  check name carries its shard and its filter text and every one of them is skipped on a docs-only push. The landing command is
  `python scripts/orchestrator/enqueue.py land <branch>`.
- **There is no second compiler to differ against:** the legacy engine is deleted from `main`; `docs/rearchitecture/LEGACY-ARCHIVE.md` names
  the tag that preserves it. `guard-fast.sh` is the WiseOwl COBOL NIST leg.
- **GnuCOBOL external differential:** `python3 scripts/gnucobol_differential.py --exe src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.exe
  --report <path>` over the fetched GPL corpus (git-ignored `tests/external/gnucobol/`; `python scripts/external_corpus.py ensure` fetches it
  when absent, the one rule `battery.sh` and every gate apply). It catches reference-format and grammar bugs the internal battery is blind to.
  It is a green/red gate, and the diff is mechanical: it diffs each case against the committed
  `tests/external/gnucobol-verdict-baseline.tsv` (one `id⇥tier⇥verdict` row per case, all of it our generated results) and prints
  `=== DIFFERENTIAL: n PER-CASE FLIP(S) ===`; **0 is required**, an absent baseline is a RED, and NEW/REMOVED cases are reported as a
  corpus refresh rather than counted as flips. A FIX is a divergence-to-AGREE flip, a REGRESSION is an AGREE-to-divergence flip; both show up
  as named rows, and both require the baseline be regenerated with `--write-baseline` in a commit that ATTRIBUTES every changed row (rewriting a
  baseline to clear a red destroys the only record that behaviour moved). Never read the four summary totals as the verdict: offsetting flips
  leave them identical. `battery.sh` gates on the verdict line, never the exit code. Two divergences are deliberate and permanent: `CALL BY
  VALUE` with an alphanumeric or a national operand stays `WE_REJECT_THEY_ACCEPT`, because §2023:14.9.4.3 SR22 excludes them and GnuCOBOL
  accepts them as an extension. GPL: never commit or reproduce their source or expected output; titles and keywords only.
- **"Does any program we test against have this shape?" has one answer, `scripts/corpus_sweep.py`, never `find`.** Over
  `tests/external/gnucobol` a `*.cob` glob finds two files, because the corpus programs are `AT_DATA` heredocs inside `.at` wrappers. The
  sweep reads all seven populations through `gnucobol_extract.differential_cases` / `iter_programs`, the same definition
  `gnucobol_differential.py` compiles, and always prints the per-population census so a population contributing two files cannot be written
  up as a corpus.
  - `python scripts/corpus_sweep.py --pattern '<regex>' --name '<what it looks for>'` is the reachability sweep.
  - `python scripts/corpus_sweep.py --codes COBOL1701,...  --report <differential report>` is the other half: whether a screen actually
    FIRES is a compile question no grep can answer.
  - `python scripts/corpus_sweep.py --verify-population` is the drift check, also run every build by `ExternalCorpusPopulationDriftTests`.
  A failed population check makes the sweep REFUSE to report hit counts rather than return a clean zero: a zero from a reader that opened
  nothing is the defect, not the answer.
- **Mechanics:** build `WiseOwl.Cobol.sln` (not one project) before ANY `--no-build` test or CLI smoke: a stale test-bin compiler DLL hides
  regressions. Never `| tail -N` a guard verdict: redirect the FULL output to a file, then `grep 'ALL GREEN'` and `grep -iE
  'crash|abort|Failed: *[1-9]'`. Read the verdict line, never the exit code. A high-JOBS parallel NIST leg can FALSE-RED: re-run the NAMED
  test serially before believing a regression, and never `taskkill dotnet.exe` immediately before a guard. Gating a construct's `introducedIn`
  breaks every test and golden that compiles it below the new edition, so sweep and re-bake in the same change set. Do not edit compiler
  sources while `battery.sh` runs: phase 1 is `--no-build`, but `guard-fast` in phase 2 rebuilds, so a mid-run edit splits the battery across
  two trees and every leg after phase 1 becomes unattributable. If sources must change, stop the run, then re-run it whole. Every dispatched
  writer has its own worktree (`DESIGN-test-build-ci.md` §1.7).
- **A gate is read by its audit line and its totals' invariants.** Conformance and Unit totals move with every golden and every drift test, so
  what must hold is zero failures and zero skipped, never a particular total. The NIST audit compares PER-PROGRAM against
  `tests/nist/corpus.tsv` and fails on a missing, duplicated, stray or unexpected verdict; the audit line, not the MATCH count, is what
  counts. Every harness retry or non-observation appends to `WISEOWL_COBOL_HARNESS_LOG`: read that file before believing or disbelieving a
  red, and attribute every red by name, because a gate that can go red without a defect trains everyone to discount reds.
- **Every spec citation is validated mechanically:** `python scripts/spec/cite.py --check "§2023:<clause>" "<text>"` (CLAUDE.md rule 1). The
  failure mode is inheriting a citation, not inventing one: a note carries a §, its quoted text is genuinely in the standard, and the clause
  number is never re-derived. The tool reads the MARKDOWN, never `spec-rule-catalog.json`: the catalog has no block for a prose clause and its
  ordinal stops tracking the printed number once a rule has sub-letters.
- **Validating the rule text is not validating the premise.** Ask what the construct can SYNTACTICALLY BE, not only what the rule says about
  it. A Format-3 `USE` cannot carry `GLOBAL` at all (§2023:14.9.49.2 gives `[ GLOBAL ]` to Formats 1 and 2 only, confirmed by rendering
  printed page 804), so a rule that asks for an outward GLOBAL walk from a Format-3 `USE` is unreachable however correct its citation.
- **A finding's stated scope is an estimate, not a ceiling** (CLAUDE.md rule 5). Expect to correct the recipe, and update the design doc.

- **Mission (owner decision D13):** 100% CONFORMING per ISO §2023:4.2.1 across ALL FOUR editions (85/2002/2014/2023): mandatory core
  complete plus every required implementor-documentation item; optional modules may remain documented non-support. **Done = the P14 Step-0
  traceability inventory at zero GAP.**
- **Releases (D14):** v1.0 is the P15 exit (100% conforming across four editions). P16 CIL is v2, off the conformance critical path.
- **Diagnostic codes: claim the next free code by RUNNING `session_probe.py`, never by reading a list.** It takes the ceiling of BOTH scans
  (src grep + `DiagnosticCatalog`). Two channels legitimately diverge: compiler-channel raw `Edition.Error` codes are NOT catalog
  descriptors (the `EveryEmittedCode_IsACatalogDescriptor` drift test queues folding them in), so src-max >= catalog-max is the expected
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
- **Other live registers: consult them, never duplicate them here:** §3 execution model, §8 forward-residue ledger, §9 verification commands
  and corpus mechanics, §11 analysis backlog, §12 risk register.
- **Standing rules:** the NON-NEGOTIABLE PROCESS RULES live in `CLAUDE.md` (spec-first with cited §s, implement from the deep-dive design
  docs, complete and never test-scoped, docs current, root-cause and never a workaround). Design SSOT is `docs/DESIGN.md` plus the
  `docs/rearchitecture/DESIGN-*.md` deep-dives. History is `DEVLOG/` (one file per entry).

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
   missing arm a COMPILE error; CodeGen decomposes into `ProgramEmitter` + per-verb emitters + renderers over an
   immutable `EmitContext`, with a structural (non-string) `Place` rendered by a Roslyn-side `PlaceRenderer` behind an
   **`CodeGenBackend`** seam and a typed `RuntimeApi` façade. **The binder is edition-AGNOSTIC** (zero `Check` calls save the UDF exception; the complete remainder is the DESIGN-version-conformance-pipeline §1.1 ledger);
   edition conformance is ONE `VersionConformancePass` over the bound tree, and **bind and emit are SEPARATE phases the
   driver gates** so codegen never runs on an errored tree (`DESIGN-version-conformance-pipeline.md`). Pipeline:
   `parse → bind (edition-agnostic) → VersionConformancePass → emit-if-clean → backend`.
4. **`WiseOwl.Cobol.Runtime`** — the typed-native value library plus one `RunUnit` context owning all run-unit state and
   one `FileConnector`/`FileRegistry` replacing the three duplicated file machines.
5. **`WiseOwl.Cobol.Cli`**.

The legacy engine is deleted (Cut 2, archived at a tag), its differential net first baked into committed greenfield goldens;
a self-standing golden + 403-census + negative-corpus + version-matrix guard replaces `guard.sh`; and the full ISO
§2023:4.2.16 conformance documentation set is published. Hard invariants upheld throughout: typed-native data only (`byte[]`
confined to the sanctioned Tier-C REDEFINES / file boundary), spec-first correctness, one canonical mechanism per job,
no god classes, a **backend-neutral bound tree so a CIL backend is droppable in (§3)**, and a battery that is green at
every phase boundary.

## §2 Guiding principles (non-negotiable through the migration)

1. **Green at every boundary; migrate by prove-then-delete.** Each phase is independently shippable to `main` and
   leaves the FULL battery green (greenfield conformance + unit + characterization + the CLI-level NIST guard — the
   current counts live in the STATUS banner). For every mutable flag or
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
8. **Backend-neutral bound tree (see §3).** No C# string, Roslyn `Syntax*`, mangled identifier, or format literal ever
   enters a bound node or `Place`. Neutrality is *proven by a second backend*, not merely asserted.
9. **Four editions in one, harness-validated.** Every construct's (edition × behavior) matrix is proven by fixtures;
   VCR status is DERIVED from the harness, never hand-ticked; every gate ships a negative witness; a too-new or removed
   construct fails LOUD with a named construct + edition, never a generic parse error.
10. **Interleave; keep sequencing risk behind the safety net.** Stand up characterization/oracle-bake FIRST; land the
    independent early feature track (version-gating) on the new editions framework; then the deep data-model/binder/
    emitter rearchitecture; then the big feature waves (OO, national, M3, M4) ONLY on the rearchitected foundation.
11. **Every post-85 feature ships in ONE change set** with its conformance golden, its reject-at-earlier-edition matrix
    rows, and its negative case; the subsystem deep-dive + `DOC_INDEX` update in the same commit. Recognized-but-not-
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
  Step 12 without it, and `DESIGN-backend-abstraction.md` formalizes it as PHASE-16 M0. The bound-tree neutrality
  invariant it proves is guarded in the interim by the §7 I1 `BackendNeutrality` grep gate.) **Phase 16** then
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

## §3 EXECUTION MODEL — tiered testing + batching + parallelism (owner-directed; use it every session)

- **Tiered testing.** *Wave-local gate* (~2–3 min): fresh `WiseOwl.Cobol.sln` build → characterization +
  `ConformanceSuiteTests` filtered to the wave + targeted unit tests + a CLI probe. *Comprehensive gate*
  (~12–17 min; the Conformance leg itself is ~10 min since the [[A13]] collection split — §0 Gates):
  FULL greenfield Conformance + (when forced) the FULL NIST guard — once per BATCH of waves and
  MANDATORY before any merge to `main`. Forcing guardrails: any shared-`.g4`/preprocessor/lexer change → full
  NIST guard; any bound-tree shape change or shared-infra refactor → full Conformance; any `#if DEBUG`/
  `[Conditional]` → a `-c Release` leg; enabling a shared-corpus golden → the guard too. ⚠ An
  acceptance/semantics change gates with the FULL Conformance project, never a CorpusRunner-only filter (the
  `9e64113f`/`36b3518b`/GOBACK-GR3 lessons — three recurrences).
- **Batching.** Land 3–4 INDEPENDENT greenfield waves sequentially in ONE tree, gate each wave-local, ONE
  comprehensive battery per batch, then commit each wave SEPARATELY off the green tree (verdict-gated) + push.
- **Parallelism.** RELIABLY parallel: scouts, adversarial reviews, mechanical/disjoint bulk — fan out ≤10-agent
  batches and DURABLY FOLD+COMMIT each batch's results before launching the next (so a spend-limit outage
  loses at most one batch). KEEP SERIAL: waves sharing EC/gate hot files; the grammar batch; the
  phase chain 13→14→15. Pre-allocate diagnostic ranges before any parallel fan-out. Spec-first FEATURE work
  stays supervised.
- **Scope-control rule (D15).** Every newly-found work item is TIERED at fold time: CONFORMANCE-BLOCKING /
  QUALITY / POST-v1.0. Only the first may gate a phase; the other two are scheduled without extending exit
  criteria. This is the counterweight to the review/inventory ratchet — analyses ADD knowledge, not
  automatically deadline-scope.
- **Guard-flake rule:** a guard verdict naming a file-I/O suite (SQ/IC/IX/ST/OB) under JOBS=32 is the known
  environmental flake class — re-prove by SOLO rerun before treating as real.


## §4 Phase roadmap (dependency-ordered)

Tracks: **F**=foundation · **R**=rearchitecture · **I**=feature/ISO · **C**=cleanup. Keep the battery green at every
phase boundary. The first column marks a phase complete (✅ or ☑), in progress (◐) or not started (☐).

| ☐ | Phase | Trk | Risk | Deps | Title | Doc |
|---|-------|-----|------|------|-------|-----|
| ✅ | 00 | F | LOW | — | Migration safety net (characterization harness, oracle bake-out, corpus consolidation, ref caching) | complete |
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
| ◐ | 14 | I | HIGH | 03,13 | **Step 0: the FOUR-EDITION SPEC-TRACEABILITY INVENTORY (the D13 definition-of-done instrument: every clause/statement/function/directive/format × edition mapped LIVE/STAGED/DISPOSED/GAP with evidence; + Step 0a authority-sufficiency + Step 0b SR-enforcement census)** + **the D17 OO MANDATORY-SURFACE OPENING WAVE (parallel lane)** → matrix closure (VCR zero-todo) + in-repo greenfield guard + **Step 12 perf gate**; §11 campaigns A3/A4 run here and gate P15 | Part II §PHASE-14 |
| ◐ | 15 | C | MED/HIGH | 14 | **= v1.0 (D14: 100% conforming across four editions).** G8 legacy retirement (Cuts 1, 2 and 2.5 are decoupled from v1.0) + §2023:4.2.16 conformance docs + runtime namespace flip (Cut 3) + **§"CUT 2.5" D10 SUBSCRIPT-mode removal** | Part II §PHASE-15 |
| ☐ | 16 | R/I | HIGH | 07 (seam) ; 08 (full) | **= v2 (D14: off the conformance critical path). CIL/Cecil backend + backend-neutrality proof** (`--backend srm`, equivalence harness) | Part II §PHASE-16 |

> **Phase 16 sequencing:** its cheap *seam-proof* milestone (Milestone 0: proving `CodeGenBackend` is real and the
> bound tree carries no C#) belongs to PHASE-16; the interim guard is the §7 I1 `BackendNeutrality` gate. The full
> `CilBackend` build-out proceeds behind the backend-equivalence harness. See `PHASE-16` for the milestone breakdown.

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
| D5 | Structural `Place` (backend-neutral IR). | ✅ **Mandatory & not deferrable** (the §3 neutrality contract). |
| D6 | Binder output immutability. | ✅ **Fully read-only `BindModel`** — passes mutate only via explicit write handles; emit consumes read-only views. |
| D7 | Bound-tree dispatch exhaustiveness. | ✅ **Roslyn source generator** (compile-time exhaustive visitor; a forgotten arm fails the build). |
| D8 | Tier-C confined-`byte[]` codec. | ✅ **Implement in Phase 11 as its own increment**; single-source the loud rejection until then. |
| D9 | Binder decomposition granularity. | ✅ **One class per verb (~18)** over an injected `BinderContext`. |
| D10 | SUBSCRIPT lexer-mode. | ✅ **FULLY REMOVE** the lexer `SUBSCRIPT` mode + the binder subscript re-parse (a grammar-level `x(i)` rule) — the ambitious option, NOT the "defer" default. **The ruling belongs to PHASE 15 §"CUT 2.5"**, which runs after P15 Cut 2 deletes the legacy compiler's shared `SUB_*`/`SubscriptEntryContext` consumer. Designed in `DESIGN-frontend-grammar.md §9`. |
| D11 | Emitted `.g.cs`. | ✅ **Keep always-on** (a Roslyn-backend debugging artifact; the CIL backend emits IL, not `.g.cs`). |
| D12 | national (`PIC N`) / boolean (`PIC 1`) representation. | ✅ **The VALUE CARRIER stays CHARACTER-width** — one C# `char` per position on the shared `CobolString` substrate (D-N1/D-B1). ⚠ That is a statement about the CARRIER, never about what an item OCCUPIES. A `USAGE BIT` item occupies BITS (§2023:13.18.60.4 GR5) and images packed — design **D19**. Its carrier is unchanged, which is exactly why every MOVE/compare/ref-mod path was untouched. |
| D13 | The conformance TARGET reading. | ✅ **100% CONFORMING** per ISO §2023:4.2.1 (*"To conform … an implementation of standard COBOL shall provide the required normative elements specified in Clause 6 … through Clause 16 … and optionally meet the normative elements identified in A.4 … and meet the criteria of 4.2.2 through 4.2.17"* — §2023:4.2.16, the USER DOCUMENTATION criterion, is one of the criteria it pulls in, not the definition): the MANDATORY core of each edition complete + every required implementor documentation item (§2023:4.2.16) — with optional modules/processor-dependent elements permitted to remain **documented non-support** (§2023:4.2.6/§2023:4.2.7/Annex A; the CONFORMANCE.md dispositions are part of the deliverable, not a waiver). "Implement every optional module" is explicitly NOT the target; claiming one later is a new owner decision. The definition of DONE is the PHASE-14 Step-0 traceability inventory reaching zero-GAP/zero-UNKNOWN (every row LIVE, STAGED-with-schedule, or DISPOSED). |
| D14 | RELEASE MILESTONES. | ✅ **v1.0 = the P15 exit** ("100% conforming, four editions" — the D13 target achieved and documented). **P16 (the CIL backend) = v2** — an architecture deliverable, explicitly OFF the conformance critical path. Intermediate nameable milestones: **M4-beta** = the P13 merge to `main`; **conformance-mapped** = P14 Step 0 complete (every GAP scheduled). The legacy deletion (P15 Cuts 1, 2 and 2.5) is decoupled from v1.0; v1.0 = zero GAP + Cut 3 + the §2023:4.2.16 documentation. |
| D15 | SCOPE-CONTROL RULE (the ratchet counterweight). | ✅ Every new finding/analysis output lands TIERED: **CONFORMANCE-BLOCKING** (may gate a phase exit) · **QUALITY** (scheduled work, never gates) · **POST-v1.0**. Only CONFORMANCE-BLOCKING items may extend a phase's exit criteria; the tier is assigned when the item is folded (review/inventory/campaign outputs alike). |
| D16 | THE P13 CLOSE-LINE. | ✅ P13 closes on: the M4 feature waves (the grammar batch + Wave D) + review fixes to P13-LANDED code only + Wave I close. The REST of the §24 fix queue is formally RESCHEDULED into P14's GAP-closing work (the Step-0 inventory re-derives and re-tiers it). P13 is thereby bounded at ~4–6 sessions. |
| D17 | THE OO MANDATORY SURFACE (review V16–V19). | ✅ **Implement inside P14 as its own wave — the P14 OPENING FEATURE WAVE** (inline `::` invocation identifier form + disposition of the shipped non-ISO statement rule · object-view §2023:8.4.3.5 · ACTIVE-CLASS/ONLY §2023:13.18.60.2 · parameterized classes/interfaces + REPOSITORY EXPANDS/AS). Spec-first from a persisted scout per the proven wave pattern; sized 4–8 sessions; runs in a parallel lane with the Step-0 inventory. |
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
are corrections/extensions, not missing pillars. **Each executing session MUST apply the refinements tagged to its
phase** (detail + file:line in the cited `SURVEY-*.md` / `CRITIQUE-*.md` ROADMAP GAP CHECK sections).

- **R1 — Backend-neutrality is broader than `Place`** *(→ PHASE-05/06/07, PHASE-16).* The C#-leak reaches into
  `BoundTree.cs` itself (bound *statement* nodes carry C# path/identifier strings: `BoundSearch.IndexField/DependCount/
  DynTable`, `BoundSetCapacity.TablePath`, `CapacityRegisterPlace.TablePath`, `BoundIndexRef.IndexField`)
  and into the whole **program skeleton** (PC dispatcher, `ICobolProgram` ABI, USE/`__IoCheck`,
  GLOBAL bridges, entry wrapper, file registration) — none covered by the original P07. Fold in the exact PHASE-05/06/07
  additions + the program-skeleton neutralization checklist in `DESIGN-backend-abstraction.md`; make `RuntimeApi` a
  neutral `RuntimeMembers` op-vocabulary, not a Roslyn-only façade. *(SURVEY-codegen-emitter.md, DESIGN-backend-abstraction.md)*
- **R2 — Frontend diagnostics stay stringly-typed** *(→ PHASE-02, PHASE-04).* PHASE-02's diagnostic registry is scoped
  to the compiler side; the frontend preprocessor emits the `07xx/08xx/09xx` band as bare string literals with no
  descriptor (`TurnDirectiveProcessor`/`ReferenceFormatProcessor`/`CopyProcessor`), so the "one diagnostic model" exit
  criterion could be declared met while a second stringly-typed path survives. Also: `ConditionalCompilationProcessor`
  (2002+ `>>DEFINE/IF`) is never edition-gated though its sibling is (correctness), and a `SourceLocation.Line`
  0-vs-1-based off-by-one between parser and preprocessor. *(SURVEY-frontend-plumbing.md)*
- **R3 — Run-unit statics under-scoped; the audit grep is blind** *(→ PHASE-08).* PHASE-08 limits Intrinsics to
  "Pow10+clock," leaving `CobolIntrinsics._random`, `CobolSort.Files`, `ExternalSwitches.States`, and
  `CobolTable.Scratch<T>.Slot` (a `ref`-returning process-global generic static) as un-homed run-unit state — so the
  "ONE owner of run-unit state" exit criterion is NOT actually met and concurrent/repeat in-process run units collide
  on RANDOM/SORT/switches. **The hidden-mutable-static CI grep is defeated by its own filter** (omits `Random`/
  `ConcurrentDictionary`; its `readonly .* =` exclusion skips exactly the `static readonly Dictionary = new()` pattern,
  and it cannot match a generic `static T`). Fix the grep and home ALL of them on `RunUnit`. *(SURVEY-runtime-io-control.md,
  SURVEY-runtime-value.md)*
- **R4 — Data-model: the OO cross-unit `StorageForm` harmonization is the real risk** *(→ PHASE-05).* The `StorageForm`
  bet is validated (COMP-3 is the same `long` as DISPLAY; the ~5 concurrent numeric representations the
  pre-rearchitecture engine reconciled only by mutating a public `StoreAsImage` flag are now one computed `StorageForm`). But the OO override-
  harmonize step (`CSharpEmitter.Oo.cs:694`) is a *pairwise cross-unit* reconciliation between two independently-bound
  formals — the design assumes it collapses to "one declarative per-item rule" and under-specifies it; it is the hardest
  parity risk. Also: the Tier-C `byte[]` codec (D8) stays unimplemented, so the "unified" model still cannot represent
  common mixed-usage REDEFINES; and the `Place`-from-`StorageForm` mapping must distinguish *phantom* items (CAPACITY
  register, RENAMES alias) from real stored ones. *(SURVEY-xcut-data-model-coherence.md)*
- **R5 — Encapsulation: pillars adequate, 4 refinements** *(→ PHASE-06/07/09).* The plan's `BinderContext` +
  `SymbolTable` + immutable `BoundCompilation` (deleting `MarkStoreAsImage`) fix all three worst offenders (emitter
  mutating `DataItem`; the bind pipeline living inside `CSharpEmitter.CallEmitRunUnit`; the public-dictionary
  blackboard). Refinements: (a) the P6 `OoBindCallbacks` seam temporarily re-introduces an emitter→binder callback —
  add a P9 grep-gate to remove it; (b) the settable `DataBinder.OoClasses` handshake is a write channel not in the
  Step-5 sealing list; (c) `WholeGroupReferenced` needs a named `UsageCollectionPass` owner, not the resolver's
  incidental mid-resolve writes; (d) `ProcedureBindPass`/`StorageFormPass` must be *required* in the manifest (no "or
  leave a TODO" escape) so the whole-group→storage-form ordering watermark actually holds. *(CRITIQUE-encapsulation.md)*
- **R6 — Doc-drift + G8 flip under-scopes direct compile-time runtime calls** *(→ PHASE-08, PHASE-15).* `CobolNum`'s
  class doc wrongly describes a native-`long` engine with an "Int128 escape hatch" that does not exist (computation is
  Int128-uniform; `long` is storage-only) — correct it and name the `CobolNum.Store` funnel as the unifying invariant.
  The G8 namespace flip is scoped to emitted `using`s, but the compiler makes **direct** compile-time calls into the
  runtime (`CobolEdit.Format`/`MaskScale` for constant-VALUE folding) that the `RuntimeApi` façade must also cover.
  *(SURVEY-runtime-value.md)*

### Improvement registry (I1–I4)

Owner-proposed refinements, each anchored to EXISTING infrastructure with **zero architecture impact**
(the bound-tree shape, the edition data, and the conformance machinery already exist). Adopted as below, with the
mechanism refinements noted inline. These turn already-asserted invariants into *checked* gates and publish
already-derivable coverage; none change the pipeline.

- **I1 — Bound-tree backend-neutrality gate** *(→ PHASE-16 M0; a grep leg addable at PHASE-14).* Make R1's neutrality
  claim a CHECKED invariant, not an assertion. **Now (a PHASE-14 grep exit criterion):** a `BackendNeutrality` gate
  over `Binding/Bound/` that fails on the C#-SPECIFIC leak patterns R1 enumerates (`*.CsName`, `*.TablePath`,
  `*.IndexField`, `*.DependCount`, the `*.DynTable` path string — i.e. mangled identifiers / .NET type names / Roslyn
  `Syntax*` / format literals), NOT legitimate COBOL-domain strings (data-names, literal text, PIC). The R1-listed
  existing leaks are the P16 M0 neutralization checklist. **Robust form (PHASE-16, as the backend-neutrality proof):**
  promote the grep to a Roslyn analyzer **COBOL9001** (a build error on a NEW leak; a `[BackendNeutral]` assembly
  marker + a `[CSharpArtifact]` opt-out allowlist for the sanctioned residue). NOTE: COBOL9001 is an
  analyzer-on-our-own-C# code (the `9xxx` band, free), distinct from the COBOL-facing `COBOL0xxx/1xxx` diagnostics.
  ⚠ **Anchor correction:** the seam-proof (`NullBackend`/`DisplayBackend` + the contract test) is **PHASE-16
  Milestone 0** per `DESIGN-backend-abstraction.md`, NOT the roadmap-§3 "PHASE-07 Step 13" — P07 closed at Step 12 and
  the seam-proof did not land there (§3 corrected in the same change set). *(R1; DESIGN-backend-abstraction.md)*
- **I2 — ICE-free robustness gate** *(→ PHASE-14, new exit criterion 8).* Enforce the §1.4 loud-failure invariant
  against MALFORMED input: `CompilerInvocationHarness.TryCompile` over a deterministic **one-token-deletion corpus of
  the committed NIST sources** must never throw an uncaught exception — only diagnostics or a clean success (an
  internal compiler error is a bug, a NAMED diagnostic is the contract). ⚠ **Refinement:** do NOT commit the mutated
  corpus (NIST × per-token ≈ 10^5 files → repo bloat); commit the harness + a fixed seed and GENERATE the deletions at
  test time (reproducible). A sampled subset per push, the full sweep at the P14 gate. Explicitly a bounded
  deterministic corpus, NOT a continuous fuzzer. *(§1.4; §2 principle 1)*
- **I3 — Edition-delta coverage report** *(→ PHASE-14 deliverable; published PHASE-15).* `scripts/gen-edition-delta-
  report.ps1` (a sibling to `gen-vcr.ps1`) folds `constructs/` + `docs/VERSION_CHANGE_REFERENCE.md` +
  `docs/CONFORMANCE.md` dispositions into `docs/EDITION-DELTA-COVERAGE.md` — Supported / Deferred / Rejected-loud
  tables per 2014→2023 (and prior) delta. Drift-guarded by `EditionDeltaCoverageDriftTest` (the existing generate-then-
  diff pattern the VCR + differential goldens already use). Land the generator at **P14** (all source data exists now;
  it also renders the live P13 wave rollup) and finalize/publish with the **P15** conformance docs.
  *(VERSION_CHANGE_REFERENCE.md, the construct catalogue, CONFORMANCE.md, gen-vcr.ps1)*
- **I4 — Negative-corpus edition-boundary coverage gate** *(→ PHASE-14, extends exit criterion 4).* EC#4 already
  asserts every DIAGNOSTIC descriptor has ≥1 negative case; I4 adds the orthogonal CONSTRUCT×EDITION axis:
  `NegativeCorpusCoverageTests` enumerates every `constructs/` row and asserts a below-edition negative fixture
  exists at each earlier-edition boundary the construct crosses (introducedIn 2023 ⇒ 85/2002/2014 witnesses; 2002 ⇒
  85). ⚠ **Mechanism correction:** an `[Ignore("STUB")]` xUnit test is SKIPPED (green) and does NOT block CI — the
  GATE is the coverage assertion (missing fixture ⇒ the test fails red), not ignored stubs; `gen-negative-stubs.ps1`
  only scaffolds the fixture files to author. Scoped against the existing `VersionMatrixTests` (which already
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

## §9 Verification commands + corpus mechanics (operational reference)

- CLI probe (from a scratchpad dir): `cobol.exe <src.cob> --std 85|2002|2014|2023 -o out.dll --run`.
- The gate, one command with ONE shape (kb/Work PB3022): `pwsh scripts/build-local.ps1 -Priority BelowNormal` (a
  landing's at Normal priority); bash `scripts/build-local.sh`. There is no mode and no filter. The driver is `scripts/gate.py` (`--self-test` proves every arm); each
  gate writes a fresh run directory `TestResults/build-local/<n>-<UTC stamp>/`, n its number in the worktree (listings, `plan.json`, every
  leg's log, trx and identity record, `verdict.json` with the timings and the first red; the newest five are kept)
  and prints one `=== BUILD-LOCAL GATE: GREEN|RED|RED/INCOMPLETE|BUILD FAILED|BUSY|NOT RUN [<cause>] — … ===` line;
  a change of only inert paths says `GREEN — INERT LANE`, and one of only tooling no compiler test reads says
  `GREEN — TOOLING LANE`, neither with a build or a test host.
  ⛔ Any OTHER filtered `dotnet test` you run or script goes through `scripts/filter_population.py` first (vstest
  answers an unmatched filter with a passing run of zero tests); add `--allow-build` when the
  run itself is what builds the project.
  Comprehensive: `bash scripts/battery.sh [outdir]` (§0 Gates). It obtains the git-ignored GnuCOBOL corpus itself, by
  the gate driver's own rule (`scripts/external_corpus.py`; a failed fetch is the named red `EXTERNAL CORPUS FETCH
  FAILED, POPULATION UNMEASURED`), so a fresh worktree runs it whole.
- Script self-tests: `python scripts/self_tests.py` runs every self-test under `scripts/` (discovered: a script that
  handles `--self-test`, or a file named `test_*.py`/`test_*.ps1`), in parallel, each with a private `COBOL_COORD_DIR`
  and git global config; `--built` runs the ones that read the built test assemblies; `--list` prints what it found.
  The gate runs it as its `SELF-TESTS` audit, a hand-run Linux gate as legs `selftests`/`selftests-built`, and CI in its
  `linux-self-tests`, `linux-built-self-tests` and `windows-self-tests` jobs (the runner's own self-test holds it). A
  self-test that cannot run on one platform says so in its header (`# SELF-TEST-PLATFORM: windows — <reason>`).
  `--reuse` (the implementer gate's) reports a self-test REUSED while everything its recorded PASS read is unchanged;
  every other run records; each self-test that runs takes a place in one machine-wide budget, and a hung one is HANG,
  never RED (DESIGN-test-build-ci.md §3.14.10). `python scripts/self_test_inputs.py <self-test>` prints
  a self-test's static inputs. A Python self-test that can read the wall clock passes only if it also passes with the
  clock moved forward 400 days, so a fixture dated near its authoring day fails at once (a self-test comparing the clock
  with a real one declares `# SELF-TEST-CLOCK: real — <why>`; a recorded PASS is reused only inside the horizon it
  proved, `scripts/self_test_clock.py`, DESIGN-test-build-ci.md §3.14.10 item 5). A gate that re-runs
  such a self-test whose clock key (its own file and the inputs that read a clock, do time arithmetic or carry a date)
  matches a recorded proof runs it once and reuses the proof (kb/Work PB5226).
- The order (`docs/rearchitecture/DESIGN-test-build-ci.md` sections 3.13 and 3.14.2): every gate runs
  the whole population; the test framework's `GateOrderer` runs the classes named by `WISEOWL_COBOL_GATE_FIRST` (the
  gate's `first-classes.txt`: red at its previous run, the hand-run Linux gate's newest run or the bouncing merge-group
  run) first, then every collection longest first by `tests/_shared/test-weights.json`. Only the gate hands a host that
  variable; it orders and never selects. The gate cap has a CODED DEFAULT: cap 2 (kb/Work PB7002). ONE shared setting in the slot directory every worktree shares departs from it: `python
  scripts/pipeline/capacity.py set-cap N [--until ISO] [--why TEXT]` (an expired setting is its default again); `capacity.py
  clear` returns to it; `capacity.py status` shows it, every held slot and the queue. `enqueue.py queue` records each
  landing (`scripts/orchestrator/landing_measure.py`), and `landing_measure.py summary` reports the merge queue's landings.
- Greenfield conformance: `dotnet test tests/WiseOwl.Cobol.Tests.Conformance` · unit: `tests/WiseOwl.Cobol.Tests.Unit` ·
  characterization: `tests/WiseOwl.Cobol.Tests.Characterization` ·
  FULL CLI-level NIST guard: `bash scripts/guard-fast.sh` (`JOBS=1` runs it serially; gate on the VERDICT line). It drives
  `cobol` and its lines name the compiler — `=== NIST (cobol): … ===`; it has no other arm.
- The conformance suite: `conformance-suite/cases/<clause>-<Name>/<id>.cob|.out` (WiseOwl's own behaviour in
  `wiseowl/cases/`), each with a metadata header (`rules`, `accept`, `source-format`); refused programs are
  `wiseowl/diagnostics/<id>.json` files (`refuse-at`, `expect`); `python conformance-suite/harness/generate.py --check`
  is the audit, `ConformanceSuiteTests` the runner (conformance-suite/README.md). Matrix rows: `tests/version-matrix/constructs/` (+
  `reserved-words.json`); regen `.g.cs` via `scripts/gen-constructs.ps1` / docs via `gen-vcr.ps1`,
  `gen-diagnostics-doc.ps1`.
- Work register: `python scripts/spec/work.py check` (frontmatter well-formed, including the `closes_rows`
  back-link's shape; and, through `scripts/spec/work_inventory.py`, the register against the inventory) ·
  `python scripts/self_tests.py --only scripts/selftests/spec/work/test_work.py` (the register's ONE frontmatter reader against
  `tests/version-matrix/work-frontmatter-cases.json`, and every rule of `check` on a scratch register and tree). ⛔ The checks that enforce the register against the
  inventory are audits, so a `kb/`-only change runs them (the inert lane, DESIGN-test-build-ci.md §3.18): **coverage**
  (every defective-verdict row is claimed by a LIVE note's `inventory_rows`) and the **back-link**
  (every landed `kind: defect` note names the rows its fix CLOSED in `closes_rows`, or says why it closed none;
  and every row so named is one the inventory still counts as OK — its computed `state`, which is what the
  burn-down reports). `python scripts/spec/backfill_closes_rows.py`
  re-derives the back-link from the inventory's own commit history — idempotent, and it never overwrites an
  answer a human wrote.
- Owner status page: `python scripts/spec/gen_ledger.py` renders the **WiseOwl COBOL Completion Ledger** artifact per
  edition (kb/Work PB5994): one line per edition in the owner's order (1985, 2002, 2023, 2014) with its verdict, which is
  `scripts/spec/edition_status.py`'s, then per edition its open notes, its normative text in no catalog row and the work
  in flight on it (the branch survey), then pacing (`budget.py`'s reading; the landings and the notes each edition filed
  and closed). A refresh is one run plus one publish to the artifact's existing URL; `--check` renders it from the
  repository alone.

## §10 Document map (post-consolidation)

- **THIS DOC** — the only plan. `DEVLOG/` — the only history (one file per entry, rendered descending by `scripts/devlog.py render`). `docs/DOC_INDEX.md` — the doc
  registry (keep in sync).
- **Design SSOTs (unchanged):** `docs/DESIGN.md` (+ §0.5 deep-dive list) · `docs/rearchitecture/
  DESIGN-*.md` (10) · the subsystem `*_DESIGN.md` corpus.
- **Evidence ledgers (unchanged):** `docs/rearchitecture/PHASE-13-plan-vs-spec-review.md` (the verified findings
  + §24 fix queue) · `PHASE-11/12-scout-notes.md` (durable spec-to-code traceability) · the two P13 scouts
  (working designs for the remaining waves; DELETE at P13 close) · `docs/CONFORMANCE.md` (the §2023:4.2.16 record) ·
  `docs/VERSION_CHANGE_REFERENCE.md` + `docs/DIAGNOSTICS.md` (generated).
- **Frozen analyses:** SURVEY-*/CRITIQUE-*/EVAL-* are pre-rearchitecture analyses (cited by §7 and the
  review ledger); delete at the P15 doc sweep.


## §11 ANALYSIS BACKLOG (owner-recorded — the durable register of USEFUL-BUT-MISSING analyses; every row has a scheduled home)

> These are the known analytical blind spots identified after the P13 plan-vs-spec review reached
> verification-complete. Each row is integrated into the work plan at the named home; when an analysis runs,
> flip its Status here and fold its outputs the same way the review was folded (batched agents, durable
> per-batch commit, adversarial verify on findings). Do NOT silently drop a row — rescheduling is an §0 edit.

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
| R-1 | The D17 OO wave overruns (largest single feature block, 4–8 sessions) | wave-local gates slipping past session 8 | Split: land inline-invocation + ACTIVE-CLASS first (smaller), re-tier object-view/parameterized-classes with a D15 review; v1.0 date moves only on owner sign-off |
| R-2 | Step 0a finds underivable per-edition facts | any "underivable" inventory row | D18 pre-authorized acquisition of the historical standards; rows carry documented assumptions in the interim |
| R-3 | A perf surprise in the Tier-B storage model after P15 deletes the comparison | Step 12 cost model flags an order-of-magnitude issue | the benchmark compares against GnuCOBOL and the self-relative R0 baseline; escalation is an architecture decision |
| R-4 | Spend-limit outages mid-campaign | agent-batch failures | MITIGATED: the §3 durable-fold discipline; resume via journal caches |
| R-5 | Inventory GAP-count blowout re-opens unbounded scope | Step 0 yields ≫ expected GAP rows | D15 tiering at fold time: only CONFORMANCE-BLOCKING rows gate v1.0; QUALITY/POST-v1.0 scheduled behind it |
| R-6 | **A non-deterministic battery makes "every leg green" unfalsifiable** — two full Conformance runs on one tree can give different counts | any red that does not reproduce on re-run, or any leg whose count moves without a tree change | ⛔ Never accept "flake" without a NAMED mechanism (`feedback_gate_on_the_verdict_line`). Re-run the named test serially, then the whole leg, and record the distribution. **§11 A12 owns the audit**; until it closes, treat a green battery as necessary-but-not-sufficient evidence for a conformance claim, because the same non-determinism that produced a false RED can mask a real failure |


---

# PART II — LIVE-PHASE EXECUTION DETAIL (absorbed step-by-steps)

# PHASE-14 — Step 0 traceability inventory → matrix closure → greenfield guard → equivalence proof

### Goal

Close the version-correctness program to zero open work and make the greenfield test net self-standing and provably faithful, so the legacy engine could be deleted (it has been). Concretely: (1) drive every row of `docs/VERSION_CHANGE_REFERENCE.md` (VCR) to `green`/`GATED` or a written disposition — no `TODO` survives; (2) run the full INV-1 / INV-2 / INV-3 sweeps in both strict and permissive modes, **including golden re-match at `--std 2023` (INV-1-strong at the shipping default edition — the fatal-challenge criterion)**; (3) complete the negative corpus so every registered diagnostic descriptor has ≥1 case, enforced by a registry-coverage unit test; (4) `scripts/guard.sh`/`guard-fast.sh` drive `cobol` over the 376-program in-scope corpus (run-only + chain handling theirs); the `.ps1` sibling for the OS gap and, if still wanted, widening the population to the full 459-row census remain; there is no second guard to prove equivalent and no `LEGACY_DIVERGENT` citation list to migrate.

**OUT of scope (P15):** the static runtime façades' deletion (the namespace flip came with the product rename) and the §2023:4.2.16 documentation (the legacy engine is deleted).

### Exit criteria (the phase is DONE when all hold)

1. **VCR zero-TODO:** `grep -c '| TODO |' docs/VERSION_CHANGE_REFERENCE.md` returns `0`. Every row is `GATED`/`green` or carries a written disposition (a `DISPOSITION:` note with an ISO citation and the reason it is intentionally not gated). A drift test binds VCR status to harness reality (Step 2).
2. **G7/G8 exit criteria satisfied as counts/exit codes** (the criteria P3 wrote into `docs/COMPLETION_ROADMAP_COUNCIL.md` Phase 1, line 45): continuity-sweep green permissive at all four editions with every strict failure tracing to a recognized edition-band code (0801/0802/0810/0811/0873/0875–0879/0882/0893/0900-band); the 2023-permissive golden run byte-matches; drift tests green over scrubbed metadata.
3. **INV sweeps green:** INV-1 (strict + permissive, weak *and* the strong `--std 2023` golden re-match leg), INV-2 (introduction-gating both directions), INV-3 (behavior-variant rows) all pass in `dotnet test`.
4. **Negative-corpus / registry coverage:** every diagnostic descriptor in the registry (P2) has ≥1 negative-corpus case, asserted by `DiagnosticRegistryCoverageTests`; the corpus manifest drift test is green.
5. **Greenfield guard exits 0** covering: goldens (byte-match ≥357 GREEN), the full census (all 459 census programs compile+run health, golden-less residue accepted by design), per-edition discovery (positive+negative corpora), the INV sweeps, and `dotnet test` (Unit + Conformance + Characterization). Runs cross-platform (`.sh` + `.ps1`).

### STATUS

`IN PROGRESS` — the Step-0 inventory is the instrument: `python scripts/spec/edition_status.py --edition <1985|2002|2014|2023>` prints each edition's state.

> The executing session updates this line to `IN PROGRESS @ step N` after each step, and to `DONE` when all exit criteria hold. Also add a DEVLOG entry per landing on main (descending, real timestamp) referencing `PHASE-14`.

---

### 2. Rationale — the problems this phase fixes

This phase is the load-bearing hinge between "the compiler works" and "we can safely delete the oracle." The survey/critique findings it closes:

- **The net evaporates at G8 unless a faithful replacement is proven first** (`DESIGN-test-build-ci.md` §1.2; `COMPLETION_ROADMAP_COUNCIL.md` §4 risk 4). `scripts/guard.sh`/`guard-fast.sh` drive `cobol` over all 376 in-scope programs and diff `tests/nist/valid/*.txt`, so the census coverage (the golden-less residue, the run-only programs, the compile+run health of the full corpus) is greenfield. What remains of this risk: the guard's NIST leg is bash/Linux-only, and `NistDifferentialTests` still asserts only the 349 green∪divergent rows in-process, so the two must stay reconcilable (`CorpusManifestTests` asserts the containment structurally, `guard-nist-audit.sh` per program).

- **Version-gating is unaudited and the VCR ledger is stale** (`DESIGN-edition-framework.md` P7/P8; `VERSION_CHANGE_REFERENCE.md` — `grep -c TODO` = 117 rows still open, 6 done/GATED as of this writing). The "four compilers in one" mission (`docs/VERSION_TEST_MATRIX_DESIGN.md`) is only validated at its deltas/boundaries; a `TODO` row is an un-proven claim. P3 made the audit harness-driven (`scripts/gen-vcr.ps1` + `--emit-status`); P14 is where the burn-down actually reaches zero and the ledger becomes structurally incapable of drifting.

- **The default shipping edition (2023) is never behaviorally executed before G8** — the critics' one *fatal* challenge (`COMPLETION_ROADMAP_COUNCIL.md` §2 Phase 1, decision #10). `NistDifferentialTests` hard-compiles at `DialectLevel 85` (`CompilerUnderTest.cs`: `WiseOwlCobolCompiler(int dialectLevel = 85)`); the INV-1 sweep only asks "does it *compile*" via `check-batch` (`scripts/version-continuity-sweep.sh`), never runs. The `WISEOWL_COBOL_NIST_STD` / `WISEOWL_COBOL_NIST_PERMISSIVE` env override (`NistDifferentialTests.cs`) exists precisely so the whole golden run can be re-targeted to `--std 2023 --permissive` and asserted byte-identical; P14 promotes that leg to a hard, always-on G7 exit criterion.

- **Diagnostics are unaddressable without a coverage floor** (`DESIGN-test-build-ci.md` §3.5). P2 built the first-class descriptor registry; P14 is where "every rule has a test" becomes an enforced invariant (`DiagnosticRegistryCoverageTests`), so a registered code with no negative-corpus case is a red — closing the false-green class the 0899 catch-all and `1533`-style code reuse can hide.


---

### 3. Target end-state (what exists when this phase is DONE)

Files created / changed by P14 (real paths):

**Scripts / tooling**
- `scripts/greenfield-guard.sh` — the in-repo greenfield census guard (bash). Drives `src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.dll` over the full NIST census (from `tests/nist/corpus.tsv`), compiles+runs every program, diffs golden-bearing ones against `tests/nist/valid/`, accepts golden-less run-only programs (census health), resolves producer→consumer chains, and carries the `LEGACY_DIVERGENT` set as expected-diff sourced from the LEDGER. Exit 0 iff no regression.
- `scripts/greenfield-guard.ps1` — Windows-parity wrapper (thin; may shell the same census-runner logic or a shared `dotnet` entry). Behavior-equivalent output vocabulary.
- `scripts/gen-vcr.ps1` — (from P3; extended here) regenerates VCR status from `constructs/` + harness results so `TODO` can never be hand-ticked back in.

**Compiler / CLI**
- `src/WiseOwl.Cobol.Cli` — a census *run* mode. Prefer extending the existing `check-batch` command (`Program.cs:103` — parse+bind only, no Roslyn) with a sibling `run-batch` (or `census`) subcommand that compiles **and runs** each manifest entry and reports `MATCH`/`DIFF`/`COMPILE-FAIL`/`RUN-FAIL`/`NO-GOLDEN` per program, so the census guard is one warm process instead of ~459 cold `dotnet` invocations. If a run-batch command is judged too heavy, the guard script may fall back to per-program `cobol` + `dotnet <dll>` (the `guard.sh` shape), but the single-process form is the target (matches P0's Roslyn-cache throughput goal).

**Tests**
- `tests/WiseOwl.Cobol.Tests.Conformance/VersionMatrixTests.cs` — (from P0/P3) extended: INV-1 strict+permissive rows over `corpus.tsv`; the `expectDiagnostic` assertions cover every folded-in VCR row.
- `tests/WiseOwl.Cobol.Tests.Conformance/VersionBehaviorMatrixTests.cs` — (from P3) INV-3: every `variant`-tagged construct row runs under each `--std` and its stdout is diffed against the per-edition expectation.
- `tests/WiseOwl.Cobol.Tests.Conformance/Inv1StrongGoldenTests.cs` — NEW: the always-on INV-1-strong leg — compiles AND runs the full golden set at `--std 2023 --permissive` and asserts byte-identical output (the `WISEOWL_COBOL_NIST_STD`/`WISEOWL_COBOL_NIST_PERMISSIVE` path promoted from an env-gated leg to a first-class `[Theory]`).
- `tests/WiseOwl.Cobol.Tests.Unit/DiagnosticRegistryCoverageTests.cs` — NEW: asserts every `DiagnosticDescriptor` in the P2 registry is (a) unique-coded and (b) exercised by ≥1 negative-corpus `.err` case (or an inline diagnostic-snapshot case). A registered-but-untested code is a red.
- `tests/conformance/**/manifest.json` + `tests/conformance/negative/*.{cob,err}` — completed so every registered descriptor and every folded-in VCR gate has a witness; `CorpusRunnerTests.Manifest_CoversEveryProgram_NoOverlap` stays green.

**Docs**
- `docs/VERSION_CHANGE_REFERENCE.md` — zero `TODO`; each row `GATED`/`green` or `DISPOSITION:`-noted with citation.
- `docs/DOC_INDEX.md` — rows added for this phase doc; the VCR row's maintenance note updated ("status generated, never hand-ticked").

**CI (`.github/workflows/build-and-test.yml`)**
- The existing `guard` job (`guard-fast.sh`, driving `cobol`) STAYS as the CLI-level NIST leg; no legacy cross-check job exists.

---

### 4. STEP-BY-STEP

> Ordering rationale: the burn-down and sweeps (Steps 1–5) make the *greenfield truth* complete and green; the guard (Steps 6–8) packages that truth into a self-standing regression. There is no equivalence-proof step and no divergence-ledger migration step: the one guard drives `cobol`, so no second guard exists to prove it against, and CI wiring is the existing `guard` job.

#### Precheck (no commit) — reproduce the baseline green

Before touching anything, prove the battery is green from a clean build (incremental builds can mask a regression):

```
dotnet build WiseOwl.Cobol.sln -c Debug
dotnet build src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj -c Debug
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj
dotnet test tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj
bash scripts/guard-fast.sh                 # CLI-level NIST leg through `cobol`: ALL GREEN
bash scripts/version-continuity-sweep.sh | tee /tmp/sweep.log ; ! grep -q BREAKS /tmp/sweep.log
```

Expected: conformance + unit green; `guard-fast.sh` prints `=== ALL GREEN ===`; the sweep prints no `BREAKS`. Record the counts in the DEVLOG opener. If any is red, STOP — a precondition phase (P3/P13) is not actually complete.

Confirm the P14 preconditions exist:
- `tests/nist/corpus.tsv` exists (P0): the source of the green NIST set and its chains for the tests, and of the
  guard's population (`guard_nist_population`).
- The P2 diagnostic-descriptor registry exists (`src/WiseOwl.Cobol.Editions/Diagnostics/` with `DiagnosticDescriptor`/`DiagnosticCatalog`). If absent, Step 4's coverage test cannot be authored — escalate; it is a P2 deliverable.

---

##### Step 0 — THE FOUR-EDITION SPEC-TRACEABILITY INVENTORY (the D13 definition-of-done instrument) — NEW, runs FIRST

**Why.** D13 sets the target: 100% CONFORMING per §2023:4.2.1. The P13 plan-vs-spec review proved every existing
coverage instrument is partial (the audit missed mandatory OO surface; capped-sample finders cannot certify
completeness). "All remaining work" is unknowable without a clause-level map. This step builds it.

**The artifact.** `docs/rearchitecture/TRACEABILITY-INVENTORY.md` + `tests/version-matrix/inventory/`
(machine-readable; the .md renders from it). One row per construct at CLAUSE/STATEMENT/FUNCTION/DIRECTIVE/FORMAT
granularity — §7.3.x directives · §8 fundamentals sub-clauses (incl. the EC catalog raise surface, identifier
forms §2023:8.4.3.x, operators) · §9 I-O concepts + the §2023:9.1.13 status table · §10–§12 division/paragraph clauses ·
§2023:13.5–13.18 entry types + clauses · §2023:14.9.x statements PER FORMAT · §15.x functions · the §2023:4.2 conformance
obligations + Annex A implementor-documentation items (cross-referenced to CONFORMANCE.md). Rows carry
per-edition applicability flags (85/2002/2014/2023), NOT 4x duplication. SR/GR-level notes only on PARTIAL rows.
Estimated 600–900 rows.

**The four states (+ evidence per row):**
- `LIVE` — implemented; row cites the code seam + the test/golden that proves it.
- `STAGED` — recognized and rejected LOUD with a NAMED diagnostic; row cites the descriptor.
- `DISPOSED` — documented non-claim per CONFORMANCE.md (§4.2.6/§4.2.7/Annex A — conforming); row cites the row.
- `GAP` — anything else (unimplemented+silent, generic parse error, untested claim, wrong behavior).
`UNKNOWN` is a transient load-state, illegal at step exit.

**Method — the proven batch discipline (owner-directed):** partition
the spec by clause ranges into ~25–30 batches of ≤10 agents; each agent emits rows (schema-forced) with
evidence; FOLD each batch into the persisted inventory + COMMIT + PUSH before launching the next (durable
against limit outages). Seed from the existing instruments rather than re-deriving: the construct catalogue + the VCR,
CONFORMANCE.md, the residue ledger (§8 of Part I), the P13 review ledger (its verified findings are pre-made GAP
rows), the conformance/NIST goldens as test evidence. A 2-lens verify pass runs per batch on GAP/PARTIAL rows
only (LIVE rows are spot-sampled, 1 in 10).

**Exit criteria for Step 0:**
1. Zero `UNKNOWN` rows; every row carries evidence.
2. Every `GAP` row has an OWNER: a named wave/phase row in this plan (most land in this phase's Steps 1–11
   worklists or the P13 ledger fix queue) or an explicit CONFORMANCE.md disposition (which converts it to
   `DISPOSED`).
3. A drift guard: a CI test asserts (a) every construct catalogue row + CONFORMANCE.md disposition references an
   inventory row id, and (b) every `LIVE` row's cited test still exists. The inventory is thereafter maintained
   in the same change set as any surface change (the CLAUDE.md rule-4 discipline).
4. The DEFINITION OF DONE for the whole mission becomes checkable: 100% conforming = zero GAP rows.

**Step 0a — the per-edition AUTHORITY SUFFICIENCY analysis (§11 row A1; runs alongside the inventory).** For
every pre-2023 applicability flag the inventory assigns, record the DERIVATION AUTHORITY: the 2023 text /
an Annex E backward statement / a NIST fixture / or NONE (underivable). Output = the per-edition sufficiency
verdict; any "underivable" class escalates to the owner as a decision (acquire the historical standard vs a
documented assumption) — it may overturn council decision #1.

**Step 0b — the SR-ENFORCEMENT CENSUS (§11 row A2; deepens the inventory).** For each inventory row, its SRs
get one of: ENFORCED (diagnostic + fixture cited) / LENIENT (dialect-registered leniency) / UNENFORCED (the
gap class the review proved — glued VALUEs, DISPLAY UPON, ASSIGN USING, BWZ/JUST/SIGN). Every UNENFORCED SR
either gets a scheduled fix row or a leniency-registry entry. Feeds the negative corpus, which is the
census regression net.

#### Step 0-W — the OO MANDATORY-SURFACE OPENING WAVE (owner decision D17; runs in a PARALLEL LANE with Step 0)

The four review-confirmed mandatory gaps (ledger §11 batch-4 verdicts V16–V19), implemented as ONE feature
wave per the proven pattern (persisted spec-first scout → supervised implement, CLI-probe each, golden +
below-edition negative per construct → adversarial review): (1) **inline method invocation** (implemented):
the ISO §2023:8.4.3.4 IDENTIFIER form `{class|id} :: literal [(args)]` in every sending position
that admits a function-identifier, over the §2023:8.7.4 `::` lexer token; the registry row is
`inline-method-invocation-2002`, gated on RECOGNITION (the ISO introduction is 2002, not 2023);
(2) **object-view** §2023:8.4.3.5 (`identifier AS [FACTORY OF] class [ONLY] | interface | UNIVERSAL`) +
the EC-OO-CONFORMANCE raise site; (3) **USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS + the ONLY phrase**
§2023:13.18.60.2 (today ACTIVE-CLASS mis-diagnoses as unknown-class); (4) **parameterized classes/interfaces**
(CLASS-ID/INTERFACE-ID USING, REPOSITORY EXPANDS/AS — mandatory 2023 surface) — USING + EXPANDS are implemented
(`OO_DESIGN.md` D12 — one ordinary class per expansion, by re-parse); the
class-/interface-specifier `AS literal` is not yet parsed. Grammar changes ride the
shared-`.g4` guardrail (ONE full NIST guard for the wave). Sized 4–8 sessions; CONFORMANCE-BLOCKING (D15).

#### THE P14 PARALLEL-LANE MAP (compress wall-clock; the §3 discipline per lane)

- **Lane 1 (analysis):** Step 0 inventory batches + 0a/0b — batched agents, durable per-batch fold.
- **Lane 2 (features):** Step 0-W (the OO wave) — supervised, serial within itself.
- **Lane 3 (infra):** Step 12 perf-suite build + the Step-13 GnuCOBOL fetch/extractor/classification sweep.
- **SERIAL tail (after the lanes):** matrix closure (Steps 1–5 — consumes the inventory) → the guard
  (Steps 6–8, 11) → campaign A (numeric
  depth — consumes inventory rows). (The equivalence proof, Step 9, and the §11 A3/A4/A5/A6 gate check on the P15 delete
  were dropped by R69.)
- Lanes share the diagnostic-band pre-allocation rule and NEVER share the EC/gate hot files; integration of
  each lane's output takes the comprehensive gate.


#### Step 1 — Drive the VCR to zero-TODO (green/GATED or written disposition)

**Files:** `docs/VERSION_CHANGE_REFERENCE.md`; per-row, a `constructs/` row (`tests/version-matrix/constructs/`) + its `VersionConformancePass` check (the ONE gating mechanism — never a binder-embedded `Check`; see `docs/rearchitecture/DESIGN-version-conformance-pipeline.md`); `tests/conformance/negative/<row>.{cob,err}` for each newly-gated row.

**Change:** enumerate the ~117 `TODO` rows (`grep -n '| TODO |' docs/VERSION_CHANGE_REFERENCE.md`). For each, ONE of:
- **Gate it** (the row names a real, in-scope gating obligation whose feature is implemented by P13): add/confirm the `constructs/` row + its `VersionConformancePass` check + a negative witness, run the row's matrix cell, then flip the status cell to `GATED (…, DEVLOG NNN)` with the code and site — mirroring the existing `GATED (W2: move-alphanumeric-figurative-removed-2023, 0902 …)` shape already in the file.
- **Disposition it** (the row is intentionally not gated — e.g. an Annex A.4 documented-non-support module per ratified decision #3, a behavior with no observable edition delta, or a spec-undefined choice): replace `TODO` with `DISPOSITION: <one line + ISO § + reason>`. Non-support dispositions must trace to a `COMPLETION_ROADMAP_COUNCIL.md` §5 decision (screen/MCS/commit-rollback/locale/extended-letters/A.4.8/A.4.13/VALIDATE) or the §2023:4.2 conformance document plan.

Work in row-family batches (do NOT try all 117 at once). Natural batches: Table 1 (2014→2023 E.2 substantive), Table 2/3 (new directives / reserved words), Table 5 (behavior rows), the archaic/obsolete flags (VCR 89/90/126/127), the 85→2002 interim rows. For each batch, cite the ISO § and the edition. This is a spec-first burn-down: derive the expected outcome from `specs/ISO_COBOL_2023.md` and cite the § in the row and (for a gate) in the code (`feedback_spec_is_the_oracle`, `project_spec_to_code_traceability`).

**Why:** a `TODO` row is an unproven version-correctness claim; the exit criterion is zero. Making status *derived* (Step 2) is what stops it drifting back.

**Verify (per batch):**
```
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj --filter "VersionMatrixTests|EditionGateDiagnosticTests|CorpusRunnerTests"
```
Expected: green, with the new matrix reject/accept cells and negative witnesses passing. At the end of the last batch: `grep -c '| TODO |' docs/VERSION_CHANGE_REFERENCE.md` → `0`.

**COMMIT BOUNDARY** (one per batch): `docs(wiseowl-cobol): VCR burn-down batch <name> — <k> rows GATED/dispositioned to zero-TODO (PHASE-14)`. Keep the battery green at each commit.

---

#### Step 2 — Make VCR status harness-derived + add the drift guard

**Files:** `scripts/gen-vcr.ps1` (from P3 — extend); `tests/WiseOwl.Cobol.Tests.Unit/VcrStatusDriftTests.cs` (NEW or extend a P3 drift test).

**Change:** ensure `scripts/gen-vcr.ps1` regenerates every row's status column from `constructs/` + a `VersionMatrixTests --emit-status` run (a row is `GATED` iff its `(construct × edition)` fixture passes; `DISPOSITION` rows are pass-through from a `disposition` field in `constructs/`). Add `VcrStatusDriftTests` asserting the committed `VERSION_CHANGE_REFERENCE.md` status column equals `gen-vcr.ps1`'s output (mirroring `ConstructRegistryDriftTests`). A future hand-edit that re-introduces a `TODO`, or a gate that silently regresses, now fails the drift test.

**Why:** `DESIGN-edition-framework.md` §2.10 / P8 — "a stale ledger becomes structurally impossible." Without this, Step 1's zero-TODO is a snapshot, not an invariant.

**Verify:**
```
pwsh scripts/gen-vcr.ps1 -Check          # exits non-zero on any drift
dotnet test tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj --filter VcrStatusDriftTests
```
Expected: no drift; test green.

**COMMIT BOUNDARY:** `feat(wiseowl-cobol): VCR status is generated from the harness + drift-guarded — no hand-ticked rows (PHASE-14)`.

---

#### Step 3 — Promote the INV-1-strong golden re-match at `--std 2023` to an always-on test

**Files:** `tests/WiseOwl.Cobol.Tests.Conformance/Inv1StrongGoldenTests.cs` (NEW); reuses `NistDifferentialTests.RunNist` / `Normalize` / `Chains` (make them `internal static` shared helpers or lift into a `NistRunner` helper class so both test classes call one implementation — `feedback_one_mechanism_per_job`).

**Change:** author a `[Theory]` that, for every golden-bearing program in `corpus.tsv` (status `green`), compiles AND runs it at `DialectLevel: 2023, Permissive: true` and asserts byte-identical normalized output vs `tests/nist/valid/<name>.txt`. This is the `WISEOWL_COBOL_NIST_STD=2023 WISEOWL_COBOL_NIST_PERMISSIVE=1` env path (`NistDifferentialTests.cs`) promoted from an env-gated manual leg to a first-class always-run test. Keep the env override too (for ad-hoc runs at 2002/2014), but 2023-permissive now runs unconditionally in `dotnet test`.

If any program diffs at 2023-permissive, it is a real bug in a version-gating behavior (not the test): triage against a VCR behavior row; fix the gate; re-run. This is exactly the fatal-challenge triage (`COMPLETION_ROADMAP_COUNCIL.md` §2 Phase 1: "re-run the 318 goldens at --std 2023 permissive and triage every diff against VCR behavior rows").

**Why:** decision #10 (RATIFIED) — INV-1-strong at the default edition is a G7 exit criterion; the shipping default must be behaviorally executed before G8.

**Verify:**
```
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj --filter Inv1StrongGoldenTests
# Sanity that the env path still agrees (optional):
WISEOWL_COBOL_NIST_STD=2023 WISEOWL_COBOL_NIST_PERMISSIVE=1 dotnet test ... --filter NistDifferentialTests
```
Expected: all golden programs byte-match at 2023-permissive.

**COMMIT BOUNDARY:** `feat(wiseowl-cobol): INV-1-strong — full golden run byte-matches at --std 2023 --permissive, always-on (PHASE-14)`.

---

#### Step 4 — Complete the negative corpus + the registry-coverage floor

**Files:** `tests/WiseOwl.Cobol.Tests.Unit/DiagnosticRegistryCoverageTests.cs` (NEW); `tests/conformance/negative/*.{cob,err}` (add missing witnesses); `tests/conformance/negative/manifest.json` (list them); `tests/conformance/{2002,2014,2023}/manifest.json` (enable per-edition positives that P13 landed).

**Change:**
1. Author `DiagnosticRegistryCoverageTests`: enumerate every `DiagnosticDescriptor` in the P2 registry; assert each `Code` is unique; assert each code appears in ≥1 negative-corpus `.err` file (or an inline diagnostic-snapshot case for codes that cannot be triggered by a whole-program `.cob`, e.g. internal ICE guards — those are allowlisted with a reason). The set of `.err`-referenced codes is computed by scanning `tests/conformance/negative/*.err` for the `COBOL####` token.
2. For each uncovered code, add a minimal `<name>.cob` that triggers it + a `<name>.err` naming the code, list it in `tests/conformance/negative/manifest.json` with the editions it should reject at, and verify via the CLI before enabling (the discipline `COMPLETION_ROADMAP_COUNCIL.md` W2(c) used: "every (case × edition) rejection AND every pre-removal-edition clean compile verified against the CLI before enablement").

**Why:** exit criterion #4 — "every diagnostic descriptor ≥1 case." Closes the false-green class where a registered code has no test and can silently rot.

**Verify:**
```
dotnet test tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj --filter DiagnosticRegistryCoverageTests
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj --filter CorpusRunnerTests
# spot-check a new negative case:
dotnet src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.dll tests/conformance/negative/<new>.cob --std 2023 --check   # expect the .err code
```
Expected: coverage test green (no uncovered descriptor); corpus manifest drift green.

**COMMIT BOUNDARY:** `test(wiseowl-cobol): negative-corpus completion + registry-coverage floor (every descriptor has a witness) (PHASE-14)`.

---

#### Step 5 — Run the full INV-1 / INV-2 / INV-3 sweeps (strict + permissive) and close any gap

**Files:** none new necessarily — this is a *run + fix* step over `VersionMatrixTests` (INV-1 weak + INV-2), `Inv1StrongGoldenTests` (INV-1 strong, Step 3), `VersionBehaviorMatrixTests` (INV-3), and `scripts/version-continuity-sweep.sh` (INV-1 permissive, check-batch).

**Change:** run all four; every failure is a version-gating bug to fix (`feedback_spec_is_the_oracle`). Confirm the continuity-sweep exit condition of the G7 criteria: every *strict* later-edition failure traces to a recognized edition-band code (0801/0802/0810/0811/0873/0875–0879/0882/0893/0900-band) — add a sweep post-check that, for each strict `BREAKS`, greps the compile diagnostics for one of those codes and fails otherwise (this makes "traces to a removal/reserved row" machine-checked, not asserted).

**Why:** exit criterion #3 + #2. INV-3 (behavior-variant) is "the currently-weakest leg of four-compilers-in-one" (`DESIGN-edition-framework.md` §2.10) — running every `variant` row under all four `--std` and diffing stdout is the discovery tool that catches un-gated semantic deltas.

**Verify:**
```
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj \
  --filter "VersionMatrixTests|VersionBehaviorMatrixTests|Inv1StrongGoldenTests"
bash scripts/version-continuity-sweep.sh | tee /tmp/sweep.log ; ! grep -q BREAKS /tmp/sweep.log
pwsh scripts/version-continuity-sweep.ps1   # add a .ps1 sibling if P3 didn't
```
Expected: all green; sweep no `BREAKS`; strict breaks (if any) all edition-band-coded.

**COMMIT BOUNDARY:** `test(wiseowl-cobol): full INV-1/2/3 sweeps green strict+permissive; strict breaks are edition-band-coded (PHASE-14)`.

---

#### Step 6 — Add the census `run-batch` CLI mode (single warm process)

**Files:** `src/WiseOwl.Cobol.Cli/Program.cs` (add a `run-batch` command next to `check-batch` at `:103`); `src/WiseOwl.Cobol.Cli/CliOptions.cs` if a DTO is needed.

**Change:** add a `run-batch <manifest>` subcommand. Manifest line format (TSV): `<source>\t<std>\t<name>\t<permissive 0|1>\t<golden|-|run-only>\t<chain-preds space-joined|->`. For each entry it compiles (with NIST X-card preprocessing when the source is under `tests/nist/programs`), runs chain predecessors first (in an isolated dir), runs the program, locates the print file (`<name>.txt`) or stdout (the `guard.sh` discovery order), normalizes (drop CR, strip trailing, mask `COMPUTED=`), and reports one line per program:
`<name>\tMATCH | DIFF | COMPILE-FAIL | RUN-FAIL | NO-GOLDEN | DIVERGENT`. It parallelizes across cores (like `check-batch`) but each program's chain runs serially in its own scratch dir (port the isolation model from `NistDifferentialTests.RunNist` and `guard-fast.sh`). It reuses the cached Roslyn reference set (P0) so 459 compiles are one process.

**Why:** the census guard must exercise compile+**run** health of all 459 programs, not just the 318 golden-bearing ones (`guard.sh` drives `cobol` over the in-scope programs). A single warm process is the throughput target (P0's Roslyn-cache rationale). Reusing the exact `RunNist`/`guard.sh` normalization and chain logic keeps the two NIST runners comparable.

**Verify:**
```
# build a tiny 5-program manifest and run it:
printf 'tests/nist/programs/NC101A.cob\t85\tNC101A\t0\tgolden\t-\n' > /tmp/m.tsv
dotnet src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.dll run-batch /tmp/m.tsv
```
Expected: `NC101A\tMATCH`. Add a run-only (golden-less) program and a chained consumer (e.g. `ST103A` with preds `ST101A ST102A`) and confirm `NO-GOLDEN` and `MATCH` respectively.

**COMMIT BOUNDARY:** `feat(wiseowl-cobol): cobol run-batch — warm-process census compile+run over a manifest (PHASE-14)`.

---

#### Step 7 — The in-repo greenfield census guard

`scripts/guard.sh`/`guard-fast.sh` ARE the greenfield census guard: they drive `cobol` themselves (`scripts/guard-compiler.sh` selects the
compiler and asserts its identity against the binary's own `.deps.json`) over the 376-program in-scope corpus, with the verdict-evidence rules,
the declared-chain isolation model and the population/expectation audit in place. A second runner (`scripts/greenfield-guard.sh`) would be a
THIRD NIST runner doing the second one's job (`feedback_one_mechanism_per_job`), so it is not created. **What this step still owes:**
(a) the `.ps1` sibling that closes the OS gap; (b) extending the population from the 376 in-scope programs to the full 459-row census, if that
is still wanted. The census manifest comes from `tests/nist/corpus.tsv` (the single source: `status`, `golden`, `chain-preds` columns), never
a hand list; golden `green` rows must be `MATCH`; `run-only`/golden-less rows must be `COMPILE-FAIL`-free and `RUN-FAIL`-free (census health:
output not compared, by design); a `DIFF`/`COMPILE-FAIL`/`RUN-FAIL` on a `green` row is a regression (exit 1); the golden-cleanliness sweep
refuses an empty golden, a `FAIL*` in a golden and a nonzero footer; the summary prints `<GREEN>/<census> GREEN` and `=== ALL GREEN ===` /
`=== N REGRESSION(S) ===`.

**Verify:** `bash scripts/guard-fast.sh` prints `=== ALL GREEN ===` (the census summary at or above 357 GREEN, exit 0); on Windows
`pwsh scripts/greenfield-guard.ps1` (once it exists) gives the same verdict.

---

#### Step 8 — Reconcile the greenfield guard's GREEN set with the golden set

**Files:** possibly `tests/nist/corpus.tsv` (status fixes), `tests/WiseOwl.Cobol.Tests.Conformance/NistDifferentialTests.cs` (repoint at `corpus.tsv` `[MemberData]` if P0 didn't).

**Change:** confirm the census guard's `green` set == the `NistDifferentialTests` golden set == the `corpus.tsv` `green` rows == `guard.sh` `NIST_TESTS`. Any mismatch is a triplication artifact — fix it in `corpus.tsv` (the single source) and re-point the in-process test's `[MemberData]` at it (if P0 left `[InlineData]` in place, do the fold here). Add/confirm `CorpusManifestTests` asserting: every `tests/nist/programs/*.cob` is listed; every `green` row has a `valid/<name>.txt`.

**Why:** the in-process and the CLI-level NIST runners must enumerate the *same universe* from the *same manifest* (`DESIGN-test-build-ci.md` §1.2).

**Verify:**
```
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj --filter "NistDifferentialTests|CorpusManifestTests"
bash scripts/greenfield-guard.sh   # GREEN count unchanged
```
Expected: green; the three green-sets agree.

**COMMIT BOUNDARY:** `refactor(wiseowl-cobol): single-source the green NIST set in corpus.tsv; census guard == goldens == matrix (PHASE-14)`.

---

#### Step 12 — PERFORMANCE BENCHMARK + generated-code cost model (§11 row A6 — the perf gate)

Build the in-repo benchmark suite (BenchmarkDotNet or a timed harness): compile throughput on large
programs/deep copybooks; runtime cost of the Tier-B string-canonical storage on MOVE-heavy loops;
PC-dispatcher overhead (PERFORM-dense kernels); sequential/indexed file throughput; allocation profile
(strings per MOVE; Int128 paths). Produce the COST MODEL note (what the typed-native model costs where, vs
the design claims) and escalate any architecture-relevant surprise to the owner (the benchmark compares against GnuCOBOL under WSL and the self-relative R0 baseline). Wire the suite into CI as a trend (not a hard gate). CAMPAIGNS A (numeric depth) and B
(external differential corpus) — §11 rows A3/A4 — also run inside this phase (neither gates the legacy delete).

#### Step 13 — CAMPAIGN B: retrieve + incorporate the GnuCOBOL testsuite (§11 row A4 — a REQUIREMENT, owner-directed; P15 gate)

**Goal.** Run the GnuCOBOL project's testsuite (the largest maintained external COBOL test corpus: the
`tests/testsuite.src/*.at` groups — syntax `syn_*.at` + runtime `run_*.at`, ~1000+ groups — plus its NIST
runner configuration) through WiseOwl COBOL, and fold every divergence into the traceability inventory / the
conformance dispositions. External corpora find what every in-house instrument is blind to.

**⚖ LICENSING POSTURE (load-bearing — do not deviate):** GnuCOBOL and its testsuite are GPL-licensed; this
repo is BSL 1.1. Therefore: **NEVER commit GnuCOBOL test text into this repo.** The committed artifacts are
OURS only: (a) the retrieval script (`scripts/fetch-gnucobol-tests.ps1` — pinned release tarball from the
official GNU mirror, checksum-verified, extracted into the git-ignored `tests/external/gnucobol/`); (b) the
`.at`-format EXTRACTOR (parses autotest groups into (source, expected-stdout | expected-diagnostic) pairs at
run time, in memory or under the ignored dir); (c) the ADAPTER test project (compiles each extracted case with
`cobol.exe` per edition and compares); (d) the CLASSIFICATION + EXPECTATIONS LEDGER
(`tests/external/gnucobol-expectations.json`, independently authored facts: per-case id → ISO-CONFORMING |
GNUCOBOL-EXTENSION (excluded, non-ISO) | IMPLEMENTOR-SPECIFIC (dispositioned) | DIVERGENT (triaged), with our
§-cited rationale). If retrieval or licensing proves blocking, record the
attempt here and escalate the fallback (full-NIST + independently-authored equivalents) as an owner decision.

**WHERE THE LINE SITS (owner decision — refines the above):** the prohibition is on the
**substantial expressive content** — their COBOL test SOURCE and their EXPECTED OUTPUT/diagnostic text. Those
are never committed and never reproduced. Short factual **group TITLES and KEYWORDS are citable identification**
— the same nominative use a magazine article or online write-up describing the suite would make — so our
differential report and the expectations ledger MAY carry them, and doing so is what makes the ledger usable for
triage. Case IDs (`syn_move:38`) are coordinates we compute, not their expression. Net effect: **our reports are
committable; their corpus is not.**

**Sub-steps.**
1. The retrieval script + the ignored-dir plumbing (a missing corpus SKIPS the suite with a loud notice —
   never a silent pass; CI may cache the tarball).
2. The `.at` extractor (start with `syn_*.at` diagnostics-only groups, then `run_*.at` stdout groups; skip
   groups needing GnuCOBOL-specific runners).
3. FIRST SWEEP (batched ≤10 agents, durable per-batch fold — the §3 discipline): classify every group into the
   expectations ledger. The GNUCOBOL-EXTENSION class is expected to be large (non-ISO surface — reject-with-
   diagnostic is OUR correct outcome and is so recorded).
4. The adapter runs the ISO-CONFORMING class per edition; every DIVERGENT case gets the review treatment
   (spec-first adjudication, 2-lens verify): our bug → an inventory GAP row / a §24-style fix entry; their
   bug / implementor freedom → a documented disposition in the ledger.
5. CI wiring: a periodic (not hot-path) job running the adapter suite; the expectations ledger is the drift
   guard.

**Exit criteria for Step 13:** the retrieval+extractor+adapter exist and run green on the classified corpus;
the expectations ledger covers 100% of extracted groups (zero UNCLASSIFIED); every DIVERGENT case is
adjudicated (fix row or disposition); the NIST module-coverage map (which CCVS modules our 353 baselines
actually exercise vs the full suite) is produced as part of the same campaign.

### 5. Verification — the full battery at phase end

Run all of the following from a clean build; every one must be green before declaring DONE:

```
# 1. Clean build (no incremental masking)
dotnet build WiseOwl.Cobol.sln -c Release          # warnings-as-errors on Release
dotnet build src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj -c Debug

# 2. In-process greenfield battery
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj
dotnet test tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj
dotnet test tests/WiseOwl.Cobol.Tests.Characterization/WiseOwl.Cobol.Tests.Characterization.csproj   # gate 2 & 3 (P0)

# 3. INV sweeps
bash scripts/version-continuity-sweep.sh | tee /tmp/sweep.log ; ! grep -q BREAKS /tmp/sweep.log
pwsh scripts/version-continuity-sweep.ps1

# 4. Greenfield census guard (the P15-survival regression) — both OSes
bash  scripts/greenfield-guard.sh          # === ALL GREEN ===, ≥357 GREEN, exit 0
pwsh  scripts/greenfield-guard.ps1

# 7. VCR / drift invariants
test "$(grep -c '| TODO |' docs/VERSION_CHANGE_REFERENCE.md)" -eq 0
pwsh scripts/gen-vcr.ps1 -Check
```

**Behavior-neutrality / byte-exact checks:**
- The greenfield census guard's GREEN-golden set is byte-identical to `tests/nist/valid/*.txt` on the NIST acceptance basis (drop CR, strip trailing, mask `COMPUTED=`) — proven per-program by Step 7.
- INV-1-strong: the full golden set byte-matches at `--std 2023 --permissive` (Step 3), i.e. the shipping default edition produces conforming output on every golden program.
- Characterization snapshots (P0 gate 3) are unchanged — P14 adds no emitter behavior, so `Snapshots/` must not move. If a snapshot diffs, a Step-1 gate accidentally changed emission; investigate before re-baselining.

---

### 6. Rollback / resumability

- **Every step is its own commit boundary and leaves the battery green.** To resume after an interruption, read the `STATUS` line, run the Precheck battery, then continue at the next unstarted step. Steps 1–5 are independently valuable and independently revertible (a bad VCR batch or matrix fix reverts without touching the guard).
- **Step 1 (VCR burn-down) is resumable mid-family:** the `grep -c '| TODO |'` count is the progress meter; work in row-family commits so a partial burn-down is still green and mergeable.
- **The guard (Steps 6–8) is additive** — it introduces new scripts/tests and a new CLI subcommand; it changes no existing behavior, so it cannot regress the battery. If `run-batch` proves too complex, the guard may fall back to the per-program `cobol` + `dotnet <dll>` shape (the `guard.sh` idiom) — slower but equivalent; note the fallback in the script header.

**Risks + mitigations:**
1. **A VCR row is genuinely ambiguous (2002/2014 edge with no in-repo authority).** Mitigation: per ratified decision #1 (no standards acquisition), disposition it with a provisional-confidence marker and an Annex-E/legacy-inventory citation; a provisional edge is a written disposition, not a `TODO`. Never gate on a guess (`feedback_spec_is_the_oracle`; a wrong gate can reject a valid program).
2. **Snapshot / warnings-as-errors churn from the new test/CLI code.** Mitigation: the new code is test/tooling, not emitter; keep it warning-clean (Release build gate) and it cannot move a characterization snapshot.

---

### 7. ISO feature work in this phase

P14 is primarily verification/tooling, but the VCR burn-down (Step 1) closes the last version-gating gaps and the INV sweeps (Step 5) may surface un-gated behavior deltas. All work is spec-first; cite `specs/ISO_COBOL_2023.md` §s in every row and gate.

**Spec sections / editions in play (Step 1 batches + Step 5 discoveries):**
- **2014→2023, Annex E.2 substantive changes** (VCR Table 1, ~50 rows): the remaining `TODO` removal/behavior rows — CALL … ON OVERFLOW removal (E.2 item 1c, §2023:14.9.11), ALIGN/strong-typing bit alignment (E.2 item 2), boolean shift operators B-SHIFT-* (E.2 item 3, §2023:8.8.x — new-feature-gate ≥2023), UCS user-defined-word character changes (E.2 item 4), the nine new directive words (E.2 item 5). Each: positive at ≥ intro, negative (reject with the edition-band code) at intro−1; behavior rows diff stdout per `--std` (INV-3).
- **2023 new reserved words** (VCR Table row 32; ISO §2023:8.9): the interval-encoded witnesses already exist — confirm each has a matrix row + negative case (Step 4).
- **Archaic / obsolete flags** (VCR 89/90/126/127; ISO §2023:4.2.12 archaic / §2023:4.2.13 obsolete): EXIT PROGRAM, NEXT SENTENCE — 0903 warnings at ≥2023, their own sub-code in the band (`COMPLETION_ROADMAP_COUNCIL.md` D12).
- **85→2002 / 2002→2014 interim rows** (VCR Table 7): where the 2023 spec cannot adjudicate, disposition with a provisional edge + legacy-inventory citation (ratified decision #1).
- **Annex A.4 documented-non-support dispositions** (screen A.4.2, MCS A.3, commit/rollback A.4.3, locale A.4.9, extended-letters A.4.6, A.4.8, A.4.13, VALIDATE A.4.14 — per ratified decision #3): these VCR rows are `DISPOSITION:` (documented non-support with a uniform diagnostic + the §2023:4.2 conformance-document plan), never `TODO`.

**Conformance tests / goldens to add:**
- One negative-corpus `.cob`/`.err` per newly-gated VCR row (Step 1) + per uncovered diagnostic descriptor (Step 4), listed in `tests/conformance/negative/manifest.json`, verified against the CLI at each named edition before enablement.
- INV-3 behavior-variant `.out` fixtures for every `variant`-tagged row (Step 5), one per edition where the behavior differs.
- The INV-1-strong leg (Step 3) adds no new goldens — it re-runs the existing `tests/nist/valid/*.txt` at `--std 2023 --permissive`.

No new *positive* NIST goldens are minted in P14 (the corpus is COBOL-85; new positive per-edition corpora are P9–P13 work). P14 proves what exists is correct and complete, and packages it into a self-standing, equivalence-proven guard.

# PHASE-15 — G8 legacy retirement (three cuts + CUT 2.5 D10) + conformance docs + namespace flip

### GOAL (one paragraph)
The legacy engine is severed from the build and test graph (Cut 1) and deleted from `main` (Cut 2), archived at the annotated git tag
`legacy-byte-engine-final` with a WSL reproduction recipe (`docs/rearchitecture/LEGACY-ARCHIVE.md`). The phase also removes the SUBSCRIPT
lexer mode (Cut 2.5, D10), deletes the static runtime façades (the runtime's root namespace equals its assembly, `WiseOwl.Cobol.Runtime`),
and publishes the complete ISO/IEC 1989:2023 §2023:4.2.16 user / conformance documentation set (the implementor-defined element list A.1,
the processor-dependent claims-and-absences A.3, the optional-element claims A.4 including the A.4.10/11/12 rows, nonstandard extensions and
any added reserved words §2023:4.2.10, archaic §2023:4.2.12 and obsolete §2023:4.2.13 identification, and the §2023:4.2.3/§2023:4.2.4
interaction statements). Cuts 1, 2 and 2.5 are decoupled from v1.0; v1.0 keeps Cut 3 and the §2023:4.2.16 documentation. There is no
equivalence-proof step: the one guard drives `cobol`, so no second guard exists to prove it against.

> **⛔ SUB-TRACK — D10 (SUBSCRIPT-mode removal).** The owner's D10 ruling (master §6 D10) — FULLY REMOVE the lexer
> `SUBSCRIPT` mode + the binder subscript re-parse, replacing the flat `SUB_*` stream + the hand-rolled C#
> re-parsers with interpreted grammar rules — is the isolated **§"CUT 2.5"** sub-track, sequenced after Cut 2 (which deleted the legacy
> compiler that consumed `SUB_*`/`SubscriptEntryContext` from the shared grammar) and before the Cut-3 namespace flip. The
> decision-complete DESIGN is `DESIGN-frontend-grammar.md §9` (incl. the §2023:9.4 ISO §2023:8.3.5 space-separator decision the
> executing session must resolve first).

### EXIT CRITERIA (phase is DONE when ALL hold)
0. **(D10 sub-track) The SUBSCRIPT lexer mode + the flat `SUB_*` stream + the hand-rolled C# subscript re-parsers are
   REMOVED**, replaced by interpreted grammar rules per `DESIGN-frontend-grammar.md §9` (retaining only the minimal
   spec-compelled WS mechanism per §2023:9.4); the whole-population gate stays green; a subscript/ref-mod/space-
   separated-args/nested-FUNCTION corpus (the §9.5 D10.1 set) is green. (Sequenced after Cut 2; see §"CUT 2.5".)
1. **Legacy references are gone:** the legacy projects, their `ProjectReference`s, their
   solution entries and the legacy guard scripts do not exist, and no doc, skill or code comment describes the
   engine as present; the one pointer is `docs/rearchitecture/LEGACY-ARCHIVE.md`.
2. **The gate is green:** the whole-population gate (`pwsh scripts/build-local.ps1`) and the CLI-level NIST leg
   (`bash scripts/guard-fast.sh`, driving `cobol`) are green from a clean checkout on Windows and Linux.
3. **The §2023:4.2.16 conformance document is published:** the statement (its sources under `docs/conformance/`, rendered whole as
   `docs/CONFORMANCE.md` and carried by the NuGet packages) is complete per the section map in
   §7 of this doc, is linked from `README.md` and `docs/DOC_INDEX.md`, and every claim cites a spec § and (where a
   behavioral claim) a passing conformance test / golden.
4a. **Static runtime facades are retired with the flip (owner-ratified, DESIGN-runtime-library §6 Q3):**
   the P8 delegating facades (`ProgramRegistry`/`ExceptionState`/`ExternalStore`/`CobolModule`/
   `ExternalSwitches`/`CobolFile`/`AcceptSource` statics) exist only as the pre-G8 byte-stability scaffold and are
   DELETED at Cut 3; emitted code reaches the instances through the run-unit driver's ONE captured
   `RunUnit` local (capture-once — never a per-statement `AsyncLocal` read on hot paths), routed via the
   `RuntimeApi` façade so the retirement + namespace flip is one emitted-surface change and ONE reviewed
   characterization re-baseline.
4. **Runtime namespace flipped with emitted code green:** `RootNamespace` is `WiseOwl.Cobol.Runtime`; the `Generated/`
   regenerates clean; a representative program compiles, its `.g.cs` shows the new `using`, and it runs byte-identically
   to before the flip. Met by the product rename.
5. **DOC_INDEX reconciled:** `docs/DOC_INDEX.md` has no rows pointing at deleted docs/scripts, has rows for
   `CONFORMANCE.md` and this phase doc, and the count/preamble is updated.

### STATUS
`IN PROGRESS — Cuts 1, 2 and 2.5 are done and Cut 3's namespace flip is met; the static runtime façades' deletion (item 4a) and the §2023:4.2.16 documentation stay with v1.0`
<!-- The executing session updates this line to `IN PROGRESS @ step N` and finally `DONE`.
     Keep the per-step checkboxes in §4 current so an interrupted session can resume exactly. -->

---

### 1. Preconditions to VERIFY before starting Cut 2.5 or Cut 3 (do not skip)
The deletes are done, so the preconditions are the state the remaining steps build on. Run these and abort if any
fails — the missing precondition belongs to an earlier phase, not here.

```bash
git tag -l legacy-byte-engine-final                       # the archive tag exists (docs/rearchitecture/LEGACY-ARCHIVE.md)
ls tests/nist/corpus.tsv                                  # P0 corpus manifest must exist
# P7/P8 done: the RuntimeApi façade is the single runtime ABI surface.
ls src/WiseOwl.Cobol.Backend.CSharp/**/RuntimeApi.cs 2>/dev/null || find src/WiseOwl.Cobol.Compiler -name RuntimeApi.cs
```

Expected: the tag is listed, `corpus.tsv` and `RuntimeApi.cs` exist. If `RuntimeApi.cs` does not exist, step 9 (the
namespace flip) cannot be done as a one-file change — STOP and finish P7/P8 first.

**Baseline the battery once, green, before any change** (this is the number every later step must reproduce):

```bash
pwsh scripts/build-local.ps1               # the one gate: leg 1, fail-fast (kb/Work PB3022); read the verdict line
```
Record the verdict line's per-assembly counts. Any later step that changes them is a regression to investigate before
the commit boundary.
---

### 2. Rationale — the problems this phase fixes
**Fixed (Cuts 1 and 2).** The differential net was coupled to code that was to be deleted: the conformance project referenced the legacy
engine and ~60 differential tests asserted `wiseowl-cobol == legacy` at run time. The legacy stdout is baked into committed goldens
(`tests/differential/**/*.out`), so the edge was dead. The CI authoritative gate drives `cobol` (a gate that drove the legacy CLI would not
see a wrong answer in the current compiler), so the `guard` job is the CLI-level, separate-process NIST leg. The guard scripts
(`guard-fast.sh`, `guard-run-group.sh`, `guard-population.sh`, `guard-verdict.sh`, `guard-nist-audit.sh`, `guard-verify.sh`,
`guard-compiler.sh` and `guard-compile.sh`) are the WiseOwl COBOL CLI-level NIST leg plus its verdict-evidence rules, chain-isolation model and
population/expectation audit.

**What the rest of the phase fixes:**
1. **The static runtime façades** (the P8 delegating statics) are the byte-stability scaffold of the runtime namespace and are deleted at Cut 3
   (exit criterion 4a). The `RuntimeApi` façade owns the emitted `using`s, so the namespace is a one-file emitted change.
2. **No published conformance documentation.** ISO §2023:4.2.16 *requires* an implementation to document its
   implementor-defined (§2023:4.2.5 / A.1), processor-dependent (§2023:4.2.6 / A.3), optional (§2023:4.2.7 / A.4), nonstandard
   (§2023:4.2.10), archaic (§2023:4.2.12 / F.1) and obsolete (§2023:4.2.13 / F.2) elements and its non-COBOL / cross-implementation
   interaction (§2023:4.2.3 / §2023:4.2.4). A "commercial-quality, full-ISO compiler" (the North Star) cannot *claim* conformance
   without this artifact. It is authored here because only now (post P9–P13) is the feature set frozen enough to be
   accurately documented.

---

### 3. Target end-state (concrete — what exists when P15 is DONE)
**Cuts 1 and 2 leave:** the legacy source trees and their solution entries, every `ProjectReference` and
`InternalsVisibleTo` to them, the legacy CI jobs and the legacy guard arms are deleted. The archive is the tag
`legacy-byte-engine-final` plus `docs/rearchitecture/LEGACY-ARCHIVE.md` (and its `DOC_INDEX.md` row).
`WiseOwl.Cobol.sln` builds only the `WiseOwl.Cobol.*` projects.

Files/dirs **changed (Cut 3 and the documentation set):**
- `src/WiseOwl.Cobol.Runtime/WiseOwl.Cobol.Runtime.csproj`: `RootNamespace` → `WiseOwl.Cobol.Runtime`; csproj banner updated
  (no deferred-rename note).
- Every `src/WiseOwl.Cobol.Runtime/**/*.cs`: `namespace WiseOwl.Cobol.Runtime[.X]` → `namespace WiseOwl.Cobol.Runtime[.X]`.
- The `RuntimeApi` façade (`src/WiseOwl.Cobol.Backend.CSharp/.../RuntimeApi.cs`): the ONE place the emitted `using`
  namespace(s) is produced flips to `WiseOwl.Cobol.Runtime`. Every runtime member reference in generated code follows.
- `docs/DOC_INDEX.md`: rows for `CONFORMANCE.md` and this phase doc added.

Files/dirs **created:**
- `docs/CONFORMANCE.md` — the complete ISO §2023:4.2.16 conformance / user-documentation set.
- The annotated tag `legacy-byte-engine-final` on `main`'s last commit that contains the engine, with the WSL run
  recipe in its message and in `docs/rearchitecture/LEGACY-ARCHIVE.md`.

Invariants still upheld: typed-native data only; the full greenfield battery green; four-editions-in-one; JSON/XML
absent.

---

### 4. STEP-BY-STEP (numbered, ordered, resumable)
> Convention: each step is a small, independently-green change. `[ ]`/`[x]` checkboxes track resumability — an
> interrupted session reads the last `[x]` and the STATUS line and resumes at the next `[ ]`. Commit boundaries are
> called out; keep the battery green at each. Order: **Cut 1 (test graph) → Cut 2 (delete engine) → Cut 2.5 (D10) → Cut 3 (namespace flip) →
> conformance doc**: the engine delete needs a test graph that does not reference it, and the namespace flip happens against a tree that does not
> build a legacy stack.

#### CUT 1 and CUT 2 — the legacy engine is gone from the build, the tests and `main`
- The conformance project has no legacy `ProjectReference` and no `LegacyCompiler`; no test asserts `wiseowl-cobol == legacy` at run time.
- CI's authoritative gate drives `cobol`: the `guard` job is the CLI-level NIST leg. The legacy `legacy-oracle` job, the legacy Unit and
  Integration legs and the guard scripts' legacy arms (with `compliance.sh`, `nist-batch.sh` and `run-suite.sh`) do not exist.
- `docs/rearchitecture/LEGACY-ARCHIVE.md` (with its `DOC_INDEX.md` row) is the one pointer to the engine: the annotated tag
  `legacy-byte-engine-final` marks `main`'s last commit that contains it, and the page carries the build-and-run recipe. An implementer neither
  tags nor pushes, so the orchestrator creates the tag.
- The five legacy trees and their solution entries are deleted, with every `InternalsVisibleTo`, impact-map, drift-test and CI reference;
  the solution file is `WiseOwl.Cobol.sln`. A grep for legacy names over `src tests scripts .github WiseOwl.Cobol.sln` is empty except the
  traceability inventory's adjudication notes, which are verdict records naming legacy tests as evidence.

#### CUT 2.5 — D10: SUBSCRIPT-mode removal (the owner-override sub-track)
Sequenced HERE, after Cut 2, because Cut 2 deletes the legacy compiler — so `SUB_*`/`CobolParserCore.SubscriptEntryContext`
have no second front-end consumer and the SUBSCRIPT machinery can leave the grammar.
This is a HIGH-risk rearchitecture task; keep it a self-contained sub-track that does not touch the Cut-3 cleanup work.
Execute it FROM `docs/rearchitecture/DESIGN-frontend-grammar.md §9` (the decision-complete design), staged §9.5
D10.1–D10.5, battery-green at every commit boundary.

- [x] **Step D10.1 — resolve §2023:9.4 + land the before-corpus.** (Option A from §2023:8.3.5 1)/2); the corpus
  is `85/pb2113_subscript_list_separators`, `2002/pb2113_subscript_expressions_and_arguments` and
  `negative/pb2113-keyword-omitted-arguments-85`, each green on the pre-change compiler too.) Answer the §2023:9.4 space-separator decision (recommended
  Option A — preserve ISO §2023:8.3.5 space-separated subscript/argument lists via a scoped WS mechanism; Option B narrows the
  language and is a spec violation). Add the NEW conformance/characterization corpus (§9.5 D10.1: multi-subscript
  space/comma lists, relative offsets `I+1` vs `I + 1`, signed literals `+1`/`-15.6`/`-.5`, ref-mod `(a:b)`/`(a:)`,
  qualified subscripts, nested FUNCTION args, string/national/boolean args, `table(ALL)`) captured GREEN first. **COMMIT.**
- [x] **Step D10.2 — converge ref-mod** onto the DEFAULT-mode `refModPart` (`refModPart` takes REF_LPAREN); delete the ref-mod branch of the binder's
  `InterpretSubscripts`. **COMMIT.**
- [x] **Step D10.3 — interpreted subscript grammar rule** (`subscriptPart : REF_LPAREN subscriptList? REF_RPAREN`;
  `WrittenListReader.SegmentsOf` reads one segment per parsed item; the typed position walk replaces `RenderSegment` and the D18 text
  re-parse, DESIGN-binder-bound-tree.md §3.9) (per §2023:9.4's answer) + rewrite `ReferenceResolver`'s subscript
  interpreters (`HasDepth0Colon`/`InterpretSubscripts`/`SplitSubscriptTokens`/`RenderSegment`/`ResolveSubscriptName`)
  over real `arithmeticExpression`/`subscript` nodes. **COMMIT.**
- [x] **Step D10.4 — reduced by P7 Step 12** (the keyword-omitted channel binds the parsed items, `FunctionArgFragment` is deleted; FUNCTION
  arguments parse as real trees through `functionArgList`, UdfBinder and keyword-omitted route through the ONE `BindArgOperand`). Residual
  scope: reunify `functionArgList` with `inlineMethodInvocationStatement`'s
  `argumentList` (one argument rule), and convert the keyword-omitted D2 channel from the `FunctionArgFragment`
  text re-parse to the interpreted-subscript grammar (falls out of D10.3, which makes a dataReference's captured
  subscripts real nodes). **COMMIT.**
- [x] **Step D10.5 — delete the SUBSCRIPT-mode block** + the `LPAREN` mode-entry action + the now-dead structured
  `subscriptList/subscriptEntry/subscriptQualification/relativeOffset` rules. Under §2023:9.4's Option A
  `PreviousTokenCouldBeDataName` and the `subscriptTrigger` column stay — the lexer still decides which '(' opens a list
  region (REF_LPAREN), because only it can see the space that separates `-1` from `- 1`. **COMMIT.**
- **Verify (each step):** greenfield battery + `guard.ps1` + INV-1-strong; the D10.1 corpus green; token equivalence is
  NOT the metric (tokens change by design — prove OUTPUT/behavior equivalence). Exit criterion 0 holds when D10.5 lands.

#### CUT 3 — Runtime namespace flip
The runtime's root namespace equals its assembly, `WiseOwl.Cobol.Runtime`, and the generated program's `using` names it through the one
`RuntimeApi` façade (the product rename, `scripts/rename_retired_names.py`, made every project, assembly and namespace `WiseOwl.Cobol.*` in one
change). What remains of the cut is exit criterion 4a, the static runtime façades' deletion.

#### Conformance documentation + final doc pass

- [ ] **Step 11 — Author `docs/CONFORMANCE.md` (the §2023:4.2.16 set).** See §7 for the required section map, sourcing, and
  the derive-don't-guess method. This is a large writing task; treat it as its own commit(s). Every claim cites a spec
  § and, where behavioral, a passing conformance test / golden. Cross-link from `README.md`.
  - Verify: the §7 checklist is fully satisfied; `grep -c "§" docs/CONFORMANCE.md` shows dense citation; the "claimed
    optional features" table matches what actually compiles+runs (spot-check ≥1 program per claimed A.4 subsection).
  - **COMMIT BOUNDARY.** Suggested message: `docs(wiseowl-cobol): P15 — publish the ISO §2023:4.2.16 conformance / user documentation set (CONFORMANCE.md)`

- [ ] **Step 12 — Final DOC_INDEX + doc reconciliation.**
  - File: `docs/DOC_INDEX.md`. Remove rows for the deleted byte-engine architecture guides (already deleted at the
    PIVOT, but confirm no dangling rows), the deleted guard scripts (if indexed), and any doc that referenced the
    legacy engine as live. Add rows for `CONFORMANCE.md`, `LEGACY-ARCHIVE.md`, and this phase doc
    (Part II §PHASE-15). Update the preamble count. Also update this plan's §0 banner and `CLAUDE.md`'s PIVOT
    STATE line to record G8 complete (legacy severed; runtime namespace flipped; conformance doc published).
  - Verify:
    ```bash
    # every doc referenced in DOC_INDEX exists; no dangling links
    grep -oE "docs/[A-Za-z0-9_./-]+\.md|[A-Za-z0-9_-]+\.md" docs/DOC_INDEX.md | sort -u | \
        while read f; do [ -e "docs/$f" ] || [ -e "$f" ] || echo "MISSING: $f"; done
    ```
    Expected: no `MISSING:` lines.
  - **COMMIT BOUNDARY.** Suggested message:
    `docs(wiseowl-cobol): P15 — reconcile DOC_INDEX + live-state banners for G8 completion`

- [ ] **Step 13 — Final exit-criteria gate.** Run §5 in full; confirm all five EXIT CRITERIA hold; set STATUS to `DONE`.

---

#### The v1.0 RELEASE DEFINITION (D14 deliverable checklist; QUALITY-tier items marked)

P15's exit is not only "the criteria hold" — it SHIPS v1.0. The release checklist (each item a small step,
most rolling into the existing conformance-doc pass):

1. **User documentation** (v1.0-required — "commercial-quality" + §2023:4.2.16 imply it): a USER MANUAL covering
   installation, the CLI reference (`cobol` options, `check-batch`, `--std`/`--permissive` semantics), the
   per-edition language-support statement (generated FROM the traceability inventory — LIVE/DISPOSED rows),
   a migration-from-other-compilers note, and pointers to the error-message reference (`docs/DIAGNOSTICS.md`)
   and the conformance record (`docs/CONFORMANCE.md` + the A8 interpretations register).
2. **Packaging**: a `dotnet tool` package + release binaries (win-x64 / linux-x64), reproducible from a tag.
3. **Versioning + release engineering**: semantic versioning from v1.0.0; an annotated git tag; a CHANGELOG
   generated from the DEVLOG phase records; release notes stating the D13/D14 conformance claim verbatim.
4. **The release gate**: the full battery + the greenfield census guard + the §11 gates all green ON THE TAG.
(QUALITY-tier per D15: the manual's migration note and packaging polish never gate the conformance claim
itself — but items 1's language-support statement and 4 DO gate the v1.0 release.)

### 5. Verification (full battery at phase end)
Run all of these from a clean checkout on BOTH Windows and Linux (WSL) — cross-platform parity is now the whole gate:

```bash
dotnet clean WiseOwl.Cobol.sln && dotnet build WiseOwl.Cobol.sln              # green, warnings-as-errors in Release
python scripts/pipeline/capacity.py set-implementer-scope whole --until <ISO>  # the battery's form: both legs (kb/Work PB3022)
pwsh scripts/build-local.ps1                                          # GREEN verdict line: whole population, every leg
bash scripts/guard-fast.sh                                            # CLI-level NIST leg through `cobol`: ALL GREEN
bash scripts/version-continuity-sweep.sh | grep -q BREAKS && echo FAIL || echo "INV-1 OK"
```

Behavior-neutrality / byte-exact checks specific to P15:
- **Namespace flip is behavior-neutral:** the NIST golden set (`tests/nist/valid/*.txt`) and the differential goldens
  (`tests/differential/**/*.out`) must match byte-for-byte before and after Cut 3 — a namespace rename cannot change
  program output. The ONLY permitted diff is the emitted `.g.cs` `using` line (the P0 emit-snapshot gate re-baseline in
  step 9).
- **Grep gate (exit criterion 1):** the legacy-name grep over `src tests scripts .github WiseOwl.Cobol.sln` stays empty
  outside `DEVLOG/`, `docs/rearchitecture/LEGACY-ARCHIVE.md` and the traceability inventory's adjudication notes.

No equivalence proof precedes the Cut-2 delete: the one guard drives `cobol`, so no second guard exists to prove it
equivalent to.

---

### 6. Rollback / resumability
- **Resuming mid-phase:** read the STATUS line and the last `[x]` checkbox. Each step is its own commit boundary, so
  `git log --oneline | grep "P15"` shows exactly how far the phase got. Resume at the next `[ ]`.
- **Rollback of a namespace flip (Cut 3):** it is a mechanical rename; `git revert` the Cut-3 commit restores
  `WiseOwl.Cobol.Runtime` cleanly. Low risk.
- **The legacy engine** is not on `main` and nothing in the build, the tests or CI depends on it. It is preserved at
  the tag `legacy-byte-engine-final`; `docs/rearchitecture/LEGACY-ARCHIVE.md` has the recipe to build and run it in a
  separate clone. Restoring it into `main` is not a supported path.
- **Risks & mitigations:**
  - *Risk:* the namespace flip is more than one emitted place (the `RuntimeApi` façade is incomplete). *Mitigation:*
    step 9's `.g.cs` inspection catches a stray `using WiseOwl.Cobol.Runtime` immediately; if found, that member bypasses
    the façade — route it through `RuntimeApi` first (a P7 gap), then flip. Do NOT hand-flip generated strings scattered
    across the emitter; fix the façade.
  - *Risk:* a re-baselined emit snapshot masks a real behavioral change. *Mitigation:* gate-1 output goldens
    (NIST + differential `*.out`) are the authority; they must be untouched. Only the `using` line may move.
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
from `constructs/` + harness results so the conformance doc is regenerable and cannot silently drift from the
implementation (mirrors the `gen-reserved-words.ps1` discipline). A hand-written narrative wraps the generated tables.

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
No new *language* goldens (features are frozen). Add instead a **documentation-integrity test** so the conformance
claims cannot rot:
- `tests/WiseOwl.Cobol.Tests.Conformance/ConformanceDocDriftTests.cs` — asserts every A.4 subsection the doc marks
  "supported" has a named passing test, and every construct the doc marks "not supported" is `pending`/absent in
  `constructs/`. This binds `CONFORMANCE.md` to the harness the same way `CorpusManifestTests` binds `corpus.tsv`
  (DESIGN-test-build-ci §3.5). Green = the doc's claims match reality.

---

### 8. Commit / DEVLOG discipline (per project rules)
Every landing on main above gets a DEVLOG entry: one file, `DEVLOG/NNNN-<slug>.md` (kb/Work PB3025),
numbered and stamped at the landing by `devlog.py stamp` (`## Entry NNNN — YYYY-MM-DD HH:MM TZ — Title`), referencing "P15 / G8". Commit messages are forensic and end with the mandated
Co-Authored-By / Claude-Session trailers. Push every checkpoint (fully-autonomous rule). After the phase, update
this plan's §0 + `CLAUDE.md` PIVOT STATE to "G8 COMPLETE".

# PHASE-16 — CIL/Cecil backend + backend-neutrality proof

### 1. Preconditions & how to resume

Before starting, confirm P6/P7 landed the neutral seam (grep to verify — all must exist):

```bash
cd E:/COBOL
grep -rln "abstract class CodeGenBackend" src/WiseOwl.Cobol.Compiler/Backend  # the seam (kb/Work PB6832)
grep -rln "record BoundCompilation"        src/WiseOwl.Cobol.Compiler/Binding   # P6 immutable result
grep -rln "record AccessPath"              src/WiseOwl.Cobol.Compiler/Binding   # P7 Step 11 structural Place
grep -rln "class RuntimeMembers"             src/WiseOwl.Cobol.Compiler           # neutral runtime catalogue (DESIGN-backend-abstraction §2.3)
grep -rln "CSharpReservedKeywords"        src/WiseOwl.Cobol.Compiler/Binding/Model/CsNames.cs   # the one CLR name allocator (§2.4)
# The bound tree must be neutral: these must return NOTHING (L3/L4 de-C#'d in P6):
grep -rn  "string TablePath\|string IndexField\|string CsName\|string SendingPath" \
          src/WiseOwl.Cobol.Compiler/Binding/Bound src/WiseOwl.Cobol.Compiler/Binding/Model/Place.cs
grep -rn  "Read()\|Write(" src/WiseOwl.Cobol.Compiler/Binding/Model/Place.cs         # must be gone (P7 Step 11)
```

If the seam or the structural `Place` is missing, STOP and finish P6/P7 first. If the last two greps return hits, the
**bound tree is not yet neutral** — the CIL backend cannot consume it; finish P6's L3/L4 de-C#-ing
(`DESIGN-backend-abstraction.md §1.3`) first.

**The battery (run at every commit boundary; must stay green):**

```bash
# 1. Greenfield conformance (~2003 cases). Run with BOTH backends from Milestone 3 on (§ CLI matrix).
dotnet test tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj -v quiet
# 2. Greenfield unit (~213).
dotnet test tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj -v quiet
# 3. Backend-contract neutrality test (DESIGN-backend-abstraction §6) — MUST be green from Milestone 0.
dotnet test tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj --filter Category=BackendContract -v quiet
# 4. Backend-equivalence harness (NEW this phase) — Roslyn vs Cil stdout byte-compare over the enabled subset.
dotnet test tests/WiseOwl.Cobol.Tests.BackendEquivalence/WiseOwl.Cobol.Tests.BackendEquivalence.csproj -v quiet
# 5. FULL legacy differential guard — only if a SHARED .g4 is touched (this phase touches NONE) + once at phase end.
bash scripts/guard-fast.sh
```

**Behavioral probe (prebuilt CLI, both backends):**

```bash
dotnet src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.dll <source.cob> --std 2002 -o /tmp/r.dll --backend csharp --run
dotnet src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.dll <source.cob> --std 2002 -o /tmp/c.dll --backend srm    --run
diff <(dotnet /tmp/r.dll) <(dotnet /tmp/c.dll) && echo "BYTE-IDENTICAL"
```

**Resuming mid-phase:** every step is an independent COMMIT BOUNDARY leaving the battery green. To resume, read the
STATUS line, `git log --oneline | grep "P16"` for the last landed sub-commit, continue at the next. No step leaves the
tree non-compiling at its boundary. Milestones 3–6 are multi-sub-commit; each carries its own resumability note (§6).

---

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
harness, and CI on both backends — additive, Roslyn-default, battery-green throughout.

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

**Production CIL backend (Milestones 1–6 — Mono.Cecil, isolated assembly)**
- assembly `src/WiseOwl.Cobol.Backend.Cil/` (refs `WiseOwl.Cobol.Compiler`, `WiseOwl.Cobol.Runtime`, `Mono.Cecil`) — the ONLY
  place the Cecil dependency lives (`DESIGN-backend-abstraction.md §3.2`).
- `CilBackend.cs` — `CilBackend : CodeGenBackend`; drives `CilProgramEmitter` per unit; writes the PE + portable PDB
  + `.runtimeconfig.json`.
- `CilProgramEmitter.cs` — one program/class/interface unit → its `TypeDefinition` + the `__Dispatch` method + entry
  wrapper (the same shape the Roslyn `ProgramEmitter`/`DispatchEmitter` emit, in IL).
- `CilStatementEmitter : IBoundStatementVisitor<CilFlow>`, `CilExpressionEmitter : IBoundExprVisitor<CilVal>`,
  `CilConditionEmitter : IBoundConditionVisitor<CilBranch>`, `CilBoolEmitter`, `CilPlaceLower` (structural `Place` →
  ldfld/stfld/ldelema/call), `CilDispatcher` (the PC `while(true)switch` lowered to a branch table),
  `CilRuntimeApi` (Cecil `MethodReference`s over the shared `RuntimeMembers`).
- The visitor implementations INHERIT exhaustiveness from the source-generated interfaces (P7 Step 6) — a new bound
  node is a compile error in the CIL backend too.

**Wiring & tests**
- `Cli/Program.cs`: the `--backend {csharp|srm|cecil}` option (and `WISEOWL_COBOL_BACKEND`), which arrives with
  the second back end; `Cli/Backends.cs#Create(BackendId)` constructs the back end by name and the host passes it to
  `CompilerDriver.Compile(Options, CodeGenBackend)`. The back end is never an `Options` property (each is a key of the
  compiled-program cache) and the compiler holds no factory (kb/Work PB6832 decisions 2 and 3).
- `tests/WiseOwl.Cobol.Tests.BackendEquivalence/` — the harness (§ Milestone 2); a per-program `[Theory]` over the
  enabled corpus subset, byte-comparing `dotnet r.dll` vs `dotnet c.dll`.
- CI: the conformance job runs the enabled subset under `--backend srm` in addition to `--backend csharp`.

---

### 4. STEP-BY-STEP

> Ordering principle: **seam-proof first (cheap, in-box), then the Cecil backend feature-by-feature, each gated by the
> equivalence harness.** Every milestone step is a COMMIT BOUNDARY; run battery items 1–4 at every boundary (item 5
> only at phase end). The CIL backend is additive: a not-yet-implemented node lowers to a loud `NotSupported`, and the
> equivalence harness only enables a program once every node it uses is implemented — so the battery is never red for
> "CIL doesn't do X yet".

#### Milestone 0 — the seam-proof (recommended: execute as PHASE-07 Step 13)

##### Step 0.1 — `NullBackend` through the seam

- **Files:** create `tests/WiseOwl.Cobol.Tests.Unit/NullBackend.cs` and its test.
- **Change:** `NullBackend : CodeGenBackend` returns a successful `BackendArtifact` with no assembly. The test passes it
  to `CompilerDriver.Compile(options, new NullBackend())`: the driver already takes the back end as an argument, so no
  option and no factory is added. Proves the seam carries a `BoundCompilation` end-to-end with zero C# rendering.
- **Verify:** the compile returns success and writes nothing; battery 1+2+3 green.
- **COMMIT:** `P16 step0.1: NullBackend through CompilerDriver.Compile (seam carries BoundCompilation end-to-end)`

##### Step 0.2 — in-box `DisplayBackend` (Reflection.Emit, DISPLAY-only)

- **Files:** create `tests/WiseOwl.Cobol.Tests.Unit/DisplayBackend.cs`.
- **Change:** `DisplayBackend : CodeGenBackend` over `System.Reflection.Emit.PersistedAssemblyBuilder` (.NET 10
  in-box — no external dependency, `DESIGN-backend-abstraction.md §3.3`). Walk `BoundCompilation`; for a
  `BoundProgram` whose statements are `BoundDisplay` (of `BoundStringLiteral`/`BoundNumericLiteral`/simple
  `BoundFieldOperand`) and `BoundStop`, emit a `Main` that `call`s `Console.WriteLine`/`Console.Write`; every other
  node throws `NotSupportedException` at emit (loud, never silent). Save a runnable `.dll` + `.runtimeconfig.json`.
- **Why:** the dependency-free proof that a **non-C#** backend consumes the neutral tree. If any node still exposed a
  C# string, this backend could not be written — that is the point.
- **Verify:** a test compiles `hello.cob` with `new DisplayBackend()` and with `new RoslynBackend()` and the two runs print the same;
  battery 1+2+3 green.
- **COMMIT:** `P16 step0.2: in-box Reflection.Emit DisplayBackend (DISPLAY-only) — seam proven by a non-C# consumer`

##### Step 0.3 — the backend-contract test, assertion 3 (two real consumers)

- **Files:** create `tests/WiseOwl.Cobol.Tests.Unit/BackendContract/` fixtures (assertions 1–2 land in P7 Step 11; this
  adds assertion 3, `DESIGN-backend-abstraction.md §6`).
- **Change:** a `[Category("BackendContract")]` test builds a fixed DISPLAY-only `BoundCompilation` and runs it
  through `RoslynBackend` AND `DisplayBackend`, asserting byte-identical stdout. Now a residual C# string in any node
  used by that program breaks the build.
- **Verify:** battery 1+2+3 green; the test is a hard CI gate.
- **COMMIT:** `P16 step0.3: backend-contract test assertion 3 (Roslyn≡Display on a neutral DISPLAY program)`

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
- **Verify:** the solution builds; `cobol hello.cob --backend srm` produces a loadable (empty-Main) assembly;
  battery 1+2+3 green (CIL not yet in the equivalence subset).
- **COMMIT:** `P16 step1.1: WiseOwl.Cobol.Backend.Cil assembly + CilBackend skeleton (PE + portable PDB writer)`

##### Step 1.2 — `CilRuntimeApi` over the shared `RuntimeMembers`; `CilPlaceLower` (read); DISPLAY

- **Files:** create `CilRuntimeApi.cs`, `CilPlaceLower.cs`, `CilStatementEmitter.cs` (partial — DISPLAY + STOP),
  `CilExpressionEmitter.cs` (partial — field/literal read).
- **Change:** `CilRuntimeApi` imports `MethodReference`s from `RuntimeMembers` (`DESIGN-backend-abstraction.md §2.3`).
  `CilPlaceLower.Read(Place)` lowers a `MemberPlace` `AccessPath` to `ldsfld`/`ldfld`/`ldelem` (the SENDING side).
  `CilStatementEmitter` implements `Visit(BoundDisplay)`/`Visit(BoundStop)` → `Console.Write*` + the runtime image
  calls (`CobolNum.FormatDisplay` via `CilRuntimeApi`). Names are the allocated CLR names the model carries (`CsNames.Allocate`, §2.4).
- **Verify:** DISPLAY of a group/field/numeric matches Roslyn byte-for-byte (probe below); battery 1+2+3 green.
  ```bash
  diff <(dotnet /tmp/r.dll) <(dotnet /tmp/c.dll)   # for a DISPLAY-of-fields program
  ```
- **COMMIT:** `P16 step1.2: CilRuntimeApi + CilPlaceLower read + DISPLAY/STOP (byte-matches Roslyn)`

#### Milestone 2 — the backend-equivalence harness (the growth engine)

- **Files:** create `tests/WiseOwl.Cobol.Tests.BackendEquivalence/BackendEquivalenceTests.cs` + an
  `enabled-cil-corpus.txt` manifest (starts with the DISPLAY-only programs).
- **Change:** a `[Theory]` over the manifest: for each program, `CompilerDriver.Compile` with `Backend=Roslyn` → run
  → capture stdout/stderr/exit; same with `Backend=Cil`; assert **byte-identical** all three. A program enters the
  manifest ONLY when every bound-node kind it uses is implemented in the CIL backend (so the harness is always green;
  it grows as milestones land). Provide a `scripts/cil-corpus-add.sh <glob>` helper that trial-runs candidates and
  reports which pass, to grow the manifest safely.
- **Why:** the single mechanism that keeps CIL provably equal to Roslyn as features land; it is the CIL backend's
  "differential oracle" (`DESIGN-codegen-backend.md §2` bonus — the two backends cross-check each other).
- **Verify:** the harness is green over the DISPLAY-only manifest; battery 1+2+3+4 green.
- **COMMIT:** `P16 step2: backend-equivalence harness (Roslyn≡Cil stdout) + growable enabled-corpus manifest`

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
- **Verify:** equivalence harness green over the numerics+moves subset; probe COMPUTE/divide/ROUNDED/edited-MOVE
  programs byte-identical.
- **COMMIT (per sub-group):** `P16 step3X: CIL <numerics|moves|arithmetic> lowering; grow equivalence corpus`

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
- **Verify:** equivalence harness green over control-flow programs (PERFORM THRU, VARYING/AFTER, GO TO DEPENDING,
  EVALUATE, SEARCH ALL). This is where the harness earns its keep — byte-identical stdout on branch-heavy programs.
- **COMMIT (per sub-group):** `P16 step4X: CIL <dispatcher|PERFORM|EVALUATE|SEARCH> branch lowering; grow corpus`

#### Milestone 5 — file I/O (multi-sub-commit)

- **Files:** extend `CilStatementEmitter` (`BoundOpen`/`Close`/`Read`/`Write`/`Rewrite`, keyed I/O, SORT/MERGE,
  Report Writer verbs, `BoundUnlock`), reusing the SAME `WiseOwl.Cobol.Runtime.IO` façade the Roslyn backend calls (via
  `CilRuntimeApi` over `RuntimeMembers`). File-connector keys come from the neutral `FileModel` (the emit-side
  qualification in `Verbs/CallEmitter.cs` is a P6/driver concern, not a node string).
- **Change:** lower OPEN/READ/WRITE/CLOSE + FILE STATUS + USE declaratives to IL calls into the runtime file system;
  no new runtime code (the runtime is shared). Grow the manifest with the SQ/RL/IX corpus families.
- **Verify:** equivalence harness green over the file-I/O subset (compare stdout AND any produced data files
  byte-for-byte).
- **COMMIT (per sub-group):** `P16 step5X: CIL <sequential|keyed|sort|report-writer> I/O lowering; grow corpus`

#### Milestone 6 — OO + the EC exception model (multi-sub-commit)

- **Files:** extend `CilProgramEmitter` (class/factory/interface `TypeDefinition`s, `__CobolInvoke` dispatch),
  `CilStatementEmitter` (`BoundInvoke*`, `BoundSetObjectRef`, `BoundRaise`/`Resume`/`RaiseObject`/`Raising`,
  `BoundEcChecked` → IL try/finally, pointers/`ALLOCATE`/`FREE`).
- **Change:** lower the OO type model (the method names are the allocated CLR names, `BoundMethod.ClrName` /
  `OoMethodSymbol.ClrName`, DESIGN-backend-abstraction §2.4) and the EC machinery (try/finally + the runtime
  `ExceptionState`/`__EcDispatch` calls via `RuntimeMembers`). This is the last feature family; at its end the manifest
  can grow toward the full corpus.
- **Verify:** equivalence harness green over the OO + EC subset (IC/OBSQ families, `>>TURN`, RAISE/RESUME, USE F3).
- **COMMIT (per sub-group):** `P16 step6X: CIL <OO dispatch|EC model|pointers> lowering; grow corpus`

#### Milestone 7 — CLI + CI on both backends

- **Files:** `Cli/CliOptions.cs`, `Cli/Program.cs`, `CompilerDriver.cs`; CI workflow.
- **Change:** add `--backend {csharp|srm|cecil}` (default `csharp`) to the command line; the host maps it to a
  `BackendId`, constructs the back end with `Backends.Create` and passes it to `CompilerDriver.Compile(options, backend)`
  (an id this cobol does not ship is refused by name). In CI, add a matrix leg that runs the **enabled CIL
  subset** of the conformance corpus under `--backend srm` (byte-comparing to the golden AND to the Roslyn output via
  the equivalence harness). Roslyn remains the default and the full-corpus authority.
- **Verify:** `cobol … --backend srm` and `--backend csharp` both work from the shipped CLI; CI green on both legs.
- **COMMIT:** `P16 step7: --backend {csharp|srm|cecil} CLI wiring + CI matrix on both backends`

---

### 5. Verification (phase end)

Run the COMPLETE battery and confirm all green + neutral + equivalent:

```bash
cd E:/COBOL
dotnet build WiseOwl.Cobol.sln -v quiet                                                   # all projects incl. Backend.Cil
dotnet test  tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj -v quiet     # Roslyn: ~2003 green, 0 diffs
dotnet test  tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj -v quiet                   # incl. BackendContract
dotnet test  tests/WiseOwl.Cobol.Tests.BackendEquivalence/WiseOwl.Cobol.Tests.BackendEquivalence.csproj -v quiet  # Roslyn≡Cil subset
bash scripts/guard-fast.sh                                                             # legacy guard (untouched — no .g4 change)
```

Exit checks (all must pass):

1. **Byte-equivalence over the defined subset.** The equivalence manifest covers the target subset (grown from
   DISPLAY-only to the full feature families in Milestones 3–6); every entry's Roslyn and Cil stdout/stderr/exit are
   byte-identical. The subset's size and the growth-to-full plan are recorded in the manifest header.
2. **The neutrality contract is green (proven by construction).** The backend-contract test
   (`DESIGN-backend-abstraction.md §6`) passes: no `Place`/`Bound*` node exposes a `string`-returning render member
   or a raw-C#-identifier field, AND a non-C# backend (`DisplayBackend`, and now `CilBackend`) consumes the tree — the
   executable proof that the IR carries no C#.
3. **Roslyn is untouched as default.** `--backend csharp` is the default; every pre-existing battery item is green;
   the Cecil dependency exists ONLY in `WiseOwl.Cobol.Backend.Cil` (grep: `Mono.Cecil` appears in no other csproj).
4. **A missing node is a compile error in BOTH backends.** Add a throwaway `sealed record BoundProbe : BoundStatement;`
   → `dotnet build` fails in `StatementEmitter` AND `CilStatementEmitter` (the source-generated exhaustiveness, P7
   Step 6, inherited by the CIL visitor). Remove the probe; do not commit it.

---

### 6. Rollback / resumability

- **Every step is an independent, battery-green commit.** Resume: read STATUS, `git log --oneline | grep "P16"` for
  the last landed sub-commit, continue at the next.
- **Milestone 0 is the anti-rot floor.** Even if Milestones 1–6 are deferred indefinitely, the seam-proof
  (`NullBackend` + `DisplayBackend`) + the contract test keep neutrality enforced with NO Cecil dependency. Reverting
  the Cecil milestones never un-proves the seam.
- **CIL is additive — a partial backend never breaks the battery.** An unimplemented node lowers to a loud
  `NotSupported`, and the equivalence manifest only enables a program once every node it uses is implemented. So a
  half-built CIL backend leaves the manifest smaller, never red.
- **Milestone 3–6 internal resume:** each is per-feature-family sub-commits; the enabled-corpus manifest records
  exactly which families are live, so the resume point is "the first family not yet in the manifest".
- **Risks & mitigations** (from `DESIGN-backend-abstraction.md §7`):
  - **R — CIL control-flow parity (HIGH, Milestone 4).** The private dispatcher branch lowering must match the
    Roslyn `while(true)switch` byte-for-byte in behavior. Mitigation: the equivalence harness on branch-heavy
    programs; land Milestone 4 in small sub-commits, one construct at a time (`feedback_tiered_gates`).
  - **R — `RuntimeMembers` overload identity (MEDIUM).** A Cecil `MethodReference` import must pick the exact overload.
    Mitigation: `RuntimeMember` carries a parameter-shape key; `CilRuntimeApi` throws loudly on an ambiguous import.
  - **R — PDB / debug-info scope (LOW for correctness).** Portable-PDB sequence points are a quality goal, not a
    correctness one; the equivalence harness compares runtime behavior, not debug info. Defer full source-line PDBs
    to a follow-on if needed (`DESIGN-backend-abstraction.md §7` Open Q2).
  - **R — neutral tree regressions from later phases.** Any phase after P7 that adds a bound node with a C# string
    field fails the backend-contract test (§ Verification #2) — caught in CI, not years later.

---

### 7. ISO feature work in this phase

**None.** P16 is a **backend-additive** phase — it adds NO ISO construct and changes NO observable output of the
default (Roslyn) backend. The CIL backend's entire correctness criterion is *byte-equality with the Roslyn backend*
over the enabled corpus subset; it introduces no new semantics, no new goldens (it re-uses the existing conformance
goldens through the equivalence harness), and touches no `.g4` (no legacy-guard exposure). The four owner-locked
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
| `RuntimeMembers` catalogue (planned) / the current `RuntimeApi` static class (CIL adds `CilRuntimeApi`) | `DESIGN-backend-abstraction.md §2.3`; `Backend.CSharp/Roslyn/RuntimeApi.cs`; runtime members `grep -hoE "Cobol[A-Za-z]+\." src/WiseOwl.Cobol.Backend.CSharp` |
| CLI options (add `--backend`) | `Cli/Program.cs`, `Cli/Backends.cs` (the back end is an argument of `CompilerDriver.Compile`, never an `Options` property) |
