# DESIGN — Test, Build & CI Architecture

Status: AS BUILT. Section 0 is the pipeline as it is; the `gate` skill states its rule (THE RULE, owner decision).
Every later section describes the mechanism it names as it is now; how it got here lives in `DEVLOG/` and in git.
Scope: the harness, build and CI machinery that keeps the battery green: the three test projects, the NIST and
characterization nets, the verdict-evidence rules every harness obeys, the gate and its slot cap, the compiled-program
cache, the landing pipeline through GitHub's merge queue, and the inert lane.

Section numbers are anchors. Code, workflows and tests cite them (`DESIGN-test-build-ci.md §3.14.6`), so nothing
renumbers: a section that was retired leaves its number unused.

---

## 0. THE PIPELINE AS IT IS

THE RULE in the `gate` skill is the rule; this section is the design it rests on, in the order a change meets it.
Every later section describes one mechanism of it in detail.

1. **The one gate, at the branch's head** (`pwsh scripts/build-local.ps1 -Priority BelowNormal`, `scripts/gate.py`;
   §3.13, §3.14). THE POPULATION IS THE PLAN (owner decision 1): the gate decides a lane from
   the diff's paths (`scripts/inert_lane.py classify`, §3.18). An INERT change runs the tree audits alone (about 40 s,
   no slot). A TOOLING-LANE change (every non-inert path in `scripts/`, `.github/`, `tools/` or `.claude/` and none the
   build or a compiler test reads, `CODE_READS`) runs the audits with the script self-tests whose
   recorded inputs it touches, no slot and no build. Any other change builds the solution once and runs the WHOLE population
   of every test target (`scripts/build_targets.json`) not up to date at its key on Windows, one host each at once under a gate slot (cap 2), the classes red last time first and then
   longest first by `tests/_shared/test-weights.json` (`GateOrderer`), each population checked by name against its
   listing (`scripts/test_population.py check`); the audits run beside the build and the hosts, and a change that touches
   a SCRIPT (`scripts/`, `.github/`, `tools/`, `.claude/`, any `.py`/`.ps1`/`.sh`) adds the script self-tests whose
   recorded inputs it touches; a compiler data file a self-test reads (`TOOLING_READS`) adds
   none, its self-tests' first run being the merge group's (owner decision, kb/Work PB4409; §3.18). There is no impact map, no tier, no selected leg
   and no Linux half per change; `bash scripts/linux-gate.sh` reproduces a Linux CI red by hand (§3.15).
   A gate runs detached, records its head, its measured tree and its base, and a re-gate of an unchanged tree answers
   `REUSED` from its GREEN record (§3.14.12).
2. **The landing reads that record and gates nothing** (`python scripts/orchestrator/enqueue.py land <branch>`, §3.17.2
   step 3; kb/Work PB3612). It refuses a tip no GREEN record covers (exit 14), a tip of a change that
   touches a script that no GREEN Linux run covers (exit 14 too, §3.15) and, before it reads the record
   and before every later write of the worktree, a gate of the worktree that runs or is starting (exit 12, whatever
   record exists); it merges `origin/main` in with plain git (`git_merge.py`), stamps the DEVLOG entry, runs
   the landing checks and queues one pull request in GitHub's merge queue. It never gates the merged head, a true
   textual merge in a shared file included, and a lane MANDATORY-PRACTICES I10 does not review gates its own tip.
3. **The pull request's own run is the cheap jobs** (`changes` and `ci-gate`, plus `toolchain-cache` on a push to main), and its caches are saved from main only.
4. **The merge group is the whole-population net (on Windows, for each target with no local pass at the merged tree's
   key) and the ONLY run of the merged tree, of
   Linux and of Release** (`.github/workflows/build-and-test.yml`, §1.4, §3.14.14; kb/Work PB5235): eight Windows and twelve Linux
   weighted shards (the runner-drift family on the Linux leg only, §1.4, kb/Work PB6591), each dealt test classes by their measured weight (`scripts/shard_weights.py`), their union checked
   against one listing per OS and assembly in `ci-gate`; the audits (a matrix of four legs, `gate_audits.AUDIT_GROUPS`); every Linux self-test (two shards, `self_tests.py --shard`); the Windows self-tests (six shards)
   when a tooling path changed, a `TOOLING_READS` data file included (§3.18); `timeout-minutes` on every job and a bounded, retried checkout.
   Linux runs every target in Release. Windows runs Debug, and runs a target only when the store ref holds no pass for
   it at the merged tree's key: the owner's machine's pass stands for that target there (owner decision; §3.14.14).
5. **THE RULE** (owner decision): every case the merge group runs on
   Windows already ran green at the pushed head, on this host, under the same `toolchain.env`. The merge group is the
   FIRST run of (a) the merged tree, (b) Linux, (c) Release with a cold compile cache, (d) the Windows tooling
   self-tests on a tooling change and the Windows self-tests a compiler change's data files reach, and (e) GitHub's
   runners; a red there is one of those five, a flake or
   infrastructure, never an untested case.
6. **Every merge-queue red is classified before anyone is blamed** (`scripts/orchestrator/land_lane.py`, the queue
   watch): the failed run's red cases (downloaded into the worktree's `TestResults/ci-bounce`,
   which the finisher's gate runs first, and trusted only when `fetch_bounce_results` answers that they are the failed run's:
   a failed download leaves an older bounce's results there, and the red is then UNCLASSIFIED), its trx red cases and
   its red checks (each self-test file, gate audit or other check step that failed: §3.17.2 step 4), are compared with
   the branch's GREEN record. INFRA (no test and no check failed: a job died in machinery or was stopped, the reason
   naming the job and its step; or the run timed out, or every red case is the runner's host running out by the gate's own signature table:
   §3.14.3; with a test red beside them those cases are set apart and the rest classified) and RUNNER (every red case ran GREEN in the record, or the record is the inert or the tooling lane's, and no red check is the branch's own) are re-queued once
   with no agent and filed against the pipeline (`landing_measure.py`'s `reds`, the `infrastructure` cause); GENUINE (a
   case the record listed but did not run, or a red check whose file the branch adds or changes), MERGE (a case it
   lacks), UNCLASSIFIED and a second red of a re-queued
   landing end the watch at a BOUNCE stop, the review lane's bounce finisher's, its brief the watch's record with each
   red's class and why (`land_lane.bounce_stop`, `review_lane.bounce_brief`); a red HELD for its cause's fix is the
   operator's alert. No flake is retried inside a run: a
   flake is a kb/Work defect fixed at its root.
7. **The nightly runs what no landing waits for** (`.github/workflows/nightly.yml`, §1.4a): the CLI
   NIST guard (`scripts/guard-fast.sh`), every self-test on both operating systems, the GnuCOBOL differential, the
   toolchain's latest-version check and the shard-weights report. It blocks nothing.
8. **Per accumulated batch**, before a release: the comprehensive battery plus the GnuCOBOL differential in its own
   worktree (plan section 9; the `gate` skill).

---

## 1. Current state

### 1.1 Test projects (three)
| Project | Role |
|---|---|
| `tests/WiseOwl.Cobol.Tests.Conformance` | End-to-end program behavior against COMMITTED goldens only: the differential feature tests (`*DifferentialTests.cs`), `NistDifferentialTests` (the corpus goldens, `[MemberData]` over `corpus.tsv`, §3.2), `VersionMatrixTests`, `ConformanceSuiteTests` (the one runner of `conformance-suite/cases`), `EditionHarness`, `CompilerUnderTest`/`CutRunner`. The theory-heavy families are PARTITIONED across xUnit collections (§3.11). |
| `tests/WiseOwl.Cobol.Tests.Unit` | Runtime kernels, the drift tests (`ConstructRegistryDriftTests`, `ReservedWordsDriftTests`, the CI and gate drift tests named below), `CheckOnlyCompileTests`, the CLI parser, `EditionContextTests`. |
| `tests/WiseOwl.Cobol.Tests.Characterization` | The behavior-neutrality harness (§3.3): diagnostic and emitted-C# snapshots over `tests/characterization/`. |

Every one is gated whole (§3.13), runs under `GateTestFramework` (§3.14.3) and carries a `GateLegDriftTests` (§3.14.4).

### 1.2 The differential oracle
`CompilerUnderTest.cs` defines `WiseOwlCobolCompiler` (drives `CompilerDriver`) and `CutRunner`. The `*DifferentialTests.cs`
compile each source and compare its normalized stdout (`CutRunner.Normalize`: the host's newline, CR LF or LF, as LF,
per-line trailing-trim, trailing line ends dropped; a lone CR, a form feed, NEL, LS and PS are output and stay; the conformance suite's `run.py` `normalize()` is the same rule, both held to
`conformance-suite/harness/normalization-fixture.json`) with a committed golden under `tests/differential/`
(`DifferentialGolden.Assert`). There is no
second compiler to compare against, so a new golden is spec-derived and never baked from another engine.

`NistDifferentialTests` compares output to the committed goldens `tests/nist/valid/*.txt`. Its program set and every
chain's predecessors come from `tests/nist/corpus.tsv` through `CorpusManifest`; the guard derives its population from the
same file (`scripts/guard-population.sh#guard_nist_population`: the asserted rows plus their declared chain predecessors),
so the two NIST legs run one population by construction. `CorpusManifestTests.GuardNistPopulation_*`
keep the derivation in place and the script's `--self-test` proves it.

Both legs compare a report on ONE acceptance basis, written in two languages by nature: `NistRunner.Normalize` (C#) and
`scripts/guard-verdict.sh#guard_normalize_into` (shell). Lines end at LF; every CR goes with the spaces before it (a CR
LF golden, and the overprint `marker   \rtext` of a WRITE … ADVANCING 0); the spaces before a form feed go and the form
feed stays, because a page eject is not a line advance; each line loses its trailing spaces; the COMPUTED= operand is
masked; trailing empty lines and the final line end go. NEL, LS, PS and a vertical tab are characters. Both arms are held
to every case of `tests/nist/normalization-cases.json` (`NistWrittenFilesTests` and `guard-verify.sh --self-test`), so
a change to one that the other does not make is red (the shell arm kept the padding before a form feed and
the C# arm read a form feed as a line break, so SQ101M was a false red in the nightly guard while the in-process gate
compared a page eject equal to a line advance).

Both legs run a program in ONE environment, written once as data: `tests/nist/run-environment.tsv` (`NAME<TAB>VALUE`
lines, `{run-directory}` the program's own run directory), read by `NistRunEnvironment` (C#) and by
`scripts/guard-run-group.sh#guard_run_environment` (shell), each refusing a malformed line or a repeated name, loudly.
It declares external SWITCH-1 ON, the default locales pinned to `INVARIANT` and the MCS directory, and
`NistRunEnvironmentTests` holds it to every variable `CutRunner.RunExit` sets for a program, so the CLI leg, which
has only the file, gives its programs the environment the C# leg's get; `guard-verify.sh --self-test` shows a program
the shell runs sees each one (the shell exported `COBOL_SWITCH_1` alone, so a program that read the
host's default locale was graded under two environments). And both read the exit status BEFORE the report: a run
that did not exit zero is never a match, however its report reads (`NistRunner.Run` fails it;
`guard-verdict.sh#guard_output_verdict` scores a matched report from such a run `RUN FAILED — REGRESSION!`, or a RUN
NO-VERDICT when it timed out, was killed or gave no diagnostic); a row `corpus.tsv` declares TERMINATES is scored by
its termination instead.

### 1.3 Guard scripts (bash, Linux, over the `cobol` CLI)
⛔ **The NIST leg drives `cobol` (`src/WiseOwl.Cobol.Cli`)** and no other compiler. A guard that
drives a binary lacking `WiseOwl.Cobol.Compiler`, the Roslyn code generator that IS the product, is structurally blind to
every codegen defect and reports a true statement about the wrong thing. There is ONE guard and ONE runner of NIST programs:
a serial twin that ran every program in one shared directory let a program meet the files of those before
it, and was retired.
- `scripts/guard-compiler.sh` — ⭐ the ONE place that answers "which compiler is this gate measuring?". `guard_assert_compiler_identity`
  reads the resolved CLI's own `.deps.json` and REFUSES to run when the closure lacks `WiseOwl.Cobol.Compiler`, so a path typo,
  a stale bin directory or a project rename never silently points the gate at another binary. Its `--self-test` proves the
  refusal on synthetic manifests.
- `scripts/guard-compile.sh` — the compile invocation, written once (`cobol` takes the test name as `--nist NAME`; its parser
  binds the next token, so `--nist prog.cob` would consume the SOURCE).
- `scripts/guard-fast.sh` — THE NIST guard: builds the CLI under test, compiles the population (and, under a `GUARD_TESTS`
  subset, the subset's declared predecessors), runs EVERY PROGRAM AS ITS OWN JOB across the cores and diffs against
  `tests/nist/valid/` (the `divergent` goldens included, since those are exactly what the compiler must reproduce; a
  `TERMINATES` row must instead end on its declared condition), then audits every verdict ABSOLUTELY against the manifest
  (`guard-nist-audit.sh`) and runs the golden-cleanliness sweep. Every summary line names the compiler: `=== NIST (cobol): … ===`.
- `scripts/guard-run-group.sh` — the one runner: each named program in its own clean scratch directory after exactly its
  declared predecessors (NistRunner's rule); runs the per-test EVIDENCE RULES that `guard-verdict.sh` holds (§3.10).
- `scripts/guard-nist-audit.sh` — the population, manifest and expectation audit; `scripts/guard-population.sh` — the ONE
  shell reader of the manifest (the population, the chain predecessors and the `TERMINATES` rows).
- `scripts/guard-verify.sh --self-test` — the guard's instrument self-test, discovered by `scripts/self_tests.py` and run
  again by `guard-fast.sh` before it measures (§3.10).
- `scripts/version-continuity-sweep.sh` — INV-1: one warm `cobol check-batch` over ~350 programs × 4 editions (no Roslyn),
  fails on any `BREAKS`.

**NIST is measured twice, by two paths, and they are ONE POPULATION.** `NistDifferentialTests` (6 partitions) drives
`CompilerDriver` IN-PROCESS over the 364 green and divergent rows on both OSes; `guard-fast.sh` drives the `cobol` CLI as a
separate process over the whole 376-program in-scope corpus from bash on Linux. Neither subsumes the other (one covers the
library API and Windows, the other the shipped exe, the CCVS chain-isolation model and the compile+run health of the
golden-less programs), and both derive their population AND expected verdict from `tests/nist/corpus.tsv`.
`CorpusManifestTests` asserts that structurally (guard population ⊇ every asserted program, ⊆ the manifest, surplus only
`pending` rows, neither guard hard-coding a CLI path); `guard-nist-audit.sh` asserts it dynamically, per program.

### 1.4 CI (`.github/workflows/build-and-test.yml`) — a gated matrix behind ONE required check
Thirteen jobs. `changes` decides whether the matrix runs at all; `supersede` (merge group only) cancels the runs the queue replaced; `audits` (a matrix of four legs, one per group of `scripts/gate_audits.py` `AUDIT_GROUPS`: `views`, `citations`, `lineage`, `tree`, so no leg holds the merge group for the whole serial list; each CI step names its leg in its `if` and `ci_audit_group_findings` holds it to the leg owning its audit) and `linux-self-tests` (every Linux script self-test, the gate's `SELF-TESTS` audit as a job of its own, `gate_audits.CI_AUDIT_JOBS`, in two shards) run in every merge group and on no pull request or verified push; then, concurrently, `linux-generate` and `windows-generate` (each leg's generated targets, made once, §3.14.14), `linux-shard` (ubuntu, 16 weighted shards,
Release, INV-1-strong a step of each) · `windows-shard` (windows, 8 weighted shards, Debug, each target skipped where the store ref holds the merged tree's pass, §3.14.14) ·
`linux-built-self-tests` (`self_tests.py --built` after a build) · `windows-self-tests` (every script self-test
on a Windows checkout, no build, in six shards); `toolchain-cache` and `package-cache` (push to main only, both OSes: save the
manifest's tools, Python's directory, the NuGet packages and the GnuCOBOL tarball under main, below); and finally `ci-gate`,
which also checks that the shards ran the discovered population exactly once (below). The NIST corpus through the `cobol`
CLI (`guard`) runs in the nightly (owner decision), whose job is its one home (§1.4a). NuGet cached (restored by every matrix job, saved by `package-cache` alone); `Generated/` regenerated per checkout (java+pwsh prerequisites). A second workflow,
`nightly.yml`, runs once a day and blocks nothing (§1.4a).

**⛔ The script self-tests run in shards, one job per platform, one count each (`scripts/self_tests.py` `shard_of`,
`ci_shard_findings`).** `linux-self-tests` deals the discovered population to two shards and `windows-self-tests` to
six, with `self_tests.py --shard K/N`: shard K runs the self-tests whose index in discovery order (the sorted paths) is
K-1 modulo N, so the N shards partition the population, each self-test exactly once, whatever it holds. The round robin
needs no table of recorded durations, which every new self-test would make stale. A whole file is the unit of any deal,
so a self-test longer than a shard's share sets the slowest shard whatever the deal; a self-test that runs for minutes is
cut into case files the deal can spread (the lane replay's sweep runs as one case file per kind and point,
DESIGN-landing-pipeline.md section 11), and the longest file left on the Windows runner is `orchestrator/enqueue.py`'s
inline self-test, 5.1 minutes (both runs of its clock proof, §3.14.10). Each count is the smallest whose slowest shard,
dealt from each self-test's measured seconds, ends before the last Linux test shard does, so neither job sets the merge
group's wall: on Linux two, whose slowest shard runs 4.7 minutes of self-tests and ends about 7.7 minutes after the run's
creation; on Windows six, whose slowest runs 5.6 and ends about 10.4 (five would run 6.4 and end at 11.2). A job's count
is written once, its matrix list `shard: [1, …, N]`; its name
(`… ${{ matrix.shard }}/N`) and its `--shard ${{ matrix.shard }}/N` say the same N, and the runner's own self-test
(`ci_shard_findings`) is red when the three disagree or when a platform's self-tests run in one job.

**⛔ CI and every local host run the tool versions ONE manifest names, and each is the tool's latest release (`scripts/toolchain_audit.py`).** The owner decision: "CI tooling should match local tooling versions -
always", then "CI and local should always be using the latest version". `toolchain.env` (the repository root) names the
exact version of every tool a CI job or a local gate runs (the .NET SDK, Python, the Oracle JDK, pwsh, each image's git,
gh, jq, uv, semgrep) and the two runner images (`ubuntu-26.04`, `windows-2025-vs2026`); it is the only place a version
is written. `scripts/toolchain.py`'s `TOOLS` is the one table of the tools: each row names a tool's manifest key, the
command it reports its version with, how a host gets it (`install-tool.sh`, `actions/setup-python`, the runner image,
`uv tool`) and whether it runs in CI. The manifest must name exactly its keys; `install-tool.sh`'s `TOOL_INSTALLABLE`
must be exactly its install-tool rows (`toolchain.py check` refuses otherwise, in every CI job and every gate); the
action installs what `toolchain.py ci-installs` prints and the host setups loop over `install-tool.sh --list`; and the
drift tests read the rows from `toolchain.py`'s text, keeping no list of their own. So a new tool is one row, one
manifest line and, for an install-tool row, one `tool_spec` arm. Every job of every workflow runs
`.github/actions/setup-toolchain` as the step right after its checkout (and the checkout's one retry, below). The action installs Python with
`actions/setup-python` at the manifest's version, and every `ci-installs` tool (the SDK, the JDK, pwsh, gh and jq) with
`scripts/install-tool.sh`, all restored from one Actions cache entry keyed on the manifest's version lines, the OS and the
architecture. The entry also holds Python's directory in the runner's tool cache (`$RUNNER_TOOL_CACHE/Python/<version>`), restored
before `actions/setup-python`, which then finds it and downloads nothing. It puts them first on `PATH` (with `DOTNET_ROOT` and `JAVA_HOME`), then runs `python scripts/toolchain.py
check --scope ci`, which fails the job unless every tool it installed reports the manifest's version. git is the one tool
CI cannot install: `actions/checkout` runs the image's git before any repository file exists, and no publisher ships a
Linux git of a chosen version (the Ubuntu image lacks the zlib and libcurl headers a source build needs). So the manifest
names each image's git, `GIT_LINUX_VERSION` and `GIT_WINDOWS_VERSION` (git's own release, without Git for Windows'
`.windows.N` suffix), one per image because GitHub rolls the two on different weeks, and each host installs that release.
A job on an image whose git moved warns and runs: a failure there would stop every landing until a bump, and with the
two images moving on different weeks no single value could clear it. The nightly's `images` job (§1.4a) holds each image
to its newest release.
On the hosts, `scripts/wsl/setup-wsl.sh` and `scripts/cloud/setup-env.sh` install from the manifest (WSL's Python and semgrep through
uv; semgrep runs on its own uv-managed CPython, `SEMGREP_PYTHON_VERSION`, until upstream ships a cp315 wheel). The
Windows dev box installs with winget. The gate holds every host to the manifest the change's MERGED tree carries
(`toolchain.expected`): origin/main's `toolchain.env` unless the change moves the manifest's block
against its merge base, when the change is a toolchain bump and carries its own. The merge group runs that tree, so
that is the toolchain CI will run, and a worktree cut before a bump is measured under the bump's tools once it has
landed, with no merge of main first. Before its audits, `gate.py` (`gate_host.Host.toolchain`) compares the host with
it, stops `NOT RUN [toolchain]` (an ENVIRONMENT cause) on any mismatch, and names the manifest and the toolchain it ran
under in its verdict line and its record. The refusal (`toolchain.bump_advice`) never tells a worker to install a tool
or edit the manifest, since two workers doing so would flip a shared host back and forth: a host's tools move only in
a toolchain bump, the operator's unit below. The probe keeps what happened: `toolchain._run`
answers a `Probe` (answered, with its output and exit code; not on PATH; did not answer within `PROBE_LIMIT_S`, 60 s;
could not start, with the OS error), and only "not on PATH" is ABSENT. A tool on PATH whose version could not be read
(it did not answer, could not start, or answered no version) is UNREAD: it still fails the check (exit 3,
`EXIT_UNREAD`; an unresolved version never passes), the line names what happened (`dotnet-sdk did not answer within
60 s`, `dotnet-sdk could not start: <error>`, `dotnet-sdk answered no version: "<first 200 characters>", exit <code>`),
and the gate stops `NOT RUN [toolchain-unread]`, its own ENVIRONMENT cause, which gives no install advice: the tool is
not shown to be missing. `scripts/python-resolve.sh` and `.ps1` accept exactly
`PYTHON_VERSION`. The SessionStart readiness check (`scripts/hooks/tooling_check.py`) prints the same comparison for
every tool, ASK-OWNER on a mismatch or an absent tool, UNREAD on a tool whose version was unread. On a Windows box it
prints a second line for the box's Linux host, the WSL distribution `scripts/linux-gate.sh` runs itself in
(`toolchain.linux_host`: the gate scope, each version command run there through `wsl.exe` in a login shell, the
interpreter by `python3`; `python scripts/toolchain.py linux-host` prints the same rows and a verdict). A WSL the last
bump's host update did not reach stops that script NOT RUN, and this line is where a session hears of it before a
landing needs the tool: ASK-OWNER names each tool off the manifest and what it stops. A host that does not answer is
asked once and is UNREAD; a box with no WSL, a Linux host and a cloud session print N/A. Identical holds at every commit; LATEST holds within a day. `nightly.yml`'s `latest` job
runs `python scripts/toolchain.py latest` every day. It asks each publisher for its newest stable release (the newest
SDK of the .NET release index's GA channel of the manifest's major; for CPython the newest stable release EVERY
installer of the manifest can supply, so the target is one each host can reach: actions/python-versions' stable list
(setup-python, in CI) and the download list of uv's newest release for Linux x86-64 glibc (`toolchain.uv_pythons`:
WSL and the cloud image install the manifest's CPython with uv), a newer release that only one of them carries being a
warning that names the installer lacking it, as is a manifest that already names one; Oracle's current releases; GitHub's `releases/latest`; for each runner image's git,
the image's newest release; PyPI for semgrep). The run is red, naming each tool, while the manifest is behind or a publisher cannot be read.
A newer GA .NET major is a warning on the run, never red: moving to it also moves `global.json` and every
TargetFramework, an owner's decision, and a standing red would hide the next release `bump` can take. An image's git
has ONE source, `toolchain.image_release`: the newest release of actions/runner-images tagged for the
image (`ubuntu26/20261111.196`, the `Image Release:` line a job's log prints), a prerelease included and a draft never,
and the git its readme names at that tag. The readme on `main` is not a source: actions/runner-images publishes the
release when GitHub starts rolling the image out and moves `main`'s readme only when the rollout completes, so the nightly can run on a newer image (git 2.56.1) while `main`'s readme still names an older one (git 2.56.0), and the `images` job would be red on a git `bump` cannot see. Its `images` job runs `toolchain.py check --scope image` on each
runner image. The manifest's duty is to name the git of the image's newest release. An image whose git is the
manifest's is OK and reads nothing. One whose git differs is red when the image's newest release carries that git too
(the manifest is behind it), and red, naming the manifest's, the image's and the release's gits, when the job ran on
another image and the manifest is off the release too, behind or ahead of it; `bump` clears both, because an image's
git FOLLOWS the image's newest release either way: `latest` reports a manifest newer than that release `AHEAD` (no
release carries it, a nonzero exit) and `bump` sets it to the release's git, while an installable tool never moves
backward (a manifest ahead of its publisher fails loudly at install). One decision, `Newest.state`, serves both. Only when the
manifest names the newest release's git and the job ran on another image (the rollout's old image, or one newer than
any published release) is it a warning, `ROLLOUT`, and green: then no change of the manifest can follow it. A release
that cannot be read is red.
`python scripts/toolchain.py bump` moves the manifest and its cloud copy forward within the .NET major. It does so in a
change of its own that carries the hosts' update and lands like any other, so CI and the hosts move together.
**The bump is ONE operator unit, run while no train or finisher of the fix lane is in flight:**
(1) `toolchain.py bump` on a branch of its own; (2) the hosts' update (winget on the Windows dev box,
`scripts/wsl/setup-wsl.sh` in WSL, the cloud environment's setup script pasted again); (3) the branch's gate, which
measures under its own manifest because it moves it, and, when semgrep moves, `python scripts/semgrep/verify.py`,
which no gate runs (a new semgrep can read a control the rules depend on it not reading, or stop reading a product
file); (4) its landing, alone or in a train (a train that carries it
moves the manifest, so the train's gate measures under the new tools too). From step 2 until the landing reaches
origin/main every other gate on that host stops `NOT RUN [toolchain]`, since it measures under origin/main's
manifest; that window is the bump's own gate and landing, which is why the unit runs with the lane idle. After it,
every worktree's gate measures under the new tools without merging main. Implementers run no whole-population gate, so the window holds trains and finishers only. The gate scope stays every tool CI runs: with the
merged manifest the window does not outlive the bump, so narrowing the scope would buy nothing the unit needs. The drift test holds the rest. The manifest names each tool once, exactly; the
cloud setup carries the manifest's block byte for byte; every job sets up the toolchain right after its checkout and runs
on a manifest image. No workflow or action installs a tool any other way: no `actions/setup-*` but the action's own
Python step, no package manager, no `dotnet tool install`. Every command a step runs is a manifest tool, a repository
script, or the image's shell and utilities, so a new tool fails the test on the day it is added. The host setups write no
version of their own.

**⛔ The .NET SDK is installed one way, never through the aka.ms redirect (`scripts/toolchain_audit.py`).** `toolchain.env` pins the exact SDK version (one `global.json`'s `11.0.100` and
`rollForward: latestMinor` accept; the audit checks it), and `scripts/install-tool.sh` lists the SDK's feeds,
`builds.dotnet.microsoft.com` first and `ci.dot.net/public` second. Every tool the script installs is downloaded from the
first feed that serves it and its checksum file (the SDK's `.sha512`, the JDK's and uv's `.sha256`, or the release's
checksum list: PowerShell's UTF-16 `hashes.sha256`, gh's `checksums.txt`, jq's `sha256sum.txt`). The script checks the
asset against it, unpacks it, and only then writes a completion marker that records where the executable is. A transfer
that breaks off is retried on the same feed, while a refusal (an HTTP error, a 404 or a 409) moves on to the next feed.
A merge group's run restores only what its own ref or main saved, and its ref is new every time, so `toolchain-cache`
saves the tools (and Python's directory) under main on every push to main: a merge group then finds them even while every feed refuses. A warm-up
that fails warns and passes, because the merge group's own install still tries the feeds. `scripts/wsl/setup-wsl.sh`
calls the script. `scripts/cloud/setup-env.sh` runs before the repository is cloned, so it carries the script's install
block byte for byte between the `tool-install` markers. An exact version never goes through aka.ms.

**⛔ CI is bounded, and every cache is saved from main only (`scripts/ci_bounds.py`).** Every job states a `timeout-minutes`, and it is there to catch a HANG, so it sits at **least twice the job's longest run of the last 20 runs** (about twice the p90 would sit under the longest runs of a job whose runs vary, and a job cancelled at its limit makes the queue remove a green change). Measured (the longest run of the last 20 runs of each workflow, as `--durations` reads them; limit stated): `changes` 1.4 min, `supersede` 0.5, `ci-gate` 0.6 (limit 10 each); `audits` four matrix legs of **15** each (the longest leg 4.1 min); `linux-shard` 15.9 in one run, 9.3 in every other (**30**); `windows-shard` 11.7 (**30**); `linux-built-self-tests` 8.0 (**25**); `linux-self-tests` two shards of **15** (6.5); `windows-self-tests` six of **21** (10.2 in one run, on a runner that ran its shard's self-tests 1.29 times slower than the same shard of the same pull request's earlier merge group; 8.2 in every other); `linux-generate` 1.2 and `windows-generate` 2.1 (10); `toolchain-cache` 1.7 and `package-cache` 3.5 (20). In the nightly (§1.4a): `latest` 0.5 and `images` 1.1 (10), `shard-spread` 3.0 and `job-limits` 2.0 (15), `guard` 60 (18.7), `self-tests` 60 (30.4), `member-census` 60 (11.5), `cil-census` eight shards of 60 (9.3) and `differential` **90** (34.9, so `MAX_JOB_MINUTES` is 90: it blocks no landing, so its bound only stops a hang); `runner-drift-windows` four matrix legs of **45** (25.0 the longest, with the build). The slow audits inside `audits`: `Code citations` 66 s, `Rendered views` 25 s (150 s in the local gate), the rest 10 to 21 s each; making them cheaper is a separate piece of work. **The limit stays true by a nightly check, not a tree audit:** `python scripts/ci_bounds.py --durations` (the nightly's `job-limits` job, §1.4a) reads the last 20 runs of each workflow with `gh` and is red for a job whose longest run times two passes its limit, so a job is reported at half its limit, days before it bounces a landing. A run's job counts for the workflow job whose name it matches, a `${{ matrix.<key> }}` standing for exactly the values that job's matrix lists, so the runs of a leg the matrix does not list count against no limit. **A job that a change made faster states a reset**: the comment `# ci_bounds: durations since YYYY-MM-DD (<why>)` in the job drops its runs started before that day (UTC), because the window is runs, not days, and twenty nightly runs are twenty nights in which the only way to green would be a limit raised to fit a cost that is gone. The comment sits in the job body or in the comment block above its key. The reason is required; a malformed comment, a second one, an impossible day or a day after today is an error, never a reset silently ignored or one that switches the check off. It is a nightly job and not a recorded-durations file because the tree audits that every gate runs make no network call, and a committed file refreshed by a bot would be one more churning artifact; the self-test (`--self-test`) proves the check fires, and that the nightly runs it. Every `actions/checkout` step and every `setup-toolchain`
step is killed after 5 minutes; a job's first step is a checkout with `id: checkout` and `continue-on-error: true`, and its
second is the same checkout (the same `with:` block, which the audit compares) run `if: steps.checkout.outcome !=
'success'`, so one transient failure or hang costs at most 10 minutes and the job, not the queue's verdict, absorbs it (the
`supersede` job's retry is `checkout-retry` and is itself `continue-on-error`). Caches: the matrix jobs only
RESTORE (`actions/cache/restore`; `actions/cache@` is refused, since it saves on every ref), and a merge group's ref is new
every time, so a copy it saved was never read again and only filled the 10 GB budget. The saves are the `setup-toolchain` action's (when `github.ref` is main) and the `toolchain-cache` and
`package-cache` jobs', which run on a push to main alone: main's push run skips the matrix, so these jobs are what keeps the
caches a merge group restores. A save runs only after the step that produced what it stores succeeded: `package-cache`'s
`dotnet restore` and GnuCOBOL fetch continue on error, so their saves require `steps.restore.outcome` and
`steps.fetch.outcome` to be `success`, since a failed restore would store a partial package set under the exact key and a
run that hits an exact key never saves it again. `scripts/ci_bounds.py` holds all of it: `--check` over every workflow and action, and a
`--self-test` that fires each audit on the shape it forbids before it runs them over the real tree .

**⛔ A restore fails for what the package audit finds, never because the audit cannot reach its source
(`Directory.Build.props`, `RestoreAuditDriftTests`).** NuGet audits every restore's packages against the vulnerability
data of its sources, and the repository makes every warning an error but one: NU1900, the audit could not reach a
source. That is the network's state, not the tree's, and as an error it would fail every fresh restore while nuget.org
is unreachable: each CI job's (the package cache restores the packages, not the audit's data) and each staged build of
the build-graph tests. What the audit finds stays an error (NU1901 to NU1904, a package with a known vulnerability), so
a newly published advisory fails the first restore that sees it. `WarningsNotAsErrors` holds NU1900, which NuGet reads
and MSBuild's own list (`MSBuildWarningsNotAsErrors`) defaults to. A restore that must download a package still needs
nuget.org: a job whose package cache missed fails in an outage with NU1301, which names the source. The repository names
no audit source (`auditSources`): an unreachable one would also raise NU1905 (it gave no vulnerability data), which a
reachable source that serves none raises too, the tree's fault, so it stays an error (`RestoreAuditDriftTests` refuses
an audit source in `nuget.config`).

**⛔ The tests run as weighted shards, and `ci-gate` proves they ran the population (`GateLegDriftTests` `Shard_*`, `test_population.py --self-test`'s filtered-run audit).** Each shard job builds the solution and runs every
test assembly (`scripts/build_targets.json`'s targets, and on Linux INV-1-strong's `FullyQualifiedName~NistProgram_MatchesGolden`
under `--std 2023 --permissive`) with `WISEOWL_COBOL_SHARD=k/N` in its environment, N = 16 on Linux and 8 on Windows (§1.4). The
test framework of each host (`tests/_shared/Gate/`: `GateShard`, `TestWeights`) runs the cases of the test classes
the DEAL gives shard k: every class `tests/_shared/test-weights.json` names, of every assembly, heaviest first to the
lightest shard so far (ties to the lowest), then the run's classes the file does not name, in ordinal order, at its
`default_seconds`. A PARTITIONED FAMILY is dealt by count: a partition (`X_P<k>`, `TestWeights.PartitionStem`)
goes to the lightest of the shards holding the fewest of its family so far, so every shard holds the floor or the ceiling
of the family over N whatever the weights say, because a shard runs its partitions at once and a partition's wall, and
so its measured weight, follows how many of its family share the shard (§1.4); the weights balance the shards only
within that (`Shard_Deal_SpreadsEveryPartitionedFamilyByCount_WhateverItsWeights`,
`Shard_TheCommittedWeights_DealEveryPartitionedFamilyByCount`). The deal is a function of the file (embedded in every test assembly by `tests/Directory.Build.props`,
so a host deals by the weights it was built with), N and the classes present, and every shard of one run sees the same
three, so the shards partition the population; discovery never sees the variable, so `--list-tests` stays the whole
population. A malformed value, or a shard variable beside the local gate's leg handshake, refuses every case (an
execution error, never a silent whole run). The weights are each class's median seconds in the merge group, per run and
OS the sum over that run's trx (INV-1's re-run of a NIST class included, since it runs in its class's shard), written by
`python scripts/shard_weights.py generate` from the newest three successful merge-group runs (1,163 classes, dealing 5 and 7 shards within 0.1 % of the mean). A stale weight costs the balance, never a case: `ci-gate`
downloads every `test-results-<OS>-shard-<k>` artifact and runs `test_population.py check` per OS and assembly, the
shards' trx against the one listing shard 1 made, and INV-1's five trx against the Conformance listing's
`NistProgram_MatchesGolden` cases (`--method`), so a case dealt to no shard or two is a named NEVER RAN or RAN TWICE.
**⛔ One leg for a declared family (kb/Work PB6591 decision).** `BothRunnersVerdictDriftTests_P*` (the in-process
runner and `run.py` agree on every in-suite test's verdict: a compile process and a run process per test, 3-15 s
each) was 71.4 % of the Windows Conformance assembly's test-seconds and 74.9 % of Linux's (12,858 of
18,008 and 10,516 of 14,039), and 24 minutes of merge-group wall. It checks the harnesses' agreement, not the compiler on
a user's program (`ConformanceSuiteTests` asserts the in-process verdicts on both legs), and the local gate runs it on
Windows at every branch head, so the merge group runs it on the **Linux leg only**. The MERGED tree's Windows run is the nightly job
`runner-drift-windows` (nightly.yml: the family in four matrix legs, Debug, each leg's population checked after its run), so a merge that
breaks the runners' agreement on Windows alone is a red nightly within a day. The exemption
is declared ONCE, in `tests/_shared/one-leg-families.json` (assembly key, the STEM of the partition classes, the leg;
a partition added later matches with no edit), read by `tests/_shared/Gate/OneLegFamilies.cs` and by
`scripts/one_leg_families.py`, and a malformed declaration is refused in both. (1) The DEALER: `TestWeights.Deal` takes
the host's leg (`OneLegFamilies.HostLeg()`, the operating system, never a variable a step could forget) and, on the
other leg, deals the family to no shard and leaves its weight out of the deal, so the other classes even out without
it; without `WISEOWL_COBOL_SHARD` (the local gate) every class runs. (2) The POPULATION CHECK: `ci-gate` passes
`--assembly A --leg OS` to `test_population.py check`; on the other leg the family's listed cases leave the expectation
(not NEVER RAN), one that ran is RAN ON THE WRONG LEG (red), on the declared leg it is checked as every class (a case
that did not run is NEVER RAN), a declared stem that matches no listed class is an error, and the verdict line counts the
cases exempt on that leg; `shard_union_checks` keeps `--leg` in the workflow's check. (3) The WEIGHTS: `shard_weights.py
generate` weighs the family on its own leg's observations only (the file is one, so the Linux deal sees the Linux
seconds), and `report` leaves it out of the other leg's unweighted share; the spread was always per OS. Sizing (run
46613831547's trx; a test host runs about 3.9 test-seconds a second): with the family gone Windows has 9,026 test-seconds
over Unit, RepoDrift, Characterization and the rest of Conformance, and Linux 17,142; about 280 s of a Windows shard
and 210 s of a Linux one is setup, build and INV-1-strong, and the Windows `generate` job and `changes` add 168 s before
the shards start, so for a merge-group wall under 900 s a Windows shard's tests must stay near 310 s (8 shards, dealt
within 1.06x) and a Linux shard's near 390 s (12 shards then): an estimated 13 to 14 minutes of wall, in place of 24, at about 16,700
runner-seconds weighted by price against 21,600. **Measured after landing:** two merge groups
took 13.4 and 14.5 minutes, Linux the critical path (shards 8.3 to 12.2 min; Conformance steps 198 to 416 s). The
family's partitions are NOT a fixed floor: a partition took 195 s in a shard that ran two of them and 375
to 383 s in a shard that ran three (each Linux runner's processors are shared by every partition and class its shard runs
at once, and a partition's `cobol` compile and run processes compete for them), so a shard's Conformance wall follows how
many partitions it holds. Linux therefore has **16 shards**, two partitions each (32 / 16; the deal spreads a partitioned
family by count, never by its weights alone, which put three in one shard and one in another), for a Conformance step near 200 s
and a shard near 8 minutes; more partitions would not help (64 dealt to 12 shards still leaves about 2.7 partitions' work a
shard).

`WISEOWL_COBOL_SHARD` is a scrubbed variable (`test_population.is_scrubbed`), so no local caller of `dotnet test` can run
a part of an assembly through it, and `audit-callers` allows a workflow to set it only where the same workflow runs the
check. The nightly's `shard-spread` job (§1.4a) is the regeneration trigger, and it has two arms because the weights go
stale in two ways. A named class's cost drifts, which only the spread shows. And the population grows: every class
added since the file was written is dealt blind at `default_seconds`, after every named class, so one heavy new class
lands whole on whichever shard the ordinal order reaches (`CommunicationCcvsTests`, 92 s dealt as 0.1 s,
was most of the 150 s of unweighted work shard 2 of Linux carried in every run, and the spread reached 1.54x). The report measures that blindness directly, from the class seconds `generate` reads, as the work of classes
the file does not name over the mean shard's, and calls the file STALE above `UNWEIGHTED_LIMIT` (0.10). That share
grows with every landing that adds a class, while the spread is the wall clock of shared runners (one deal measured
1.10x to 1.54x across eight runs), so the STALE arm reddens on cause, days before the spread does on effect: a run
three days after a regeneration, already measured 0.17 on Linux and 0.32 on Windows at a spread of 1.32x.
The regeneration stays a change that lands by hand: the weights file is read by every test host, so it lands through
the code lane's gate like any other change, which a scheduled job cannot produce.

**⛔ An artifact never decides a verdict (`CiArtifactDriftTests`).** Every test job uploads its
results (TRX, population listing, shard log, harness observation log) `if: ${{ always() }}`, so a red job's results
can be read without a re-run. Every upload goes through ONE step, the composite action `.github/actions/upload-results`:
it tries the upload three times (30 s, then 90 s apart; each retry `overwrite: true`), and when all three fail it warns
and passes, because a job's verdict is its tests'. The one artifact a verdict does depend on, a test shard's
trx and shard 1's listings, is checked by the job that reads it: `ci-gate` downloads through
`.github/actions/download-results` (three attempts; only the third failure fails the step), and a shard whose upload
was lost is absent from the union it checks, so the guard fails there and names the missing cases. No workflow names the raw upload or download action; the
drift test holds every step, and both actions' retry shape, to this rule. (`actions/cache` needs no such step: a
cache restore or save that fails only warns. The one network fetch a job makes itself, the GnuCOBOL testsuite on a
cache miss, retries the same way inside `scripts/fetch-gnucobol-tests.ps1`: three attempts before it fails.)

**⛔ `ci-gate` is a REQUIRED status check on `main`** (owner decision),
with `enforce_admins: true` — an administrator exemption would be worthless when every push to this repository is
made with the owner's credentials. It is the terminal job: `if: always()`, `needs:` every other job, and it PASSES
only when each of them is `success` or `skipped` (a whitelist, so `cancelled` and any future result value fail).
It is the only name in the file a protection rule can require — the conformance jobs are matrices whose check
names carry the shard AND its filter text (`Greenfield conformance (Linux, sharded) (corpus-nist, FullyQualified…`,
measured on `ed31486d`), so any shard edit renames the context, and every matrix job is skipped on a docs-only
push, which a required check reads as "never reported".

**Whether the matrix runs is the inert lane's decision (§3.18).** `changes` decides it by calling `scripts/inert_lane.py classify` over `base .. github.sha` (§3.18: the one
classification, which the local gate and the Linux gate call too), and outputs `run_matrix`; every other job carries
`needs: changes` + `if: needs.changes.outputs.run_matrix == 'true'`. A merge group's base is its
`merge_group.base_sha`, so a group of inert pull requests skips the matrix; a pull request never
runs it (its run is `changes` and `ci-gate`, §3.17.6); a push to main diffs from `before`, and with no resolvable `before` the
matrix runs. `changes` also short-circuits a push whose sha already carries a green run of the workflow from an event
other than `pull_request` — the merge group's, since the queue advances main to the very commit it tested — so main's
push run does not pay for the matrix a second time, and it carries the drift check that asserts every job id is in
`ci-gate`'s `needs` list.

**The landing protocol is `enqueue.py land` into GitHub's merge queue (§3.17):** main takes only pull requests the queue
tested (the ruleset binds administrators), so the push trigger is `branches: [ main ]` and the one push it sees is the
merge-queue commit. `cancel-in-progress` is restricted to `pull_request`, because a cancelled push run leaves its sha
permanently unlandable.

### 1.4a The nightly (`.github/workflows/nightly.yml`) — what no landing waits for 

One scheduled workflow (09:17 UTC, and `workflow_dispatch`) that no branch protection, ruleset or merge queue names, so a
red job is a morning's reading and never a refused landing. Its jobs have no `needs` (one red never hides another's
verdict) and each is bounded as §1.4 states (`timeout-minutes`, a checkout retried once, 5 minutes on each checkout and
toolchain step), and only RESTORES its caches: main's push run saves them (`toolchain-cache`, `package-cache`), and main
is the ref a scheduled run reads:

| job | measures | red when |
|---|---|---|
| `guard` | the NIST corpus through the `cobol` CLI (`scripts/guard-fast.sh`, Linux, about 12 minutes at JOBS=4) | the guard is not ALL GREEN (a REGRESSION, DIFF, FAIL*, audit finding, build warning, or its own instrument self-tests) |
| `self-tests` (both OSes) | every script self-test (`scripts/self_tests.py`, nothing reused), then the `--built` phase after a solution build | any self-test is red on either OS: the Windows ones whether or not the day's landings touched a tooling path |
| `differential` (Windows) | the GnuCOBOL differential: `scripts/battery.sh` with `SKIP_TESTS=1 SKIP_GUARD=1`, so the citation audits, the corpus fetch, the solution build and phase 3, the battery's one definition and never a copy | a per-case verdict flip against the committed baseline, or a case with no compiler verdict. Windows, because the baseline was measured there and `gnucobol_differential.py` defaults to the `cobol.exe` apphost |
| `cil-census` (Windows, 8 shards) | the CIL census (`scripts/arch/cil_census.py run --shard K/8`, kb/Work PB6861; `DESIGN-emit-tree.md` section 11): every case of the oracle population under csharp, cecil and srm, the tree columns, D4, D5, the twin and ILVerify, per family over E_F | the report is red: a census error, or an admitted program that fails the promotion bar (a census in which no program is admitted is green) |
| `shard-spread` | `scripts/shard_weights.py report`: for each OS of the newest 8 successful merge-group runs of the last 24 hours that ran the matrix (one run's artifacts, about 200 MB, are downloaded and deleted before the next), the slowest `test-results-<OS>-shard-<k>` shard's wall (the sum of its trx `<Times>`) over the mean shard wall, measured only for an OS whose shards together ran every assembly the weights file deals: `TestWeights.Deal` balances the sum over all of them in one pass, so a Windows leg that ran only the targets with no published pass (kb/Work PB5235) runs a subset whose spread no regeneration changes, and is PARTIAL, left out and named in the line; beside it, the worst UNWEIGHTED work of those (run, OS), the seconds of the classes the weights file does not name over the mean shard's class seconds, with the heaviest such class named | the worst spread exceeds 1.5, or the unweighted work exceeds 0.10 (STALE) (exit 1 either way; the weights file wants regenerating, `shard_weights.py generate`), or a download, a trx or the weights file cannot be read, or the weights file deals an assembly no shard of the window ran, or shard runs were read and no (run, OS) was measured (every one partial or of one shard), or a run's shard artifacts hold no trx (exit 2, UNMEASURED). NOT MEASURED and green only on a day with no matrix run. Live while `tests/_shared/test-weights.json` exists and `build-and-test.yml` names `WISEOWL_COBOL_SHARD` (the weighted shards), since regenerating that file is its remedy |
| `job-limits` | `ci_bounds.py --durations`: every job of every workflow against its `timeout-minutes`, over the last 20 runs of each workflow (§1.4) | a job's longest run times 2 passes its limit (raise the limit or make the job faster), or the newest run of a workflow has a job no job of the workflow names (the measurement would silently skip it) |
| `latest` | `toolchain.py latest`: is `toolchain.env` at every publisher's newest release (§1.4) | the manifest is behind a tool, or a publisher cannot be read |
| `images` (both OSes) | `toolchain.py check --scope image`: each runner image's own git against `toolchain.env` and the image's newest release (§1.4) | the image's git differs from the manifest's, unless the manifest names the newest release's git and the job ran on another image (a ROLLOUT warning); or that release cannot be read |

`latest` and `images` were the `toolchain-freshness.yml` workflow; folding them in keeps one daily schedule. The Guard
job's one home is the nightly: the weighted-shard step took it out of the merge group, whose shards run the same
NIST programs in-process.

### 1.5 Drift discipline (a genuine strength — preserve it)
`ConstructRegistryDriftTests` binds `constructs/` ↔ in-code `ConstructRegistry` both directions;
`conformance-suite/harness/generate.py --check` refuses every on-disk file no test declares (it replaced the corpus's
`Manifest_CoversEveryProgram_NoOverlap`);
`ReservedWordsDriftTests` binds `reserved-words.json`. Nothing silently undiscovered.

### 1.7 The shared command-line parser of the hooks (`scripts/hooks/shell_location.py`)
The ONE parser of both shells' command lines and location changes (`cd`, `pushd`/`popd`, a subshell, `bash -c`;
`Set-Location`/`sl`/`chdir`/`Push-Location`, `pwsh -WorkingDirectory`, `Start-Process -WorkingDirectory`, cmd.exe's
`cd /d`), read by `forbidden_commands.py` (every rule) and
`worktree_rm_allow.py`. It is the ONE model of a command line those rules read: heredoc bodies cut out
at their own delimiter lines, and every place a shell takes a command line from walked as one (`$( … )`, backquote and
PowerShell expressions and script blocks; `bash -c`, `pwsh -Command` / `-EncodedCommand`, `cmd /c`, `eval`,
`Invoke-Expression`, also behind `timeout`/`env`/`xargs`/`wsl -e`), each step carrying its nesting depth (one level per enclosing
substitution, group or payload), the directory it runs in, and a walk carrying what its own stdin holds. `test_shell_location.py` is its self-test.

---

## 3. The mechanisms

### 3.0 Guiding principle: three neutrality gates, ranked
A change to the compiler is behavior-neutral iff, in order of authority:
1. **Output goldens** (primary, spec-anchored): NIST `valid/*.txt`, the conformance suite's `.out` files and the negative
   `.err` expectations. They are the ISO-conforming oracle and stay byte-identical across a refactor.
2. **Diagnostic goldens** (primary): every emitted diagnostic (code, message, location) for a fixed corpus of positive and
   negative programs is snapshotted; a refactor does not change the diagnostic surface.
3. **Emitted-C# snapshots** (secondary, reviewed): the generated `.g.cs` for a representative program set is snapshotted. A
   pure reorganization leaves it byte-identical; a deliberate change of emission form RE-BASELINES it with explicit review,
   and gate (1) proves the re-baseline preserves behavior. The runtime version a module records (`CobolRepository`,
   `EnsureRegistered`) is the package version, which every runtime major bump raises (DESIGN-external-repository.md §15.4):
   the snapshot holds it as `{RUNTIME-VERSION}`, substituted only where it is the runtime's own version, so a bump
   re-baselines nothing and an emitter stamping any other version still diffs.

Gates (1) and (2) are hard (red = stop). Gate (3) is a reviewed diff, never auto-accepted, never silently drifting.

### 3.1 Test project taxonomy
The three projects of section 1.1 live under one namespace root `WiseOwl.Cobol.Tests.*`. `ConformanceSuiteTests` is the one
suite runner (it replaced `CorpusRunnerTests`), and no test compares against a live second compiler.

### 3.2 The green-corpus single source of truth: `tests/nist/corpus.tsv`
Replace the three copies with ONE declarative manifest, consumed everywhere.

```
# tests/nist/corpus.tsv — the ONE list of NIST programs and their status.
# name  suite  status         chain-preds(space-joined, '-' if none)   golden(valid|none)   note
NC101A  NC     green          -                                        valid                first NC program
ST103A  ST     green          ST101A ST102A                            valid                SORT USING/GIVING chain
IX999Z  IX     pending        -                                        none                 not yet compiling
```

- `status ∈ {green, pending, divergent}`. `green` ⇒ a `[Theory]` row asserting golden match. `divergent` ⇒ also
  asserted, but the golden departs from the output first recorded for it (an ISO re-baseline, a CCVS defect or a
  declared termination) and the note carries the ISO citation. `pending` ⇒ catalogued, not asserted (the mass-red
  guard).
- `chain-preds` is the chain table `NistDifferentialTests` and the guard's program runner read: a program runs in its
  own clean directory after exactly its declared predecessors, so no order carries a chain. The runner
  runs those predecessors ungraded and, like `NistRunner` (`[chain p] …`), never grades a consumer over a predecessor
  that did not run to a normal end or has no compiled program: the consumer's verdict is that failure, named, under
  the §3.10 evidence rules (`guard_predecessor_verdict` / `guard_predecessor_compile_verdict` in
  `scripts/guard-verdict.sh`).
- `NistDifferentialTests` reads `corpus.tsv` via `[MemberData]`, NOT a hand-maintained `[InlineData]` list.
- The bash guard reads the same file for its population (the asserted rows plus their declared predecessors) and its EXPECTED verdicts: a plain
  `divergent` row expects `MATCH` (the golden IS the ISO-conforming output WiseOwl COBOL must reproduce).
  ⛔ **A fact about the rows is DERIVED, through one reader** — `scripts/guard-population.sh`, sourced by
  `guard-fast.sh`, `guard-run-group.sh` and the audit. A hand-written list of the divergent names in the guard, beside the manifest, would be three writings with no comparison and would drift; the one-reader rule holds.
- ⛔ **A `divergent` row whose note begins `TERMINATES EC-<NAME>` is the other kind**: its golden
  records a run that continued past a fatal I-O status nothing covers, and WiseOwl COBOL's ISO §2023:9.1.13.1 choice
  (Annex A.1 item 103) ends the run unit there. The run must exit non-zero on that condition (`TERMINATES <EC>`, scored
  by `guard-verdict.sh#guard_termination_verdict`, called by both runners). From COBOL-2002 on the report names the whole
  exception-name. COBOL-85 has no exception conditions, so its report names the I-O status and file alone, and the run is pinned by the condition's COBOL-85 status class: the first status digit
  §2023:9.1.13.1 corresponds to it, among 1985's critical classes 3, 4 and 9 (§1985:VII.1.3.5 p3), so
  EC-I-O-PERMANENT-ERROR is a 3x and EC-I-O-LOGIC-ERROR a 4x, and the report names no `EC-`. The rule is
  `CorpusManifest.Cobol85StatusClass`, read by `CorpusManifest.AssertAbnormalEndNames` (the one C# reading of the
  report); the guard, which always compiles at the NIST edition (85), reads its tabulation `GUARD_TERMINATES_CLASS_85`
  in `guard-population.sh`, and `CorpusManifestTests.Cobol85StatusClassTable_IsTheCSharpRule` holds the table equal to
  the rule. The shell reader of the marker is `guard-population.sh` (`GUARD_TERMINATES_MARKER`, `guard_terminating`),
  which the audit also asks; the C# reader is `CorpusRow.ExpectedTermination` (used by `NistDifferentialTests`);
  `CorpusManifestTests` holds the two grammars equal and refuses a malformed or non-fatal marker, or one with no
  COBOL-85 status class.
- A drift test (`CorpusManifestTests`) asserts: every `tests/nist/programs/*.cob` is listed; every `green` row has a
  `valid/<name>.txt`; every `divergent` row has a non-empty note containing a `§` citation; and
  `GuardScripts_CarryNoHandMaintainedNistNameList` fails on ANY NIST-shaped name list written out by hand in any
  `scripts/guard*.sh`, so the next such list cannot be a different variable and go unseen.

This kills smell #3 and makes "add a green program" a one-line manifest edit.

#### 3.2.1 The written-file goldens: the net grades EVERYTHING a CCVS program writes
`tests/nist/valid/<TEST>.txt` is the program's REPORT: its print file (`<test>.txt` in the run directory), or its
stdout when it has none — the whole discovery rule, with no "first `*.txt`" or `print-file.txt` guess. The report is
one file of the run, and the differential reads every file of the run: RW104A's report-writer output (`xxxxx049.txt`) lost a
field's COLUMN under `--permissive` while `rw104a.txt` stayed byte-identical, and a differential that read only the report would be green over it.

So **every file the program WROTE** — created or modified since just before it ran, which excludes the compiler's
artefacts and a chain predecessor's files — plus its console output beside a print file or after an abnormal end (`(stdout)`) is
compared with `tests/nist/valid-files/<TEST>/<file>`, and the two sets must be EQUAL: a file written with no golden,
a golden not written and one different byte are each red. 150 programs write one or more: the sequential,
relative and indexed files of the SQ/RL/IX/ST/SM/IC families, the OBSQ chain, the RW report files. The next
program that writes a second file is graded with no change anywhere.
- **Two arms, one rule.** `NistRunner`/`NistOutputs` (`tests/WiseOwl.Cobol.Tests.Conformance/NistRunner.cs`, graded by
  `NistDifferentialTests`) and `guard-verdict.sh#guard_files_apply` (called by `guard-run-group.sh`, so CI's `guard` job
  grades the same files). `NistWrittenFilesTests` and the `guard-verify.sh --self-test` cases are the
  twins that make every way of being wrong red; each was shown RED against the code before it.
- **Bytes, not text.** The files are compared byte-for-byte (`-text` in `.gitattributes`): a sequential or relative
  file has no line terminator, an indexed store is binary. They pin WiseOwl COBOL's own file format (the standard
  leaves the storage layout to the implementor, ISO §2023:13.18.43.4 GR2); the standard-defined content is what the CCVS
  program reads back and reports in its print file. Two exceptions, each because the HOST decides the bytes: a TEXT
  file (only tab, line feed, form feed, carriage return and printable ASCII) is compared with each CR LF taken as LF,
  because a line sequential file ends its records with the host's newline (DOC-A.1-114; ISO §2023:12.4.5.10.3 GR2, "an
  implementor-defined line delimiter") — RW101A to RW104A's report files are CR LF on Windows and LF on Linux, and the
  goldens hold LF — while a lone CR is record data and still counts, and a BINARY file is never normalized, so a
  newline translation in a record file is a difference. And `(stdout)` is compared on the acceptance basis (the
  console's line ends are the host's too: carriage returns dropped, per-line trailing spaces stripped, trailing
  newlines ignored, and a console of only blanks printed nothing and is no written file). `NistOutputs.Canonical`,
  `NistOutputs.StdoutBasis` and `guard-verdict.sh#guard_canonical_into` are the one rule in its two arms.
  `guard_files_apply` has its own failure modes, each a `FILES NO-VERDICT` and never a pass or a difference: a missing
  run directory or marker, a `find` that fails, a canonicalization that fails (`guard-verify.sh` drives each through the
  function with the failing step shimmed, beside the control with nothing failing).
- **The population includes the 15 guard-asserted `pending` rows.** `OBSQ1A` and `SQ106A` … `SQ227A` have a golden and
  were run by the guard only; the first Linux run of the written-files arm failed on them for having no golden to
  grade against, and the differential now runs them as green rows (they match on both hosts).
- **Re-capture** after a deliberate format change: `WISEOWL_COBOL_UPDATE_NIST_FILES=1 dotnet test … --filter
  NistDifferentialTests`, then review `git diff tests/nist/valid-files` — the same discipline as
  `WISEOWL_COBOL_UPDATE_SNAPSHOTS`.
- **A `TERMINATES` row is graded for files too** (the owner's requirement that the abnormal paths are covered as fully as the success paths). Its run ends abnormally by declaration, and what it had written by then — the closed data files, the print file, the console output — is graded with the same rule: a run that exits non-zero has NO report to separate out, so `NistRunner` returns every file it wrote (print file included) and its console output whenever it printed anything (`NistRunResult.Written`), and `guard_files_apply` is called with an empty report name on the termination arm. ST146A is the witness: `xxxxx014.txt` (SQ-FS1, closed before the end), `xxxxx015.txt` and its partial `st146a.txt` have goldens. `NC401M` terminates before it writes any file, so it has no directory.

### 3.3 The characterization harness (`WiseOwl.Cobol.Tests.Characterization`)
The behavior-neutrality proof for refactors. `CharacterizationCorpus.cs` discovers `tests/characterization/**/*.cob` (with a
per-file `.std` directive); `positive/*.cob` compile clean and have their emitted C# snapshotted, `negative/*.cob` must
diagnose and have their diagnostic list snapshotted. The snapshots are the committed `Snapshots/*.diag.txt` and
`Snapshots/*.g.cs.txt`.

- `DiagnosticSnapshotTests` compiles each program, formats its diagnostics deterministically
  (`{code}\t{severity}\t{line}:{col}\t{message}`) and asserts equality with `Snapshots/<name>.diag.txt`.
- `EmittedCSharpSnapshotTests` emits the C# for each positive program and asserts equality with `Snapshots/<name>.g.cs.txt`
  (line endings normalized). Roslyn is NOT invoked: it snapshots the emitter's output string, which is cheap and
  deterministic.
- **Re-baselining** is a deliberate, reviewed action, never run in CI (CI always compares), and THE ONE RULE for every
  re-recordable pinned file (`cobol-implementer.md` rule 8 points here). A re-record is legitimate when the
  change INTENDS the output change (a codegen or diagnostic fix, a new construct, a model property): the report says so, the
  DEVLOG names each re-recorded file, and the diff shows in the pull request. A behaviour-neutral change (a conversion, a
  refactor) re-records nothing unless the oracle or a test first proved the IL identical (gate (1) proves the re-baseline
  preserves behavior). Run the switch on a filtered `dotnet test` of the one class, never on the whole run:

  | Switch (`=1`) | Class | Pinned file | Preflight class |
  |---|---|---|---|
  | `WISEOWL_COBOL_UPDATE_SNAPSHOTS` | `EmittedCSharpSnapshotTests` | `Characterization/Snapshots/*.g.cs.txt` | yes |
  | `WISEOWL_COBOL_UPDATE_SNAPSHOTS` | `DiagnosticSnapshotTests` | `Characterization/Snapshots/*.diag.txt` | yes |
  | `WISEOWL_COBOL_UPDATE_LISTING_SCHEMA` | `ListingJsonSchemaDriftTests` | `src/WiseOwl.Cobol.Listing/Json/listing-v1.schema.json` (also decide the schema version, DESIGN-listing.md 7.3) | yes |
  | `WISEOWL_COBOL_UPDATE_NIST_FILES` | `NistDifferentialTests` | `tests/nist/valid-files` | no |

  `scripts/gate_host.host_env` clears every `WISEOWL_COBOL_*` variable from a gate host, and `scripts/preflight.py` uses it, so
  a switch left in a shell never turns a comparison into a re-record that passes.

### 3.5 Diagnostic-code registry
The compiler's diagnostics are a first-class catalogue, `DiagnosticCatalog` (`src/WiseOwl.Cobol.Editions/Diagnostics/`): each
rule has a `DiagnosticDescriptor` (`Code`, a stable `Id`, `Severity`, `Title`, `IsoSection`, `SuppressKey`), so the version matrix, `--suppress` and per-rule tests key on an address instead of a literal.
`DiagnosticCatalog.All` reflects the public descriptor fields, so a new descriptor needs no hand-kept list.
- `DiagnosticRegistryDriftTests` (Unit): every descriptor has a unique `Id`; codes are unique outside the declared split
  families; every code the compiler emits is a registered descriptor; a split code has no bare emit literal in the compiler.
- `docs/DIAGNOSTICS.md` is a RENDERED view (`pwsh scripts/gen-diagnostics-doc.ps1`, §3.17.4), never committed.
- The diagnostic goldens of gate (2) key on these stable codes.

**The wire encoding of a diagnostic is part of the diagnostic**. A message carries its ISO citation, so it
carries non-ASCII (`(ISO §2023:11.10.3 SR5–6)` holds U+00A7 and U+2013). `WiseOwl.Cobol.Runtime.IO.StandardStreams.EnsureUtf8()` is
the ONE place that rule is written, and BOTH process entries call it: `Program.Main` in the CLI before it parses an argument,
and `ProgramTable.RunModule` for a compiled program's `Main` (never a host entry such as `RunMain`, whose host owns its
console). No golden can see a violation: the corpus runner matches `.err` files on a pure-ASCII code
substring and the harness decodes every capture as UTF-8. The witness is therefore a BYTE assertion through a redirected
stream, `CliDiagnosticEncodingTests`, which drives the CLI from a console forced to cp437 on Windows and FAILS if that code
page was not actually in force (a child with no console inherits .NET's UTF-8 default and would pass on a broken build).

### 3.9 DEVLOG discipline
The migration roadmap and live state are `docs/REARCHITECTURE_PLAN.md` (section 0 is the live state, never a worklist). The
only history is `DEVLOG/`, one file per entry (§3.17.4, kb/Work PB3025): one entry per landing on main, checked by
`enqueue.py land` and CI through `python scripts/devlog.py check`. `docs/DOC_INDEX.md` names the one
canonical doc per subsystem.

### 3.10 THE VERDICT-EVIDENCE INVARIANT (the instrument gate — plan §11 A12/A12b/A12c/A12d/A12e)

> **A missing observation is not a negative observation.** Every harness in this repo produces verdicts about
> the compiler. Each of them had the same defect, and each of them had it silently: an outcome the harness
> *failed to observe* was folded into a bucket that means *the compiler did something wrong*. This section is
> the design rule that closes the class, and every gate below implements it.

**The rule.** A verdict about the compiler is produced ONLY from an observation the harness actually made.

| verdict | the evidence it requires | with nothing else |
|---|---|---|
| ACCEPT / compiled | the process exited 0 **and** the artifact it claims to have produced exists | NO-VERDICT |
| REJECT / compile failed | the process exited non-zero **and** emitted at least one diagnostic line | NO-VERDICT |
| RUN, for MATCH / DIFF | the program **ran to completion** — not killed, not timed out, not failed to launch — and a non-zero exit carries a **diagnostic**, exactly as a rejection must | NO-VERDICT |
| COMPARE, for MATCH / DIFF | output that **exists and has bytes**, and a comparison that **completed**: the normalization ran to the end and `diff` reported *same* or *different*, never *could not tell* | NO-VERDICT |
| *(no line at all)* | — | ⛔ NO-VERDICT, and LOUD: a missing verdict is a failure, never a subtraction |

⚠ **All THREE arms, not two.** The compile, run and COMPARE arms each read a non-zero exit by its evidence: a non-zero `diff` exit does not mean "not this file", and a report **byte-identical to its golden** is never scored `DIFF — REGRESSION!`. Two arms hardened and one left is this repository's most reproducible defect
shape; when a rule has arms, count them.

A NO-VERDICT is never MATCH and never REGRESSION. It is an explicit statement that the run learned nothing,
and it fails the gate as UNRESOLVED so it gets read rather than absorbed.

**Five corollaries, each earned by a defect.**

1. **Assert the POPULATION, not just the failure count.** A verdict computed from the results that *arrived*
   cannot see a program that produced none — losing one lowers MATCH and still passes. `guard-fast.sh` printed
   `=== ALL GREEN ===` at 352 MATCH against a 353 baseline exactly this way. Every iterating harness asserts
   that its results are a **partition of its declared population**: one verdict per member, no strays.
2. **Compare against a COMMITTED MANIFEST, never a remembered number.** "353 MATCH" was a fact in a document.
   The expected verdict of every NIST program is *derivable* — `tests/nist/corpus.tsv` status/golden columns
   crossed with the population — so `scripts/guard-nist-audit.sh` compares per-program and self-updates the
   moment a golden lands. It also cross-checks the manifest against what is on disk, so a golden that vanishes
   cannot quietly turn its program into an expected `NO BASELINE`.
3. **Prove the instrument can fail, and prove it fails for the right reason.** `--self-test` on the audit runs
   eleven synthetic runs each built to break exactly one check, and asserts each produces *its own named
   finding* — the first draft had two cases "passing" because an unrelated bug had already reddened the
   control. `gnucobol_differential.py` runs an **evidence control** at startup (one program that must be
   accepted, one that must be rejected *with a reason*) and refuses to score anything if this build cannot be
   told apart, because `has_evidence` would otherwise reclassify every genuine rejection as a lost result.
4. **⛔ THE POPULATION A CLAIM IS ABOUT MUST BE THE POPULATION THE INSTRUMENT OPENED — and two instruments
   answering about "the corpus" must not each define it**. Corollary 1 makes a harness assert
   its OWN declared population; it says nothing about whether that declaration matches the corpus the claim is
   written about. The differential defined its 1,323 cases inline in a `ProcessPoolExecutor` worker, so every
   reachability sweep had to re-invent the same noun and re-invented it as `find … -name '*.cob'` — which
   returns **two files** over a tree whose programs are `AT_DATA` heredocs inside `.at` wrappers. Two waves
   therefore proved a shape absent from a corpus the gate then found it in, twice. The rule: **one executable
   definition of a population, called by every reader**, a per-population count PRINTED on every run so a
   contribution of two files cannot be reported as a corpus, and a drift test binding the readers together.
   And a population that cannot be measured is not a population of zero — `corpus_sweep.py` REFUSES to report
   hit counts when its population check fails, because the clean zero from a reader that opened nothing is
   indistinguishable from evidence of absence.
5. **⛔ THE COMPARISON IS AN OBSERVATION TOO — and the plumbing that carries it must not be able to lose data
   silently**. Corollaries 1–4 are about the SUBJECT (did the program run, was the population
   whole). This one is about the INSTRUMENT'S OWN WIRING. The NIST guards compared with
   `diff <(normalize golden) <(normalize actual)`, so both sides arrived over a `/dev/fd/N` process
   substitution. A short delivery there is **indistinguishable from a difference**: `diff` prints nothing on
   stderr and reports *different* over input that is identical. Measured: the compare alone, hammered 3000×
   at `-P32` with nothing else running, never failed; the same loop under the battery's concurrent `dotnet`
   load failed **1 in 640**, and battery #43 lost that coin flip at 1 in 376. The rule: **a verdict-bearing
   comparison reads REAL FILES whose writes have completed**, checks the normalization's own exit status, and
   distinguishes the comparator's *"different"* (exit 1) from its *"could not tell"* (anything else). Detecting
   the loss is not enough — remove the mechanism that can lose it, and keep a drift test so it cannot come back
   (`guard-verify.sh` fails on any `diff <(…)` / `comm … <(…)` in a verdict path). The same reasoning retired
   the last one in `guard-fast.sh`'s lost-result computation, where a short read would have shrunk the set of
   programs to re-observe.

**Where it is implemented.**

| site | what it does now |
|---|---|
| `tests/_shared/ProcessObserver.cs` | **THE one child-process observer.** It replaced seven copies of "start `dotnet`, wait N s, return whatever came back". A run that does not complete raises `HarnessNonObservationException` and never returns partial output for a caller to compare. It retries **once, serialized**, first: that re-attempts a measurement that did not complete, not a failed assertion. A process a test holds open (`tests/_shared/LiveProcess.cs`, a file-lock holder) is started by the same rule: `LiveProcess.StartExpecting` takes its first stdout line, printed before the test sent it anything, and a first line that does not come within the unit kills it and starts it once more under the observer's retry gate; a second miss is the non-observation, and every live non-observation names its tree's processor time and live processes and the host's load (a holder that answers in under half a second alone was silent for the whole unit under three gate hosts). A tree killed at its budget has not necessarily ended: the wait after the kill is read, a process of the tree still alive makes the attempt `ProcessOutcome.SurvivedKill` (every survivor named in the detail and carried held, a handle or an id with its start time, never a bare id), and the retry waits for them on that hold (`SurvivorWaitMs`) before it restores the run directory, or raises the non-observation naming them. A tree that ended with its output still open `DrainWaitMs` (5 s) later, a process outside it holding a pipe, is `ProcessOutcome.OutputHeld`, a non-observation naming the pipe's holders. A caller that runs a PROGRAM in a directory names it (`runDirectory:`), and the retry starts from the state that directory had before the first attempt (`RunDirectoryState`; a larger file the killed attempt changed makes the retry a non-observation, never a measurement over another input). `EveryRunOfACompiledProgram_NamesItsRunDirectory` keeps every `dotnet <dll>` call site on it. **The budget is a rule over the WORK, never one fixed number** (`tests/_shared/ObservationBudget.cs`): one harness unit (120 s, `WISEOWL_COBOL_RUN_TIMEOUT_MS`) for the observed process plus one per serial round of the child processes it runs, `1 + ceil(children / parallel)` units. A program that waits on its own clock by design states the wait, which is ADDED to the units and never multiplied (`ObservationBudget.OneProcessWaiting`): CCVS CM102M's three 30-second ACCEPT FROM TIME delays (90 s) are now part of its budget, which is a budget that says what the program does, not an explanation of why it was killed at 120 s on GitHub's Windows runners: that stall (31 s of CPU, then off the processor on an idle host) is UNEXPLAINED and open. A timeout reports the budget, the work it covered, the tree's processor time and live processes, the host's load across the attempt and the durable-flush time of its run volume (`HostLoad.Describe`, `HostLoad.DurableFlushLine`: CM102M makes 544 durable device flushes, so a slow volume stalls it off the processor), so load is told from a hang and a hang from a slow disk (a hypothesis for CM102M, not yet read off a runner). What a killed process had written by then goes to the observation log as one `KILLED-TAIL` record, the last 40 non-blank lines of each stream, a line over 400 characters cut to its END, with each stream's character and line counts (`ProcessObserver.KilledTail`; both streams are drained into buffers the timeout reads while the child still runs, each on a thread of its own (`tests/_shared/StreamPump.cs`, THE way the harness reads a child's stream; `LiveProcess` and every test that starts a process use it, never a thread-pool read, which a test host's blocked pool can stall until the child hangs in a full pipe)), never to the caller: a hung build's tail names the target it stood in. BEFORE the kill, the timeout arm also captures WHERE the child waits (`tests/_shared/HungChildStacks.cs`): every managed thread's stack of every process of the child's tree (the tree's members, `ChildTree.Live`, so a grandchild whose parent has exited is read with the root; on Linux, Yama's ptrace scope 1 lets the host read only its own descendants, and an orphan the kernel has given to another parent is named with the reason it was not read), read through ClrMD (`Microsoft.Diagnostics.Runtime`, the one package the linked `_shared` sources add) into a `hung-stacks-<pid>-<tick>.txt` (the first member's id) beside the observation log, bounded in time (`CaptureBudgetMs`), frames and file size, named with its top frames in a `KILLED-STACKS` record and in the observation's detail; a capture that fails says so in that line and never hides the timeout. Every retry and non-observation is appended to `WISEOWL_COBOL_HARNESS_LOG`, which the gate (`gate.py`'s `leg_env`), every CI test step (`scripts/test_linux_gate.py`) and the Linux reproduction tool point into their results directory; CI uploads it with the TRX, so the rate is measurable and a CI non-observation is readable afterwards. **Every child is the root of a tree of its own** (`tests/_shared/ChildTree.cs`, the one launcher this observer and `LiveProcess` start through, which also adopts the Windows pseudoconsole's child `WindowsPseudoConsole` starts suspended; `DESIGN-landing-pipeline.md` §3.3): on Windows a kill-on-close job of its own that the child enters before its first instruction (started suspended, assigned, resumed) and whose one handle is the host's, so a child that makes a job of its own is still in it and the host's death, however it comes, kills the tree; on Linux what `/proc` reads: the group the child leads, every process whose environment carries the tree's mark (`JobMark`, the scripts' process job's `WISEOWL_PROCESS_JOBS`) and every descendant of a member, so a member in a session of its own is still in it. The observer measures, kills and waits for the tree, and a file read after it (`tests/_shared/HeldFile.cs`) that another process still holds is a non-observation naming the holder. A dead host takes no tree with it on Linux, by decision. |
| `tests/_shared/CiWorkflow.cs` (`CiWorkflowDriftTests`) | **THE one reader of a CI workflow's shape**: the jobs under the top-level `jobs:` key, each job's `steps:` list, each step's own keys (`Value("uses")`, `Value("continue-on-error")`, `Input("overwrite")` for a `with:` input) and the comments. **A comment or blank line belongs to what follows it**: a banner above a job documents that job. A shape the line reader cannot read (no `jobs:`, a job with no id, a flow-style `steps:`) raises `InvalidDataException`, never an empty answer. `CiWorkflowDriftTests` holds its arms on a fixture workflow and sweeps `tests/` for a job-key regex, a `jobs:` anchor or a hand-found `steps:` key of any other file. |
| `ProcessObservationDriftTests` | Keeps the extraction collapsed (the `TestRepoDriftTests` pattern): no test source may start a process under its own bounded wait. Plus five behavioural facts, including "a process that never finishes RAISES instead of returning empty output" and "`Observe` reports a timeout with an **empty** stdout" — if that ever returns content, the defect is back. |
| `scripts/guard-nist-audit.sh` | The population + manifest + expectation audit, consumed by the guard so the rule is written once. A plain `divergent` row expects `MATCH` and a `TERMINATES` row expects `TERMINATES <EC>`, the second set asked of `guard-population.sh`; a verdict word it does not know (the retired `LEGACY DIVERGENT` included) is an UNRECOGNIZED finding. `--self-test` proves all sixteen checks can fail, including the two `divergent` arms and the five TERMINATES arms. `guard-fast.sh` runs it, with `guard-population.sh --self-test` and `guard-verify.sh --self-test`, before every guard run. |
| `scripts/guard-compiler.sh` | ⭐ **THE one answer to "which compiler is this gate measuring?"**: `cobol`. `guard_assert_compiler_identity` reads the resolved CLI's own `.deps.json` and REFUSES to run when the closure does not contain `WiseOwl.Cobol.Compiler`. Earned by the guards hard-coding the legacy CLI, so `guard NIST: 353 MATCH` measured the ORACLE for the whole rearchitecture and battery #58's NC215A wrong answer was invisible to it. `--self-test` (discovered by `scripts/self_tests.py`, and run by `guard-verify.sh` too) proves the refusal fires on synthetic manifests. |
| `scripts/guard-compile.sh` | The compile invocation for one NIST program, written once (`cobol` needs `--nist NAME` because its parser binds the next token). Called by the guard's parallel compile and its serial re-observation retry, two call sites that would otherwise each have had to be kept in step by hand. |
| `scripts/guard-verdict.sh` | ⭐ **THE evidence rules for the NIST guard, written ONCE and sourced by its one program runner** (`feedback_one_rule_one_place`). `guard_compile_verdict` (compile arm), `guard_output_verdict` (run + compare arms: normalization, candidate resolution, the FAIL*/footer rules, the verdict), `guard_preserve` (keep a non-MATCH's evidence). It reports through `GUARD_VERDICT` / `GUARD_CLASS` (`match` · `regression` · `no-verdict`) so each caller keeps its own recording and counting, and every function is option-local (`local -`) and returns 0: a scoring routine that can abort a `set -e` caller is not a scoring routine. **The comparison materializes both normalized sides into real files** — corollary 5 — and reads `diff`'s exit status explicitly. |
| `scripts/guard-baselines.sh` | ⭐ **THE baseline-cleanliness audit, written ONCE and called by the guard** (`feedback_one_rule_one_place`). Empty / `FAIL*` / non-zero-footer baselines are refused, unless the program is declared `CCVS-DEFECT` in `tests/nist/corpus.tsv` — the same declaration, read from the same file, that `CorpusManifestTests.GoldensCarryingACcvsFailure_AreExactlyTheDeclaredCcvsDefects` states as a set equality. The complement is audited here too (a declaration with nothing to describe is a defect). Exits with the FAILURE COUNT, so each caller keeps its own aggregation. |
| `scripts/guard-run-group.sh` | ⭐ **The ONE runner of NIST programs**: each named program in its own clean `mktemp` directory after exactly its declared predecessors. A serial twin, `scripts/guard.sh`, carried a COPY of the rules "kept character-for-character in step" by prose — which had already drifted (one `normalize()` had a `[ -f ]` guard, the other did not) and kept both copies of the compare-arm hole — and ran every program in ONE shared directory, so IX115A graded over the `tf024.txt` IX114A fenced; it is retired, and `guard-verify.sh` fails on any other guard script that runs a NIST program. Compile diagnostics are captured (`<TEST>.compile.log` + `.compile.rc`) instead of `/dev/null`; the run is bounded by `timeout` and its exit status kept instead of `\|\| true`; **any non-MATCH's report, streams and both normalized sides are copied into a run-scoped forensic directory** before the program's dir dies with it (attributing battery #43 cost hours because that directory was already gone). |
| `scripts/guard-fast.sh` | THE NIST guard. Runner stderr captured instead of discarded (a runner could die and take its verdicts with it in silence); the audit gates `ALL GREEN`. ⛔ **FULL FAN-OUT IS KEPT AND THE LOST OBSERVATIONS ARE RE-TAKEN INSTEAD** — capping `-P` would pay for the damage on every run to protect against something the evidence rules now DETECT. Contention cannot corrupt a verdict, only lose one, so step 3b re-runs serially just the lost programs and the members that declare one of them as a predecessor. See this table's isolation row below. |
| `scripts/guard-fast.sh` isolation | ⭐ **Every program is its own job**: its runner gives it a clean directory and runs its DECLARED predecessors (`corpus.tsv` `chain-preds`) there first, so no grouping and no order carries a chain, and a non-predecessor cannot touch a consumer's file at all. It replaced the chain graph's connected components (332 groups over 376 programs, each serial in one directory), which had replaced a hand-written "these six suites run serially" list. Justified by evidence, not guessed: `NistDifferentialTests` runs every asserted program in a per-program directory with only its declared predecessors and is green. A missing predecessor edge shows as a consumer DIFF, never a false green. The leg is throughput-bound on `dotnet` cold-start, not tail-bound; the isolation is kept for correctness and to retire a hand-maintained list, not for speed. |
| `scripts/guard-verify.sh` | `--self-test`, discovered by `scripts/self_tests.py` (every gate and CI's audits) and run again by `guard-fast.sh` before it measures. **The evidence-rule witnesses** — synthetic runs through the REAL `guard-run-group.sh` over a fake repo root with `dotnet`/`diff` shims on `PATH` and a fake `corpus.tsv`, one rule per case, no corpus and no compiler: absent report → NO-VERDICT, 0-byte report → NO-VERDICT, `diff` forced to exit 2 → NO-VERDICT, `rc≠0` with empty stderr → NO-VERDICT, **a genuinely wrong report → REGRESSION** and `rc≠0` *with* a reason → REGRESSION (the discriminators, without which the fix could turn every regression into a NO-VERDICT and look green), plus the compile arm, the FAIL*/footer rules, the written-files and termination arms, the forensics, **the run directory** (a consumer is not corrupted by a non-predecessor that wrote its file, and gets its declared predecessor's file when run alone — both red against a shared-directory runner — with a discriminator proving the consumer needs the file) and the structural checks (no process substitution in a verdict path; one copy of the rules; one runner of NIST programs). Re-run them against an old runner with `GUARD_GROUP_RUNNER=<old copy>`. |
| `scripts/gnucobol_differential.py` | A rejection needs a non-zero exit **and** a diagnostic; an acceptance needs the artifact. Evidence-free compiles are retried once and then bucketed `NO_COMPILER_EVIDENCE`, which counts as a harness failure and is **named for re-run**, never folded into a divergence bucket. Its population is not its own: it filters with `gnucobol_extract.differential_cases()` before dispatch, so `len(payload)` IS `cases run` and the corpus has one definition. |
| `scripts/gnucobol_extract.py` | **THE external-corpus population, as an API** — `primary_source` (the one "is this a case" predicate, returning the `(member, compile-check)` pair the caller actually needs so nothing re-derives half of it), `differential_cases` (the 1,323), `iter_programs` (the 1,611 COBOL members, what a sweep must read). Both readers call it; there is no second place to define the corpus. |
| `scripts/corpus_sweep.py` | The reachability instrument and its lock. The sweep prints a per-population census on EVERY run and refuses to report hit counts when its population check fails. Its `--self-test` asserts the sweep's live external population equals the differential's COMMITTED per-case baseline — two independently produced numbers, so agreement is evidence — obtaining the corpus through `external_corpus.ensure` first. The check was **proved failing first**, driven against the old `*.cob` reader, where it reported `{"external": 2, "baseline": 1323, "state": "drift"}`; the self-test's emptied-extraction arm keeps that red permanently reachable, and its census arms run on a planted tree. An absent corpus is a LOUD failure, never a skip. |
| `scripts/fetch-gnucobol-tests.ps1` | **THE fetch the population gate depends on, and a gate in its own right**. Extraction lands in a STAGING directory and is swapped in only after tar succeeded **and** the payload was verified (nothing is deleted before its replacement exists); the archive is named RELATIVE to its own directory, which neither GNU tar nor bsdtar misreads (⛔ `--force-local` is the wrong repair: bsdtar rejects it); and the tar is chosen by ATTEMPTING the work down an ordered candidate list rather than by trusting `Get-Command` (Git-for-Windows' GNU tar cannot read a `.tar.xz`). Every failure prints one `FETCH FAILED: <cause>` line and exits non-zero, and `build-local.{ps1,sh}` both surface it: the gate goes RED with `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. `-SelfTest` drives the REAL `Invoke-CorpusExtraction` over a synthetic `.tar.xz`, failure branches included, and `scripts/external_corpus.py --self-test` runs it and reads its named check lines. |
| `scripts/external_corpus.py` | **THE one rule for obtaining the corpus in a tree**: present when `tests/external/gnucobol/tests/testsuite.src` exists, otherwise the fetch script runs there, and a fetch that exits non-zero, exits 0 with no corpus or cannot start is ONE named red, `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. The gate driver (`Host.fetch_corpus`), `battery.sh` (phase −½, before the Unit leg and the differential), `record_impact_map.py`, `linux-gate.sh` and the cloud session hook all apply it; battery #89 read NOT GREEN at a green tree because `battery.sh` alone had no fetch. Its `--self-test` drives every arm (`corpus_sweep.py --self-test` holds them declared), runs the fetch's `-SelfTest`, refuses a `--force-local` tar invocation and keeps any other script under `scripts/` from naming the fetch script; CI's two fetch steps are the recorded exception (a fresh checkout never holds the corpus, and the step's exit status is the red). |

**What this does not claim.** The invariant makes a false GREEN and a false RED *visible*; it does not by itself
prove the battery is deterministic. That is the measurement A12/A12d asks for, and it is recorded in plan §11
beside the row, not here.

### 3.11 TEST-COLLECTION PARALLELISM — the partitioned-theory mechanism (plan §11 A13)

> **A test CLASS is a scheduling unit, not just a namespace.** xUnit 2.9.2 parallelizes at TEST-COLLECTION granularity and
> by default **each test class is one collection**, so every test in a class, every row of a `[Theory]` included, runs
> SERIALLY ON ONE THREAD. A fat class caps an assembly's whole wall clock, and nothing in the normal output says so.

**The instrument.** `scripts/profile-test-parallelism.py <run.trx>` reads a trx and prints, per class, `tests / sum(s) /
span(s)` plus the assembly's average concurrency. Read the two time columns together: `sum ≈ span` means the class ran
serially and is a splitting candidate; `span << sum` means it was already spread across threads.

**The mechanism** — `tests/_shared/TestPartitioning.cs`, linked into every project under `tests/`. xUnit v2 offers two levers
and only one can split: `[Collection]` MERGES classes, so it never divides one. The naive class split duplicates the test
bodies, which is how a split rots, so the tests live ONCE in an abstract generic base and each partition is one line:

```csharp
public abstract class FamilyTestsBase<TSlot> where TSlot : ITestPartitionSlot
{
    public const int Partitions = 12;                     // read by the drift audit

    [PartitionedRowSource(nameof(Rows))]                  // the UNPARTITIONED set
    public static IEnumerable<object[]> AllRows() => …;

    public static IEnumerable<object[]> Rows() => TestPartitioning.SliceRows<TSlot>(AllRows(), Partitions);

    [Theory][MemberData(nameof(Rows))] public void TheTest(…) { … }   // written once
}

public sealed class FamilyTests_P0 : FamilyTestsBase<Slot0>;          // one line per collection
```

Row `i` belongs to slot `i % Partitions` — a STRIDE, not a contiguous block, because theory rows are ordered by construct or
program name and adjacent rows have correlated cost. ⭐ **Why it works:** static members of a CLOSED generic type are
per-type-argument, and xUnit resolves `[MemberData]` against `testMethod.DeclaringType`, which for a method inherited from
`FamilyTestsBase<Slot3>` is the *closed* type (proved with a standalone probe on xunit 2.9.2 / runner 2.8.2: 3 partitions
over 9 rows gave 9 tests; open-type resolution would have given 27 tests and 18 failures).

**⛔ The invariant, and its gate.** A partitioned family FAILS OPEN: delete one partition class and the rows it owned are
never run, with no error and a smaller, plausible test count. `TestPartitionAudit`, run per assembly by
`TestPartitionCoverageDriftTests`, closes that. It is SHAPE-DRIVEN, not registered: it finds every family by structure (a
top-level, author-written, abstract generic base with one type parameter constrained to `ITestPartitionSlot`), so a NEW
family is covered the moment it is written. Five checks, one per way a family loses rows silently or rebuilds the serial
pole it exists to remove:

| check | what it catches |
|---|---|
| the row source yields NOTHING | every check below would compare an empty union against an empty source and report green |
| slot indices ≠ {0 … `Partitions`−1} | a deleted, duplicated or mis-slotted partition class |
| an EMPTY partition over a non-empty source | more partitions declared than the source can fill, which the union check cannot see |
| a partition outside its even SHARE (⌊rows/P⌋ or ⌈rows/P⌉) | a sliced member that filters by something other than the stride, so one partition grows into the family's pole while the union still covers every row once |
| union of the partitions ≠ the source as a MULTISET | rows dropped or double-run, each named in the failure |

Plus a ladder check, once and centrally: `Slot9.Index => 8` would put two classes in one partition and corrupt EVERY family.
Roslyn emits a nested `<>O` delegate-cache class inside any generic type that caches a lambda, and a nested type inherits its
enclosing type's generic parameter with its constraints, so the audit skips compiler-generated nested types.

**⭐ How many partitions: the host's parallelism, never the row total.** A partition's time is its family's
time over `Partitions` (P), and the leg's ideal wall is the leg's time over the host's T workers, so a partition stays under
that wall while **P ≥ T × (the family's share of the leg's work)**. Neither side moves when a family grows with the leg. A
family's `Partitions` is therefore chosen from the gate host's parallelism and the family's share, kept at its measured
floor by a drift test (`ConformancePartitioningDriftTests`: a floor of 24 for the conformance suite, 16 for the runner-drift comparison, 8 for the optional-word sweep), and re-measured when the host or the shares change, never raised because rows were added.
**The CI shard is a host too**: a merge-group shard runs a 1/N deal of the population on a runner of T
processors, so its ideal wall is the population's time over N × T, and a partition stays under it while **P ≥ N × T × (the
family's share of the population)**; the floor is the larger of the two hosts'. The runner-drift comparison at 8 partitions
broke this (a third of the work, 8 shards of 4 processors: floor 11), and each partition was its shard's Conformance wall. No test bounds
the rows a partition holds: an absolute bound guarded nothing the floor and the share check do not, and it turned every
golden-adding branch red once the suite crossed it.
- **A row is the smallest unit of work the theory can judge alone.** The share check balances rows, so it balances time only
  when rows cost about the same: the optional-word sweep's row is one SPELLING, not a whole format (a format of seven
  optional words is 128 compiles, 41–59 s).
- **The partition classes are written, not generated.** The count changes only with the host, and the suite's rows exist
  only at test time (`SuiteManifest` runs `generate.py` in the test process), while xUnit v2 makes a collection of a
  compile-time class.

#### 3.11.1 What is partitioned
| family | `Partitions` | notes |
|---|---|---|
| `VersionMatrixTests_P0 … _P11` | 12 | the continuity cells, once the lexer lock was removed (§3.14.5) |
| `NistDifferentialTests_P0 … _P5` | 6 | the 364 asserted programs |
| `ConformanceSuiteTests_P0 … _P31` | 32 | one partition per processor of the 32-way gate host, held above its floor of 24 |
| `OptionalWordSubsetDriftTests_P0 … _P7` | 8 | each an eighth of the SPELLINGS |
| `StorageFormNistEquivalenceTests_P0 … _P15` | 16 | slice-`[Fact]`s of the corpus |
| `BothRunnersVerdictDriftTests_P0 … _P31` | 32 | Linux leg only in the merge group (§1.4, kb/Work PB6591); a REPLAY: `run.py` once per edition its share names, judging the in-process runner's recorded observations through a hook of the WiseOwl adapter, so it starts no program and no `cobol` but one warm compile worker for the 85 compiles the real command makes with its default listing (the in-process judgement of a test is made once per host and shared with `ConformanceSuiteTests`, `JudgedSuite`); the real two-process path runs on a sample that walks every stratum within 64 first-parent commits (`BothRunnersRealCommandDriftTests`, every leg); suites generated once per test host (`SuiteManifest.Generated`); 32 since the suite reached 1,696 in-suite tests, when an eighth was 405-759 s and each was its CI shard's Conformance wall, the merge group's critical path; held above its floor of 16; a share's wall follows how many shares its shard runs at once, so the Linux leg's 16 shards hold two each; every process its run.py starts holds a slot of the host-wide child budget (§3.11.3) |
| `RunUnitFileLockPairDriftTests_P0 … _P7` | 8 | 768 (sharing × open mode) pairs, 96 each |

Four serial classes have no row set to slice (their cases are different programs), so they are split into classes along the
cases themselves over one abstract harness holding the helpers: the keyed-store witnesses, 
`CommitRollbackRuntimeHarness`, `SequentialCommitControlHarness` and the `UsageInheritance` equivalence. The cut is made by
cost; a case added to a class grows that class alone, and a class that outgrows its share is split again at a test boundary.
Whole-corpus assertions stay OFF the partitioned base and run ONCE (`VersionMatrixTests`' catalogue facts, the
alternative-sign-convention test, `BothRunners_RunExactlyTheSameTests`): an inherited `[Fact]` would run N times. A sliced
sweep keeps a POPULATION assertion per partition (its proportional share rounded UP), so a partition that silently stopped
binding goes RED instead of green-and-empty (§3.10 corollary 1).

**Per-row parallelism was measured against the partitions and not adopted**. On the
shared host the arm that collapsed the suite into one class under `Meziantou.Xunit.ParallelTestFramework` led by about 12 %
(p = 0.07); on a host reserved overnight, with the gate cap at 1, six alternated rounds measured 133.2 s (partitions, sd 5.8)
against 129.7 s (per-row, sd 4.0), 2.6 % and inside the noise: the shared host's lead was contention. Its four costs, each
witnessed, are what any future proposal must answer: (1) under xunit 2.9.2's default algorithm it is unbounded (1,720
threads in the first run; it needs `parallelAlgorithm: aggressive` to keep the cap); (2) it names its own
`[assembly: Xunit.TestFramework]`, and an assembly names exactly one (`GateTestFramework`, §3.14.3); (3) it schedules the long
pole last (the runner-drift comparison queued behind thousands of rows); (4) it removes the bound on a heavy family (three
NIST rows of one partition ran together at 52–56 s each against 12–24 s). The remaining levers reduce the WORK (§3.12).

#### 3.11.2 ⛔ Filters must key on the METHOD, never on `Class.Method`
A partition class is `VersionMatrixTests_P0`, so `FullyQualifiedName~VersionMatrixTests` still selects it, but
`~VersionMatrixTests.Cobol85Program_…` can never match `VersionMatrixTests_P0.Cobol85Program_…`, and **vstest answers a filter
that matches nothing with a SILENT GREEN**. A filter that must survive a re-partition keys on the method name alone, which is
unique in the tree (INV-1-strong's `~NistProgram_MatchesGolden` is one); the population check (§3.14.4) catches this class of
error for every whole-assembly run.

### 3.11.3 THE HOST-WIDE CHILD BUDGET — one semaphore over every child process

**The defect it closes.** The partitions of §3.11 run side by side, and the runner-drift comparison's 32 partitions each started
`conformance-suite/harness/run.py` with `--jobs min(ProcessorCount/2, 8)`. Measured: ONE Conformance test host ran 31
run.py processes, 203 `cobol.exe` on 32 processors, at 100% CPU, and a second gate on the host doubled it. Past the processor count
more processes add JIT, context switches and memory pressure, not throughput, and the load turned unrelated cases into
non-observations. A parallelism sized per partition, per test host or per gate is a multiplication nobody states.

**The mechanism: one counting semaphore per machine, sized to the host's budget.** `ChildSlots` (`scripts/pipeline/capacity.py`) and its C#
twin `ChildSlotPool` (`tests/_shared/ChildSlotPool.cs`) share one lock-file protocol, extending the gate cap's primitives (§3.14.6):
slot `k` is `<git common dir>/cobol-gate-slots/child-slots/<k>.lock`, held by an exclusive OS lock on the one byte at offset 2^30
(`LockFile` on Windows; `fcntl` `F_SETLK` on Linux, the primitive both .NET's `FileStream.Lock` and Python's `fcntl.lockf` are), the
holder's label at the start of the file. The OS drops a lock when its holder dies, so a crashed holder frees its slot and no pid is
guessed at. The cap is the directory's `cap` file when it holds a positive integer (a malformed one is an error), else the
processors; the governor writes that file as the host's budget, the processors less the owner's reserve, when it has none
(`capacity.ensure_child_cap`, called by `capacity.govern`; DESIGN-pipeline.md section 5.6), so every holder in either language
reads one cap (`WISEOWL_COBOL_CHILD_SLOT_DIR` names a throwaway directory for a test). It is NOT the gate pool: that pool counts whole
gates (3), orders them by ticket and class and admits them by commit; this one counts processes, has no queue (a waiter polls in
index order with jitter), no admission and no job binding, so the gate pool's machinery is reused where it is the same job (the lock
primitives, the slot directory, the status listing) and left out where it is not. `python scripts/pipeline/capacity.py status` lists the
held child slots; `capacity.py child-run -- <command>` holds one around a command.

**Who holds a slot.** Only a LEAF, for its life: run.py's `execute` (one per compiler or program process) and the C#
`ProcessObserver.Observe` of every budget but a supervisor's. A SUPERVISOR holds none (`ObservationBudget.ForSlotHolders`: run.py
under `PythonInstrument`), or 32 supervisors would hold all 32 slots and starve their own children; because no holder ever waits
for a slot while holding one, the pool cannot deadlock. A process with children of its own that do not draw slots (a build's nodes,
`ObservationBudget.ForChildren`) is one leaf and holds one slot. `Environment.ProcessorCount` therefore sizes the pool once, here;
`ChildBudgetDriftTests` refuses any other test source that reads it, or hands a runner a `--jobs`, without a stated reason
(`child-budget-exempt: <why>`: threads that start no child), and refuses a run.py observed any way but as a supervisor of slot
holders. `--jobs` is a ceiling on one run.py's THREADS and sizes nothing else: 32 partitions of eight threads start at most
the processor count of processes.

**The clock starts when the child holds its slot.** `acquire` returns before the process and its timeout start, so a wait is never
charged to a leaf: one program's hang costs another program nothing, and run.py's per-process hang guard (`HANG_GUARD`) runs from
`Popen`. A SUPERVISOR's budget is credited instead: its observer gives it a ledger file (`WISEOWL_COBOL_CHILD_WAIT_LEDGER`), every
wait of its children for a slot appends its milliseconds, and when the budget runs out the observer adds the ledger's sum over the
supervisor's parallelism (the waits of that many concurrent children overlap) and waits on while the allowance grows past the time
spent (`ProcessObserver.WaitForExitWithCredit`, a stepped clock in its test). The budget rule of §3.10 is unchanged: one unit for the
process and one per serial round of its children; the credit is the time spent not working.

**Measured (one gate's Conformance project: `dotnet test --no-build`, 30,235 tests, Debug, cold compile cache, the 32-processor
host at 100% CPU with other gates and agents running, so the wall times carry that noise; the peak is the count of `cobol.exe`
descendants of the test host, sampled every 300 ms).** Before (`aa2026f619`): peak **244** concurrent `cobol.exe`, wall **1,261 s**, above
32 in 107 of 376 samples. After: peak **32**, wall **1,020 s**, above 32 in 0 of 492 samples; the same 30,235 tests passed.

### 3.12 THE COMPILED-PROGRAM CACHE — reducing the WORK of a re-gate

The largest repeated work in a gate is recompiling programs when only a test changed (a probe template, a stale test-ref, a
pinned expectation): thousands of cases recompiled although no compiler or runtime bit changed.
`tests/WiseOwl.Cobol.Tests.Conformance/CompiledProgramCache.cs` makes a re-gate reuse every compiled program. **A hit still
RUNS the program** — runtime behaviour is what a case checks; only the compile is skipped.

**Where a case's time goes (measured first; Debug build, serial, a loaded host).** A sampled
corpus case: front end + bind ≈ 60 ms, emit + Roslyn + packaging ≈ 40 ms, the program RUN (a `dotnet` child
process) ≈ 176 ms. A sampled NIST case: front end + bind ≈ 634 ms, emit + Roslyn ≈ 98 ms, run ≈ 203 ms. So
**Roslyn emit is NOT the dominant cost — the COBOL front end is**, and the cache is sized to skip the WHOLE compile
(front end, bind, emit), not only the backend. The run is irreducible; it bounds what a cache can recover.

**The key is complete, by construction and by test.** A cache that omits one compiler input returns a stale
program — a green verdict about code that does not exist — so the key is everything the output depends on:

| axis | how it is keyed | proof (`CompiledProgramCacheDriftTests`) |
|---|---|---|
| the compiler's own bits | SHA-256 of every non-framework assembly in `WiseOwl.Cobol.Compiler`'s reference closure (compiler, front end, editions, runtime, Roslyn, ANTLR) and of the runtime every program is compiled against and deployed with (`AssemblyPackager.RuntimePath`, the ReadyToRun image of §3.16, which is not the assembly loaded in-process) + the exact shared-framework build + culture + working directory (`CompiledProgramCache.ToolFiles`) | a byte flipped in one closure assembly, and in the deployed runtime, changes the fingerprint; every loaded `WiseOwl.Cobol.*` product assembly is in the closure |
| every compile option | **reflection** over `CompilerDriver.Options`, rendered per TYPE; an unknown type THROWS | every property is flipped by type-derived value and must change the key — an option added tomorrow is covered with no edit |
| the source | its full path and its content hash | an edit misses; the same text at another path misses |
| copybooks, probes, environment | the compiler's OWN record, `CompilerDriver.Result.Inputs` (below), re-verified on every lookup | an edited copybook misses; a copybook that newly SHADOWS the one found misses; a `>>DEFINE … PARAMETER` variable set/changed misses |
| the clock | never keyed — a compilation that read it (WHEN-COMPILED) is **never stored** | the WHEN-COMPILED program misses every time; a program without it never reads the clock |
| the output DIRECTORY | deliberately NOT keyed (only the output file name) | the same programs compiled cold into two directories agree byte-for-byte in every output file, diagnostic and warning |

**`CompilationInputs` — the compiler states its own inputs.** The one structural change to the product: every
AMBIENT read a compilation makes — the source and copybook reads, every copybook-search probe (including the ones
that found nothing — an absent answer is an input), the NIST default-library probe, a directive's environment
variable, the WHEN-COMPILED clock — goes through `src/WiseOwl.Cobol.Frontend/Common/CompilationInputs.cs`, which
performs the read AND records it; `CompilerDriver.Result.Inputs` carries the record and `Result.OutputFiles` every
file the compile wrote (the backend and the packager report their own writes). That is the dependency list any
incremental build needs (the `gcc -MD` shape), not a test-only affordance; the cache re-derives nothing. The
WHEN-COMPILED stamp is captured LAZILY (still once per compilation), so only a compilation that renders it depends on
the clock. Two source-form drift tests keep "complete" true: an ambient-read API anywhere in
`WiseOwl.Cobol.Compiler`/`Frontend`/`Editions` outside `CompilationInputs.cs` is red unless its line says why it is not
a compilation input (the compiler's own deployment, its own output), and the compiler may expose no public mutable
static. A third keeps the SCOPE true: the one direct `CompilerDriver.Compile` in the Conformance assembly is
`CompiledProgramCache.CompileCold`.

**What is not keyed, and why that is safe.** Roslyn compiles a program against the host's trusted-platform set,
which in a test host includes the TEST assemblies — deliberately unkeyed, or a test-only fix could never hit. The
only way one could shape the output is by the program BINDING to it, which would appear as an assembly reference;
the cache reads the produced assembly's reference table and refuses to store a program that references anything
outside the keyed closure or the framework. A backend failure is never stored. Runtime-library code the compiler
calls at compile time is covered by the closure hash (its bits) — its own ambient reads are run-time behaviour by
construction and are not scanned; a compile-time call into one would be a defect the ambient scan does not see.

**Stable source paths.** A harness that wrote its program into a fresh random directory had a different
`SourcePath` — a different key — every run. `CompiledProgramCache.StageSource(plannedPath, text)` places the text
at a CONTENT-addressed path (`<store>/src/<hash>/<name>`), alone in its directory, so the same text compiles to the
same key every run; the run directory stays per-case. With the cache OFF it writes to `plannedPath` exactly as
before, so a cold run keeps the historical layout.

**Store, concurrency, eviction.** Default store `.cache/compiled-programs/` under the worktree root (git-ignored):
parallel worktrees never share one, and a removed worktree takes its store with it (`WISEOWL_COBOL_COMPILE_CACHE_DIR`
relocates it). Entries (`entries/<key>.json`) name content-addressed, Brotli-compressed blobs (`blobs/<sha>`). The
1.8 MB runtime every program deploys is not stored at all: an entry names it with no blob, and a hit deploys it beside the
program by the compiler's own rule (`AssemblyPackager.DeployRuntime`: left alone when the file there already is this
runtime, else a copy renamed over it; never a hard link), which the key covers because it hashes the runtime's bytes
(`RuntimePath` is one of the tool files, cache format 7). Every write is temp-file-then-rename, so parallel test
collections and parallel test hosts only ever see whole files, and every READ of a placed file shares write and delete (`CompilationInputs.ReadShared`, the ONE such read: the compiler's, and the store's key, verify and store reads call it): a rename's handle still holds the file with delete access for a moment after its name is visible, and a read sharing read alone was refused then (1,498 of 3,000 reads right after a move); a torn or evicted entry is a MISS, never an error —
correctness never depends on the cache. Once per test process, under an exclusive lock file, a store over its cap
(`WISEOWL_COBOL_COMPILE_CACHE_MAX_MB`, default 4096) drops its least-recently-used half and every blob no survivor
names (blobs younger than ten minutes are spared for a concurrent writer), and staged sources untouched for a week
go. Each process appends its hit/miss tally to `stats.log`.

**The switch.** `WISEOWL_COBOL_COMPILE_CACHE=off` disables it, `=on` forces it. Unset, it is ON for local gates
(`build-local`) and OFF under CI (`CI` set — GitHub Actions always sets it); `scripts/battery.sh`
exports `off`, so **the battery and CI run COLD** (the owner may decide otherwise).

**Measured** — the whole Conformance assembly, 7,951 cases, three back-to-back runs on one unchanged
tree at `BelowNormal` on the shared 32-core host: **cold, cache off: 22 m 53 s**; **first run, cache on and empty: 21 m 31 s**
(the store's overhead is inside the noise); **re-gate, warm, no product change: 1 m 27 s** (13,133 hits, 27 misses: the 6
WHEN-COMPILED programs and the few harnesses whose sources live in a per-case random directory). The compile, not the run, was
the wall-clock pole under full parallel load. The whole store was 49 MB.

**⛔ A Debug build must not depend on the commit it was built at.** The SDK stamps the commit into every assembly
(`AssemblyInformationalVersion` "1.0.0+&lt;sha&gt;", and the Source Link map whose PDB checksum the assembly embeds), so a
test-only COMMIT would change every compiler bit, miss every case and recompile every project. `Directory.Build.props` therefore
sets `EnableSourceControlManagerQueries=false` (and drops the revision suffix) for **Debug only**; Release, the shipped build,
keeps its stamp. `ADebugBuild_DoesNotStampTheCommit` pins it on the built bits. Re-measured on the real flow (populate at one
commit, a TEST-ONLY commit, rebuild, whole assembly): build 5 s + 1 m 18 s, 13,133 hits / 27 misses, 7,952 green.

### 3.13 THE POPULATION IS THE SELECTION — the gate runs every case

**The decision.** Owner decision 1: the local gate runs the WHOLE Windows
population for a change a test can read, not its own tests and not a plan's leg 1. The arithmetic behind it
(PIPELINE-REVIEW.md §3.3): A 48-verdict sample had 12 changes in 48 red outside their own tests,
and the impact map that aimed leg 1 missed five reds the population would have run (I14, I17, I25, I29, I31
of the review's incident survey). The selection machinery is gone: the order plan (`gate_plan.py`, its tiers, budgets,
collection cap and whole-tier switch), the impact map (`impacted_tests.py`, `impact_store.py`, `record_impact_map.py`,
`impact_lane.py`, `tools/impact/`, `cs_members.py`, `adopt_main.py`'s feed), the shared timings store
(`.git/cobol-gate-timings/`), the leg handshake and identity records (`GateHandshake`, `GatePlan`, `GateIdentityRecord`,
`GateNameKey`), the implementer scope `leg1|whole` and the light slot pool of `capacity.py`.

**The acceptance measurement** (one worktree's build, the
compile cache OFF so every run is cold as after a compiler change, BelowNormal, the box otherwise idle: gate slots 0
held at every start and end; evidence `E:\COBOL-coord\scratch\w-p5\w20261805a\m\*\result.json`). Every run was GREEN:
Conformance 20,468, Unit 39,237, Characterization 37 cases.

| run | xunit threads per assembly | Conformance s | Unit s | Characterization s | wall s |
|---|---|---|---|---|---|
| one gate's populations (three) | 32 (the default) | 246.1 | 138.1 | 4.0 | **247.1** |
| one gate's populations (three) | 16 | 243.2 | 139.1 | 4.0 | 244.2 |
| one gate's populations (three) | 8 | 279.1 | 147.1 | 4.0 | 280.1 |
| three whole gates started together | 32 (the default) | 501.2–502.2 | 277.1–277.2 | 5.0 | **503.2** |
| three whole gates started together | 16 | 871.4–879.3 | 247.1–275.1 | 5.0 | 880.5 |

**The settings fixed on them.** `maxParallelThreads` stays xunit's default, the processor count (32 here, 4 on a GitHub
runner): 16 threads equals it alone and costs 75 % under three gates (Conformance's cases wait on child processes, so
fewer threads overlap fewer waits), and a checked-in `xunit.runner.json` would also bind CI's runners. The gate cap stays
3 (§3.14.6): three gates together take 503 s each, 2.04 times one gate alone, so they finish 741 − 503 = 238 s sooner
than three run one after another. The review's bound for three overlapped gates was 14.6 min; the measured is 8.4.

**What the gate runs now** (`scripts/gate.py`; §3.14.1–3.14.3): the inert lane runs the audits alone (§3.18); every other
change builds once and runs every target's population whole, one host each at once, the audits beside them, the population
checked by name (§3.14.4). Ordering is the one lever left (§3.14.2): the classes red at the previous run first, then
longest first by the committed weights file. The growth trigger reads the
`timings.tests_s` of every GREEN code-lane gate, kept beyond its worktree (§3.14.13).

### 3.14 THE WHOLE-POPULATION GATE, WHOLE-SUITE SPEED AND THE GATE CAP (kb/Work PB1708)

#### 3.14.1 The contract

- **Every gate of a change a test can read runs the WHOLE discovered population** of Conformance, Unit and
  Characterization, every time (§3.13; owner decision 1). Ordering changes WHEN a test runs, never WHETHER,
  with one exception: a red PREFLIGHT (the declared classes whose red means a derived or pinned file is stale, run after
  the build and before the population) ends the gate before the population starts (owner decision;
  §3.14.15). A green preflight's cases are part of the population, run once.
- ⛔ **Sound by construction: every discovered test case runs exactly once.** One host per assembly runs all of it; the
  gate CHECKS it on every run by name (§3.14.4) and a drift test proves the check fires.
- ⛔ **Nothing narrows a gate's host.** The one variable a test host's framework reads from the gate,
  `WISEOWL_COBOL_GATE_FIRST`, only ORDERS (§3.14.2); the other, `WISEOWL_COBOL_GATE_ONLY`, names the cases a RE-GATE of
  a target's key an earlier run measured still has to run, and the population check composes the passes that run carried
  (§3.14.12 item 5); CI's shard variable `WISEOWL_COBOL_SHARD` divides a merge-group run
  whose union `ci-gate` checks (§1.4); every other caller scrubs all three and the MSBuild VSTest channels, and every
  whole-assembly run — the battery and CI as well as the gate — asserts its population with one tool (§3.14.4).
- **GREEN only when every host is green and every population is exact.** A gate is done only on `GREEN`.
- **The verdict line counts the whole population, by discovered case:** `=== BUILD-LOCAL GATE: GREEN — Conformance
  20,468/20,468 · Unit 39,237/39,237 · Characterization 37/37 cases ran (skipped 0) · slot 1 of 3 (…) · toolchain …
  (no class first; run <run-id>-…) ===`. A case "ran" when it has a Passed or Failed result; a case whose only result is
  NotExecuted (a `[Fact(Skip)]`) is counted SEPARATELY as skipped, never as ran (`b3`).
- **The gate has ONE shape** (owner decision; §3.17.3): `build-local.ps1` takes no mode
  and no scope (`-Priority` only sets the process priority) — the audits, a gate slot (§3.14.6), the worktree's gate
  lock, the populations and their check, for an implementer's commit and a re-gate after a fix alike. The battery and CI
  do not use the driver.
- **A gate outlives its caller, and a measured tree is gated once** (§3.14.12): it runs DETACHED in its
  run directory and its verdict file is the one thing any reader waits on, and a re-gate of an unchanged tree answers
  from the recorded GREEN, saying `REUSED` (never from a record of schema below 5, which may be a `LEG 1 ONLY` one); a target the one store shows up to date at its key starts no host, and at a target's
  key a re-gate runs only what an earlier run did not pass (kb/Work PB5099, PB5218; section 3.14.12 item 5).

#### 3.14.2 The order: the classes red last time first, then longest first

- **The first classes** (`scripts/gate_legs.py` `Legs.first`): every test class with a red case in the worktree's previous
  gate run (`TestResults/build-local/`, the newest earlier run with a verdict and a trx), its newest hand-run Linux gate
  (`TestResults/linux-gate/`) or the failed merge-group run that bounced its pull request (fetched into
  `TestResults/ci-bounce/` by `queue_facts.fetch_bounce_results`), read by `test_population.red_classes`
  (the class of each trx definition with a Failed result, through the one trx reader). They are written
  one per line to `<run>/first-classes.txt`, whose path every host gets as `WISEOWL_COBOL_GATE_FIRST`.
  `test_population.TRX_WRITERS` names every live tool that writes a trx file and what the gate takes from it, and
  `test_population.py --self-test` holds it equal to the tools (`audit-trx-writers` over the real tree). A trx the gate cannot read
  is named on the console and KEPT in the run directory as `unreadable-<its directory>-<its name>.bad` (never `.trx`:
  later readers glob a run's trx files), and the gate goes on without it: this orders the run, it never selects it.
- **The orderer** (tests/_shared/Gate/GateOrderer.cs `GateOrderer`, installed by `GateAssemblyRunner` in every run): the test
  collections holding a first class go first, then every collection longest first by the committed weights file
  (`tests/_shared/test-weights.json`, each class's median merge-group seconds, written by `scripts/shard_weights.py
  generate`; a collection weighs its classes' sum, a class the file does not name its default), ties in
  xunit's order. Longest first keeps a long collection from starting last and running alone at the end. ⛔ Its output is
  checked to be a permutation of its input (`GateOrder.Permutation`): a dropped or repeated collection throws, and xunit
  then keeps its own complete order. A first-classes file that cannot be read keeps xunit's order too, with a diagnostic
  message; neither can cost a case.

#### 3.14.3 How the hosts run on this runner (xunit 2.9.2 · xunit.runner.visualstudio 2.8.2 · Test.Sdk 17.11.1)

- **One host per assembly, three at once**: `dotnet test <built dll> --results-directory <run> --logger
  trx;LogFileName=<assembly>.trx` (on the BUILT assembly, `Host.test_dll`, so no MSBuild evaluation of the project runs at any of an assembly's up to three starts: listing, preflight, population; `HOST_STARTS_PER_ASSEMBLY`), its whole output to `<run>/<assembly>.log`, inside the gate slot (`Slot.spawn_kwargs`)
  at the gate's priority, each host the root of a ProcessJob (`scripts/process_job.py`) so a RED audit stops its
  whole tree (`Host.stop_hosts`). Each host's report is printed through `scripts/test_leg_report.py` (a green host
  its verdict line, a red one its complete output), in a fixed order.
- **The exclusive stage** (DESIGN-landing-pipeline.md section 3.2): a test that starts a build (`dotnet
  build|publish|pack|msbuild` with a target) lives in `tests/WiseOwl.Cobol.Tests.BuildGraph/`, the `build-graph` target of
  `scripts/build_targets.json`, declared `"stage": "exclusive"` and keyed to the build files (`**/*.csproj`, `**/*.props`,
  `**/*.targets`, `global.json`, `nuget.config`, the analyzer) and its own harness, never the product's sources, so a change that
  touches none of them finds it up to date. When its key moved, the gate runs it after the solution build and before the
  preflight (`Legs.exclusive`): it gives its slot back and queues for the whole gate pool (`GateSlots.widen`: a ticket in
  service order, served when no slot is held, so two widening gates never each hold one slot and wait for the other's), lists
  and runs the target alone, and narrows back to one slot (`Slot.narrow`) whatever the host did; a hang there ends the gate
  HUNG with the population not run. The audits go on beside it (they are no test host).
  `NoBuildInThePopulationDriftTests` (RepoDrift) refuses a build started from any other test project; an MSBuild
  evaluation (`-getProperty:`/`-getItem:` and no target) is no build. A staged build audits no package
  (`StagedRepository` runs every build with `NuGetAudit=false` in its environment): the tree's own restore audits the
  tree's packages, and with the audit off a staged restore whose packages the global packages folder holds, as it does
  after any build of the solution, asks the network nothing (NuGet logs no request, not even a cache read, where the
  same restore with the audit on reads the vulnerability data of nuget.org). `RestoreAuditDriftTests` turns the audit on
  for the one case that tests it.
- **The gate's build** is `dotnet build WiseOwl.Cobol.Gate.slnf`: the solution less the Benchmarks project, which
  no gated target reads (about 10 s). **The compiler server stays off** (`BUILD_SERVERS_OFF`), a measured choice: a per-gate
  private server (`UseSharedCompilation=true`, `SharedCompilationId` per run) took a cold solution build from 121-131 s to 115 s
  (about 8 %), and leaves a VBCSCompiler of about 1 GB behind the build for the slot's job to kill; the saving does not pay for a
  server whose lifetime a Linux gate does not bound. **What remains the dominant fixed cost** is xunit discovery of the
  Conformance suite (about 55-65 s per start, three starts a gate: listing, preflight, population).
- ⛔ **THE ONLY PLACE A TEST HOST'S ENVIRONMENT IS MADE** (`gate_host.host_env`): the scrubbed environment
  (`test_population.scrubbed_env`: no `WISEOWL_COBOL_GATE_*`, `WISEOWL_COBOL_SHARD`, `VSTest*` or `RunSettingsFilePath`),
  in English, with the gate's own `WISEOWL_COBOL_GATE_FIRST` when it has first classes and the harness observation log
  in the run directory, one per host.
- **The listings** (`dotnet test --list-tests`, scrubbed, one per assembly, kept as `<run>/listing-<assembly>.txt`) run
  BESIDE the hosts, and so do, when the change touches a script, the self-tests that read the built assemblies
  (`self_tests.py --built`); both are joined after the hosts.
- **The built settlers** (`Gate._settle`, DESIGN-landing-pipeline.md section 5.3) run after the build and before any test
  host when the gate tests a target whose build a settler reads (the edges ratchet over the RepoDrift build), from
  `product_clear_env` with the settler's own variable. What one lowered is committed as the one `settle:` commit once the
  audits begun at the first head are GREEN, and the gate measures that commit: its head, trees, keys and audits are fixed
  again there.
- **The threads**: xunit's default `maxParallelThreads`, the processor count, measured best (§3.13); no
  `xunit.runner.json` caps it. The test hosts run Server GC with no background collection.
- **The record** (`verdict.json`, schema 5): the verdict, its line and exit code, the measured head and trees, the head
  a settle commit was made over (`settled_from`), the base,
  the toolchain, the slot, the lane, whether tooling was touched, the first classes, each host's exit, wall and finish,
  the timings (`slot_wait_s`, `slot_taken_s` (seconds from the gate's start to its slot, so the run directory's UTC stamp
  plus it is WHEN the slot was taken), `build_s`, `settle_s`, `tests_s`, `first_red_s`, `wall_s`, the waits beside),
  `assembly_wall_s`,
  `effective_concurrency` and each population's counts.
- **A gate that measured nothing ends `NOT RUN [<cause>]`**, never GREEN and never RED. `gate_verdict.NOT_RUN_CAUSES` is the ONE table
  of causes, each with a class: ENVIRONMENT (the host, not the tree: `settings`, `interpreter`, `toolchain`,
  `toolchain-unread`, `disk`, `tree`,
  `launch`, `run`, `merge-blocked`, `host`, `sdk`, `host-exhausted`, `unobserved`, `host-died`) or BRANCH (the tree's own scripts or merged tree: `driver`,
  `merge-failed`, `population`, `arguments`, `verdict`, `unclassified`). The landing judges a NOT RUN by its class (§3.17.2
  step 3), and a NOT RUN verdict naming no known cause is `unclassified`.
- **THE HOST RUNNING OUT IS NOT A TEST RED.** `scripts/host_resources.py` `SIGNATURES` is the ONE table of
  host-resource signatures: PRIMARY rows are the host's own errors as a .NET process or the dotnet host prints them
  (`Insufficient quota to complete the requested service`, ERROR_PAGEFILE_QUOTA 1454 / ERROR_WORKING_SET_QUOTA 1453;
  `0x800705AF` or `The paging file is too small…`, ERROR_COMMITMENT_LIMIT 1455; `0x8007000E`, E_OUTOFMEMORY), each naming
  its resource (`commit`, `memory`), and one row the harness prints: a HARNESS NON-OBSERVATION (the child never finished,
  so nothing was learned) whose BOTH attempts ran on a host at least 90 % busy names `cpu` (on such a
  host a Release build got 8-10 s of processor time in 360 s; a non-observation on a host with processors to spare is
  UNOBSERVED, below; that row matches text two C# files write, tests/_shared/ProcessObserver.cs and HostLoad.cs, and the
  host_resources self-test renders the message from their own templates, so a reworded template reds the self-test, not
  a train). SECONDARY rows are what a test sees after one (an empty output, `exit non-zero:` with nothing said,
  `Decoder ran into invalid data`) and count ONLY in a run that also shows a primary signature of the same KIND
  (`RESOURCE_KIND`: the commit limit and memory are one kind; saturated processors kill no process before it writes).
  `host_resources.judge` reads each red host's failed cases' texts (`test_population.failed_texts`: message, stack trace,
  output), whether its trx explains its red (`PassCarry.red_explained`) and its log. When every red is the host's the
  verdict is `NOT RUN [host-exhausted]` (exit 2, ENVIRONMENT) with `HOST EXHAUSTED (<resource> exhausted): N case(s)
  UNJUDGED (…; every one in <run>/unjudged.txt)` and what to do: wait for the host (`host_resources.wait_hint`: its free
  commit, or the gates and fleets beside it to finish) and gate again, which runs only what the
  gate did not pass (§3.14.12 item 5: the carry is verdict-blind). A test red beside them keeps the gate RED for that red
  and names the unjudged cases apart. A host that could not start (no trx, a primary signature in its log) is unjudged
  whole. Nothing is retried inside the gate. The record keeps `exhausted`, `unjudged` and `peak_commit_bytes`. The landing
  refuses such a record as it refuses any tip no GREEN record covers (exit 14), and the merge-group classifier reads the
  same table (§3.17.2: a red whose every case is the runner's host running out is INFRA).
- **A non-observation is UNOBSERVED** (DESIGN-landing-pipeline.md section 3.1). A failed case whose text
  carries `HarnessNonObservationException` (`gate_verdict.UNOBSERVED_MARK`) and that no host-resource signature took learned
  nothing about the tree (`Gate._unobserved`). A host whose every failed case is one, with a trx that explains its red, is
  no test red. When nothing else is red the verdict is `NOT RUN [unobserved]` (exit 2, ENVIRONMENT); beside a test red the
  gate is RED and the record keeps the cases apart (`unobserved`). The train lane gates the same tree again, and the pass
  carry runs only those cases. The carry hands the earlier run's `unobserved` map to the next gate
  (`Carry.unobserved`, the record's `unobserved_before`). A case unobserved in both runs, on a host with no resource
  signature, is `RED — UNJUDGED TWICE`. A run whose host shows a signature is host-exhausted and counts for nothing.
- **A host that died is UNJUDGED; a host lost twice is RED** (DESIGN-landing-pipeline.md section 3.1). A red host the
  watchdog did not kill whose log carries vstest's `The active test run was aborted` (`gate_legs.HOST_DIED`, read once per
  host by `Legs.run_hosts` into the record's `died`, by file stem) DIED: the cases the listing holds that its trx does not
  report were never judged. When its failed cases are none or all UNOBSERVED and nothing else is red the verdict is `NOT
  RUN [host-died]` (exit 2, ENVIRONMENT), naming the log's line and the listed cases that never ran; its unmeasured
  population is no reason of its own. Beside a test red the gate is RED and names the death apart; in a host-exhausted run
  the death is named in the `NOT RUN [host-exhausted]` line. A preflight host that dies ends the gate at the preflight, as
  a hung one does (`Gate._lost`). The carry hands forward, for every assembly whose key a run of the worktree shares,
  whether or not that run passed anything there (a hung host writes no trx), the names its hangs named
  (`gate_reuse.hang_names`: the tests the stacks name, or `<assembly> host hung` when they name none; the record's
  `hung_before`) and the runs whose host of it died (`died_before`). The next gate runs that assembly whole (its red no
  case explains) and nothing it already passed; a host HUNG again in a name the first hang named, or dead again, on a host
  with no resource signature in that run, is `RED — UNJUDGED TWICE` (`Gate._twice`, at all three places a gate can end
  for a lost host: the exclusive stage, the preflight and the verdict). A GREEN writes each case and host its carried runs
  could not judge to `observed_again` (a host by `gate_verdict.host_case`: `<assembly> host died`, `<assembly> host
  hung`), and the train lane holds the release (`train_lane.hold_release`, `unfiled_flakes`) until an open kb/Work
  defect names each in `flaky_cases` (`work.open_flaky_cases`); `work.py check` refuses closing that defect while a
  train on a base that carries its close journals the case `unobserved` (`work.unobserved_since_fix`,
  DESIGN-landing-pipeline.md section 3.1).

#### 3.14.4 Soundness: the population check — ONE tool for every whole-assembly run

`scripts/test_population.py` (a module and a CLI) answers one question for any run: did the union of its trx files
execute exactly the discovered population? Its callers are the gate driver (per assembly: the module's
`list_population` and `check`), the battery (`battery.sh` PHASE 1, every gated assembly — `check --project … --trx …`) and
CI's `ci-gate` job (`check --assembly A --leg OS --listing … --trx …` per OS and test assembly, the one-leg families of the other leg expected to have run nowhere (§1.4), over the weighted shards' trx files, and `--method
NistProgram_MatchesGolden` over INV-1-strong's; a bare count cannot see a dropped test offset by one that
ran twice). Shard 1 of each OS lists its build's population (`test_population.py list`, 2 s) and uploads it beside its trx as
`test-results-<OS>-conformance-<shard>`, so the checking job needs no .NET and no build of its own, and the listings
of one platform must be identical — the shards ran one build — or the check is an error. It also owns the ONE parser
of a `--list-tests` output (`parse_listing`); `filter_population.py` imports it.
- **The population** is `dotnet test --list-tests` — vstest discovery, which never calls the executor and so cannot see
  the leg filter — listed by the tool itself in a SCRUBBED environment (§3.14.3), because the VSTest environment
  channel narrows discovery exactly as it narrows the run.
- **The executed set** is the multiset union of the trx files' TEST DEFINITIONS (`<UnitTest name>`, one per
  discovered case that executed). Not the RESULT names: xunit lists a theory whose data it cannot serialize as ONE
  case and then reports one result per row, so Unit's results carry 33 names `--list-tests` never printed and miss 2
  it did, while its 29,703 definitions equal the listing exactly (`b8`).
- **One spelling**: the two sides are compared in the trx logger's spelling (`trx_spelling`), which is
  what the logger did to the listed name, so a case always meets itself. The rewrite cannot be inverted (the logger escapes no backslash), so two LISTED names it spells alike are an error naming both,
  never one merged count.
- a name short → `NEVER RAN` (red, each named) — unless the run was stopped early (a red audit stops the hosts), when the
  remainder is reported as NOT RUN and the verdict is already RED;
- a name over → `RAN TWICE` (red, named), whether or not the run stopped early;
- a definition the listing never printed → `NOT IN THE POPULATION` (red, named: a trx of another build or assembly),
  whether or not the run stopped early;
- a definition with no Passed or Failed result → counted as SKIPPED on the verdict line, never as ran;
- an input it cannot read (a missing or non-trx file, a listing without vstest's marker, an EMPTY population, listings that
  disagree) → exit 2, an error, never a finding. Each run prints one line,
  `=== POPULATION <label>: EXACT — 9,317/9,317 cases ran (skipped 0) across 1 trx ===` or `RED — …` followed by the named
  cases.

**The drift tests that prove it fails** (`GateLegDriftTests`, one per assembly, each arm one method named for its number,
for the test assemblies' half; the scripts' half is their own self-tests'):
(2) the orderer runs the named classes first, then longest first, and its output is a permutation of its input (a planted
non-permutation throws); (3) the case files of `scripts/selftests/gate/` and `test_population.py --self-test` declare every arm (a dropped case,
a duplicated case, a skipped case, a foreign definition, a red audit that stops the hosts, a second gate in the same worktree
refused, one shape for every gate): `scripts/self_test_arms.py`'s `DECLARED`, the one register of the arms each pipeline
self-test must declare; (4) every test project under `tests/` links `tests/_shared/Gate/` and names `GateTestFramework`;
(5) no discovered display name in a gated assembly contains the repository root (the audit reads the attribute and xunit's
own discovery with theories pre-enumerated, `tests/_shared/Gate/GateLegAudit.cs`, and matches the root as TEXT in its written, `/`
and xunit-escaped forms, never through the host's path rules; Unit's witness plants a Windows, a POSIX and the host's own
root, so the arm is proven on each OS CI runs); (6) every `dotnet test` caller scrubs `WISEOWL_COBOL_GATE_*`, `VSTest*` and
`RunSettingsFilePath` (`test_population.py audit-callers`, §3.14.3, run over the real tree by `test_population.py
--self-test`); plus `Shard_*` for CI's deal (§1.4), and `test_population.py --self-test`'s real-tree arms that hold
`test_population.TRX_WRITERS` and the one trx reader (§3.14.2).

#### 3.14.5 Whole-suite speed: what was measured, and what it fixed

A whole-Conformance run is bound by what its threads wait on and by the lock-free-ness of the compiler's hot path, so each
speed lever below was found by measuring a run first (`scripts/profile-test-parallelism.py`, stack samples, an in-process
scaling probe), never by assuming.

- **M6 — after warm-up, lexing performs NO ATN simulation.** The twelve continuity partitions were the
  critical path, 4.5 s a row in one process against 0.97 s alone, with the test host using ~3.8 of 24 cores: 28 of 30
  single-thread stack samples sat in ANTLR's `LexerATNSimulator.ComputeStartState` / `AddDFAState`, half blocked in
  `Monitor.Enter`. ANTLR 4.13.2 caches a mode's start state only when its closure carries no semantic context, and never
  stores a DFA edge whose target configuration set passed through a predicate (`AddDFAEdge` returns early when
  `q.hasSemanticContext`), so every token that REACHED a predicate recomputed under `lock (dfa.states)`. That is a PRODUCT
  defect (the `cobol` CLI paid it serially, any parallel host paid the lock), fixed in `CobolLexer.g4` by removing the
  predicates from the lexer's hot paths rather than by sharding processes (which would route around the defect):
  `FNARG_SEPARATOR` and `DEFINED` match the same text as their fallback, so an ACTION picks the outcome (`DEFINED` is a
  virtual token that `IDENTIFIER`'s action retypes when the directive expression is primed; DESIGN-frontend-grammar.md
  §3.3e); the four `FN_SIGNED_*` rules stay unconditional default-mode rules whose action (`OnSignedLiteral`) keeps the
  signed literal where `SignedLiteralCanStart()` holds, and otherwise cuts the token back to its sign and re-seeks. Actions
  do not suppress DFA edges. `LexerDfaCacheDriftTests` pins the invariant: after one warm-up pass over the suite's sources,
  no ASCII character of a re-lex leaves the cached DFA, and `s0` is non-null for every mode. Its instrument is a probe on
  the INPUT side (`Lexer.NextToken` and `LexerATNSimulator.Match` each `Mark()` the `ICharStream`, which then walks the
  cached DFA over the coming characters exactly as `ExecATN` will), because in ANTLR 4.13.2 `MatchATN`, `ComputeTargetState`
  and `ExecATN` are not virtual and no subclass can count them. The next predicate on a common prefix is red wherever in the
  rule it sits. DFA edges cover characters 0–127 only and the EOF transition is never cached, so those are REPORTED, never
  asserted. The one-thread wall of the scaling probe fell from 110.1 s to 3.4 s, with ZERO contended `Monitor` acquisitions.
  Sharing one front end across editions was REJECTED as unsound (edition state is cached in the front end).
- **Server GC with a bounded heap count.** Once the lexer lock was gone, 69 % of a 32-thread compile
  probe's wall was workstation-GC pause; `tests/Directory.Build.props` sets `ServerGarbageCollection` for every test host
  and `System.GC.HeapCount` to 8. Server GC's default is one heap per logical processor, and on the 32-processor host the
  GC threads of 32 heaps spin between collections when the processors are contended. Alone on a quiet box the heap count
  changes nothing (the Unit leg, 46,193 cases, identical pass sets: 1,477 to 1,667 CPU seconds by default, 1,488 to 1,697
  with 8 heaps; 4 and 16 heaps the same; a workstation GC 1,915 CPU seconds in 559 s); with legs run at once on the same box
  it does: two Unit legs 1,816 and 1,840 CPU seconds in 233 s by default, 1,457 and 1,471 in 207 s with 8 heaps; four legs
  1,931 mean in 360 s against 1,353 in 312 s. A gate's legs always share the box, and CPU is what concurrent gates and agents
  share, so it is the measure. An explicit heap count also turns off DATAS (the runtime's dynamic adaptation of the heap
  count and memory to the application's size): the host keeps its fixed 8 heaps. Each gated assembly's
  `GateLegDriftTests` asserts its host's runtimeconfig carries `System.GC.Server` and a `System.GC.HeapCount` of 1 to
  `GateLegAudit.MaxGcHeapCount`.
- **No background collection in a test host.** The zero-allocation witnesses read
  `GC.GetAllocatedBytesForCurrentThread`, and under a background (concurrent) GC that counter is not an allocation count:
  a background gen2 collection that completes inside the window retires the measured thread's allocation context and the
  counter adds its unused remainder, with no object allocated (dotnet/runtime#134724). `tests/Directory.Build.props`
  sets `ConcurrentGarbageCollection` false for every test host but the benchmark host, so each collection is a blocking
  one, for which the counter is exact. `AllocationCounterHostTests` replays the condition (a non-blocking gen2 collection
  completing while the locale key order's comparisons of cached keys are measured) and asserts the host's latency mode is
  `Batch`.
- **M7 — the long poles.** `pb505-table-value-dynamic-span-levels` (266 s; 29.6 s alone through the CLI for a 26-line
  program) and `DynamicWithoutTo_HigherSubscriptsShallBeEqual_1946` (116 s) were one product defect: `TableValueOdometer.Resolve`
  filled up to 64,000,000 elements before reaching the SR23 violation that `COBOL1946` reports (ISO §2023:13.18.63.3 SR23). The
  fix computes the phrase's element count as the mixed-radix distance from subscript-1 to
  subscript-2 BEFORE anything is read, returns none for a phrase SR20/SR21/SR23 reject, and keeps the PHRASES instead of an
  element map; the SR23 shape lives once in `TableValueOdometer.UnboundedBelow`. The pb505 program now rejects in 0.49 s. The
  battery summary prints the five slowest tests (a REPORT, never a wall-clock assertion), so the next pole is seen when it
  appears.
- **The gate-cost levers.** The audits run before the slot (about 230 s of every slot
  hold became 0), `audit_doc_citations.py --check` runs in-process (78.2 s to 2.5 s, byte-identical output over 949
  citations), and the compiled-program cache (§3.12) and the ReadyToRun runtime (§3.16) cut the rest. Evidence:
  `docs/rearchitecture/evidence/w1033-gate-levers/`.
- **The compiled-program cache (§3.12)** already stores check-only results, so a TEST-ONLY re-gate hits every continuity
  cell; a gate after a product change misses by design.

#### 3.14.6 The gate cap (M2)

> The gate cap counts WHOLE GATES. The processes inside them (the compiler and the programs a test starts) draw from a second, finer
> pool in the same directory, one slot per processor of the host's budget, held across gates and test hosts: §3.11.3.

`scripts/pipeline/capacity.py` is ONE counting semaphore for the whole repository, served FIFO. It rations builds and test legs, so
the cap bounds the concurrent solution builds as well as the test legs (an inert-lane gate runs neither and takes no slot).
- **Slots.** N lock files `<git common dir>/cobol-gate-slots/<k>.lock`, each held by an exclusive OS file lock (`LockFile` on
  Windows, `flock` on Linux), so a crashed holder releases its slot when it dies and no stale-pid cleanup exists. The holder
  writes its label (who, pid, since when) at the start of the file; on Windows the lock covers one byte far past the end of
  the file, so the label stays readable. The label is informational: a slot is free exactly when its lock can be taken.
- **Tickets.** A waiter first takes a TICKET: under an exclusive lock on `tickets.lock` it increments the monotonic counter in
  `tickets.seq` (rewritten atomically; a counter that is not a number is an error, never a silent reset, since a reset could
  hand a new waiter a number below a live one), creates `ticket-<seq>.lock` and holds it for as long as it waits. A ticket is
  LIVE while its file is locked, so a waiter that dies drops out of the queue by itself. A waiter may take a free slot only
  when no live ticket is served before it, and it drops its ticket only AFTER it holds the slot; a gate that finishes and
  re-gates at once therefore queues BEHIND everyone already waiting. `gate-slot: waiting, k ahead (ticket t, cap N, …)` is
  printed each time `k` changes, `gate-slot: took slot k of N (ticket t, waited s)` on acquisition, and a waiting gate says
  WHY it waits (a count that rises while it waits is a ticket of an earlier class numbered after its own and served first; the gate next
  in line says it waits for the first released slot). A queue whose place does not move, and a gate in its test phase, are never silent either: each writes a
  heartbeat line (`gate-slot: still waiting, …`; `build-local: tests running, n of m test host(s) finished, …`) at least every
  `capacity.HEARTBEAT_S` (120 s, `Heartbeat`, an injected clock), because the loop's progress report reads the log the gate
  is redirected into as the group's act (26.7 minutes of silence in the queue, 20 and more in the test phase).
- **Three classes, served in `GATE_CLASSES` order.** A ticket is `landing`
  (`ticket-<seq>-landing.lock`, `COBOL_GATE_CLASS=landing`), `fix` (`ticket-<seq>-fix.lock`, `COBOL_GATE_CLASS=fix`: the
  re-gate of a branch already through a review round, which a review or gate finisher sets, owner decision) or
  `implementer`; every live ticket of an earlier class is served before every ticket of a later one, FIFO within a class,
  with the same cap, so a branch one fix away from CLEAN stops queueing behind a new group's first gate. The order is the tuple's, so a class added to
  it is served at its place. ⚠ Since the landing stopped gating nothing sets `landing`
  deletes that one class.
- **What holds it.** A Python caller uses `GateSlots.for_repo().acquire(label)` (released by its `with` block or the holder's
  death); a shell caller wraps a command with `capacity.py run [--label TEXT] -- <command>`. `gate.py` (started by
  `pipeline gate`, DESIGN-pipeline.md 5.1) takes the slot as the governor's `gate` class (`capacity.hold("gate", …)`) after
  the worktree's gate lock and BEFORE the build, and holds it through the population check. The audits run BESIDE the
  slot wait, not ahead of it, and a RED audit decides the verdict: `acquire(..., abandon=)` polls the gate's "an audit is
  RED" predicate on every poll, and when it turns true the ticket is withdrawn (the dead waiter's way out), `QueueAbandoned`
  is raised, the slot is never taken, and the gate writes verdict.json and its log and exits non-zero at once. The slot is held
  by the gate's whole PROCESS TREE. On Windows, acquisition puts the holder ITSELF into a Job object with
  `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE` (`process_job.bind_current`, the one copy of the Job-object code) before it
  spawns anything, so no grandchild can escape and a dead driver takes every
  `dotnet` process with it. On Linux the slot's descriptor is inherited by the children (every spawn passes
  `**slot.spawn_kwargs()`), and an `flock` lives until the last descriptor closes, so an ORPHANED Linux tree keeps its slot
  until it exits. ⛔ `spawn_kwargs` also turns PERSISTENT BUILD SERVERS off in every child (`MSBUILDDISABLENODEREUSE=1`,
  `UseSharedCompilation=false`): a reused MSBuild node or VBCSCompiler started inside the slot is a descendant of the holder
  that OTHER worktrees' builds connect to, so the job would kill it in the middle of another gate's build. Acquisition is
  nested in one fixed order (worktree lock, ticket, slot), so no two gates can wait on each other in a cycle.
- **The commit admission.** The cap counts gates; it cannot see what the host can hold. Three whole-population gates beside two probe fleets can run this host out of COMMIT (false reds). So a waiter at the head of the queue that finds a slot free takes it only when
  `host_resources.admit` lets it: the host's free commit (the commit limit, RAM plus the paging files, less the commit
  charge, from GetPerformanceInfo: never free RAM) less each holder's remaining reservation (one gate's peak less what its
  process tree has committed now, read from the holder's pid in its label; a holder it cannot read is reserved a whole peak)
  must be at least `host_resources.GATE_NEED_BYTES`, the measured peak `GATE_PEAK_COMMIT_BYTES` plus the margin
  `ADMISSION_MARGIN_BYTES`, stated there and nowhere else. Otherwise it gives the slot back at once and WAITS first in line,
  saying `gate-slot: waiting for COMMIT … (reading)` and at every heartbeat; `capacity.py status` prints `commit admission
  OPEN|WAITS — <reading>`. It is not a second cap: with room it never waits. It is right whatever the paging-file size (the
  owner's machine setting, which sets the limit) and whatever else has committed, because it reads both live. Off Windows
  there is no reading and it is open by that policy (Linux does not refuse a commit by default). ⚠ What a gate adds to the
  host's charge is more than its process tree: the kernel's pools grow with every file it touches (on this host about 8 KB
  of paged and nonpaged pool per cached file on the ReFS Dev Drive, 4.5 million files, about 44 GB of pool, trimmed only under physical pressure), so the tree-based reservation under-counts what a holder has already
  committed and errs toward waiting. Every gate records its slot-held tree's peak (`peak_commit_bytes`: the job's
  `PeakJobMemoryUsed`, `process_job.bound_peak_bytes`), so the threshold is re-measured from records. THE MEASUREMENT:
 two whole-population gates sampled every 2 s from slot to GREEN verdict peaked at 7.5 and
  8.6 GiB of tree commit (12.1 GiB together), and a whole-population gate with the script self-tests beside its test hosts
  at 12.1 GiB (its slot-held job 7.6 GiB), so `GATE_PEAK_COMMIT_BYTES` is 13 GiB and the need 21 GiB. The host's commit
  limit is 137.7 GiB (127.7 GB of RAM and a 10.25 GB paging file, which grows to about 147.9 GiB on demand); with no gate
  running 81 GiB was already committed, 26.5 GiB of it by every process together and the rest by the kernel's pools. Three
  gates (39 GiB) fit on that with nothing else running, so a cap of 3 is safe on commit alone and the cap of 2 more so; what ran the host out was
  three gates beside two probe fleets, and an interactive program of 30 GiB later showed the same pressure, which the
  admission now waits out.
- **Long holds are flagged, never killed.** Every released hold records its duration per kind in
  `holds.json` (the last 50 per kind); `capacity.py status` marks a held slot older than 5 times the median of its kind
  (at least 5 recorded) `LONG HOLD`, and the session probe prints it. The flag is advice; the operator verifies the holder's
  pid before stopping anything.
- **The cap is ONE shared setting**: `cobol-gate-slots/settings.json`, written only by `capacity.py set-cap N
  [--until ISO] [--why TEXT]` (under `settings.lock`, replaced atomically) and re-read by every waiter on every poll, so a raise
  reaches the queue at once (while each gate read N from its own environment, a cap-1 gate at the head waited for slot 1
  while slot 3 stood free, blocking every cap-3 gate behind it). An expiry (an ISO time with its UTC offset) returns the
  CODED DEFAULT with no one acting; `clear [cap]` removes the setting (the one repair of a malformed file); malformed settings
  stop the gate with the reason. ⛔ THE CODED DEFAULT IS A RECORDED DECISION (kb/Work PB7002), in `capacity.py`
  and nowhere else: `DEFAULT_SLOTS = 2`. A setting lives in the slot directory's OWN file, never as a new key of another
  tool's settings (every worktree reads it with its own copy of `capacity.py` and refuses an unknown key).
- **Why 2.** The bound is the growth trigger's test-phase limit of 360 s (§3.14.13, `gate_growth.py`): a gate's test legs cost
  about 5,000 CPU seconds (Conformance host about 2,500 to 2,700, Unit 1,450 to 1,800, RepoDrift about 400, the capture about
  350; `process_job` accounting), so N gates testing at once on the 32 processors take at least N × 156 s: 312 s at 2, inside
  the limit, and 470 s at 3, past it whatever else the host runs. A lower cap costs throughput: three whole gates started
  together take 503 s each, 2.04 times one gate alone (247 s), and finish 238 s sooner than three run one after another; at
  cap 1 implementer gates waited 62 % of their wall time (the w1033 survey), and a whole-Conformance leg stayed within 1.25×
  of its quiet time only with no other gate beside it (1.24× and 1.30× with one other gate, 1.58× with two, 1.56× with three:
  evidence `m13`). The trade is measured by `flow_numbers.py` (landings per day, gate minutes per landed note); kb/Work PB7002
  names the reading that raises the cap (`capacity.py set-cap 3`). **The host's
  throughput at N concurrent legs (the reserved host):** N copies of the Conformance assembly
  started together inside one slot, runs per hour = N × 3600 / the batch's wall:

  | N | 1 | 2 | 3 | 4 | 6 | 8 |
  |---|---|---|---|---|---|---|
  | batch wall, rep 1 / rep 2 (s) | 125 / 123 | 213 / 217 | 308 / 298 | 421 / 389 | 618 / 594 | 841 / 824 |
  | runs per hour (mean) | 29.0 | 33.5 | 35.7 | 35.6 | 35.7 | 34.6 |

  Throughput rises 23 % from one leg to three and not at all beyond (one quiet leg already keeps most of the 32 processors
  busy, counting the compiled programs it runs as children). At N = 8 ten runs ended RED on a HARNESS NON-OBSERVATION (a
  compiled program not finished in two 120 s attempts at 77–87 % host load), never on a value.
- **Who takes one.** Every gate (one shape, kb/Work PB3022). The BATTERY never takes a slot and never waits.
  `capacity.py status` prints the cap with who set it, EVERY held slot (one taken under an earlier, higher cap included) and
  the live tickets in queue order. ⛔ The cap does not span operating systems: a Windows lock and a WSL lock on a drvfs mount
  do not see each other. So the Linux tool (§3.15) takes its slot on the host it is started on: on the Windows host, around its
  hand-off to WSL (`capacity.py run`, a hold of the kind `linux-gate.sh`), where it is counted against the cap like a gate.
- **THE CHECK POOL: the standalone checks run BelowNormal and bounded, by construction.** The gate's checks also run
  OUTSIDE any gate: `gate.py --audits-only` (the named audits included) and `preflight.py` are the READY proof of every
  implementer and finisher, the READY stamp's two checks (`ready.py stamp`, by hand or the train lane's), the train's
  pre-check (`train.gate_audits`) and the probe's controls. One audits-only run starts all 45 audits at once, the script
  self-tests among them, and a preflight builds the solution and starts a test host per target, so N of them at once are N
  fan-outs, and one started at Normal outruns a `BelowNormal` gate
  beside it. So the WORK guards itself,
  not its callers: each ENTRY of whole-population work calls its guard first in `main`, whoever starts it.
  `capacity.govern` puts the process in the governed job (DESIGN-pipeline.md section 5.6: Windows, a Job object that
  holds every member at `BelowNormal` under the CPU hard cap of the host's budget; POSIX, niceness 10, never raising one
  already lower); `gate.py` (every form that runs work), `self_tests.py` and `probe.py` call it.
  `capacity.hold_check` calls it and then holds a slot of the CHECK POOL (`CHECK_POOL`, its own slots, tickets,
  hold history and settings under `cobol-gate-slots/check-slots/`) for the life of the process: `gate.py --audits-only` and
  `preflight.py` call it. The class is the environment's (`COBOL_GATE_CLASS`; the lane's stamp names `landing` for its
  children), and a check started inside a holder's tree (`WISEOWL_CHECK_SLOT`, which no product scrub drops) takes none,
  so a nested check never waits on its own holder. The pool has no commit admission (`Pool.commit_admission`): its
  threshold is a whole gate's peak. Order: a gate-slot holder (the lane's stamp, a probe) may wait for a check slot; a
  check-slot holder never waits for a gate slot, so the two pools cannot wait on each other. The gate's own audit phase
  stays outside the check pool (it is bounded by the gates themselves and runs beside the slot wait). The drift test
  `scripts/selftests/_tree/check_pool/test_whole_population_entries.py` holds the entries to their guards, refuses a live
  script that runs the work (a host's `audits` or `run_host`, a check's body) and is no entry, and refuses an in-process
  call of a check's body around its entry; it also proves the guards on real processes (a Normal-started holder and its
  child run `BelowNormal`; at a cap of one the second check waits; a nested check takes none).
  ⛔ **THE DECISION: a pool of its own, `DEFAULT_CHECK_SLOTS = 2`, never a gate slot.** A gate slot would put every READY proof behind
  the gates it is meant to spare (a slot is held 5 to 15 minutes) and would count a check as a whole gate's build and
  hosts; the lane's stamp and the probe keep the landing-class gate slot they already hold. The measurement (four
  concurrent runs of the 44 audits other than SELF-TESTS as named audits, `gate.py --audits-only --audit ...`, each run's
  tree measured by `process_job`, from a BelowNormal harness): without the pool, 314.5 s wall, 3,097 CPU s, a mean of 9.8
  and a 5-second peak of 18.7 cores (host 49 % busy at the start); with the pool at 2, 617.8 s wall (the second pair
  waited 312 and 319 s), 2,798 CPU s, a mean of 4.5 and a peak of 9.4 cores (host 100 % busy at the start). Each run's
  own wall stayed 290 to 315 s at both widths: the audits are bound by their slowest audit, not by the CPU, so for the
  audits alone a wider pool costs little. The cap is 2 because the pool also holds the preflight, a solution build and a
  test host per target, the shape the gate cap of 2 was measured for above, and the stamp runs both checks in turn.
  The cost is the wait of a third and fourth concurrent check (about one audits run, 5 minutes). The reading that
  raises it (`capacity.py set-check-cap 3`, then the coded default) is the train lane's stamp logs: `took check slot
  ... waited` regularly above a minute while the host has idle cores.
- **A rolling wave runs as many implementers as the cap in force.** `plan_wave.py wave_concurrency` returns the
  cap, never fewer than 1; it is NOT reduced by the slots held or tickets waiting when the wave is planned, because an
  implementer codes far longer than it gates, so the planning-time holds say nothing about the slots free when its gates
  arrive. The slot queue above serializes the gates.
- **`capacity.py --self-test` declares fourteen arms** against throwaway repositories, each with one linked worktree: FIFO
  order (three waiters behind a holder are served in ticket order, and the holder re-gating the moment it releases is served
  LAST), release on a killed holder, a dead waiter leaving the queue, the orphaned tree (the job kills the orphaned child and
  grandchild on Windows; on Linux the tree keeps the slot until it exits), sharing across worktrees, the SHARED CAP (a gate
  at the head under cap 1 and one behind it both take a slot the moment `set-cap 3` is written from the linked worktree),
  the EXPIRY and the refusals, STATUS (a slot held above a lowered cap is shown), the CODED DEFAULTS, CLEAR, the CLASS ORDER (landing, fix, implementer),
  LONG HOLDS, and A WAITING GATE SAYS WHY. Each arm was seen RED on a planted defect (no ticket check, a ticket file counted
  live unlocked, no Job object, the descriptor withheld from Linux children, the per-worktree git dir, the cap read once per
  process, `status` probing only the slots below the cap). It passes on Windows and under WSL, `self_tests.py` runs it in every
  gate and in CI's Linux and Windows jobs, and `scripts/self_test_arms.py` holds the arms by name, in order, and the ALL
  GREEN count to them WITHOUT re-running it. Every helper process it starts exits once its sentinel file is deleted, so a red
  arm leaves nothing running on the host.

**Retirement is measured** (owner decision): the cap goes when a whole cold Conformance gate at `BelowNormal` costs under
6 minutes on the shared host, which M6 and M7 are what can meet.

#### 3.14.10 The self-test phase: a PASS reused for unchanged inputs, one machine-wide budget, no verdict from the clock

Every gate runs the ~70 script self-tests (§3.14.3), and a self-test is judged by what it does, never by how long it takes:
a test that fails with no regression, which the owner forbids, must not sit inside the gate. Three rules follow.

**The case layout (kb/Work PB3726; DESIGN-orchestrator-loop.md §16.2).** A script's tests live in
`<root>/selftests/<path>/<name>/` (`live_tools.ROOTS`), as `fixtures.py` and `test_<world>.py` files of `case_<name>(expect)`
functions that end in `selftest_cases.run`. `scripts/self_tests.py` calls `scripts/selftest_layout.py` before it runs
anything (a refusal is the run's RED verdict, `=== SELF-TESTS: RED — layout: … ===`), runs each case file as it runs any
`test_*.py` (discovery rule b) with `PYTHONPATH` = `scripts/` prepended in `Runner.run_one`, and takes `--only <path> ...`
to run named files by hand. Each case file is a standalone test to every rule below: its PASS is keyed on what it read,
and a change to the subject or to `fixtures.py` re-runs every file of the subject. `selftest_layout.REMAINING` is the set
of Python files that still hold an in-file self-test (a ratchet: a new one, or a stale line, is refused).

**The verdict file.** Every run writes its verdict as data before it prints the verdict line: ONE JSON
record (`self_tests.verdict_record`, schema `VERDICT_SCHEMA`) of every discovered self-test file with its state in the run
and why (`STATES`: GREEN, RED, HANG, REUSED, or NOT RUN: another system's, another shard's, not named by `--only`, or
not reached), the platform, the phase, the shard, the exit code, the verdict line and the CI run's id (GITHUB_RUN_ID,
empty off CI). It is named for its platform, phase and shard (`verdict_name`: `self-tests.<platform>.<default|built>
[.<i>of<n>].json`), so no two runs of one job or one gate write the same file, and written whole or not at all into
`--verdict-dir`, by default `TestResults/self-tests/` (`VERDICT_DIR`). The gate hands its run directory
(`gate_host.Host.verdict_dir`), so a gate record keeps the files its self-tests ran; every CI job that runs the runner
uploads the directory as an artifact of its own, named for its job under `test-results-*` (`queue_facts.RESULTS_PATTERN`,
which a bounce downloads), and `entry_point_arms` holds that against the workflow. `read_verdict` is the one reader; the
landing lane reads both sides (`land_lane.red_checks` and `record_checks`, §3.17.2 step 4).

**A red self-test is said at once (the red file).** The gate's SELF-TESTS audit is the whole runner, which ends only
after its slowest self-test; so that a self-test red in the runner's first minute is not read only at that end, the gate's
form of the audit (`Host.gate_form`) hands the runner `--red-file <path>`, a fresh file of that audit's own, and the
runner appends one whole line to it the moment a self-test ends RED, once that self-test's report is on its console
(`self_tests.RedFile`: one JSON object per line, the self-test's path and its first failing line, `first_failure`: its
first `FAIL` or `⛔` line, else its first traceback's exception line). ⚖ A file, never a pipe: an append never waits for
a reader, so a slow or dead reader cannot hold the runner, and a line that cannot be written is said on the runner's
console while the run goes on. The reader (`gate_host._RedListener`) reads the file every `RED_FILE_POLL_S` and once more
after the runner ends, taking only whole lines, each once: the period sets how late a line comes, never whether it comes
or what it says. Each red heard is printed at once, one line, the same in the gate, the audits-only run and the named
audits (`gate_host.said_at_once`): `⛔ SELF-TESTS: <path> ended RED — <first failing line>`. In the gate the first one
also records `SELF-TESTS RED` as the audit reason and stops the test hosts (`Gate._red_at_once`), as an audit phase that
ends RED does, and the gate begins nothing more (`Gate._audits_known_red`: it leaves the slot queue and starts no build
and no test host), while the runner runs on.

**The audit phase's rule.** THE FIRST RED STOPS THE REST (`Host.audits`): the moment an audit ENDS red, every audit still
running is stopped with its process tree and reported STOPPED, never RED. A red self-test said at once is no audit's end,
so it stops no audit: the runner runs to its end, so the audit's block names every red self-test and the gate's verdict
line is the one the phase's end gives, and every other audit ends as it would have, by itself or stopped by an audit
that ends red. A runner stopped that way after it said a red has judged the tree, so it is RED, never STOPPED: its block
is its output up to the stop, which reports each red it said, and a line saying it was stopped. Only a RED is said: a
hung self-test is `SELF-TESTS HANG`, never RED (rule 3 below). A green run prints nothing more and waits for nothing
more. The post-build self-tests (`self_tests.py --built`) are no audit: their reds are read when the gate joins them.

**1. Reuse — who records, who reuses.** `scripts/self_tests.py` TRACES every self-test it runs and records each PASS with
the content of everything it read, in the pipeline's ONE store shared by every checkout of the repository
(`scripts/pipeline/keys.py` `Store`, `<git common dir>/cobol-pipeline-keys/`; DESIGN-pipeline.md 5.2): each run is an
observation of the `selftest` family at its key (`self_tests.Passes`: FACETS the platform and Python, OWN the digest of
what the run read, with the key code and the host's environment every key holds), its detail the reads, the clock proof,
the seconds and who ran it, and the store's index keeps the newest `keys.HISTORY_KEEP` keys per self-test. A RED or a HANG
is recorded at the key of what its run read too, so a key a self-test went red at does not carry until a kb/Work defect
names it.
`scripts/self_test_inputs.py` owns what "read" means:
- **traced** — a `sitecustomize` tracer first on PYTHONPATH records, through the interpreter's audit hooks (PEP 578), each
  file a Python process opens (a module's `__pycache__` file counts as its source), each directory it lists and each path it
  hands a child process, inside the repository. A child's arguments are its argument LIST: on Windows `subprocess`
  raises the audit event with the one command line `list2cmdline` built, which the tracer parses back by the rules
  that built it, never by splitting on whitespace (that cut a path holding a space into fragments). Each record is one
  JSON array on one line (`TRACE_SHAPES`), so a record holding a newline, such as a multi-line `python -c` program, is
  never split, and the one reader (`trace_record`) reads a line that is not one whole record as UNKEYED;
- **imports** — each module name an import looked for (the audit event `import`, raised before the search, so a failed
  import counts), per directory inside the repository it searched: a top-level name in each sys.path entry, a submodule in
  each entry of its package's `__path__` (`import a.b` raises its event before `a` loads, so the tracer holds the name
  until `a` is in `sys.modules`). The import system's own directory listings (`FileFinder._fill_cache`) are not listings:
  read so, every self-test that imports from `scripts/` re-ran on any new file there. The IMPORT KEY holds
  instead the entries of each searched directory that could answer an imported name (`Tree.importable`: the name as a
  package or namespace directory with its `__init__` entries, and the name with each suffix
  `importlib.machinery.all_suffixes()` gives), so a new `scripts/json.py` re-runs every self-test that imported `json`, a
  namespace package gaining `__init__.py` re-runs its importers, and an unrelated new file re-runs none. Case follows the
  import system on each platform: the directory as the file system finds it (without case on Windows), a module entry
  exactly, an `__init__` file as the file system finds it;
- **static** — what no audit hook sees: the self-test's own file, the runner itself (`self_tests.py`, `self_test_inputs.py`),
  `# SELF-TEST-READS: <path> …` header declarations, and for a PowerShell or bash self-test the closure over the files its
  CODE mentions (comments and variable names dropped: `"$ROOT/scripts/x.sh"` mentions `scripts/x.sh`, `local arch`
  names no directory), followed through every PowerShell or bash script it may RUN. A script it only READS AS TEXT (an
  operand of awk, grep, sed, cat, echo, Get-Content …) or names in a message is an input as itself, and its own mentions
  are not followed: what it would read is not read. Which mentions are text is DECLARED by the mentioning script,
  `# SELF-TEST-TEXT: <script> …` on a header line, and CHECKED against its code every time the inputs are derived
  (`Deriver.text_only`): a declared script that is sourced, executed, assigned or invoked, read on a line where any
  other command is not a text reader (`cat x.sh | bash`, `eval "$(cat x.sh)"`), or read by a command that can run
  one or write a script (`system(`, `getline`, awk `print |`, sed's `e`, `> y.sh`), fails the derivation, so the runner records no PASS. An undeclared
  mention stays followed: a key too wide costs a re-run, a key too narrow a wrong GREEN. `scripts/guard-verify.sh`
  declares `scripts/guard-fast.sh`, which it greps for a process substitution, and so is not keyed on
  `scripts/selftests`, which only guard-fast.sh runs;
- **git** — a `git` command a traced process runs inside the repository reads what `git_reads` says, by the DECLARED
  GRAMMAR of its subcommand (`GIT_GRAMMAR`: its options, which of them take a value, what its arguments are; declared:
  `ls-files`, `rev-parse`, `ls-tree`, `log`, `grep`, `merge-base`, `show`, `cat-file` (one object, typed or not; an
  index object `:[<stage>:]<path>` is the path's index entry, `index:<path>`),
  `diff`, `status`, `check-ignore`, `config`'s READ modes and `remote get-url <name>`): nothing for git's
  configuration (`config <name>`, `--get`, `--get-all`, `--get-regexp`, `--list`/`-l`, each with the arguments its
  mode takes; every writing form is undeclared, and so is `symbolic-ref`, whose answer, the checked-out branch, no key
  holds) or a location query (`rev-parse --show-toplevel`, `--exec-path`); the
  NAMES (`ls-files`) or the CONTENT (`ls-files -s`, `grep`) under its pathspec (an absolute one made relative to the
  repository; `:(top)`/`:/`, `:(glob)`, `:(literal)` and `:(exclude)`/`:!` modelled exactly, an exclusion narrowing
  nothing), the whole tree when that is the command's meaning (no pathspec, `*.py` at the root); and for a HISTORY read
  (`rev-parse <rev>`, `log`) the object each revision it names resolves to (`rev:<expression>`, `HEAD` for a log naming
  none). An object is immutable, so a PASS reused while every named revision resolves to the same object is sound: a
  `rev-parse HEAD` reader re-runs on every new commit, which is the price of reading the real checkout's history.
  A WORKING-TREE read (`status`, `diff`) is keyed by what it compares under its pathspecs: the working tree's content,
  the INDEX's entries (`index:<directory>`, every stage, so a `git add` or a conflict moves it; `Tree.index`) and its
  revisions. `status` reads all three, HEAD for the commit, and only in a format that prints no branch (`--porcelain`,
  `--short`); `diff` with two revisions or a range reads only them, with one the revision and the working tree, with none
  the index and the working tree, with `--cached` the index and a revision (HEAD by default); rename detection (`-M`,
  `--find-renames`) compares the same two sides and reads nothing more. A submodule's checkout is
  in no key, so a working-tree read whose pathspecs cover a gitlink without `--ignore-submodules` is unkeyed.
  `check-ignore <path>` reads the `.gitignore` of each directory from the root to the path's own (`file:` reads, present
  or absent) and, without `--no-index`, the path's index entry; `.git/info/exclude` and `core.excludesFile` are git's
  configuration, as `config` is;
  The tracer records a git child's path arguments from the directory git resolves them in: the child's own working
  directory, then each leading `-C` pair in turn, never the tracing process's. A git child in one of the run's own
  directories outside the repository reads a scratch repository the self-test made, and no key: those directories are
  the temp directory the runner hands the self-test and the runner's scratch (`traced_env`'s `scratch`,
  `TRACE_SCRATCH_ENV`), under their canonical names;
- **unkeyed** — anything else a trace records is an UNKEYED READ (`UnkeyedRead`): a subcommand, option or argument form
  the grammar does not declare (`git diff --no-index`, `git diff -c`, `status` in its long format or with `--branch`,
  `cat-file --batch`, `check-ignore --stdin`, `ls-files --with-tree`, `grep -f`), pathspec magic it does not model
  (`:(icase)`, `:(attr:…)`), a global option such as `--git-dir`, a path outside the repository or past its top, a trace
  line that is not one whole record (cut short, of no known kind or of the wrong shape), and a `git` child whose
  directory is neither the repository nor one of the run's own (`OUTSIDE`): it asks git about whatever that path is on
  this host, a directory of the host's or none, so the same self-test has a verdict per host (the recorded case: the
  command-guard's self-test ran git in the paths its cases name, two of them repositories of the host's own). `self_tests.py` turns a passing
  run that has one into a RED labelled `UNKEYED READ`, naming each command and its directory, and records no PASS. ⛔ It is never keyed as the whole tree (the owner decision: "If it
  cannot be resolved, there is a problem/bug"): that would hide a self-test's hermeticity defect as a test that re-runs on
  every gate; and never as a path no tracked file can appear under, whose key would never change (`Tree.under` refuses
  such a path at the call).
A record holds each file's git blob id (the working tree's content id for an edited or untracked file; `-` where the run looked
and found nothing), or for a file the run read ONLY as Python code (a module its imports loaded, the script a Python process
ran as its main; the tracer's `M` and `S` records) its CODE ID, the digest of its syntax tree without positions
(`self_test_inputs.Tree.code`, the module docstring's CODE AND DATA): a comment, blank-line or layout change keeps every
key that read the module as code, and so does a docstring change (for a key a docstring is a comment: the owner's rule
that a comment-only change runs no test, DESIGN-pipeline.md 5.2); a change of one token moves it, and a file also read as
data, declared, or that does not parse is keyed by its bytes. It also holds a digest of what the run saw of each directory (`Tree.digest`) and each searched directory's import key
(the names and the entries that answered them; a record without it is of another shape and no PASS). `--reuse` reports a self-test REUSED, unrun,
while a record's inputs are ALL unchanged on the tree being gated. A self-test that RUNS says why on its console line: `first run: no PASS recorded for <platform>, Python <v>`, or `re-run: N input(s) changed since the newest PASS — a,
b, c (+k more)`. **Every gate reuses** (`gate.py` adds `SELF_TESTS_REUSE` to its SELF-TESTS audit); **CI's `linux-self-tests` and
`windows-self-tests` jobs and the hand-run Linux tool never reuse**, so a PASS reused past a read nothing traced (a PowerShell
or bash process's own reads of a path built at run time, `os.stat`-style probes and `importlib.util.find_spec`, a Python
child started with `-I`, a module search through a finder or `.pth` file a self-test installs) is caught in the merge
group. The `--built` phase reads build output no record covers: it always runs and never records. A Python
self-test whose trace does not show its own file had no tracer, and records no PASS.

**2. The machine-wide budget.** A self-test waits for one of `BUDGET_CAP` places (one per core) before it starts, and holds
it to its end: one OS file lock per place under `<git common dir>/cobol-self-test-slots/` (capacity.py's `ExclusiveLock`,
so a dead holder's place is freed by the OS). N gates therefore share the cores instead of multiplying them. ⚖ It is a budget
of its own and not the gate slot: the slot rations builds and test legs and is held for a whole gate, so moving the
self-tests inside it would make a red self-test wait behind up to three other gates' builds, which is what moving the audits
out of the slot stopped (fail fast). ⚖ One place per core, and a run says whether the cores were its
limit: the GREEN verdict line reports `the host's P processors u% busy` across the phase (`HostCpu`); near
100 % the cores were the limit, and `--budget N` measures a wider width for one run (a measurement only; no gate or CI job
passes it). Measured on CI's 4-core Windows runner, all four places were busy from the 20th second until the last
long self-test, so the places were never short of work; what costs time is the ORDER (a self-test starts in discovery order,
so one discovered late runs alone for the last 50 s).

**3. No verdict from the clock.** A self-test is never RED for being slow. A run still going `HANG_AFTER_S = 3600` s after it
took its place (counted from the place, so waiting behind other gates never counts; far above every PASS measured) is stopped
and reported HANG with its output so far: `=== SELF-TESTS: HANG — … ===`, exit 3, the gate's reason `SELF-TESTS HANG`, never
`SELF-TESTS RED`. ⛔ The stop ends the self-test's WHOLE process tree: each self-test, each audit and each
test host runs as the root of a `scripts/process_job.py` ProcessJob (Windows: started suspended, put in its own
kill-on-close Job object, then resumed, and a job a member starts nests in it; POSIX: a new session whose environment
carries the job's mark, which every process of the tree inherits and a job a member starts extends, so on Linux a member
stays in the tree at any depth of jobs, whatever session it starts and after its parent exits, and a process a read of
the tree found a member stays one while it lives, since a dying process's environment reads empty while /proc still says
it runs; the module's THE MECHANISM states the rule and what it does not reach, and the test hosts' child tree,
`tests/_shared/ChildTree.cs`, reads the same mark, so the two nest across the languages), so a kill reaches an orphaned
grandchild that
`taskkill /T` cannot, and a self-test's own jobs with it, and their output goes to FILES, never pipes, because a pipe an
orphan still holds blocks its reader (a HANG stop itself once waited 87 minutes on one). A kill RETURNS ONLY ONCE EVERY
PROCESS OF THE TREE IS GONE, so the caller can read, move or delete the files the tree wrote: `TerminateJobObject` and
SIGKILL only request the end, and Windows drops a process from the job's pid list before it closes that process's
handles, so on Windows the kill holds a SYNCHRONIZE handle to every member before terminating the job and waits on each
process object (signaled only after its handle table is run down), and on POSIX it stops every member, kills each, and
reads the tree again until no member runs; a member still running 30 s after the kill fails it loudly, naming the pid. A
self-test that exits leaving processes of its tree running has them killed, and its output names them.

⛔ **No process of a gate runs power-throttled**. Windows 11 applies EcoQoS (execution-speed throttling)
to the processes of a session it judges background, which an agent's or the loop's session is, at any priority: measured on
the 32-processor host at 8 % load, a busy child used 0.07 CPU-s a second at BelowNormal and 0.45 at Normal, against 0.99
opted out; a running `audit_code_citations.py` 0.18 against 0.99. The opt-out is per process and a child does not inherit
it (a grandchild of an opted-out child: 0.0). So `process_job` opts out the root of every ProcessJob before it resumes, and
one sweep thread (`_Unthrottler`) opts out every later member of each held job, and every descendant of one by parent link (a process started with `CREATE_BREAKAWAY_FROM_JOB` leaves the job, not its parent: measured, the `java.exe` that `gen-grammar-diagrams.ps1` starts under a test host; a link is followed only when the process holding the parent's pid was created no later than the child, since a recorded parent pid outlives its process and is reused), as it appears; the gate, first thing,
calls `process_job.unthrottle_tree`, which puts the gate process in a Job object that limits nothing (no kill on close,
breakaway allowed) so the sweep reaches everything the gate starts, the build, the audits, the hosts and their orphans. A
refusal is said on standard error, once per process, and changes nothing else: the opt-out decides how fast, never what a
gate finds. The gate's `BelowNormal` priority stays: priority orders the gate behind interactive work, throttling only
slowed it on an idle machine. `process_job.py --self-test` holds it (a root, a grandchild, the tree of `unthrottle_tree`, a descendant that is
no member of the watched job reached by one sweep through its parent link (its parent joins the job after starting it, a shape that depends on no enclosing
job's breakaway rule), a stale parent link not followed, and a control child outside every job that reports throttling allowed).

**Proof.** `self_tests.py --self-test` (`fleet_arms`) runs the phase from four CONCURRENT simulated gates over one planted
repository: a full run records; the gates on the unchanged tree re-run nothing; a changed input (a file read through a name
built at run time, which only the trace sees) re-runs exactly its self-test in every gate, at most the budget's two at a
time; an edited import re-runs only its importer; a planted 60-s self-test under a 1-s detector is HANG; a malformed store
record is skipped. `self_test_inputs.py --self-test` proves the static rule, the git classification, the tracer and the import key (an
unrelated new file changes nothing; a shadowing module, a module or package answering an imported name and a removed module
each re-run);
the case files of `scripts/selftests/gate/` prove every gate reuses and that a hung self-test is `SELF-TESTS HANG`; `scripts/self_test_arms.py`
holds the arms by name, and `self_tests.py --self-test` forbids `--reuse` in CI and the Linux tool. The red file:
`self_tests.py --self-test` (`red_file_arms`) runs a planted self-test RED at once beside a slower one that ends only once
it has read the first one's line in the red file, so the order is what the slower one saw, never a clock; one whole line
per red, in the order they ended; a green pair writes none; a hung self-test is never said; a file that cannot be written
is said and the run goes on. The gate's case files run the real runner over a planted tree as the SELF-TESTS audit of the
real `Host.audits`: a self-test RED once a test host runs beside one that ends only once the hosts are stopped proves the
line printed and the hosts stopped before the slower one ended, and the block naming both; a green pair prints no line;
the audits-only and the named runs print the same line before any block; and a runner another audit's red stops after it
said a red is RED, its block reporting that red.

**4. One scratch-repository fixture.** A self-test that needs a git repository builds and drives it through
`scripts/scratch_repo.py`'s `ScratchRepo`, the one place a self-test's git process starts. `init` and `clone` write the
identity, no automatic maintenance (`maintenance.auto = false`, `gc.auto = 0`) and no signing into the new repository's OWN
config, so every git process in it behaves the same whoever runs the self-test. Every command runs without git's
repository-selection variables, a failed one raises with git's own message (`run` is the unchecked form), and `isolate()`
drops the variables from a process whose code under test runs git itself. `scratch_repo.py --audit` reads every self-test's
syntax tree (a `subprocess` call whose argv is a git argv, a repository created around the fixture, or a nested helper over
the subject's own git runner is a finding); the fixture's own self-test runs it over the real tree and holds the
fixture's rules to that one file (`rule_copies`). **A self-test's scratch directory goes with it:** `scratch_dir(prefix)` makes it in the machine-wide
temp directory and registers `remove_tree` for the process's exit; `remove_tree` makes a refused entry writable and removes
it again, and prints what still cannot go (git's read-only objects defeat `shutil.rmtree(ignore_errors=True)` on Windows,
silently: one host's temp directory held 7,359 such directories). The audit's SCRATCH arm finds a bare
`tempfile.mkdtemp` and any `rmtree(ignore_errors=True)` in self-test code.
**A C# test's scratch directory follows the same rules: `tests/_shared/ScratchDirectory.cs`.** `ScratchDirectory.Create(prefix)`
makes every scratch directory under ONE directory per test host, `<temp>/wiseowl-cobol-tests/<pid>-<id>`, beside
`<pid>-<id>.lock`, which the host holds exclusively until its process ends; `Remove(dir)` deletes a directory whole,
read-only entries included, and reports what it cannot (`HarnessLog.ReportLeft`), never throwing from a `finally` or a
`Dispose`; the host's directory goes at exit, and every host's first `Create` REAPS each host directory whose lock is free or
gone. `LoadAssembly(path)` loads a compiled program from its bytes, so the host keeps no mapping of the file (a witness that
loaded a program by path kept it mapped, and every delete failed on Windows in silence). `ScratchDirectoryDriftTests` holds
every C# file under `tests/` to it (no recursive delete, no temp directory of its own, no assembly load from a path, no delete
in a `try` whose catches are all empty).

**5. One git process per question kind, never one per object.** A Windows process start costs tens of
milliseconds where Linux pays about one, so a script that asks git one question per branch, commit or file is bounded by
process creation (one run summed the script self-tests at 1,444 s on CI's Windows runner and 144 s on Linux, with 3,048 git
processes in `prune_worktrees.py`'s self-test alone). `scripts/git_batch.py` answers a whole list from one process each:
`Ancestry` (one `cat-file --batch-check` and one `git log --stdin <tips> --not <base>`, so `on_base`, `beyond`,
`is_ancestor`, the count ahead and the subjects are read from memory; a tip that names no commit raises, never reads "on the
base"), `diff_names` / `diff_patches` (one `diff-tree --stdin --always` over `<commit> <parent>` pairs), `object_ids` and
`tree_entries` / `blobs` (one `cat-file --batch` each). The survey, the landing check, the planner and the ledger read through
it, `git_batch.py --self-test` holds each reader to the one-process form and keeps per-object ancestry questions out of them
(`per_object_questions`) (1,246, 846, 510 and 286 processes for the four self-tests above, down from 3,048, 1,471, 646, 363).

⛔ **A drift test holds a script self-test's arms from its SOURCE and never runs it a second time.** The
runner is the one place a script self-test RUNS. What it cannot see is an arm deleted from a self-test (which still exits 0),
so a Unit drift test names the arms it requires and `SelfTestArmSource.AssertDeclares` finds each label among the script's
string literals. A drift test that ran the self-test again did so under the test harness's fixed 120 s per-process budget and
went red under load with every arm passing.

**The case layout (kb/Work PB3726).** A converted script's self-test is a directory of case files under `<root>/selftests/`,
found by this runner's rule (b) and held by the layout rule the runner calls before it runs anything
(`scripts/selftest_layout.py`, with its `REMAINING` set of the files that still hold an in-file self-test); the layout, its collector, the rule and the end state are
DESIGN-orchestrator-loop.md §16.2.

**5. The clock proof.** *The defect it removes.* A self-test planted merge-group runs dated the
day before it was written and read them through a real 24-hour window. It passed on its branch, in its merge group and
on main, then went RED for every pull request at 2026-11-01T09:00Z (#960 and #961 bounced with no fault of their own).
Nothing ran a self-test against any clock but today's, and after the expiry the local gates kept answering REUSED/GREEN
from a PASS recorded before it (the PASS key is file content only) while CI, which never reuses, ran it fresh: the local
gate and CI disagreed for a second reason (the CI invariant).
*The rule* (`scripts/self_test_clock.py`, run by `self_tests.py` `Runner.run_one`): a Python self-test whose run opened
a tracked `.py` file (the runner's own files excluded) that CAN read the wall clock (`reads_wall_clock`: `now`, `utcnow`,
`today`, `time.time/time_ns/localtime/gmtime/ctime/asctime/strftime`) is run a second time, in the same budget place,
with the clock moved forward `CLOCK_SHIFT_DAYS` = 400 in every Python process it starts, and passes only if both runs do.
The shim is the first part of the runner's `sitecustomize` (the tracer's directory), so a child inherits it; it moves
`datetime.datetime.now/utcnow/today`, `datetime.date.today`, `time.time/time_ns` and the argument-less
`time.localtime/gmtime/ctime/asctime/strftime`, once each (the self-test checks every one against the unshifted clock),
and leaves `time.monotonic` alone. The detection over-approximates on purpose (an extra run is harmless; the second run is
the semantic check, so nothing is judged from intent); a file that does not parse reads no clock.
*Reuse.* A PASS records `clock: {shift_days, real, until}` (the day the proof reaches, `Clock.until`: recorded at + 400 days for
a shifted self-test, the day it was recorded for a clock that cannot be shifted), and `Passes.lookup` refuses a record
past it (`re-run: the clock proof of the PASS of ... ended ...`), so a reused PASS cannot outlive the proof it rests on.
Only a self-test that cannot read a clock records none and is reused whatever the day. A PASS's detail carries its
version (`self_tests.DETAIL_SCHEMA`): a PASS recorded under another is not reused.
*The clock key (kb/Work PB5226).* The shifted run proves one thing, that no fixture the self-test compares with the clock
expires inside the shift, and only an input that reads a clock, does time arithmetic or carries a date can change that
answer; yet every re-run of a clock-proved PASS re-ran the shifted run too. In one build-stage1 gate, 28 of 42 self-tests that ran were clock-proved and took 6,419 of 10,022 summed seconds, about half of it the
shifted runs; `enqueue.py`, `land_lane.py` and `gate.py` re-ran theirs because `inert_lane.py` and `buildgraph.py`
changed, and neither imports a time module (`inert_lane.py` is in the key: string literals
in its code quote dates). A shifted proof is therefore recorded under its own key
(`clock: {..., key, proved}`; `Runner._proof_key`, `self_test_clock.keys_proof`): of the run's inputs, the self-test's own
file, the proof's mechanism (`self_test_clock.MECHANISM`: the shim and the tracer that installs it), every Python file
that imports `datetime`, `time`, `calendar` or `zoneinfo`, reaches the wall clock, holds a date literal in its code
(`dated_literal`: a string or bytes literal, not a comment or a docstring) or names the shift variable, every
script that reads a clock, every other file that carries a date (`DATED_RE`: an ISO date or a basic `20261111T023340`
stamp), every file whose content cannot be read, and every directory a git command read whole. These are syntactic signs
of time handling: they never find a module that only computes with time values it is handed. The runner's other files are left
out, as `Clock.of` leaves them out. When a `--reuse` run (a gate's) re-runs a self-test because its PASS inputs changed,
and after the first run the run's key equals a recorded proof's inside that proof's horizon (`Passes.clock_proof`),
it does not run the shifted run: the console says `clock proof reused: the shift of 400 days proved <when> holds until
<day>, and none of its N clock input(s) changed`, and the new PASS keeps the reused proof's `proved` and `until`, so reuse
never moves a horizon past 400 days from the day the clock was actually moved. Otherwise both runs run and the console
names the clock inputs that changed since the newest proof. The key is derived AFTER the first run, from that run's own
trace, so a file that starts reading the clock in the change under test is in the new key and the shifted run runs. A run
without `--reuse` (CI, the Linux gate, a hand run) never reuses a proof. *Its residue, named and accepted:* a module with no time import, no clock read and no date literal that does arithmetic or comparison on time
values handed to it (`def ok(today, expires): return today < expires`), or defines a window as a plain number
(`RETAIN_DAYS = 90`) for an unchanged module that compares it with the clock; a date in a data file in a form `DATED_RE`
does not match; and the names in a directory listing. Only dataflow analysis could see the first, and a list of
time-sounding identifiers would be a hand-kept heuristic, so none is kept; `self_tests.py`'s self-test pins it as known
behaviour (an arm a change that closes the gap must update). An edit to one of those reuses a proof it may have changed.
What bounds it: the unshifted run still runs on every re-run, so today's answer is always tested and only the
400-day-ahead answer is reused; every CI run (the merge group's Windows self-tests, class (d) of THE RULE in the `gate` skill
rule, and the nightly) runs both runs fresh, so such a change is caught before main, at the price of a bounce. The detector over-approximates elsewhere on purpose
(`import time` for a duration puts a file in the key): an extra shifted run is the cost.
*The opt-out, declared.* A self-test that compares the Python clock with a REAL one the shift cannot move declares it, with
the reason, among its first five lines: `# SELF-TEST-CLOCK: real — <why>`, and is not shifted. It is
not reused past the day it was recorded either (a declared PASS with no horizon would be answered REUSED
forever while CI runs the self-test fresh). Measured over every self-test (the shifted-clock sweep, repeated
through this runner): the Python ones that compare file modification times, a process's start time or git commit times with
the clock declare it (`capacity.py`, `prune_worktrees.py`, `selftests/orchestrator/plan_wave/test_planner.py`, `orchestrator/test_alloc.py`;
`spec/impact_store.py` did), and so do the runner's own self-test (`self_tests.py`: its arms nest
runners that move the clock themselves and compare it with modification times) and this module's (`self_test_clock.py`: its
arms compare child processes' clocks with its own); every other shifted self-test passed. The runner removes
`SHIFT_ENV` from the environment of every first run, so a run is at the real clock whatever process the runner is in.
Measured at the first gate that ran it: 49 of 138 self-tests shifted, which adds about 30 % to the summed self-test seconds
of a full run (CI; the shifted ones took 46 % of the summed seconds, each run twice) and nothing to a gate whose reused
PASSes are inside their horizon.
*Each reading is the one shifted instant.* The shim derives `datetime.now/utcnow/today` and `date.today` from
`time.time() + shift` through the host zone AT that instant (`fromtimestamp`), never from today's wall time plus a
`timedelta`: the sum is an hour off `time.time()` whenever the host zone's offset 400 days on differs from today's (a
daylight-saving change between now and then), which would make the module's own self-test red on those dates on a
local zone while CI (UTC) stayed green.
*Residue, named.* A PowerShell or bash self-test is not shifted (`Get-Date` and `date` read a clock no Python process
moves; the two PowerShell ones that compare a meter reading with the clock are that sweep's other false reds).
One whose CLOSURE reads a clock is held to the day it was recorded, like a declared real clock. The closure is what the
PASS is already keyed on (`Deriver.closure`: the files its text names, transitively, and the directories it reads whole,
so a sourced helper, a fake and a library are in it) plus the tracked `.py` files its Python children opened (the
tracer's trace); a script of it matching `SCRIPT_CLOCK_RE` (`Get-Date`, `[DateTime]`, `date`, `$SECONDS`, `stat`,
`-mtime`...) or a Python file of it that reads the wall clock makes it so (the first cut read only the
self-test's own text, so `test_orchestrate_lane.ps1`, whose clock reads are in `orchestrate.ps1` and its fakes, recorded no
horizon and was reused forever). Measured: 19 of the 23 PowerShell and bash self-tests are day-bound, an over-approximation
(`date` in a comment) that costs one re-run a day each. A script the closure does not name (a path built from a variable
at run time) is the remaining residue. A clock that is not Python's (an mtime, a process start time, a commit time) cannot be
shifted by this shim: the self-test that reads one declares it real. CI's merge group and the nightly still run every
self-test at today's clock. A clock every process agrees on (libfaketime on Linux, the note's first candidate) is the
root fix for the PowerShell and bash ones.
*No arm limits how long a process takes.* The module's arms compare each child reading with the interval the PARENT's own
clock brackets the child's run in (a slow start-up only widens it), and an allowance (`RESOLUTION`, two seconds in the module's arms, one in the planted `test_child.py`) covers the clocks'
rounding and the whole-second readers, never slowness.
*Proof.* `self_test_clock.py --self-test` (the detection's arms and `keys_proof`'s; the shim in a child process against the parent's
bracketing clock, every function once; a shift across a daylight-saving change under a POSIX `TZ` with a daylight rule;
the horizon, the day-bound clock) and `self_tests.py --self-test` (`fleet_arms`: a fixture written at arm time and compared
with the wall clock is RED in the proof run and records no PASS; the same test deriving its fixture from the clock, a child
process that must agree with its parent, a self-test that cannot read the clock and one declared real; an mtime comparison
undeclared is RED; the recorded horizon; reuse inside it and a fresh run past it; a declared-real PASS of an earlier day is
not reused; a bash self-test reading `date` is day-bound, so is one that sources a helper reading `date` and one whose
traced Python child opened a file that reads the clock; and the clock key, read from the shifts the planted self-test
logs: the key holds its own file and its time-arithmetic helper but not its plain helper, an edit to the plain helper
runs once and keeps the proof's day and horizon, an edit to the time helper or to the self-test runs both, a helper that
starts importing `time` in the edit runs both, a run without `--reuse` runs both, and an expired proof under an unchanged
key runs both).

**6. A file another process writes is awaited through one function.** A self-test that starts a process and reads a
file it writes calls `sharedfile.await_text(path, what)`: a name that is not there yet is looked for again, and a read
Windows refuses is retried, as every read of a shared file is (`scripts/sharedfile.py`). The writer replaces the file
whole (`sharedfile.replace_text`, or a temp file renamed onto the name), so the reader never sees part of it. A wait
for the name followed by a plain read loses a race under load: the rename's own handle holds the file for an instant
after the name appears, and Python opens a file without `FILE_SHARE_DELETE`, so the open is refused. *Proof.*
`sharedfile.py --self-test` replays the refusal with a handle opened as a rename opens it, and fails on a path a wait
asks about and that the same function then reads plainly, anywhere under `scripts/`. A wait is a call handed a
predicate that asks whether the path is there, whatever the callee is named, or a `while` loop whose test asks; the
question is the path's own `.exists` or `.is_file`, or `os.path.exists` or `os.path.isfile` given the path.

#### 3.14.11 The one Python interpreter the gate scripts run

**The rule.** A name on PATH is not an interpreter: on the Windows dev box `python3` is the Microsoft Store alias,
which runs, prints "Python was not found" and exits non-zero; a stock Ubuntu host has no `python`; and in the cloud
image an older `python3` can stay first on PATH. So every gate script runs ONE interpreter, resolved by PROBING each
candidate, in order an explicit `$PYTHON`, then `python3`, then `python`, by running it: a candidate passes only when it
is exactly `toolchain.env`'s `PYTHON_VERSION`, the interpreter CI runs (§1.4); nothing runnable is a
loud refusal, never a skipped check.

**Where it lives.** The probe has to run before any Python can, so it is written once per shell that starts a gate:
`scripts/python-resolve.sh`, sourced by every bash script that runs Python (`build-local.sh`, `linux-gate.sh`,
`battery.sh`, `measure-battery-determinism.sh`, and CI's conformance-shard population steps),
and its PowerShell twin `scripts/python-resolve.ps1`, dot-sourced by `build-local.ps1`. Each sets `PY`; the script then
runs `"$PY"` (bash) or `& $PY` (PowerShell). A script with a verdict line of its own keeps it: `build-local.sh` and
`linux-gate.sh` source the resolver in a subshell and `build-local.ps1` catches the twin's terminating error, so a host
with no runnable Python ends `=== BUILD-LOCAL GATE: NOT RUN [interpreter] — … ===` or `=== LINUX GATE: NOT RUN
[interpreter] (…) ===`, exit 2, as
every other NOT RUN does. `linux-gate.sh --self-test` drives the resolver through that path with stand-in interpreters
(a `python3` below the floor is passed over, `$PYTHON` is probed first, none is NOT RUN with exit 2). Only a provisioner
that installs the interpreter itself (`scripts/cloud/setup-env.sh`, `scripts/wsl/setup-wsl.sh`: `uv python install`)
names one directly. The rule covers the scripts; CI's other workflow steps name the runner image's interpreter
(`python3` on ubuntu, `python` on windows) and are not scanned.

**The audit.** `scripts/toolchain_audit.py` (its `--self-test`, run by `self_tests.py`): no bash script under `scripts/` and no
PowerShell twin of one names an interpreter as a command (`python3 x.py`, `command -v python`, `& python`); every script
that runs `$PY` sources its shell's resolver; and the two resolvers probe the same candidates in the same order with the
same floor probe.

#### 3.14.12 A gate outlives its caller, and a measured tree is gated once

A workflow agent's return kills the process TREE of every background command it started (the harness walks the tree; the
agent's shell is in no job object). A gate whose caller returned mid-audit therefore had no verdict and cost a finisher whose
only job was to re-run the same gate at the same head (wave 1150). The bar: the gate's result is PERSISTED and
AWAITED by the orchestrator, never left to an agent's turn budget.

**1. Detached, and followed.** `gate.py` (what `build-local.ps1` and `.sh` run) makes the run directory and starts the gate
itself (`--run <run>`) through `scripts/detached.py`, THE one launch that outlives its caller: a launcher that starts the
target and exits at once (Windows: its own process group and a console with no window, out of the caller's job where the job
allows it; POSIX: its own session, still in any process job the caller is in). The landing lane starts its runners
through the same function (DESIGN-orchestrator-loop.md
4.9). The run directory holds `gate.log`, `gate.pid`, the self-tests' verdict files (§3.14.10) and, at the end,
`verdict.json`. The caller FOLLOWS it: it echoes the log
as it grows and exits with the gate's own exit code once the verdict file is written, so every caller that blocks on the
`=== BUILD-LOCAL GATE: ` line (agents, `enqueue.py`, a person) sees the same thing; a caller that is killed leaves the gate
running to its verdict. The gate writes `gate.pid` itself, UNDER its worktree's gate lock, so a pid file proves the gate took
the lock. ⛔ **The window before the lock.** The run directory exists and its child is alive for the moment
of interpreter start before the child takes the lock; neither fact says a gate is coming. The launcher therefore records the
child it spawned in `gate.spawn`, and the child's first act under the lock replaces it with `gate.pid`. `gate_runs.gate_phase`
reads a run by THREE facts, never a pid alone (Windows reuses pids): the gate lock is held by a gate writing this run
(RUNNING); else the run has no `gate.pid`, is younger than `START_WINDOW_S` (60 s, read from the stamp in its name) and its
spawn record names a live process (STARTING); else the gate DIED. `enqueue.gate_busy` reads RUNNING and STARTING as a verdict
still owed (exit 12, never exit 14), and `--await` reports STARTING PENDING. To stop a gate, end the process `gate.pid` names.

**2. One way to wait: the verdict file.** `gate_runs.watch` (the CLI `gate.py --await <run> [--worktree W] [--wait-s N]`) reads the
run directory, never a log's tail: the record's line and exit code once `verdict.json` is there; `NOT RUN [verdict]` (exit 2,
BRANCH) when the gate DIED without one; PENDING (exit 4; exit 3 is BUSY) when the wait passes first; `NOT RUN
[run]` (exit 2, ENVIRONMENT) when there is no such directory. A relative `<run>` (`TestResults/build-local/<run>`) names a run
of the worktree that gated it, never of the reader's checkout: `gate_runs.resolve_run` is the one resolution, and the follower, the
rolling wave's await and `reports.Report.gate_state` all read through `watch`.

**3. The handoff.** An implementer or finisher that reaches its TURN CAP while its gate still runs on its committed head, with
nothing uncommitted, returns status `GATE-PENDING` with `gate_run` and `head`, its report's header saying `Status:
GATE-PENDING` and `Gate run: <run>` (MANDATORY-PRACTICES P2's one exception). The rolling wave (`wf_rolling_wave.js`
`settleGate`) awaits the run inside the agent's own ceiling, one window at a time: GREEN continues exactly as a DONE return
carrying that verdict (the finished test, then the branch review), any other verdict sends ONE gate finisher
(`gate_fix_rounds`), and no verdict by the last window, or the ceiling, is STALLED. The persisted verdict also needs no
awaiter: `reports.Report.finished` calls a GATE-PENDING report finished exactly when its run's verdict is GREEN for the
report's HEAD and measured that commit's own tree, unchanged while it ran.

**4. Reuse: a measured tree is gated once.** Every verdict record (schema 5, `gate_runs.RECORD_SCHEMA`) carries the HEAD, the TREE
the gate measured at its start and again at its end (`Host.measured_tree`: the git tree id of the working tree, tracked files
as on disk and untracked files git does not ignore, written through a private copy of the index that keeps the index file's
own mtime, git's racy-git reference; a path `coord.NEVER_WORK` names measures at HEAD's content, so the harness's edit of the
tracked `.claude/settings.local.json` is no difference and a GREEN at a clean commit measures as that commit's own tree), the
base it planned against and its exit code. A gate whose tree and base equal those of an earlier GREEN run in this worktree
whose tree did not change while it ran, written by a gate that ran the whole population (schema 5 on), takes
the worktree's gate lock, answers from that record WITHOUT running an audit, a slot, a build or a host, and says so: `===
BUILD-LOCAL GATE: GREEN — REUSED: tree … at head … was gated in run <the measuring run> and has not changed
since, so nothing ran (run <this run>); that gate: … ===`. It is the self-test reuse rule (§3.14.10) extended to the gate,
keyed on what was measured rather than on a branch or a head; a RED is never reused. A reused record carries its own seconds
(`timings.wall_s`), so `landing_measure.py` counts what each gate cost.

**5. Targets: each test assembly is a target keyed by its declared inputs and the outputs of the generated targets it
depends on, its passes in one store every worktree shares, and a re-gate runs only what has not passed at a target's key
(owner: "If only one test failed, any retry should test only that one case"; owner decision: "This is precisely what
the Unix make and Windows MSBuild utilities are for. They rerun only what is required due to changes.").** THE RULE
(THE RULE, `gate` skill) asks that every case the merge group runs on Windows already ran green AT THE PUSHED HEAD on
this host under the same `toolchain.env`, never that it ran green in ONE run or in one worktree. A gate of tree
fc15c9ace5 went RED on one harness non-observation among 63,000 cases and the re-gate of the same tree spent 58 more minutes
running the 63,000 again; records-85's gate of tree 241f5fbb05 passed all 64,465 cases and was RED only because the
orchestrate self-tests hung, and its re-gate after a merge of main that brought only `kb/`, `DEVLOG/` and three tooling-lane
scripts ran the 64,465 again.

*The targets* (`scripts/buildgraph.py`, declared in `scripts/build_targets.json`, loaded as one checked `Graph`). A target
has a KIND. A `test` target is one gated assembly: `conformance`, `unit`, `repo-drift`, `characterization`. A `generated` target is a
Python command that writes declared OUTPUTS into `<worktree>/TestResults/generated/<target>/`: `conformance-suite`, the
conformance suite's manifests (`conformance-suite/harness/generate.py --out`, the one reader of the test headers). Each
target declares its INPUTS as path patterns, each naming its reader, its exclusions, the FACETS its key covers and the targets
it DEPENDS on. `@build` (what building a test assembly reads: `src/`, the root and test-tree props, `tests/_shared/`, the
package sources and feed, the CLI's Exec scripts) is every test target's. `conformance-suite` declares `conformance-suite/`,
`tests/version-matrix/` (the traceability inventory of both editions, the schema, the construct catalogue, the reserved
words, Annex A.2 and the conformance register), both rule catalogs, the ISO text, `scripts/spec/` and the modules the
generator imports, found by reading it and by a traced run (kb/Work PB5218); its only facet is the toolchain.
`conformance` DEPENDS on `conformance-suite` and declares its own project, the suite (its tests, expected outputs, adapters,
profiles, `harness/run.py` and `config.py`), `tests/nist`, `tests/differential`, the construct catalogue
(`tests/version-matrix/constructs/`, which its tests read directly), `tests/doc-facts`, the modules `run.py` imports and
`scripts/guard*.sh`, and EXCLUDES the generator's own sources (`harness/generate.py`, `cobol_source.py`, `cobol_text.py`): the inventory, the
rule catalogs, the ISO text and `scripts/spec/` are not its inputs, because none of its sources reads them. `characterization`
declares its corpus and its snapshots. `unit` (the compiler's unit tests) DEPENDS on `conformance-suite` as `conformance`
does (SuiteManifest's readers read the generated suite) and declares, besides `@build` and its project, exactly the files its
sources read: the ISO text, the Unicode data, the rule catalog, the word lists, the construct catalogue and the conformance
register under `tests/version-matrix/`, `tests/nist/`, `conformance-suite/` (less `harness/`, the generator's, reached only
through the dependency) and `tests/doc-facts/`; the inventory is not its input. `repo-drift` (the repository's drift tests,
which bind the documents' data files, the records, the scripts a test runs, the CI files, every test source and the names of
every tracked file to each other and to the compiler, and read the inventory themselves) declares every population input
(`lane_classification.Classification.is_population_input`) and depends on nothing. The split between the two is the BUILD TARGETS
audit's, never a list (kb/Work PB5230; below). Every target excludes `@inert` and `@tooling-lane`, the classes the inert lane's
watch proves no compiler test reads. The graph is refused when it is malformed (`Graph.of`): a dependency on an undeclared
target or on a test target (which makes no output), a cycle (named: `a -> b -> a`), a generated program that is not among its
own inputs or is not Python, a hand-off variable a test host's scrub would not remove. `Graph.order` is a topological order.

A target's KEY (`buildgraph.key`, `buildgraph.keys`, `Host.target_keys`) is the sha256 of its name, its FACETS (of the
platform, the configuration the gate builds, `GATE_CONFIGURATION`, and the toolchain), the OUTPUT DIGEST of each target it
depends on (never that target's inputs), and every `git ls-tree -r` entry of the measured tree whose path its inputs match:
object ids, no file read, about 0.7 s for 35,000 paths. A target with no dependency and every facet hashes exactly as in stage
1, so `KEY_VERSION` is unchanged and stage 1's passes of `unit` and `characterization` stand. So a change to the inventory
alone changes `repo-drift`'s key and `conformance-suite`'s, and `unit`'s and `conformance`'s only when the regenerated suite
differs (Bazel's cut-off on an unchanged output, kb/Work PB5231, PB5230); a change to `docs/`, `kb/`, `DEVLOG/` or a tooling-lane script changes none. A dependency
whose output digest is not known is `Unresolved`, naming it, never a key without it (owner decision: "If it cannot be
resolved, there is a problem/bug").

*A generated target is brought up to date first* (`buildgraph.generate`, `bring_up_to_date`, `Generations.generate`), in
topological order, before any test target's key. It is UP TO DATE when the store records an output digest at its key AND its
output directory holds exactly that digest (`output_digest`: the sha256 of every file's relative POSIX path and content hash,
in path order; no absolute path, time or platform). Otherwise the directory is removed and the command runs under a Python
audit hook (`TRACER`, `traced_run`), and the generation is REFUSED, naming what stopped it, when it exits non-zero, OPENS a
tracked path its inputs do not match (an input excluded as `@inert` included: then the classification is wrong; the run's
bytecode cache is a fresh empty directory of its own, `sys.pycache_prefix`, so every Python source it executes is opened,
whatever loader runs it, an import or `spec_from_file_location` + `exec_module`, and a warm `__pycache__` in the worktree is
never read), OPENS or LOADS compiled code from inside the worktree (a sourceless .pyc, a
compiled extension, which raises no open event and is found in the module list the tracer writes at its end: code with no
tracked source the key could cover), LISTS a tracked directory no input lies in or under, STARTS a process (whose reads no
hook sees), writes a file its outputs do not
declare or leaves a declared output unwritten, reproduces NOT the digest the store records at that key (`Nondeterministic`:
the outputs are kept to compare), or runs while the working tree changes (`TreeMoved`). Only a first generation at a key is
recorded (its digest, file count, seconds, worktree). A gate whose generated target is refused ends RED before any host: a
dependent run on another suite would be recorded under a key it did not run. The generator's seconds: about 13 s traced.
THE TRACE'S RESIDUE: an existence or stat call (`Path.exists`, `is_file`, `is_dir`, `os.stat`, …) raises no audit event.
The STATIC half of the declaration (`buildgraph.static_check`, part of the BUILD TARGETS audit)
covers it before any run: the program's import closure (`source_reads.import_closure`, every import, a lazy one included)
lies in its inputs, and every existence or stat call in the program and its closure, outside self-test functions, probes a
path under its inputs when `source_reads.static_dir` can decide the path from literals and the module's static names; a call
it cannot decide is a finding until the target's `judged` map states, under `<file>|<function>|<call>`, why the path is an
input, and a judgment that names no call any more is a finding.

*The host runs the suite its key names* (soundness, kb/Work PB5231). The gate hands each dependent's host, and its
`--list-tests`, the output directory of each generated target it depends on, in the target's declared variable
(`WISEOWL_COBOL_GATE_SUITE`; `host_env`, `test_population.list_population(handed=)`), set after the scrub so no stray one
reaches a host. `SuiteManifest` reads that directory when it is handed one and generates its own only when it is not (a hand
run, CI): one generation per gate, and the key a pass is recorded under is the digest of the suite the host ran. After the
hosts, the gate digests each handed directory again (`_check_generated`): a change is a RED reason (`GENERATED OUTPUT
CHANGED`) and the dependent's pass is not recorded. A host that was handed nothing generates its own and records
`GENERATED-OWN  <target>` in its observation log (`SuiteManifest.OwnGenerationMark`); a gate whose dependent host log holds
it is RED (`GENERATED BY THE HOST`) and records no pass, so inside the gate the fallback cannot stand. Only the gate's runs
are keyed: a hand `dotnet test` or a CI run generates its own suite and records no pass in the store. A pass records the
output digests it was keyed on (`depends`). The BUILD TARGETS audit admits a read of the dependency's PROGRAM only at its ONE
hand-off site, the source that names both the variable and the own-generation mark; a second source that runs or reads the
program reads every input of the generator, none in the dependent's key, and is a finding. The verdict line names each generated target (`conformance-suite generated in 13.1 s
(output 1a2b3c4d5e6f, 5 file(s))` or `… up to date …`) and the record keeps `generated`.

*The store* is the one store (`keys.Store`, DESIGN-pipeline.md 5.2) in the git common directory: a target's record (the
counts, the facets, the worktree, run and head that proved it) is a PASS observation filed at the target's key alone
(`keys.target_key`, `Store.record_target`, `Store.target_record`), since that key is the one CI computes (§3.14.14). A target is UP TO DATE exactly when
the store holds a pass at its key: that is the only rule, so a pass recorded in worktree A is up to date in worktree B at the
same content (a branch re-cut from main, a second worktree). The store holds only what was proven: after its population check,
`PassCarry.record_passes` records each assembly whose host was green (or that needed no host because its carried passes covered
it) and whose population was EXACT, and whose KEY did not move while the gate ran. **A pass is keyed to its target's
declared inputs, never to the whole tree**: the gate computes every key again at the tree it measures after
the hosts (`PassCarry.end_keys`, recorded as `keys_end`; a generated dependency's digest read from the store at its key
there), and a target whose end key equals its start key had no input change while it ran. Before this, `record_passes`
recorded nothing when the tree moved at all, so a plan file committed while a gate ran (golden-2002-8, run
000002-20261116T031738Z: 3,184 s, `recorded: []`) voided three passes whose keys it did not touch, and the next gate re-ran
Conformance, Unit and RepoDrift at the same keys. A target whose end key differs or cannot be resolved records nothing; the
whole-gate REUSE (section 3.14.12) still needs the whole tree unchanged, because it answers for the audits too. A red, a
partial or an unmeasured population records nothing.

*A gate, per target.* After the lane (section 3.18) says full, the gate computes each target's key and asks the store. A
target up to date starts no host and is not listed; its verdict-line entry is `<assembly> up to date (run <run> of
<worktree>, N cases)`, and the record keeps `keys`, `up_to_date` (each target's pass: its worktree, run and evidence
directory) and `recorded` (the passes this gate wrote). When every target is up to date and the change touches no script,
nothing is fetched, built or run: the audits run and the line says `GREEN — EVERY TARGET UP TO DATE (kb/Work PB5207,
PB5218): the store holds a pass at each target's key: …; what ran now: the audits, GREEN`. A change that touches a script owes
the post-build self-tests (section 3.14.10), which need a build: that gate builds and runs them and starts no host for an
up-to-date target. The audits are never carried: every gate runs them at its own tree (the script self-tests among them when
the change touches a script, each re-run where its recorded inputs changed). An audit that turns RED after every test host
has exited (a self-test that hangs past the last host) stops no host (`_Live.stopped_any`): the hosts' results are whole, the
populations are checked, each exact green one's pass is recorded, and the verdict is RED for the audit alone.

*At a target's key, a re-gate runs only what has not passed* (`PassCarry.carry`, `Legs.plan`). For each target that is not up to
date, an EARLIER RUN of this worktree counts when it is a full-lane run (schema 5 on) that measured its own tree, is not
itself a REUSED record, and recorded THIS key for that assembly, a key that did not move while it ran (`tree` equals
`tree_end`, or its `keys_end` names the same key; an audit-stopped run has no `tree_end` and counts for
nothing). Its PASSES (`test_population.passed_cases`: a definition with
a Passed result and no Failed one; a failed case, a harness non-observation and a skip are not passes) are carried. The gate
lists that assembly's population first (about 2 s), writes the listed names the carried passes do not cover to
`<run>/only-<assembly>.txt` and hands the path to its host as `WISEOWL_COBOL_GATE_ONLY` (`host_env`, the one place a host's
environment is made); an assembly with nothing left has no host, and one whose host was red for a reason its cases do not
explain (`red_explained`) runs whole. The test framework's `GateOnly` (tests/_shared/Gate/GateOnly.cs, beside `GateShard`) runs
exactly the discovered cases whose display names the file holds, and refuses the run when the file is unreadable or names
none; discovery never sees it, so `--list-tests` is still the whole population. The population check composes the same way:
`test_population.check(..., carried=)` counts a carried pass as ran only when this run did not repeat that name and the
listing printed it, so a case neither carried nor run is still a named NEVER RAN, and the verdict line says `N carried from
run(s) …`. The per-case evidence stays in this worktree's run directories (the store holds whole-target passes only); the
earlier runs' trx stay as long as `KEEP_RUNS` keeps them, and a pruned source costs a larger retry, never a wrong verdict.

*Reading the evidence.* `gate_runs.measuring_runs` is the ONE resolution of the run directories that hold a verdict's evidence: the
run that measured it (or the one a REUSED record names), `composed_from`, and the run of every target the store showed up to
date, in whichever worktree recorded it, while it exists. The landing lane's classification of a merge-queue red reads the
branch's trx through it. A gate that found a target up to date or carried passes writes no growth sample (section 3.14.13),
and `perf_baseline` refuses a composed one (it ran part of the population).

*The declarations are checked, not trusted.* The BUILD TARGETS audit (`python scripts/buildgraph.py check`, one of the
gate's AUDITS) reads every test source of an assembly and each `tests/_shared` file it uses (by the top-level types it names,
transitively) and finds every repository read it spells: a `TestRepo` helper with its leading literal segments (a collection
expression's elements included), a listing of a helper's directory by a literal pattern, `Path.Combine(TestRepo.Root, "…")`,
a string literal rooted at a top-level tracked directory, the directory a `TestRepo.Within("dir/", path)` declares (a
computed path held to that directory at run time, which throws otherwise), the two trees `TestRepo.SuiteCase` lists, the
literal head of an interpolated path (`$"tests/d/{name}"` reads `tests/d/`), and every `Under` prefix of every declared
`TreeScope` (a prefix ending in `/` is that directory, any other the directory holding it, a top-level one the whole tree).
A member that IS the root (`static string HostRoot => TestRepo.Root;`) is followed: each use of it is judged as a use of the
root. A use of the root is TEXT, no read, exactly when it lies in a comment or a literal's text, is made relative
(`Path.GetRelativePath(TestRepo.Root, …)`) or named (`cref`, `nameof`), or is an interpolated hole neither neighbour of which
is a path separator or the string's own quote (`$"… '{TestRepo.Root}' …"`); a hole followed by a separator reads the
literal path after it; any other use is a bare root (a form the audit cannot classify is a read,
never text). A read outside the target's inputs is RED, naming file and line, until it is declared with its reader. A read
of the PROGRAM of a target it depends on at that target's one hand-off site (`SuiteManifest`'s `generate.py`, the run a host
makes only when no gate handed it the suite) is reached through that dependency and belongs to it, counted in the verdict
line; the same read anywhere else, a read of an excluded path, or of the dependency's INPUTS (the inventory), is a finding. A
dependent assembly whose sources do not name its dependency's hand-off variable is a finding. A generated target's declared
inputs are proved at every run of it by its trace. In a
target declared NARROWLY (without `@population-inputs`), a bare root is RED too, naming file and line (owner decision: "If
it cannot be resolved, there is a problem/bug"): resolve it to a literal or a `Within`, or judge THAT
STATEMENT by hand with a true reason, `<file>|<the statement's line, trimmed>`, so a new root in the same file is never
covered by an old judgment. The shared files' judgments sit once under `build.judged` for every target that uses the file
(TrackedTree's `git ls-files`, PythonInstrument's working directory, GateLegAudit's root as text); a judgment nothing matches
is a stale finding. Only `repo-drift`, which declares every population input, counts its bare roots in the verdict line.

A read is judged at its RESOLVED path, its `.` and `..` segments resolved (`TestRepo.Src("..", "tests", …)` reads `tests/`);
one that climbs out of the repository is a finding by name in any target. A read that names no tracked path
is dropped only when it is provably no input: a build output (a `bin` or `obj` segment) or a path git ignores (`git
check-ignore --no-index`, a cache, a scratch or a generated location); anything else in a narrow target is a finding, a typo,
a stale path or a file not yet made, until it is corrected or judged (`<file>|<read>`) with its reason: Conformance's
CompiledProgramCacheDriftTests names its own scratch directory's `src/prog.cob`, Unit's SharedReadCoherenceDriftTests asserts
a deleted runtime file stays absent.

*The one-home rule, extended*. A test source reaches the repository only through `TestRepo` (the one locator,
held by RepoDrift's `TestRepoDriftTests`) and scratch space only through `ScratchDirectory` (`ScratchDirectoryDriftTests`).
In a narrow target the audit refuses every statement that reaches the file system another way: a base-directory anchor of
the one-home rule (read from `TestRepoDriftTests.Anchors` itself, `buildgraph.root_anchors`, so the rule keeps one list),
`Environment.CurrentDirectory`, an assembly's location, an environment variable read on a line that forms a path, a string
literal handed to a System.IO call as its path, or a rooted literal handed to `Path.Combine`/`Join`; unless that statement
carries a hand judgment with its reason. It refused Unit 21 statements (15 its own, 6 shared), Conformance 8
(2 and 6) and Characterization 6 (the shared six: TestRepo's three, HostLoad's three); each is judged: the locator, a Roslyn
compilation reference to a loaded assembly, a `/proc` counter of the host, the working directory as expected TEXT, a build
output beside the host. ⛔ This audit is the EARLY WARNING; the SOUND net is the dynamic proof (kb/Work PB5235: a CI shard
fails when a test opens a tracked path outside its target's declared inputs). Only the dynamic proof sees a path computed in
a child process (a script or a compiled program a test runs), in native code, through reflection, or formed at run time
(read from a file, built in a loop, passed through a helper the audit does not follow), and what `repo-drift`'s bare roots
read.

*Re-derived evidence* (`gate.py --rederive <run> [--dry-run]`, `PassCarry.rederive`). A run whose gate predates this (or that an
audit stopped) may hold complete green results under a record that says `populations: {}` and `tree_end: null` and recorded
nothing in the store. The re-derivation proves, or refuses naming what is missing, that its record is a full-lane one; its
recorded toolchain is this host's; every gated assembly's host exited 0, its log ends in the host's own `Passed!  - Failed: 0,
Passed: P, Skipped: S, Total: T` line and its trx is COMPLETE against that line (`gate_verdict.result_outcomes`: T results, P Passed,
S NotExecuted; results, not definitions, because theory rows that share a display name are one definition); every reason is
an audit's; and its tree stood while it ran, which no file of the run records, so the evidence is the worktree's: the run
measured HEAD's own tree (`tree` equals `head_tree`) and HEAD's reflog puts HEAD at the recorded head at the run's start (its
`gate.pid`'s time, written before the tree was measured; the filesystem's clock, the hosts' and the reflog's, never the
driver's) with no move until the hosts' last write. Its residue, written into the record: an
uncommitted edit made while the run ran and undone at ANY time before the re-derivation is in no reflog, where the live gate,
which measures `tree_end` after its hosts, would have refused it. Each target's key is computed from the RECORDED tree, and a
dependent target's from the generated output the RUN recorded it was handed (`PassCarry._rederived_keys`: a run whose recorded digest the store now contradicts is refused naming both, and a run from before the hand-off has
its Conformance REFUSED (never stored or carried; its host generated its own suite). A proved
record keeps its verdict, line and exit code (RED), gains `tree_end`, `keys`, `audit_reds` and `rederived` (when, the
evidence, the residue, per assembly "stored" or "passes"), and the original stays beside it as `verdict.original.json`. An
assembly for which a run at the same key kept the listing (`listing-<asm>.txt`) is checked EXACT against it by the live check
and its pass is RECORDED in the store; one with no listing is left to the next gate, which builds, lists, runs only the cases
the carried passes do not cover, checks the population EXACT and records the pass then. Neither can turn a partial run into a
pass.

#### 3.14.13 The growth trigger, and the program differential it built 

The whole-population gate grows with the suite (Conformance: 10,503 cases, then 20,406), the owner's
"drift back to more delay" built in. PIPELINE-REVIEW.md §3.4 answers with a TRIGGER, and nothing is built until it fires:
**the weekly median of the code lane's test phase (`timings.tests_s`) exceeds 6 minutes, or Conformance exceeds 1.5 times
its 20,406 cases (30,609).**

**The mechanism** (`scripts/gate_growth.py`). A gate's `verdict.json` goes with its worktree when the branch lands, so a
week of them is never on disk at once. `Gate._record_growth` therefore writes one small file per GREEN code-lane gate that
ran its hosts (a RED, a REUSED or COMPOSED verdict and the inert lane are no sample) under `<git common dir>/cobol-gate-growth/`: the
run's UTC start, `tests_s` and the Conformance cases discovered. `gate_growth.py status` reads the trailing 7 days and
prints one line, which `session_probe.py` shows every session: **WITHIN**; **FIRED** (the population arm needs no window;
the time arm needs a complete one); **PARTIAL** (the samples span under 7 days or number under 10: the median is shown, never
judged, because one afternoon of a dozen concurrent gates is not a week: the first reading was a 7.7-minute
median over 16 gates in a single day, the box's three-gate steady state of §3.14.5); or **NOT MEASURED**. FIRED exits 1 and
names the next step.

**The differential: built, when the trigger fired** (`GATE GROWTH: FIRED (time) -- test phase median 653 s
over 304 gates (limit 360 s); Conformance 27004 cases`; owner: "Fix"). It was to be built only if the median fraction of
changed programs over the newest 20 non-runtime landings is under 10 % (`python scripts/arch/emit_fraction.py`, through the
architecture oracle, `scripts/arch/capture_oracle.py`: one capture mechanism), measured below at 0.00 %.

*The rule* (`scripts/gate_differential.py`). A local code-lane gate in which Conformance is not up to date at its key does
not run a Conformance case that is BYTE-IDENTICAL IN EVERY INPUT to a case that already passed on this host. Two digests
decide it, each of inputs only:
- the **harness key**: every input of the Conformance target whose class is `everything`, the target's facets (platform,
  configuration, toolchain), the generated suite manifest's content that is no case's entry, and the differential's own
  inputs (the capture's host `tests/WiseOwl.Cobol.ArchOracle/`, `scripts/gate_differential.py`, `scripts/buildgraph.py`
  and the classification itself);
- the **case digest** of each listed case of a carried family: its theory and row (edition, id), its suite-manifest entry
  as the generator wrote it, the blob of every file that entry names (source, data, expected output) and the oracle's three
  digests of the compile its theory performs: the emitted C#, the diagnostic stream and the PROGRAM BYTES (the assembly and
  its runtime configuration; `ArchOracle.Observation.Program`).

A case is carried when the store of passed cases holds its digest at this gate's harness key; every other case runs. So a
case runs when its program or diagnostics changed, when its entry or a file it names changed, when it is new, when no pass
stands at the harness key (any change of an `everything` input), and whenever the digest cannot stand for it exactly: a case
of no carried family (every hand-written theory, NIST, the version matrix, the optional-word sweep, the runner-drift
comparison: about 10,000 of 26,587), a truncated or twice-listed display name, a multi-unit, server or
flagged test (its other compiles are not the oracle's), a compile that threw in the capture, and a program that reads the
compile clock (WHEN-COMPILED: its bytes differ every compile; 7 of 21,574 compiles). The carried families are the suite's
two theories, `SuiteTest_IsNoWorseThanItsVerdictAllows` (an accept test) and `WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic`
(a refusal): 16,544 of 26,587 listed cases have a digest.

*The classification* (`differential` of the `conformance` target in `scripts/build_targets.json`, read by
`buildgraph.Differential`). Every input the target declares is classed by its own pattern; a narrower pattern classes a part
of one, and the longest pattern a path lies under wins:
- `program`: `src/`, the compiler. A carried case is compiled in process, so the compiler reaches it only through what it
  emits and what it reports, both in the case digest. Program BYTES, not C#: a change to the C# to assembly step (Roslyn's
  options, the reference set, the packager) changes them, and Roslyn's deterministic emit puts no output path in them (probed:
  one program compiled in two directories is byte-identical; two captures of the whole population differ only in the 7
  clock readers). Nor do they depend on the CHECKOUT's path: a program's PDB records the MVID of each
  assembly it is compiled against, and the PDB's hash is folded into the program's deterministic MVID, so a runtime whose
  own bits named its checkout (the PDB path in its debug directory, the document paths in its PDB) made every program differ
  per worktree, and a pass recorded in one worktree carried none of the suite's accept tests in another. `Directory.Build.props`
  maps the checkout's root to `/_/` (`PathMap`) for every build, and `CompiledProgramCacheDriftTests.NoBuild_RecordsItsCheckoutPath`
  holds it. The cost, taken on purpose: a stack trace and an IDE's navigation show `/_/src/...` in every configuration, since a
  map in some configurations only would give those builds per-worktree bits again; a test that opens a recorded path maps it
  back through `TypeReferenceWalk.SourceOf`, the one place (`TypeReferenceWalk` reads a PDB document's first comment through it;
  `RecordedBuildPathTests` holds it).
- `case`: `conformance-suite/cases/`, `conformance-suite/wiseowl/cases/`, `wiseowl/diagnostics/`, `wiseowl/options/`. A
  file there reaches a case as a file its entry names (staged byte for byte by `ConformanceSuiteRunner.Stage`, so in its
  digest), as library text its compile reads (so in its program digest), or through the generator into its entry.
- `uncarried`: no carried case reads it. The two carried theories judge in process
  (`ConformanceSuiteRunner.JudgeObserved` through `JudgedSuite`) and read only the generated manifest, the files an entry
  names, the adapter and the profile (`ConformanceSuite.LoadCompiler`); a file only the generator reads reaches them through
  the manifest, which the harness key and the case digests already name. So the class is in neither key, and the tests of no
  carried family that do read it always run. It holds the compiler-neutral runner and its modules (`conformance-suite/harness/`,
  run by `ConformanceSuiteRunnerDriftTests` and the runner-drift comparison), the suite's baselines, measurements, points and
  status-read records, `measured-scope.json` and `implementor-defined.json` (generator inputs), the NIST corpus, the
  differential goldens, the construct catalogue, the doc facts, the guard scripts and the Python modules `run.py` imports.
  `buildgraph._differential` refuses it for code compiled into the test host or a build input (the target's project, a C#
  source, any `@build` input): every class of the host runs in the one process the carried theories run in, so such a file
  reaches them through that process (its environment, working directory, static caches) and stays `everything`.
- `everything`: the runtime (`src/WiseOwl.Cobol.Runtime/`, which the program digest leaves out: the runtime copy beside a
  program is its build output), the harness (`tests/WiseOwl.Cobol.Tests.Conformance/`, `tests/_shared/`), the rest of
  `conformance-suite/` (the adapters and profiles a carried theory reads, and any path not classed narrower), every build
  input, and every other declared input. In doubt, `everything`; a path leaves it only on a measured cost and a stated
  reader.

*Why `uncarried` was added (measured).* The differential carried 0 cases in 29 of the 35 gates
on this host's worktrees that ran it: every carry needs a pass recorded at the same harness key, and the key moved with
most landings. Over the 50 landings to `0e2a861d0c`, 22 moved it; re-classing the paths above leaves 15 (the runtime 11,
the Conformance project 4, `tests/_shared/` 4, `Directory.Build.props` 2, the differential's own inputs 1, some landings
several). The project and `tests/_shared/` were left `everything` for the reason the refusal states; together they cost 3
of the 50 landings.

`buildgraph.load_targets` refuses a declared input with no class and a class under no declared input, so the BUILD TARGETS
audit (`buildgraph.py check`) is the drift test: an input added to the target and left unclassified fails every gate. This
is the failure class that ended the impact map (a hand list of "what a change can reach" that a new
read escaped). Here the list is the target's own declared inputs, whose completeness the BUILD TARGETS audit already holds,
and a path is classed by structure; the one class that rests on what reads a path, `uncarried`, names that reader in its
reason and is refused for anything compiled into the host or building it.

*The capture* (`WiseOwl.Cobol.ArchOracle digests [--only IDS]`, through `Host.oracle_digests`): the oracle's compiles
(`ArchOracle.Population`, the suites' own option builders) in the test host's scrubbed environment, from the test host's working
directory, handed the suite the Conformance host is handed. THE CAPTURE AND THE HOST COMPILE EACH PROGRAM ONCE:
the capture's compile goes through the compiled-program store the host compiles through (`ArchOracle.OracleCase.Digest`, not
`Observe`, which compiles for real and also hashes the emit tree and the IL), so a program either one compiled is a hit for the
other, and the digests of a hit are those of the compile it replays: a hit hands back the inputs the first compile recorded
(`CompilationInputs.Replayed`, the files it read, the probes it made and the variables it consulted, verified by the lookup), and
its restored C#, assembly and runtime configuration are the bytes the first compile wrote, so a case's digest is the same
whether its program was compiled or restored (`ArchOracleDriftTests.AnObservation_IsTheSame_WhetherTheStoreIsColdOrWarm`). A
capture with the store off would compile the carried families twice on every gate, once for the digests and once in the host:
about 20,000 compiles twice. A program the store may not hold (it read the compile
clock, or the repository) is compiled by whoever asks. The whole population is 21,574 compiles: 76 to 86 s on the 32-core
box beside other gates, 180 to 210 s beside this gate's own hosts. Two rules make it pay:
- *The captures* (the one store's `conformance-capture` family: `gate_differential.CaseKeys.capture`, one observation per
  compile, its detail the oracle's digests, recorded when the compile is made). The COMPILER KEY is the harness key
  and every `program`-class entry; a capture's key is its facets and, as its own part, the compiler key with the case's
  own inputs, plus the key code and the host's environment every key holds. A compile reads only the compiler, the harness and the case's own inputs (its source and
  declared files are staged into a scratch directory that is its copy library), so a row stored at this compiler key for a
  case with the same own inputs is the compile this tree would make, and it is reused. Only the rest are compiled
  (`--only`): a landing that changes no compiler source compiles only its new and changed cases; one that changes the
  compiler compiles every case once, and records each compile for the next gate at that compiler.
- *A deferred plan* (`Legs.run_hosts`), in every gate. Unit, RepoDrift and Characterization start at once, and the
  Conformance host's plan is a callable its own thread runs: the capture, the selection, and the ONLY file of the cases left
  (the retry channel of kb/Work PB5099: one `Carry`, one plan, one population check; `NO_HOST` when every case is carried).
  When no pass set stands at the harness key the selection carries nothing, the whole population runs on the store the
  capture filled, and the pass the gate records writes the set and the capture. The capture runs ahead of the Conformance
  host, never beside it: beside it, the two would compete for the cores while the host compiled the same programs again.
- *The gate measures its own CPU*: the verdict's `runs` carry each host's `cpu_s`, the CPU seconds of its whole process tree
  (the job's accounting), and `differential.capture_cpu_s` the capture's, because wall time on a box three gates share says
  nothing of what a change costs.

*Measured* (CPU seconds of the process trees from the job's accounting, the carried families alone, the 20,789 cases of the
two theories, on a quiet box). The capture with the store off 361 s and the host over an empty store 1,423 s, 1,784
together; the capture over an empty store 472 s (it writes the entries: 19,814 of them) and the host after it 1,067 s
(20,361 of its compiles are hits), 1,539 together: 245 s less CPU, and the wall of the two legs 229 s (82 + 147) against the
host's 325 s alone with the capture beside it. The 1,067 s the host still spends is not compiling: each accepted program is
run as a process of its own (`dotnet <dll>`, 85 ms of CPU for a suite program, measured over 40 runs, unchanged by
`DOTNET_gcConcurrent=0` and `DOTNET_TieredPGO=0`), 7,886 of them, about 670 s: the cost a CARRIED case saves, which the
capture store and the pass set do not touch. A whole gate (nothing carried, the store holding the accept programs of an
earlier capture): Conformance 2,929 s of CPU, Unit 2,109 s, RepoDrift 426 s, the capture 130 s.

*Measured* (the 32-core box with other fleets' gates beside every run, so a figure is a reading, not a bench):
the whole population had a test phase of 575 s, Conformance 574.5 s and Unit 288.1 s; a
compiler change (a seed altering one program) 314.6 s, its capture of 17,043 compiles 90.4 s, then 9,923
Conformance cases in 220.4 s, RED on exactly the altered case; a change to one case's source 292 s, its capture
reusing 17,042 compiles and making 1 in 6.5 s. The floor is the rest of Conformance: its 9,853 cases of no carried family (the hand-written theories, NIST, the version
matrix, the optional-word sweep) took 387.7 s of the 9,923 the seeded gate ran. Carrying them needs their own digest rule
(their compiles are the oracle's too: NIST, the matrix and the sweep are enrolled; the hand-written theories compile inline
source), which is the next lever after Unit.

*Measured* (the verdicts of 52 gates on this host's worktrees). The test phase is Conformance's
wall time (median 1,028 s; Unit 538 s and RepoDrift 198 s run beside it), and in an uncarried gate the suite's accept theory
holds 64 % of Conformance's test-seconds (6,029 of 9,364 s), NIST 10 %, the refusal theory 2 %. Of the gates in which a pass
stood at their harness key, every one in another worktree than the pass's carried the refusals alone (12,095 of 19,450
carriable): 7,342 accept programs had a new program digest although 4 of their C# texts had changed, because the runtime's
MVID named its checkout. With the checkout's path mapped, a program is one byte string in every worktree (probed: the
runtime and three suite programs built and compiled in two directories are byte-identical).

*The carried cases* are the one store's `conformance-carried` family (DESIGN-pipeline.md 5.2): each case with a digest is
keyed by its declaration (`gate_differential.CaseKeys.case`: the facets, the harness key, its own inputs, its case digest,
the key code and the host's environment) and CARRIED when the carry rule holds there (a PASS and no red a kb/Work defect
has not named). Every case a gate RAN is recorded at its key from its host's trx, PASS or RED, whatever the host's
verdict, while the Conformance target's key did not move (`Differ.record`): a red run's passed cases carry into the next
gate, so do those of a run an audit stopped after the Conformance host wrote its trx, and a red keeps its case running at
its key. An observation file not written for 21 days is pruned, at most once a day (`keys.Store.prune`). It never
travels: CI selects nothing (below).

*What the verdict says.* The Conformance entry counts the cases it ran out of the listing, and the line adds `Conformance N
carried as byte-identical to passed cases at harness key <12> (program differential)`; the record keeps
`differential` (the harness key, whether any case's key held an observation, how many carried, how many ran by which rule, how many recorded). A
carried selection hides no red: a case that runs and fails is RED, and the population check is the one of kb/Work PB5099.
A differential gate writes no growth sample (it is not a whole-population measurement). Every gate whose differential
made a selection, of any verdict, writes a DIFFERENTIAL sample instead (`Host.record_differential`,
`gate_growth.record_differential`, `<git common dir>/cobol-gate-growth/differential/`): its harness key, whether a pass set
stood there, the cases carried and the carriable ones (the carried families' cases with a digest). `gate_growth.py status`
prints their window as a second line, `=== PROGRAM DIFFERENTIAL: carried C of D carriable cases (P %) over N gates; K
carried none (J with no pass at their harness key, over H distinct keys) ===`, a reading never judged, so a key that stops
recurring is seen in every session's probe instead of in a hand count of gate logs.

*What a case's compile and run read beyond its digest* (the independent review,
`HUNT-gate-differential.md`, F1 to F3; each rule below has a self-test arm that fails with it removed):
- *The compile's ambient inputs.* Their one record is the compiler's own, `Frontend.CompilationInputs` (the record the
  compiled-program cache keys and replays on). A compile that read the environment (a `>>DEFINE … AS PARAMETER`,
  §2023:7.3.11.4 GR4: `g2df04_parameter_environment`, `pb1367_define_general_format_alternatives`), the external
  repository, or the content of any file outside its own scratch directory, or that found anything a probe asked there, is
  `ambient` (`ArchOracle.Ambient`): its program has no digest, and it is never carried. An observation always compiles for real (`CompiledProgramCache.Cold`), and the store's staging directory, named by its content, is the compile's own place, so the classification never depends on whether the store was warm. The capture runs with the store off.
- *What a compile did NOT find.* The default library searches the working directory first, so the capture compiles in the
  directory VSTest starts the Conformance test host in (its assembly's output directory), and each compile's absent probes
  outside its scratch directory are part of its row: a case one of whose absent probes now exists is not carried, as the
  cache's replay refuses it.
- *What the run reads.* Every test host and the capture start from ONE environment, `test_population.product_clear_env`
  (`test_population.test_host_env` adds English, and is the environment every `dotnet test` starts in: the gate's
  hosts, its settlers, and a `pipeline run` test case): the
  scrubbed environment less every product variable (`COBOL*`, `WISEOWL_COBOL_*`: the sort budget, the fixed clock, key
  checks, collation and CLDR directories, the cache switch). That closes the hole for the whole-target store too: a shell
  variable cannot make a pass stand for a run its key does not name. The installed .NET runtimes (a compiled
  program's runtimeconfig rolls forward to the newest 11.0 patch) and the process's locale are in the harness key
  (`Host.run_facts`); the whole-target key does not yet name the runtime, a residue registered with the landing. The
  calendar is in no key, for a carried case as for an up-to-date target: a verdict that depends on the day a case runs is
  that test's defect, and it reddens a whole run as well.

*On Windows a carried case runs NOWHERE at the landed tree.* The merge group's Linux leg runs every Conformance case in
Release, but its Windows leg accepts the pass the landing published at the Conformance key and runs nothing of it. So for
Windows behaviour the carry rule is the only thing standing between a wrong key and main: a key that leaves out an input
is a Windows-only false green that only a later full run would expose. That is why every input a carried case reads is
either in a digest or makes the case uncarriable, and why "in doubt, `everything`".

*The landing and the merge group.* `enqueue.py land` reads a GREEN record at the tip, and a differential GREEN is one. The
pass it records stands at the Conformance key, so the merge group's Windows leg accepts it like any other: THE RULE (CLAUDE.md
Testing) becomes "every case the merge group runs on Windows already ran green at the pushed head on this host, OR is
byte-identical in every input to a case that ran green on this host". The merge group itself selects nothing: its Linux leg
runs every Conformance case in Release, and its Windows leg runs every case of each target with no pass at the merged tree's
key.

*Why not a manifest the merge group writes* (the design before it was built). The merge group's token reads the repository
and never writes it (`permissions: contents: read`; section 3.14.14: "The ref adds no new writer"), and a manifest of main's
programs would still need a pass of each case at the same harness to carry it. The store already holds such passes, keyed
by inputs: the passes of every gate on this host, main's tree among them whenever a landing's branch was gated there. One
mechanism, no second store, no CI write.

**What was measured** (the oracle's capture of each of the 20 newest non-runtime landings of one commit,
and of its first parent: a population of about 15,700 cases of which about 4,700 emit a
program): the
median fraction of changed programs is 0.00 % (0.03 % counting the programs a landing adds, which have no entry in main's
manifest); the largest is 0.08 % (0.34 %); 2 of the 20 landings changed the emitted C# of any program (1 and 4 programs).
The review's three landings (0.0, 0.4, 0.9 %) were measured the same way. So the 10 % criterion is met by two orders of
magnitude. What the criterion did NOT measure is the other half of soundness: of the 54 code-lane landings, 28 (52 %) leave the runtime AND the Conformance harness alone (`tests/_shared`, the Conformance assembly's
code, `conformance-suite/harness`, the build properties); the other 26 change an input the differential must treat as
"run everything" unless a finer rule is proved. A builder starts there: the selection is only as sound as the
classification of a harness change, which is the failure class that ended the impact map.

#### 3.14.14 The store's transport, and the merge group's plan (kb/Work PB5235, stage 6 of PB5207)

The owner decision: CI may accept a test pass recorded on his machine. A target is up to date exactly when the store
holds a pass at its key (§3.14.12 item 5; `scripts/buildgraph.py`). This section is how a pass reaches CI and what CI does
with it.

**The ref.** `refs/cobol-build-store/passes` (`store_ref.STORE_REF`, `scripts/pipeline/store_ref.py`), a ref of the repository outside `refs/heads/` and
`refs/tags/`, so no branch rule, ruleset or checkout touches it. It names ONE commit with no parent, whose tree is the
layout `<target>/<key>.json` of each target record of the one store (`keys.Store.target_records`). A record is found
there by its key and by nothing else.

**What a record carries** (`PUBLISHED_FIELDS`): `target`, `key`, `result`, `assembly`, `facets` (platform, configuration,
toolchain), `counts` (discovered, ran, skipped, carried), a generated target's `outputs` (its output digest) and `files`,
and where it came from: `head`, `tree`, `run`, `when`. The host's
record also names its worktree and its run directory. Those stay on the host, with the evidence they point at.

**Who writes it: the landing, when it pushes the branch.** `enqueue.py`'s `queue` step 4 calls `store_ref.publish_repo`
(`enqueue.publish_passes`; by hand, `python scripts/pipeline/store_ref.py publish`) right after
`git push --force origin <sha>:refs/heads/<branch>` and before it lists, opens or queues the pull request. The merge
group's plan reads the ref only after the pull request is queued, so the record is always there in time. A publish that
fails stops the landing with exit 16, STORE NOT PUBLISHED, naming its cause, with the branch pushed and no pull request
opened (the landing lane retries it once, as it does exit 9): a merge group that found no record would run every target,
and a landing that silently skipped its publish would make that the rule. `publish`:
1. reads the remote ref (`git ls-remote`, then a fetch);
2. takes the union of its records and this host's store (every worktree's passes, projected);
3. drops each record whose `when` is older than `PRUNE_DAYS` (21);
4. writes the result as a new parentless commit through a private index, and pushes it with
   `--force-with-lease=<ref>:<the commit it read>`.

A publisher that loses the lease re-reads and re-sends, so two landings never drop each other's records, and the ref's
history stays one commit deep. Pruning is a by-product of publishing: every record pruned leaves an empty tree.

**How CI reads it: the `changes` job's plan step** (`scripts/ci_plan.py plan`). Only in a merge group does it read the ref
(`--remote origin`). It fetches it with `--no-filter`, because the job's checkout is a `blob:none` partial clone that would
otherwise fetch each record on demand. A dispatch run or an unverified push to main reads none (`--no-records`) and runs
everything. For each leg of `CI_LEGS` it computes every target's key at the merged tree with `buildgraph.keys`, the
function the local gate uses, in the graph's topological order. A dependent's key takes its generated dependency's OUTPUT
digest (§3.14.12 item 5, kb/Work PB5231): a leg that accepts records takes the digest the ref records at the generator's
key, which is the digest the local gate keyed its own pass on. A key that cannot be resolved (the Linux leg, which accepts
no record; a generator with no record at its key, because a merge changed one of its inputs) leaves its target to run. Its
log names, per leg and target, the key and either `RUN` or the record accepted (run, head, tree, time, counts), and for a
generated target the digest its dependents were keyed on. The job's summary carries the same table. Its outputs are, per
leg, the configuration, the JSON list of assemblies to run, and `<leg>_generate`: the generated targets those assemblies
depend on, each with the digest the plan keyed them on ("" when none). A ref that cannot be read is a warning, and every
target runs. A crash fails `changes`, so `ci-gate` is red.

**Generated targets in CI: made once per leg, handed to every shard** (kb/Work PB5231). A leg whose running
targets depend on a generated target makes it ONCE, in its `<leg>-generate` job (`ci_plan.py generate`), with the gate's own
traced `buildgraph.bring_up_to_date`, and uploads `TestResults/generated/` as `generated-<leg>`. Every shard of the leg
downloads it BY NAME into `TestResults/handed/generated-<leg>/` (`ci_plan.Leg.handed_dir`): download-artifact
extracts a named artifact directly into its path, while a pattern that matches ONE artifact extracts it flat and one
that matches several nests each under its name, so a pattern download of the one artifact put the suite at
`TestResults/handed/conformance-suite/` and every shard's Conformance host found no manifest (merge group 43116013863;
`.github/actions/download-results` states the layout). The shard's listing is handed it (`ci_plan.py list`, through
`buildgraph.Graph.handed`), and so is each host of a dependent target: its step sets the generated
target's variable (`WISEOWL_COBOL_GATE_SUITE` for `conformance-suite`) to that directory. Without the hand-off each host
would generate its own suite (`SuiteManifest`), a run no key names, and the Linux inert watch would charge the generator's
reads to Conformance. Three checks hold it:
- A digest the plan took from the ref is recorded at its key in the job's private store before the generation runs, so a
  generation that does not reproduce it is `Nondeterministic`: the merge group then proves the local host's suite is the
  one its key names.
- After the hosts, each shard runs `ci_plan.py handed`, gate.py's `_check_generated` in CI: the output still has the
  digest the generation wrote, and no dependent host's OWN harness log records generating its own
  (`GeneratedTarget.recorded_own`, the one test of the mark, which the gate uses too). Each host writes its own log,
  `<results directory>/<assembly>.observations.log` (`buildgraph.observation_log`, the one name, the gate's run directory
  and CI's results directory alike; `ci_wiring` and `scripts/test_linux_gate.py` hold every test step to it), and
  `handed --results` reads only the dependent's. One log per shard made the Unit host's own generation (it reads the
  suite's manifest and depends on no generated target, its key covering the suite's inputs) a Conformance red, and
  bounced #1530 twice.
- `test_population.py audit-callers` lets a workflow set a generated target's hand-off variable only where it also runs
  that check, as it lets the shard variable be set only beside the union check.

A shard job needs its leg's generate job, and runs under `!cancelled() && !failure()`, so a generate job that the plan
skipped does not skip the shards, and one that failed does.

**The trust model.** A record is accepted only when all four hold:
- it sits at `<target>/<key>.json` for the key CI computed itself at the merged tree;
- its body names that target and that key, with `result: pass` (`keys.is_pass`, the one rule the host store also
  applies);
- its facets equal the leg's;
- the leg accepts records.

A generated target's record carries no facets field: its key covers its own facets (the toolchain), so a record at the
key CI computed is at the leg's. Its digest decides only a dependent's key; that dependent's pass must still meet all four.

The leg's toolchain facet is `toolchain.summary(<toolchain.env at the merged tree>, "gate", <the leg's OS>)`. That is the
string the gate on that OS records, and the gate refuses to run under any other tools (NOT RUN [toolchain]). So a pass
measured under tools other than toolchain.env's never matches. Whoever can push the ref can write a record, and that is
exactly the set of people who can push a branch. The ref adds no new writer. A forged record can make CI skip a target on
the Windows leg only, never on Linux, never in Release, and never at a key the merged tree does not have.

**The legs** (`ci_plan.CI_LEGS`, the one statement, held by `ci_plan.ci_wiring` in its self-test, which also holds each
leg's generate job, its download, the handed listing and hosts and the after-host check):

| leg | configuration | accepts a record | what it proves that no record can |
|---|---|---|---|
| `linux` (`linux-shard`, 5 shards) | Release | no | Linux; Release; the inert watch on every test step; INV-1-strong; the merged tree on GitHub's runners |
| `windows` (`windows-shard`, 7 shards) | Debug, the local gate's configuration | yes | each target with no pass at the merged tree's key: whatever a merge of main changed in that target's inputs |

Before this change, Linux ran Debug and Windows ran Release. That pairing could never match a pass, because the local gate
runs Windows Debug. Swapping the configurations keeps both configurations in the merge group, with Release on Linux, and lets
the owner's pass stand for Windows Debug. Every configuration builds with `TreatWarningsAsErrors` (`Directory.Build.props`),
so the analyzer net is unchanged. A shard job runs only when the plan gives its leg a target (`<leg>_targets != '[]'`). Each
test step is gated on its assembly being in that set. `ci-gate` checks, per OS, the population of exactly the assemblies
the plan ran. A target the plan accepted a pass for is not checked again: its record says its population was EXACT, and the
local gate records only an EXACT one (§3.14.12 item 5).

**What the merge group still proves alone, per target.** This is never assumed:
- `unit`, `conformance`, `characterization` on Linux in Release: always (the Linux leg accepts no record).
- The same three on Windows in Debug: when no pass sits at the merged tree's key. After a clean merge of a branch that
  passed locally, that happens only when the merge changed one of the target's inputs.
- INV-1-strong: always, a step of the Linux Conformance run.
- The script self-tests (`linux-self-tests` in every merge group, `windows-self-tests`) and the post-build self-tests
  (`linux-built-self-tests`): as before, not yet targets.
- The audits: every merge group, as before. Since this change they include the BUILD TARGETS audit (`buildgraph.py check`),
  whose static half of the keys the plan trusts.

**Measured.** In the 17 green merge groups that ran the matrix before this change, the mean was 13.0 minutes
of wall time and 114.2 job-minutes. Of those, 55.3 (48%) were the Windows shards re-running a population the local Windows
gate had already passed. Replayed against the host store over main's merges #1482 to #1492 (the first merges whose gates
recorded passes), the plan covers 15 of the 33 Windows target runs and the whole Windows leg of one merge (#1489).

**Not yet** (kb/Work PB5235 addendum, "remaining"):
- The dynamic input proof per target: the Linux watch extended with `--target`, so a test that opens a tracked path outside
  its target's declared inputs fails its shard, naming the path and the tests running then.
- The nightly as graph targets, with a red shown first by the session probe.
- CI recording its own passes on the ref, so the Linux leg too would skip a target already passed at its key.

#### 3.14.15 The preflight: the cheap reds first, and the population only after them

**The decision.** The owner decision, asked whether a gate should refuse to start a whole-population run until the
cheap checks that predict a red have passed: "yes I WANT IT", after "why ... are we waiting for a known red to appear,
then handle the error?". That day five of six fix branches of one lane needed a second or third gate, and four of those
reds were visible in seconds: an emitted-C# snapshot the Characterization host finished 22.1 s after it started, in a
run whose test phase then took 981.6 s after 601.7 s in the slot queue; the runtime ABI pin; the public-API baselines
(already an audit, so already fail-fast). The decision changes the owner's earlier rule ("order, don't skip")
for this one case: on a preflight red the rest is not run. On a green preflight nothing is skipped.

**The order of a code-lane gate**, the gate's one order (`scripts/gate.py`, §3.17.3): the lock and the run directory; the
toolchain; the lane; the audits, started BESIDE everything after them; the generated targets and the keys; the corpus
fetch; the slot; the build; **the preflight**; the population; the population check; the verdict. The preflight
needs the build (its cases are compiled tests), and the build is what the slot rations, so it runs INSIDE the slot after
the build, not before the slot wait: the note's first shape (before the slot) would have built outside the cap. What it
saves is the population's test phase, never the slot wait.

**What it runs.** Each test target of `scripts/build_targets.json` may declare `preflight`, its test classes, fully
qualified, each with why its red means a DERIVED OR PINNED FILE IS STALE (a snapshot, a pin, a measured file the code must
equal). For each target the gate runs (not up to date at its key), one host per declaring assembly, all at once
(`gate_legs.Legs.preflight`, through the hosts' one runner `Legs.run_hosts`), each handed a retry file
(`<run>/preflight-<assembly>.txt`, `WISEOWL_COBOL_GATE_ONLY`) whose every line is a declared class followed by `.` and
the listing's truncation mark: the retry hook's own rule for a listed name cut short (`GateOnly.CasesOf`, every case
whose display name it begins) selects exactly that class's cases.
**The drift stage joins it** (DESIGN-landing-pipeline.md §5.1): the gate first joins the listings it
started after the build (about 2 s each), and each assembly's preflight host also runs every class of its listing that
`buildgraph.Graph.drift_stage` takes by rule (a name ending `DriftTests` or `RatchetTests`, and the classes
`preflight.drift_stage` adds), so an assembly with no declared class gets a preflight host when it holds a drift class.
The population then runs less those classes too, and the population check reads both trx files as before. A listing that
fails is `NOT RUN [population]`, as it is later. Its trx and log are `preflight-<assembly>.trx` and `.log`; the assembly's observation log
is shared with its population host (the two run one after the other), so the hand-off check after the hosts reads both.

**A red preflight** (a FAILED case, a host red that no case accounts for, or a declared class that ran no case: a stale
declaration fails loudly) ends the gate at once: `=== BUILD-LOCAL GATE: RED — PREFLIGHT RED: Characterization
<case> — fail-fast: <what it observed>; the whole population did NOT run (preflight 14.9 s) · slot … ===`. ⛔ What it
observed is never a guess at the cause (`gate_legs.observed`, the one rule, which `scripts/preflight.py`'s RED line
shares): the first FAILED case whose own error message names a cause carries it, `<case>: <that cause>`
(`test_population.failure_cause`: the message's first line, past an exception that only carries another; for an
assertion's own header, `Assert.X() Failure: <in what way>`, that header and the lines directly under it that say what it
compared (`Expected:` and `Actual:`, `Collection:` and `Not found:`; for an `Assert.All`, which lists each item that
failed, the first item alone: its `[1]: Item:`, its `Error:` and the lines of the assertion that failed on it), in one
line joined with ` | `, the position marks (`↓ (pos 0)`) left out and a run of spaces outside a quoted string collapsed,
cut at `CAUSE_CHARS` characters so that the start of every part survives (xunit cuts a long value to the neighbourhood of
its first difference itself, so the start of each value holds it). An assertion that gives no way it failed
(`Assert.True() Failure`, whose two lines restate its header), or has no such line under its header, names no cause);
else, when every FAILED case is of a class the targets file declares, what such a red means, said as the declaration's
meaning (`a derived or pinned file is stale, what a red of a class scripts/build_targets.json declares means; no failed
case's message names its cause`); else `no failed case's message names its cause`; and nothing when no case FAILED,
whose reds already say what was seen. A torn runtime, which makes
every compile of a declared class fail, is named so by the compiler's own refusal (§3.16), never as a stale pin. The
record's `preflight` holds the classes, the cases per assembly, each host's seconds, each
host's run (`runs`: its exit code, red, seconds and file stem `preflight-<assembly>`), the verdict, the red cases, the
reasons and, for a red one, `observed`, the words its line carries; `timings` hold `preflight_s` and `first_red_s`, so a later measurement can count what the stage saved, and,
when the drift stage ran, `drift_stage_s`, its wall time (the finish of the last of its hosts), whose median
`lane_health` prints (DESIGN-landing-pipeline.md section 5.1). The
record also measures its tree and keys at the end, so a re-gate at unchanged keys carries the preflight's passes
(`PassCarry.carry` reads `preflight-<assembly>.trx` beside the population's trx) and, for an assembly with carried
passes, runs no preflight host: its red case runs in the retry (kb/Work PB5099). ⛔ A preflight host red with no red
case to explain it (a fixture's cleanup that throws, a crash after the last result) is one of the carry's RED HOSTS
exactly as a population host is (`carry` reads `preflight.runs`, and `red_explained` reads a host by its own stem): a
re-gate at the same keys runs that assembly whole again, its preflight first, and never carries its passes around the
host's red.

**A preflight that could not judge is no verdict** (DESIGN-landing-pipeline.md section 3.1). Its failed cases are
classed by the population's table (`gate_legs.read_preflight` through `gate_verdict.classed`, over the run's one
judgement of its red hosts, `gate_legs.host_judgement`): a case a host-resource signature explains is UNJUDGED (host),
one whose text carries the harness's non-observation mark is UNOBSERVED, and only the rest are FAILED. A preflight whose
failed cases are all unjudged ends the gate at the preflight (`Gate._lost`) as `NOT RUN [host-exhausted]` or
`NOT RUN [unobserved]` (exit 2), naming the cases, the stage and that the whole population did not run; the record
keeps them (`unjudged` by host file stem, `unobserved` by assembly, `preflight.verdict`) with its tree and keys at the
end, so the next gate of the tree runs only what this one did not pass, and is `RED — UNJUDGED TWICE` when a case is
unobserved again. Beside a FAILED case the gate is `PREFLIGHT RED` naming only the FAILED cases, the unjudged ones
apart; beside any other red (an exclusive stage's, a case lost twice, an audit's) it is RED with the loss named apart.

**One line rule for the retry file.** The population's retry file (`only-<assembly>.txt`) is written on every code gate
whose preflight ran, one listed name a line, and the host selects by exact display name (`GateOnly`, reading the file
with .NET's `File.ReadAllLines`, which breaks a line at `\n`, `\r` and `\r\n` only). So `test_population.parse_listing`
breaks a listing at those alone, never `str.splitlines` (which also breaks at U+0085, U+2028, U+2029, `\v`, `\f` and
U+001C-U+001E and would split one display name into two that never run), and refuses a name holding a carriage return of
its own, which no line can carry. Every other transformation between a display name and its listed form is the
listing's truncation mark, which `GateOnly` reads as a stem. Measured on the first gate run with the stage
(000002-20261116T191610Z): 68,819 names were written to retry files (Conformance 27,634, Unit 41,030, RepoDrift 155),
among them 8 cut short with the mark, 380 holding non-ASCII text, 31,476 holding quotes and 2,224 holding backslashes;
every population was EXACT.

**A green preflight changes nothing else, and no case runs twice.** The population's plan (`Legs.plan`) leaves out every
listed case of a class the preflight ran (an assembly the preflight ran whole, Characterization, starts no population
host), and the population check (`Legs.check_populations`) reads the preflight's trx beside the host's: a case in both is
RAN TWICE, a declared case in neither NEVER RAN. The preflight's cases are counted as RAN, never as carried. The verdict
line adds `PREFLIGHT GREEN: n case(s) of k class(es) in s s, before the population`. The growth sample's test phase is
the preflight's seconds plus the population's. `_verdict` also reads the record's reasons, so no path past an unreturned
preflight red could count a failed case green.

**What is declared, and why** (the targets file's `preflight.measurement`): chosen from this host's 166 gate
records (53 full-lane RED, 26 with a test red), ranked by how often a class was a run's ONLY red class and by its own
seconds there. Admitted: Characterization whole (EmittedCSharpSnapshotTests, the only red of 2 runs, 6.6 s; its other
four classes 3.7 s, so the 37-case target starts no population host); Unit RuntimeAbiPinDriftTests (1 of 2),
Architecture.BinderMemberReadersDriftTests (2 of 5), DocumentedFactsDriftTests (0 of 5); RepoDrift
ArchitectureEdgesDriftTests (1 of 3) and Architecture.BackendContractDriftTests (1 of 1); Conformance ArchOracleDriftTests
(2 of 3, found 463 s and 659 s into the test phase). Left out: SpecTraceabilityInventoryDriftTests (36.2 s, weight 16.9),
behaviour reds (19 to 570 s) and source-shape drift tests whose red names no stale file.

**Bounded, in cases and weights, never on a clock.** The targets file's `preflight.budget` names the committed weights file
(each class's median merge-group seconds) and two limits, `class_weight_s` 10 and `total_weight_s` 16 (the twelve
declared classes weigh 15.7 in the committed weights, regenerated beside the one-leg change; the limit was 15 over 14.5). The BUILD TARGETS audit (`buildgraph.py check`, `preflight_findings`, in every gate and CI's
`audits` job) refuses a declared class no C# source of its project declares, one the weights file does not measure, one
over the class limit and a set over the total; reading the graph refuses a preflight with no budget, a class outside its
project's namespace and a class with no reason. **Measured on this host by hand** (the four declaring
assemblies' preflight hosts at once, after a fresh Debug build): 56.9 s the first time after the build (Conformance 56.9,
Unit 54.0, Characterization 14.7, RepoDrift 9.0: the first load of freshly built assemblies, which the population's
hosts would otherwise pay) and 14.9 s warm (Conformance 14.9, Unit 12.6, Characterization 11.0, RepoDrift 7.8). The first
gate to run it records its own `preflight_s`.

**A local stage.** CI's merge group has no preflight: it runs every target (§3.14.14), Linux in Release and Windows in
Debug where no pass stands; the preflight is part of the local gate's one order only, with no flag, mode or switch.

**Self-tests** (`scripts/selftests/gate/test_preflight.py`, on the planted machine whose preflight declares the planted
Characterization whole): a preflight red (no population host started, the record says PREFLIGHT); a green one with a
whole assembly and part of another (each case once, every population EXACT); a population host that runs a preflight
case (RAN TWICE); a declared class that runs no case (RED); an audit red before the slot, the inert lane and the tooling
lane (no preflight); a re-gate after a preflight red, at the same keys and at changed ones; a preflight host red with
every case Passed, whose re-gate at the same keys runs it again and is RED again; a preflight host that crashes, one that
exits 0 with no trx and one that exits 0 a case short (each RED, nothing recorded); and the real targets file's
declaration. The replay of a recorded RepoDrift preflight (`scripts/testdata/gate/`: four non-observations on a host
100 % busy in both attempts of each) ends the gate at the preflight `NOT RUN [host-exhausted]`, and the next gate runs
only those four and the population; the same four at 58 % busy end it `NOT RUN [unobserved]`, then
`RED — UNJUDGED TWICE` when unobserved again and GREEN with `observed_again` when observed; a FAILED case, a declared
class that ran no case, and an exclusive stage's test red beside them keep the gate RED. `buildgraph.py --self-test` plants the drift rule's findings, and `test_population.py --self-test` the one
line rule.

**An implementer runs the preflight before READY.** Four of six branches once reported READY and
their gates ended `PREFLIGHT RED` in seconds (a new architecture edge twice, an emitted-C# snapshot not re-recorded twice), each
costing a whole gate run and a fix round. `python scripts/preflight.py` runs the declared classes the way the gate does: it
BUILDS first (`Host.build`), so the verdict is of the tree as it stands; it starts each declaring assembly's host with
`Host.run_host` on the gate's retry file and `host_env`; and it reads the trx through `gate_legs.read_preflight`, the one copy of
the RED rules the gate also uses (a FAILED case by the gate's table over the run's one judgement of its red hosts, a host red
that no case accounts for, an unreadable trx, a declared class that ran no case). It prints one
`=== PREFLIGHT: GREEN|RED|NOT RUN ... ===` line naming each red class, a red one after a line per FAILED case,
`preflight: red case <assembly>::<case>` (`preflight.RED_CASE`, the probe's spelling of a check), and a line per red no
case accounts for, `preflight: red, no case: <reason>` (`preflight.RED_CASELESS`), which the READY stamp reads
(DESIGN-landing-pipeline.md section 5.2); a run whose failed cases are all unjudged prints the
gate's `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]` and its words (`gate_verdict.unjudged_named`,
`unobserved_named`), exit 2: no verdict, run it again; an empty declaration is exit 2. It is a
targeted-test helper, not a gate mode: the ONE SHAPE audit (§3.17.3) forbids a second gate shape, and this records nothing and
carries nothing into a gate. The implementer runs it LAST, on the committed head, beside `gate.py --audits-only`
(`cobol-implementer.md` rule 8, enforced by `check_practices.py`); the dispatch-spec and report templates name it.

**It also runs the drift stage** (DESIGN-landing-pipeline.md §5.1). A census ratchet pins a count across the
tree: throw arms, name comparisons outside the symbol table, unrooted qualified names, catalogued runtime members. It is not
named for the code it counts, so a targeted filter chosen by topic never picks it, and it is too slow for the declared
preflight's 16 s budget. A query over the diff's files (the governed query this replaced) still missed such classes when no
file named them or their weight passed its cap: 23 gates, 11.3 gate-hours, went red on a drift class only after the whole
population. So the stage is a RULE over the built listings, never a query and never a measurement: after the build,
`preflight.py` lists every test target's built assembly (`Host.listing`, the gate's own, so a class the branch adds is in
it) and `buildgraph.Graph.drift_stage` takes every class whose name, less a partition suffix `_P<n>`, ends `DriftTests` or
`RatchetTests`, plus the classes `build_targets.json` adds under `preflight.drift_stage` because they pin a file under
another name (each with why; the BUILD TARGETS audit, `drift_stage_findings`, holds each to a class declared in its
target's sources and not already in the stage by name). An unmeasured class runs like any other. Only
`buildgraph.DRIFT_STAGE_EXCLUDED` is left to the population, by name with why: the build-spawning class and
BothRunnersVerdictDriftTests, the suite's in-process judgement, a behaviour class that pins no file and was 952 s of the
first measured stage's Conformance host. It reads the COMMITTED head only. A listing that
fails is RED, never a smaller stage. It prints the stage's class count per assembly and the classes left, and one verdict
line over every set.

**On a change the Conformance target reads, it also runs the compile-through classes.** Many Conformance classes compile a
program held in their own source: ExternalRepositoryResolutionTests, the NIST differential, the version matrix, the
differential classes. No drift index names them for the compiler code they reach, and the conversion oracle reads only the
suite. PB6912 step 4b reported READY on the oracle, its targeted tests and the preflight, and its first whole gate was RED on
REPO-11: a whole re-gate, a slot wait and a review round. So when the committed diff holds a path the Conformance
target reads that its program differential does not class `case` (`reaching_paths`: build_targets.json's `differential`,
never a hand list; the compiler, the runtime its programs run on, the harness and the build all trigger, because the
oracle's digests leave the runtime out), `preflight.py` lists the built Conformance assembly after the build (`Host.listing`, the gate's
own, so a class the branch adds is in it) and runs every listed class (`compile_through`) except two kinds:
- the suite's partition classes, whose every case is one of the two theories the program differential carries
  (`gate_differential.CARRIED_THEORY`, the one statement of them);
- `SUITE_JUDGEMENT`, BothRunnersVerdictDriftTests: it judges every suite test in process (`JudgedSuite`) to compare
  run.py's replay with it.

The oracle's digests cover both kinds. A class holding a carried theory's case and another case is an error naming it: the
retry selects whole classes, and the other case must not be skipped silently. A failed listing is RED. The step's classes are
handed to the Conformance preflight host with the declared ones, and each host's wall time is printed.
**Measured on this 32-processor host** (the whole preflight at PB6912 step 4b's head 28d0c7f29f and at its fix
ba1c96b731, each against its pre-landing base 0e2a861d0c, after an incremental build):
- First shape, the suite judgement included, under full load (the self-tests beside it read the host 100 % busy): 377
  classes, the Conformance host 729 s. BothRunnersVerdictDriftTests was 8,208 of the 21,102 s of class time, and its
  partitions were the run's longest cases. That is over the note's 8-minute line, so the suite judgement left the run.
- The shape above, on a lighter host (58 % busy just after): 345 classes, listed in 27 to 38 s. At 28d0c7f29f the
  Conformance host took 149 s and the run was RED on `AnEntryNamingAClassNoEntryPublishes_IsRepo11` alone (3 min 27 s
  whole). At ba1c96b731 it took 226 s and the run was GREEN (4 min 19 s whole).

The note's other narrowing, by each class's declared inputs, has no source to read: build_targets.json declares inputs per
target, not per class.

#### 3.14.16 The hang watchdog: a host that stops making progress is HUNG, named and killed

**Why.** A gate printed `tests running, 2 of 3 test host(s) finished` for 110 minutes while its Unit host sat at
0 CPU, blocked in one test. `Host.run_host` waited on each host with no bound, so the gate held its slot, and the
train lane's one-train cycle held every landing, until an operator killed the host; that kill read RED, and the bisection marked the
train's one member SPLIT for a failure its diff could not reach.

**The rule (scripts/gate_watchdog.py; `Host.watched`).** Every test host, the preflight's and the population's, is waited on by the
watchdog. Its WINDOW is `HANG_FACTOR` (4) times the heaviest class of its assembly in the committed weights file
(tests/_shared/test-weights.json, each class's merge-group median): no case can legitimately wait longer than its whole class takes,
so the window bounds every legitimate idle stretch with a margin for the gate's load, and it grows with the suite; it is never a fixed
wall-clock limit. The host is HUNG when, over the window, its whole tree's CPU (`process_job.ProcessJob.cpu_seconds`: the Windows
job's accounting, every member's and every exited member's) rose by at most `IDLE_CPU_FRACTION` (0.1 %) of one core and none of its
progress files (its log, its trx and its observation log) changed. A host starved by load still runs and is above that floor; a
host blocked in a wait is not (measured: a .NET process blocked in `WaitOne` used 0.0 s of CPU in 20 s). A tree whose CPU
cannot be read is never judged, and that is said; an assembly the weights do not measure has no window, and its host is said
unwatched.

**What a hang does.** The host samples the tree's managed stacks (`dotnet-stack report -p <pid>` for each member, how a hang was
found) into `<run>/<host>.hang-stacks.txt`, names the TEST (the outermost test-assembly frame of each thread, less the shared gate
framework; an async test's state machine read as its method) and the CODE (every repository assembly on those threads, and the
directories they are built from, `paths`), records it in the record's `hung`, and kills the tree. The other hosts run to their end
and are measured. The verdict is `HUNG` (`gate_verdict.HUNG`, exit 1) when every other red is the hung host's own (its kill, its
unmeasured population); a test red beside it makes the gate RED, naming the hang too. A preflight host that hangs ends the gate HUNG
at the preflight, as a preflight red ends it RED. HUNG is no GREEN, so nothing lands on it, and no RED: a hang may be in code the
change never touched, so the train lane gates the same worktree again (`train_lane.regate`, the UNJUDGED phase of
DESIGN-landing-pipeline.md section 7.2), which runs the hung assembly whole and nothing else; the host HUNG again in a test the
first hang named is `RED — UNJUDGED TWICE`, a red located like any other; `hung[].paths` is the finisher's evidence, never a
clearance (DESIGN-orchestrator-loop.md section 17.6).

**Its witnesses.** scripts/selftests/gate/test_hang.py plants a host that blocks for ever (a real process at no CPU) under the REAL
watchdog and requires the gate HUNG, the planted stacks' test named, the record's `hung` complete and the other hosts measured; a hang
beside a test red (RED, the hang named); a preflight host that hangs (HUNG at the preflight, no population); the window from planted
weights, and a refusal for an unmeasured assembly; the idle rule over planted readings (no CPU and no write: HUNG; CPU, or a growing
log: never; an unreadable CPU: never); the naming over the shape a real `dotnet-stack report` printed; and the next gate of the
same worktree: the same host HUNG again in the test the first hang named is `RED — UNJUDGED TWICE` (it ran that assembly whole
and nothing else), passed it is GREEN with the test in `observed_again`, and in a run whose host shows a resource signature
it is HUNG; a preflight hang with no test frame on its stacks (no pass carried) twice is UNJUDGED
TWICE at the preflight, and a second hang in a name the first did not name is HUNG again. `process_job.py
--self-test` holds `cpu_seconds` to a busy grandchild's CPU and a sleeping tree's next to none; the train lane's cases hold a
HUNG train to its UNJUDGED phase: gated again in its own worktree and never searched first, a hang again in its test searched
from the base's gate, and a hang in another name held one HOLD_MIN with the train kept.

#### 3.14.17 The printer lanes: each printer runs when its own code changes (kb/Work PB6855; PB6838 plan r2 F6)

**Why.** The compiler lowers a program once, to the emit tree, and prints it twice: by C# (Roslyn) and by IL (Cecil or SRM),
`auto` choosing per program (DESIGN-backend-abstraction.md, DESIGN-emit-tree.md). A fix in a converted family is made in the
lowering, so both printers get it; a one-sided fix can only be a printer fix, and the population the gate's hosts run under
`auto` exercises only the printer `auto` chose for each program. So a change to a printer's own code runs that printer over
every program it may take.

**The rule (scripts/printer_lanes.py; `Host.printer_lanes`; `printer_lanes` of scripts/build_targets.json, the one
declaration).** A code-lane gate lists the change against its base and triggers each lane one of whose path prefixes a changed
path lies under (a change that cannot be listed triggers every lane):

| Lane | Triggered by | Runs | Selects |
|---|---|---|---|
| `cecil` | `src/WiseOwl.Cobol.Backend.Cil*` (the CIL lowering, both writers), or a change of the families at or above `Converted` | explicit `cecil` | the programs `Admission.Decide` admits under the explicit policy (every node's family `Converted` or above) |
| `csharp` | `src/WiseOwl.Cobol.Backend.CSharp/`, or a change of the families at or above `Lowered` | explicit `csharp` | the programs `auto` prints by IL (every family `Lowered`), the only ones the hosts do not already print by C# |
| `auto` | `src/WiseOwl.Cobol.Lowering/` | `auto` | the population: the gate's own hosts (`CompiledProgramCache.DefaultBackend`) |

A program is admitted only when every node of its tree is of a family at or above the policy's floor, so while no family is at
a lane's floor the lane selects ZERO programs, a static fact of `EmitFamilies.All`. The gate reads the statuses from
`tests/doc-facts/compiler-facts.json` (`emitFamilyStatuses`, written by DocumentedFactsDriftTests and held equal to the table by
that Unit preflight class) and says what each triggered lane selected, on its console and at the end of every code-lane verdict
line: `… · printer lanes: cecil lane: 0 admitted under cecil (no family is converted; 3 changed path(s)) ===`, or `printer
lanes: none (…)`. The record keeps the fragment (`printer_lanes`).

**What is not built, and how it fails loudly (kb/Work PB6855's decision).** The per-program run of an `admitted` lane (lower each
program of the population, decide its admission, print the admitted ones under the lane's printer, run them against their
expected output) needs the IL printer over the emit tree, which PB6838 P3 builds: until then an explicit `cecil` or `srm` lowers
from the bound tree and never consults `Admission`. So once a family reaches a lane's floor the static zero does not hold, and a
gate whose change triggers that lane ends `RED — PRINTER LANE RED — <lane> … is not built: it is PB6838 P3's … — no test host
ran` before the slot. A status flip changes only Lowering and the facts, so an `admitted` lane is triggered by its printer's paths
AND by a change of the families at or above its floor: the gate reads `emitFamilyStatuses` at the change's base (`git show`; a
base whose facts predate the fact has every family Unconverted, and facts git cannot read trigger every admitted lane) against
the measured tree's. So the change that converts the first family meets the lane on its own gate
and builds the run there; a later, unrelated printer change never inherits the red. A demotion below a floor triggers the lane
too, which then selects 0 again. A flip whose facts were not regenerated is the Unit preflight's red first
(DocumentedFactsDriftTests). A malformed declaration, a facts file with no statuses, or a lane prefix that names nothing in the
tree (a renamed project would silence its lane) is RED the same way. The `auto` lane's oracle half, the `.g.cs`, emit-tree and
IL hashes of every compile in the oracle (TreeHash and RoslynIlHash; `CompiledProgramCache.CompileCold`
asks for the tree under auto, the default, as well as csharp). The nightly census of both printers over every admitted program
is P4's.

**Its witnesses.** scripts/selftests/printer_lanes/test_decide.py: each lane triggered by its own paths and no other, the zero
selection while no family is at the floor, RED once one is, a flip that touches no printer path triggering exactly the lanes
whose floor it moves (Converted: cecil; Converted to Lowered: csharp), a demotion, unreadable base facts (a Converted family is below `auto`'s floor), the declaration's and
the facts' refusals, a prefix naming nothing, and the repository's three lanes. scripts/selftests/gate/test_printer_lanes.py:
the fragment on a GREEN verdict line and in the record, a lane the gate cannot run RED before the slot, the build and any host,
and the inert and tooling lanes deciding no lane.

### 3.15 THE LINUX TOOL — CI's Linux legs under WSL, run by hand and before a script change lands

> ⛔ **No per-change gate runs anything on Linux, and a change that touches a script lands only with a GREEN run of the
> Linux tool, which the landing lane makes (owner decisions: PIPELINE-REVIEW.md section 7, and kb/Work PB7154 for the
> script change's run).** The local gate once ran a LINUX HALF OF THE TARGETED LEG in a WSL
> clone; it re-ran the leg Windows had just run, cost 167 s a gate serially and was red once in 78 records (a
> population-check false red), and no compiler test was red on Linux alone in October's 31 incidents. CI's merge group runs
> the whole Linux population and every Linux self-test (the `linux-self-tests` job). `linux-gate.sh` keeps its whole-leg form as the
> tool that reproduces a Linux CI red on this box (`reference wsl_linux_repro`); a host-I-O group runs its unit and
> conformance legs at its own gate (MANDATORY-PRACTICES I8). **The script self-tests are a population of their own:** one
> is green on Windows and red on Linux for a drive-letter path Linux reads as relative, or a fixture's path of one host's
> form, and three pull requests in 27 hours bounced in the merge queue on such a red of a self-test they changed. So a
> change that touches `scripts/**` owes ONE run of the tool, `bash scripts/linux-gate.sh --legs repo-drift` at its head
> (every script self-test in the Linux clone, RepoDrift and the inert watch: about 9.5 minutes on this host, 7 of them the
> self-tests): `enqueue.py land` refuses its tip until that run is recorded GREEN, and the landing lane's runner makes
> the run before it starts the landing ("The landing's Linux evidence", below). A change that touches no script runs
> nothing on Linux, no gate starts the tool, and no Linux leg of the compiler tests is in any gate.
> **Accepted risk:** a Linux-only compiler red is found in the
> queue at the cost of one group, expected 0 to 1 a month; if two months show more than 2 a month, the response is a nightly
> whole-population WSL run on main, never a per-change Linux half.

CI runs most of its test jobs on `ubuntu-26.04` (pinned), and every local gate runs on the Windows host. **`scripts/linux-gate.sh`**
(`bash scripts/linux-gate.sh [--legs unit,characterization,conformance,guard] [--nice] [--ready]` at a tree's root; on a host
that is not Linux it runs itself under WSL through `wsl.exe -d Ubuntu --cd <tree> --exec bash -lc …`) runs the test
projects CI's Linux jobs run and the scripts they run: leg `guard` runs `bash scripts/guard-fast.sh` with a `TMPDIR` private to
the clone, leg `selftests` runs `scripts/self_tests.py` in the clone as CI's `linux-self-tests` job does in its shards,
and `selftests-built` runs `self_tests.py --built` against the audit clone's own build of the whole solution when
`--legs` asks for unit or conformance, the two assemblies it reads (NOT RUN, said in its line, when `--legs` asks for
neither, as the landing's `--legs repo-drift` run does). The audit clone is built only when `--legs` asks for a leg that
reads that build, the guard, unit or conformance (`audit_built_legs`; `linux-gate.sh --self-test` holds it), so the
landing's run builds the solution once, in the test legs' clone. `scripts/test_linux_gate.py` holds the default legs equal to
the workflows': every `dotnet test` project of a Linux job of `build-and-test.yml` and every `run: bash scripts/….sh` step of
a Linux job of it or of `nightly.yml` is a default leg.

**How: a Linux clone of the commit, never the Windows tree.** The tree's COMMITTED HEAD is cloned `--shared` (it borrows the
Windows repository's object store read-only) into `~/linux-gate/<tree>.<pid>/<tree>` on the Linux filesystem, the solution is
built there ONCE with the Linux SDK, and every leg runs in PARALLEL against that build, each to its own log (234 s against
351 s serially). The git-ignored GnuCOBOL corpus is copied in or fetched as CI fetches it. Commit before running:
uncommitted changes are counted, reported and not tested. Two earlier designs failed, each measured: (1) Windows-built
binaries run `--no-build` bake `[CallerFilePath]` goldens in as `E:\…` paths, which are relative on Linux (363 false reds);
(2) the Windows tree with `GIT_DIR`/`GIT_WORK_TREE` exported let those variables reach every test process, and
`capacity.py`'s self-test wrote `core.worktree` into the REAL repository's shared `.git/config`. So the script
exports nothing; its only git calls on the tree are READS (HEAD, the git directory, the count of uncommitted changes, the
tripwire below), all through one function, `wgit`, the TREE'S OWN git without optional locks (a Windows-drive tree is read by
`git.exe` through WSL interop: Linux git re-hashed ~16,000 tracked files across 9P for one `status`, 34 s).
`scripts/test_linux_gate.py` holds every git call on the tree to `wgit` and every arm of it to `--no-optional-locks`. A self-test
builds its repositories through `scratch_repo.py` (§3.14.10), and the script snapshots the real repository's `HEAD` and
`core.worktree` before the legs and is RED (`repository-written`) when either changed.

**The gate leaves nothing behind on the Linux filesystem.** One built gate is about 1 GB and 80,000 inodes;
345 leftover clones once filled the disk and every Linux gate on the host ended NOT RUN until someone deleted clones by hand.
Now: each gate works in its own `~/linux-gate/<tree>.<pid>/` (the clone, the guard leg's `guard-tmp` beside it, and an `owner`
file naming the gate's process by pid and start time, so a reused pid is never mistaken for it); it removes that directory on
every exit path (the EXIT trap after its verdict, and `on_signal` for HUP, INT and TERM, which first ends the legs' process
trees read from `/proc`; the one build runs in the background because bash defers a trap until a foreground command returns);
a gate killed outright is REAPED by the next gate (an owner that does not run, or no owner file and this tree's or older than
3 hours); and it refuses, `=== LINUX GATE: NOT RUN [disk] (…) ===`, below 1,000,000 free inodes or 20 GB free (`disk` is an
ENVIRONMENT cause in `gate_verdict.NOT_RUN_CAUSES`). `linux-gate.sh --self-test` drives each exit path on real directories and
processes and each bound over a stand-in `df`; its signal arm is SYNCHRONIZED through fifos, never timed, and its grandchild
takes the first signal with `sigwait` (a `bash -c` witness with a TERM trap was wrong: 2 of 256 runs recorded PROBE although
the TERM had been sent). That arm reads `/proc`, which Cygwin serves slowly, so on a Windows host it prints `n/a` and runs in
the Linux `selftests` leg and CI's `linux-self-tests` job.

**Line endings.** Every tracked text file is LF on every checkout (`.gitattributes` `* text=auto eol=lf`, kb/Work PB3029,
§3.17.4); a CRLF script dies at its first line under bash.

**Verdict.** One `=== LINUX GATE: GREEN|RED|NOT RUN [<cause>] ===` line naming the HEAD it tested; NOT RUN is never green and
its cause's class is `gate_verdict.NOT_RUN_CAUSES`' (§3.14.3). All four legs run by default, about 3–4 minutes for the three test
assemblies and about 6 with the guard leg (unit 137 s, characterization 10 s, conformance 127 s, guard 81 s).
**The question, `--ready`.** Would a run start now? The tool makes the refusals a run makes before it tests anything, in
the run's own flow, never a second list of them: its arguments (read first, on the host they were given on, so a bad one
is refused before a hand-off or a slot), a host with no WSL, the interpreter, the SDK, the tree, the toolchain (and a
toolchain it could not read), the disk, and another run of the tree. `start_gate` is that flow for a run and for the
question alike; it ends at `begin_gate`, where the question stops between the BUSY check and the registration of a gate.
Its answer is `=== LINUX GATE: READY (HEAD …, legs …: …) ===` and exit 0, or the NOT RUN or BUSY line and exit code the
run would have ended on. It takes no gate slot (the Windows host hands it to WSL with none), clones nothing and leaves
`TestResults/linux-gate` as it was; like a run, it removes what ended gates left before it measures the disk. One real
`bash scripts/linux-gate.sh --legs repo-drift --ready` on the Windows host, through WSL, answered READY in 8.6 s. A READY
line is no verdict of a run: `linux_gate_record.verdict_of` reads none in it. One answer predicts nothing of the run:
`NOT RUN [arguments]`, since the question's own argument, `--ready`, is the one the run is not given; the landing lane
makes the run then and reads its record, as on READY (`linux_gate_record.no_prediction`). `linux-gate.sh --self-test` holds the
question on the run's own functions: its parse, its hand-off to WSL with no slot, its BUSY and READY in `begin_gate`, and
the whole `start_gate` in a scratch tree, which leaves no gate and the results directory as it was.
**The record.** A run that tested a head, GREEN or RED, writes `TestResults/linux-gate/record.json` before its verdict line
(`end_gate`; `scripts/linux_gate_record.py` is the record's one writer and reader): the head the run cloned, the verdict line,
each leg's status (the `<leg>.status` file the leg wrote) and when the run ended. The results directory holds only the newest
run, so the record is the newest run's. A run that stops before its legs (NOT RUN, BUSY) tested nothing and writes none. A
GREEN run whose record cannot be written ends RED naming `record`: the record is what a later reader has of the run.
`python scripts/linux_gate_record.py show` prints it.

**The slot.** A run makes two clones, builds one or both, and runs its legs on every core, so it holds ONE gate slot (§3.14.6) from before its
clone to its verdict and never runs beside more gates than the cap allows. Started on the Windows host, the form every
session uses, it takes the slot around its hand-off to WSL (`run_on_linux`: `capacity.py run -- wsl.exe …`, and the run it
starts is told `--slot-held`). Started on a Linux host it runs itself again inside a slot of that host's pool (`hold_slot`).
A pool is a host's own: a run started inside WSL on a tree of a Windows drive cannot take the Windows pool's slot, so it
holds none and says so. The question (`--ready`) builds nothing and holds no slot.

**The landing's Linux evidence.** A branch whose change against its merge base with `origin/main` touches a path under
`scripts/` lands only when its worktree's record is proof (`enqueue.linux_tested`, the landing's step after the gate's
record): the run read GREEN, each leg a landing asks for is GREEN (`selftests`, `repo-drift`, `inert-watch`:
`linux_gate_record.REQUIRED`, the legs of `bash scripts/linux-gate.sh --legs repo-drift`), and the run's head covers the
tip by the gate record's own coverage rule (it IS the tip, or every later commit is main's, a clean merge of main or
register-only). Anything else is exit 14, `UNTESTED ON LINUX`, before anything is merged, and the report gains
`BLOCKED: enqueue — no Linux run is recorded GREEN at this tip …` with the command; a RED record at the tip names the
legs' logs instead and is a finisher's. A change that touches no script owes no run. Neither does a branch that carries
the record's writer (`scripts/linux_gate_record.py`) neither at its tip nor at its merge base: its own tool can leave no
record, the landing says so, and the branch is held to the rule from its first merge of main.

**The landing starts no run; the landing lane does.** The runner of the lane's own landing (`land_lane.linux_first`)
asks the landing's question first and, when the answer is a run not yet made, asks the tool's question
(`linux_gate_record.ready`: `--ready` in the worktree through `host_bash.bash()`, its answer read through a pipe and
never written to the attempt's log, bounded at `READY_LIMIT_S`, 120 s). On READY, or on the answer that predicts nothing
of the run (`NOT RUN [arguments]`, above), it makes the run:
`linux_gate_record.run`, in the landing class of the gate slots, its output copied into the attempt's log through a pipe
(the log is opened for append alone, and Git for Windows' bash cannot write to such a handle). Then it starts the
landing, which reads the record. It asks and makes nothing while a gate of the worktree runs (the landing answers GATE
BUSY and the lane's retry makes the run), and nothing when the record at the tip is RED (the same run of the same commit
proves nothing new). Another Linux run of the tree (BUSY, to the question or to the run) is waited for and the landing's
question asked again, since that run's record may be the proof. A no the host gives (a NOT RUN of an ENVIRONMENT cause,
no line of the tool's own, no answer within the bound, no bash to ask it with, BUSY past the tries) ends the attempt in
THE LINUX WAIT: exit 19, the runner's own, with a verdict `LINUX WAIT — …` that names the tool's answer and the question
that clears it, and no landing; no finisher is sent to fix a host, and no re-arm is needed (below). A run that began and
left neither a record nor a verdict of the branch's ends exit 2, `LINUX NOT RUN`, retried once at the head (a
second is the operator's): a wait would be cleared by the next answer at once and start it again every tick. A RED the
tool could not record, and a NOT RUN of a cause the branch carries (to the run, or any but `arguments` to the question),
are the branch's: the landing starts, refuses, and a finisher has it. A landing by hand runs the command by hand, after
its Windows gate.
`scripts/test_linux_gate.py` holds the tool to its ONE STARTER: no gate or landing script names its path in a command, and
the run (`linux_gate_record.run`) and the question (`linux_gate_record.ready`) are each called by `land_lane.py` alone.

**The Linux wait** (DESIGN-orchestrator-loop.md §4.9). The landing lane's tick lands a head whose attempt ended exit 19
again by itself once the tool's question answers READY. It asks the question AT MOST ONCE a tick and only while such a
landing is a candidate, in the worktree of the waiting branch asked longest ago, and every waiting branch reads that
answer: READY starts them all at that tick, and each runner asks again in its own tree before its run. An answer of no
writes `<coord>/land-lane/linux-wait.json` (the tool's answer, since when, the landings that wait), and its first writing
tells the running account through the mailbox, once for the outage, in the tool's own words; READY, or no landing
waiting, removes it, so the next outage is told again. `lane_health.py` prints one ⛔ line from it, the cause and how many
landings wait, and `land_lane.py status` a `LINUX WAIT` line beside each waiting branch's own verdict. A NOT RUN the asked
branch carries says nothing of the host: it frees that branch alone, whose runner reads it as above (it makes the run on
`NOT RUN [arguments]`; the landing refuses any other), clears no other branch's wait and leaves the record as it was. A
question that holds no answer within its bound is a no of the host's: the landings wait and the next tick asks again.
Its cost is one question a tick while a landing waits on it, 8.6 s on this host (above), and nothing otherwise.

**Limits.** The local WSL distro is the same Ubuntu release as the pinned runner but runs Microsoft's WSL kernel, and the tool
runs Debug where CI also runs Release : it catches platform assumptions, and
CI's merge-group run remains the proof. The landing lane's run has no time bound of its own: a WSL that hangs holds
the attempt and its gate slot until its process is ended, and `capacity.py status` marks the slot `LONG HOLD`. Its
question is bounded: a WSL that hangs answers nothing within `READY_LIMIT_S`, a no of the host's, and the tick that asked
waited that long.

### 3.16 THE READYTORUN RUNTIME — the gates and the package run the same precompiled runtime (kb/Work PB2528)

**Owner decision:** "Build the COBOL runtime ReadyToRun for both the gates and the shipped WiseOwl.COBOL
package (rebuilt automatically whenever runtime code changes)?" — "Yes, gates and package". Every Conformance case
runs its compiled program as a child process, `dotnet <prog>.dll`, with `WiseOwl.Cobol.Runtime.dll` beside it, so the
JIT compiling the runtime's methods was paid at every program start; the w1033 gate-speed diagnosis put the child at
60–75 % of a case's single-thread cost.

**The mechanism (one producer, one selector, two guards):**
- **Producer: `src/WiseOwl.Cobol.Runtime/WiseOwl.Cobol.Runtime.csproj`.** After its own compile, target
  `CobolRuntimeReadyToRunImages` runs the SDK's ReadyToRun publish of the same project once per platform in
  `CobolRuntimeReadyToRunIdentifiers` (the root `Directory.Build.props`: `win-x64;linux-x64`, the operating systems
  CI runs on), in Release whatever the outer configuration, framework-dependent, into `bin/ReadyToRun/<rid>/`, the
  platforms in parallel. Crossgen2 compiles each platform's image from any host (a Windows build produces the
  Linux image too). The images carry no source-control stamp, as Debug assemblies do not (§3.12): an image is a
  function of its sources, so a commit that does not touch the runtime leaves it byte-identical. Incremental through
  the SDK's own Inputs/Outputs, held to the completion records below: the compile and crossgen rerun exactly when the
  runtime's sources or build files change, or when an output is not one its step finished, with no manual step.
  `RuntimeIdentifiers` and `PublishReadyToRun` are static properties so that restore
  fetches the crossgen2 pack and each platform's runtime pack (`DisableTransitiveFrameworkReferenceDownloads` keeps
  it to `Microsoft.NETCore.App`).
- **Flow.** Target `_CobolReadyToRunContent` adds each image as a content item linked at
  `ReadyToRun/<rid>/WiseOwl.Cobol.Runtime.dll`, so it reaches the output of every referencing project (the compiler,
  the CLI, the test hosts) and the CLI's publish output, which is what the `WiseOwl.COBOL` tool package of
  DESIGN-USER-DOCUMENTATION §6 packs (`PackAsTool` publishes, then packs). The CLI project sets no `PackAsTool`
  (publishing the tool is the owner's decision), so a `dotnet pack` of it makes the library package `cobol`: its
  assembly, with the projects it references as package dependencies, and no image.
- **⛔ An output is trusted only when the step that wrote it finished (the repository's `Directory.Build.targets`).** An
  incremental step trusts an output newer than its inputs, and a build stopped while a step writes (a kill, a cancelled
  gate, a restart of the host; none runs a cleanup) leaves that output torn, empty or cut short or whole in length with
  bytes never written, and newer than every input. A build that trusts such an image copies it on, and the compiler
  references it: every program fails to compile with an error on every runtime name. A torn compile output fails every
  compile that reads it until the project's `obj/` is emptied, and a generated attribute file stopped at 0 bytes (what a
  stop between the file's creation and its one write leaves) compiles, without a word, into an assembly with no version.
  The test of an output is never its length. Every project imports the file (`src/Directory.Build.targets` imports it
  for the src tree; the test projects and `tools/` find it themselves), and it holds two rules:
  - *A completion record* for every step whose writer the build does not own, the SDK's. A step's record,
    `<step>.completion` beside its intermediate output, holds one line per output, its full path and its write time in
    UTC ticks, written only after the step succeeded (no hook runs after a failed target). Before the step reads its
    Inputs and Outputs, every output present that no line matches is deleted, so the SDK finds it missing and that step,
    and only it, writes it again. Each step has a target that names its outputs and two hooks, `DiscardUnfinished…`
    before it and `Record…` after it. The recorded steps, each the SDK's target, and their outputs:
    - `CoreCompile`: the assembly, its symbols, its reference assembly (`refint/`) and its documentation, in `obj/`.
    - `CopyFilesToOutputDirectory`, for its `CopyRefAssembly`: the copy of the reference assembly that referencing
      projects compile against (`obj/<configuration>/<tfm>/ref/`). It is the one copy of a build that is not by
      equality: it keeps its destination when the two MVIDs are equal, and a reference assembly carries its MVID in its
      first section, so a copy stopped anywhere after that section would be kept.
    - `CoreGenerateAssemblyInfo`: the project's generated attributes (`<project>.AssemblyInfo.cs`).
    - `GenerateTargetFrameworkMonikerAttribute`: the target framework's attribute file, whose one input is the SDK's
      `Microsoft.Common.targets`, so a torn one would be kept until the SDK changed.
    - `_CreateAppHost`: an executable's application host (`obj/<configuration>/<tfm>/apphost`, with the platform's
      extension).
    - `GenerateBuildDependencyFile` and `GenerateBuildRuntimeConfigurationFiles`: `<assembly>.deps.json` and
      `<assembly>.runtimeconfig.json` (with its development file where one is written), in the output directory.
    - `GeneratePublishDependencyFile`: the `deps.json` a publish writes for itself when it does not take the build's
      (the runtime's per-platform publishes), in `obj/` until the publish copies it.
    - `_CreateR2RImages` and `_CreateR2RSymbols`, recorded after `CreateReadyToRunImages` (which fails the build when
      any image fails): crossgen's images and native symbols, in every ReadyToRun publish, the runtime's per-platform
      images and the CLI's precompiled assemblies (§3.19) alike.

    The images' publish has a record of its own: `RecordRuntimeReadyToRunImages` writes
    `bin/ReadyToRun/CobolRuntimeReadyToRunImages.completion` after `CobolRuntimeReadyToRunImages` finished, and where
    the images are handed to a copy (`GetCopyToOutputDirectoryItems`, `GetCopyToPublishDirectoryItems`, which every
    referencing project calls, one with `BuildProjectReferences=false` among them), `RefuseUnfinishedRuntimeImages` is
    an `<Error>` that names an image no line matches. Both run only when an image present is newer than the record, or
    the record is missing.


    **The shape: one target, called, behind MSBuild's own comparison.** MSBuild runs a target once in a project
    instance, and one instance runs several recorded steps (every project compiles, generates and copies; every
    ReadyToRun publish also runs crossgen), so the records' one reader and one writer is a target every hook calls
    through the MSBuild task: `CompletionRecord`, with the repository's `Directory.Build.targets` as the project, so
    each call is an instance of its own, named by its global properties (the mode, the record, the step's outputs).
    `Discard` deletes each output present that no line matches and names it in the log; `Read` returns those, for the
    images' `<Error>`; `Write` writes the record from the outputs present. A call costs about what a small project's
    build does, so a hook calls only when it must: its Inputs are its step's outputs that exist (`->Exists()`: one never
    written has nothing to delete or record, and the SDK runs a step whose output is missing) and its Output is the
    record, and MSBuild skips it unless one of them is newer than the record or the record is missing. A record is
    written after every output it holds, so in a build that changes nothing every hook is skipped and no record is read
    or written (Guard 3 counts the calls of a second build, which must be none), and a torn output, written after its
    record, is always seen. A project with no record yet runs each recorded step once. A design-time build (an editor's)
    reads and writes no record. An inline task (`RoslynCodeTaskFactory`) would serve as the reader and writer too, but
    it compiles once in every MSBuild process that runs a hook, about 0.7 s and 2 s of CPU in each, on the path of an
    incremental build; a call takes milliseconds. The SDK's other incremental steps run in neither configuration's build
    of the solution (a publish's own host, a single-file bundle, satellite assemblies, a COM host): a step a build comes
    to run goes under a record with its outputs target, its two hooks and its case in Guard 3. A detailed log of a
    second build lists every step that found its outputs up to date ("Skipping target … because all output files are
    up-to-date"), so a step not yet under a record shows there by name.
  - *A copy by equality.* A copy that replaces its destination only when the source is newer (`PreserveNewest`) keeps a
    torn destination, which a copy stopped part way leaves with a write time of its own, newer than the source.
    `CopyOutputFilesByEquality` and `CopyPublishFilesByEquality` make every copy into an output or a publish directory
    replace its destination when the two differ in size or write time (`IfDifferent`), the copies the SDK adds itself
    included (an application host, a referenced application's `runtimeconfig.json` and `deps.json`, a publish's
    assemblies and images); the runtime's image items and the compiler's reference-assembly items say `IfDifferent`
    themselves. The CLI's copy of its images back beside `cobol.exe` is the same comparison (`SkipUnchangedFiles`).

  A writer the build owns writes whole files instead: the ANTLR generator
  (`src/WiseOwl.Cobol.Frontend/Invoke-Antlr4CSharp.ps1`) generates into `obj/antlr-out/`, which each run empties first,
  and renames each file into `Generated/` only after both generations succeeded, so a file there is whole or absent and
  an absent one regenerates (DESIGN-frontend-grammar §3.5). A file the build rewrites whenever its text differs from
  what it should hold heals itself: a torn stamp or cache (`WriteOnlyWhenDifferent`: the ANTLR generation stamp, the
  SDK's compile-inputs cache, generated global usings and editor configuration) is rewritten by the next build. A torn
  completion record is one stopped after its step finished, so the outputs it names are whole; once one of them is
  newer, its lines match none and its step runs again.
- **Selector: `src/WiseOwl.Cobol.Compiler/Backend/AssemblyPackager.cs#RuntimePath`.** This platform's image
  (`ReadyToRunPlatform`: the operating-system family and processor architecture, which is what decides whether an
  image's native code is usable, not `RuntimeInformation.RuntimeIdentifier`, which a distribution-built .NET reports as
  e.g. `ubuntu.26.04-x64`); on a platform with no image, the portable assembly beside the compiler, the same source
  compiled by the JIT. `RoslynBackend` binds every program against that one file (the host's own copy of the runtime
  is dropped from the reference set) and `Package` deploys it, so a program runs with the file it was compiled
  against. The compiled-program cache keys on it (`CompiledProgramCache.ToolFiles`, §3.12), because it is not the
  assembly loaded into the test host.
- **⛔ The compiler reads its deployment only when it is whole (`AssemblyPackager.WholeAssembly`).** The runtime it
  selects and each framework reference assembly (`ReferenceAssemblyPaths`) is checked once per process, at its first
  read: the file exists, is not empty, its PE headers read, every section's raw data lies within the file, and its
  metadata reads as an assembly's. A file that fails is a `CompilerDeploymentException` whose message names the file,
  what is wrong with it, how a file comes to be so and what replaces it; the torn image found is never passed over for
  the portable assembly, which would hide it. `RoslynBackend` adds the runtime to every compile's references with no
  existence test, so a missing or torn runtime is that one diagnostic, never an error per runtime name, and `cobol`
  prints the message alone with exit status 72 (EX_OSFILE), never as an internal compiler error. The check reads headers
  and metadata, never whole files: 177 files take about 12 ms (27 ms on a first, cold pass), once per process. A copy
  stopped part way can leave the whole length with bytes never written; when its headers and metadata survived the
  check passes it, and the next build replaces it, since every build copy is by equality.
- **Guard 1: `CobolAssertReadyToRunRuntimePublished`** in `src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj` fails a CLI publish
  that would ship without any declared platform's image.
- **Guard 2: `ReadyToRunRuntimeDriftTests`** (RepoDrift) reads the PE headers rather than the build's naming: the runtime
  the compiler deploys is this platform's ReadyToRun image (managed native header present, machine field equal to
  the architecture combined with the operating-system code of the .NET runtime's `pedecoder.h`) with no source stamp;
  every declared platform's image is in the test host and in the CLI output, byte-identical; and the declared
  platforms cover every `runs-on:` runner in `.github/workflows/` (a runner the test cannot name fails it).
- **Guard 3: `InterruptedBuildDriftTests`** (BuildGraph, the gate's exclusive stage) replays a stopped build. It builds
  the runtime and a minimal executable (the probe: the runtime is a library, with no application host and no runtime
  configuration) in a staged copy of the tree and requires a second build of the unchanged tree to run no compile and no
  crossgen, write no output again, rewrite no record and call `CompletionRecord` not once. Then it tears each output in
  turn as a stopped writer leaves it, with a write time newer than every input: crossgen's image at 0 bytes, the
  publish's copy cut short and the output's copy whole in length with its second half never written, and the publish's
  own `deps.json` cut short; the probe's assembly, symbols, reference assembly and that assembly's copy, its two
  generated attribute files, its application host and its `deps.json` and `runtimeconfig.json`, each cut short, at 0
  bytes or half never written. It builds again and requires every output and every copy to be the finished file; and a
  torn publish copy handed to a copy with no publish before it (`-t:GetCopyToOutputDirectoryItems`) is an error that
  names it. It finds each output by the SDK's own layout, never a name it assumes (the host's extension is the one the
  build gave it), so it runs unchanged on every platform. `CompilerDeploymentTests` (Unit) refuses each torn shape at
  the compiler, and `AntlrGenerationDriftTests` pins the generator's rename.
- **Off switch: `CobolRuntimeReadyToRun=false`.** It is the condition of the CLI's publish guard (Guard 1);
  nothing in the tree sets it now (the impact recorder that did was deleted with the impact map).

**What the gate certifies.** The gate's programs load the Release ReadyToRun runtime, not the Debug build of it: the same image
the package ships. `src/WiseOwl.Cobol.Runtime` has no `Debug.Assert`, and CI's Linux Conformance shards run Release (§3.14.14),
so no check is lost; the Debug portable assembly is still what the test hosts load in-process.

**Measured** (shared host; 24 stride-sampled `tests/conformance/2023` programs, 21 runs each, the two runtimes
interleaved): a program start's median fell from 104.7 ms (Debug portable runtime) to 74.5 ms (ReadyToRun), −29 %. A change to a
runtime source costs about **+4 s** of build (two Release compiles and two crossgens, in parallel), and a clean restore
downloads the crossgen2 pack and the two runtime packs once. A no-op `dotnet build WiseOwl.Cobol.sln` (Debug, three runs each,
back to back on the shared host) takes a median of 5.38 s with every step under a record, against 6.21 s with crossgen's
alone: no hook calls in it.

### 3.17 THE LANDING PIPELINE — one whole-population gate at the head, the merge group as the first run of the merged tree, one pull request per branch through GitHub's merge queue (owner decisions)

#### 3.17.1 The decisions this section stands on

Measured (frozen: the pipeline measurement under `evidence/fleet-optimization/`): of 567 lander
minutes, 233 (41 %) were local whole-population gate runs (7–13 min on a quiet host, 25–53 min under load, 8 of 15 RED, mostly
from fixed time limits under load) and 94 (16.5 %) were a direct-push landing script holding a lease while CI ran the same
population a third time. The owner decision:

- "We are free to completely rearchitect the build pipeline as needed to be maximally productive and minimally costly."
- The principle: "We need local testing to confirm the targeted changes are correct. The CI / CD should primarily ensure no
  regression on the remaining codebase. Another consideration, local runs are free." (The repository is PUBLIC, so
  GitHub-hosted standard runners are free for it.)
- Landing goes through a **GitHub merge queue** on `main`; the DEVLOG becomes **one file per entry**, rendered as a view;
  **one pull request per finished branch**, and the train and the lander role retire.

The operator's constraint: `E:` is ReFS and CI's Windows runner is NTFS; they delete differently (a race
reproduced here in 20 of 7,200 probes and may not on NTFS), so the Windows file-system race witnesses run in the local gate and the local-versus-CI survey lists the filesystem.

**Narrowed (the redesign from measurement; §0).** The local run is not a targeted leg: the
owner's decision 1 made the population the selection, the Linux half left the per-change gate (the landing gates nothing, and the CI invariant is THE RULE of §0 item 5 ("This does
weaken the CI must pass if local passes rule. I'm okay with that"). The merge queue, one pull request per branch and the
one-file-per-entry DEVLOG stand.

#### 3.17.2 The contract — what every change goes through, in order

1. **Implement**: an implementer in its worktree; its gate is the one whole-population gate (§0 item 1), its report `Status:
   DONE` with the O11 header; it writes its own **DEVLOG entry file** (§3.17.4) and flips its notes.
2. **Review on the branch** (MANDATORY-PRACTICES I10; kb/Work PB3027): a read-only reviewer (`cobol-reviewer`, the `review`
   skill's "branch form": the full-code pass over `origin/main...HEAD`, the drift rules of the changed files, fixed time limits
   in tests, `cite.py --check`, the other dimensions where the diff warrants) runs THE MOMENT the branch is DONE: the rolling
   wave hands the branch to the loop's landing driver (`landing_driver.py wake`; DESIGN-orchestrator-loop.md
   4.9.2), whose review lane starts the ONE reviewer in its next cycle (a READY branch is reviewed once, on its train, §17).
   Every decision is a line in the branch's findings file (`<coord>/scratch/review-<branch slug>.jsonl`; an older wave's
   `<scratch>/review-w<wave>-<letter>.jsonl` is read the same way), appended through `scripts/orchestrator/review_findings.py`, which computes the
   verdict from the file and stamps it into the report's header (`**Review:** CLEAN <reviewer> <head>` or `FINDINGS <n>
   <reviewer> <head> <file>`), read back through `reports.parse_review`, the one reader.
   FINDINGS go to a REVIEW FINISHER (the review lane's one `cobol-finisher` per head), who works the branch, answers every
   finding by its id (fixed at its root, or `no_change_needed` with the reason), re-gates and returns
   DONE; the branch is reviewed again, at most `review_lane.REVIEW_FIX_ROUNDS` (2) times, after which the FINDINGS stamp stays and
   `plan_wave.py` plans a finisher for it while the stamp covers the branch tip. **The rounds converge (owner: "We should not be holding finished work this long").** Round 1 is the whole branch; later rounds review ONLY
   `git diff <the head the last round reviewed>..HEAD` and the report's answers. Every finding carries a severity (critical,
   high, medium, low, info) and the verdict is a threshold (`review_findings.py verdict --blocking`): critical, high and medium
   block in every round a finisher can still answer, critical and high only in the round after the last finisher; low and info
   never block, and each non-blocking one is a LEAD the stamp lists under `## Review findings` for the clerk.
   **Nothing is held for a dependency successor** (a one-file chain lands ONCE instead, with its last link: kb/Work PB4396, `prune_worktrees.chain_links`): the successor starts once the predecessor has returned,
   merges its head, and its pull request merges on top of the predecessor's. Unanswered findings have ONE source (the
   predecessor's findings file) and ONE reader (`review_findings.last_verdict`: round, branch, head, verdict and the number of
   blocking findings), which `prune_worktrees.py` `carrying_findings` and `lane_findings_file` both call; a report
   stamp is only their rendering. While the last verdict is FINDINGS with blocking findings at a head a successor contains, the
   survey holds the successor IN FLIGHT (`waits_on`); `capped` (`review_findings.capped`, the round after the last finisher) is
   the predecessor's next-wave finisher's, an uncapped one is the successor's review's (`prune_worktrees.review_answers`).
   Every content problem in a findings file is a TEAR (unreadable, a byte-order mark, bytes that are not UTF-8, no final
   newline, no record, a line that is not a record under `review_findings.SCHEMA`), and a TORN file holds every branch it names:
   `last_verdict` returns TORN, `unanswered`, naming the file, line, offset and reason, and never raises; every writer refuses
   a torn file BEFORE writing, naming `review_findings.py repair <file>`, which only the operator runs (the review lane alone
   mends a file torn at its LAST line). `review_findings.py --self-test` cuts a findings file at every byte
   offset and mutates every schema field. Only a branch stamped CLEAN at its tip is landable, and the landing step ENFORCES it:
   `enqueue.py land` refuses (exit 11, UNREVIEWED) a branch whose newest CLEAN stamp names no commit of it, or after which it
   gained a commit that is not main's, a clean merge of main (its tree the auto-merge of its parents) or register-only; the
   lanes I10 does not review (the registrar, the golden lane, the clerk) name themselves with `--lane`.
   **REGISTER-ONLY commits.** One coverage rule answers for the review gate, the landing's reading of the gate
   record, the report's coverage and the branch survey: `prune_worktrees.mechanical` counts a commit as covered by the head
   before it when it is main's, a clean merge of main through the drivers, or REGISTER-ONLY: every path it changes is a DEVLOG
   entry or a `kb/Work/*.md` note (`prune_worktrees.register_path`). What can be wrong with such a commit is audited
   mechanically at every landing and in CI's `audits` job (`devlog.py check`, `work.py check` and, through it,
   `work_inventory.py`).
   After a FINDINGS stamp the rule is narrower: a register-only commit there is the finisher's answer
   whenever the branch's own work is a note, so the only register-only commit it covers is the landing's DEVLOG number
   stamp (`prune_worktrees.stamp_only`: numbered entries, with the pending entry each replaces). A note commit after
   FINDINGS makes the branch WAITING FOR REVIEW, a diff-only re-review. Without that, the stamp kept covering the
   answered tip and the review lane handed the same findings to another finisher.
3. **Enqueue** (`scripts/orchestrator/enqueue.py land <branch>` — a SCRIPT, deterministic, no agent, started by the loop's
   landing lane the moment the branch is WAITING TO LAND; DESIGN-orchestrator-loop.md 4.9): fetch; the review stamp (step 2,
   exit 11); the branch's LAND LOCK (`<git dir>/cobol-land.lock`; a second `land` of the branch is exit 13, never a red); then
   **READ THE RECORD OF THE BRANCH'S OWN LOCAL GATE AND GATE NOTHING** (owner decision, kb/Work PB3612: "Developers merge
   separate branches into a continually moving main all the time without problems … Why don't we do that?"; the landing lane
   landed 1.47 changes an hour while it re-gated). A branch is gated locally ONCE, at its head, by its implementer or finisher:
   `enqueue.tested_locally` reads the worktree's newest `TestResults/build-local/*/verdict.json` runs and refuses a tip no run
   covers (exit 14, UNTESTED, before anything is merged; the report gains `BLOCKED: enqueue — no local gate is recorded GREEN …`
   and a finisher gates the tip). A run covers the tip when it read GREEN with exit 0, measured the COMMITTED head's own tree
   (`tree` equals `head_tree`), and its head IS the tip or every later commit is main's, a clean merge of main or register-only
   (`prune_worktrees.unreviewed_since`). A record the branch's older driver wrote before a field the landing requires existed
   (`gate_runs.LANDING_FIELDS`, schema below `LANDABLE_SCHEMA`) is its own reason, "written by a gate older than this lander"
   (`gate_runs.predates_landing`), and its remedy is to merge origin/main into the branch FIRST and gate the merged head. A later RED
   does not unrecord an earlier GREEN of the same head. **A change that touches a script owes a second record, the Linux
   run's** (`enqueue.linux_tested`; §3.15, "The landing's Linux evidence"): with none GREEN that covers the tip it is exit
   14 too, `UNTESTED ON LINUX`, and the landing lane's runner makes that run before it starts the landing. ⛔ **BEFORE it reads the record, and before every later write of the
   worktree, it asks the gate lock** (`enqueue.gate_busy`): exit 12, never a red, when a gate of the worktree runs (the gate
   lock held, `gate_runs.live_gate`; never a process id, which Windows reuses) or is STARTING (spawned moments ago), WHATEVER record exists (an older GREEN record once let a landing merge main into a worktree
   under a running gate); the lane retries it once the lock is free. A lane I10 does not review gates its own tip.
   Then **MERGE `origin/main` into the branch** — not a rebase (a branch that merged a same-file predecessor carries conflict
   resolutions in its merge commits, which a rebase discards and asks for again, and the queue lands by merge commit anyway)
   **WITH PLAIN GIT** (`scripts/git_merge.py`; owner decision kb/Work PB5110: "No custom merge drivers are
   required"). The custom merge drivers are deleted, with the `.gitattributes` block, the DRIVER FILE QUEUED
   hold and `driver_files_free`: GitHub's merge queue runs plain git, so a driver could not protect a landing
   there and every branch that shared a driver-covered file with an open pull request had to wait. Every shared registry is one
   file per ENTRY, so two landings that each add an entry add two files and git merges them: the construct catalogue
   (`tests/version-matrix/constructs/<id>.json`, `scripts/spec/construct_store.py`), the traceability inventory
   (`inventory_store.py`), WiseOwl's refusals and compile options, and a work note's addenda (a finding, lead or landing
   paragraph added to a note after it is filed is a file `kb/Work/<id>/<yyyy-mm-dd>-<slug>.md`, which `work.py` reads as
   part of the note; the note file itself is edited only for its frontmatter and by its owner). `compact_notes.py` folds a
   note's addenda back into the note when no open pull request, worktree or dispatched group touches it, so the file count
   stays small and the fold can never create a conflict. The runtime ABI pin and the public-API baselines change only with the
   compiler surface; a conflict in them is the finisher's, resolved by regenerating (`abi_pin.py bump`, `repin` or `settle`;
   `RuntimeAbiPinDriftTests` and RS0016/RS0017 refuse a wrong resolution), and `landing_check.py` stops on a public-API symbol
   listed twice (RS0025), which plain git keeps when two branches add the same symbol at different places.
   `RegistryShapeDriftTests` refuses a `merge=` attribute and a registry file two entries share. The review's coverage rule
   reads `git_merge.is_clean_merge`, built on `merged_tree`. PROSE HAS NO DRIVER EITHER: a
   conflict in `CONFORMANCE.md` or a design document is a decision about what the text now says, the finisher's. What is left
   in conflict is real: exit 4, the merge is aborted, the report gains `BLOCKED: enqueue … conflict in <files>`, and a
   `cobol-finisher` resolves with `git merge origin/main`. A merge git REFUSED with no file in conflict is no conflict:
  `git_merge.merge` answers `clean`, `conflicts` or `incomplete` (abi_pin's `Failure(cause, why)`), and the
   cause is read from the `merge-*` rows of `gate_verdict.NOT_RUN_CAUSES`: `merge-blocked` (ENVIRONMENT: a lock, a full disk, a worktree
   git would overwrite) is exit 2, retried once by the lane; `merge-failed` (BRANCH) is exit 5, a finisher's, and has no producer
   since the merge does not settle the pin. THE QUEUE'S CONFLICTS ARE SEEN BEFORE THEY HAPPEN: GitHub's merge
   group removes an entry that conflicts (`merge_conflict`) with no event any reader sees, so `git_merge.foresee_queue` replays
   that build with git's own merge on the queue's own order and heads, `prune_worktrees.foresee_queued` asks it on every survey,
   and a queued head that conflicts reads BOUNCED (a FORESEEN CONFLICT) while the entry ahead is still queued. The landing's last line, `=== ENQUEUE: <OUTCOME> (<branch>) ===`,
   has ONE home, `scripts/verdict_line.py`, and `landing_rules.py --self-test` keeps every other script from spelling
   the prefix.
   Then `devlog.py stamp` numbers the entry (once: a stamped entry keeps its number) and the landing checks run
   (`enqueue.py checks`): `devlog.py check` (exactly one new entry file, stamped and well-formed), `work.py check` (run by the
   merged head's own copy, so a note main gained after the branch's gate meets a rule the branch added there, never first in
   CI), `rename_diagnostic_prefix.py --check` (kb/Work PB3575), `rename_retired_names.py --check` (kb/Work PB3837),
   `code_read_landing.py` (the merged head's own copy; a change that moves a member a stored code read of an edition names, or changes the rule text it covers, is refused,
   whatever that edition's status on main, with the rows and the re-read as the remedy, exit 6),
   `comment_history.py added` (the merged head's own copy; a history mark on a comment line the change adds or changes since its merge-base with main is refused, file:line and what, exit 6, kb/Work PB6973; also the gate's COMMENT HISTORY ADDED audit) and
   `landing_check.py` (a path no landing carries, `coord.NEVER_WORK`; a public-API symbol listed twice; two in-flight
   branches editing the same member). One refusal is an exit that is not a red, retried by the lane: exit 15 when the branch merged a
   predecessor whose pull request is still open and so adds that pull request's stamped DEVLOG entry beside its own
   (`enqueue.open_predecessors`). Another open pull request that changes the same file never holds a branch
   (owner): git merges the two, and a merge group that does conflict bounces the pull request, which a finisher
   fixes then. A branch whose tip is already inside origin/main ends exit 0 NOTHING TO LAND.
  A gate NOT RUN, which measured nothing, is judged by its cause's class: exit 2, no red, for an
   ENVIRONMENT cause or a BRANCH cause main fails the same way at the same step, else exit 5. Main moving again while the pull
   request is queued costs no re-gate: the merge group integrates the branch on the current main and runs the whole population.
   Then the branch is pushed and this host's passes are published to origin's `refs/cobol-build-store/passes`
   (`store_ref.publish_repo`, §3.14.14; a failure is exit 16, STORE NOT PUBLISHED, and nothing is opened). Finally
   `gh pr create` (title = the branch's one-line subject, body = the forensic message) and `gh pr merge --auto`, so
   the pull request joins the queue. No lease, no local whole population, no waiting for CI.
   **The body is within GitHub's limit.** GitHub refuses a pull request body past 65,536 characters, and `land` builds
   the body from the landing's one DEVLOG entry, the branch and its commit list (`enqueue.pull_request_text`), so
   `enqueue.bounded_body` keeps it inside the limit: a commit list that does not fit beside the entry is its count, and
   an entry that still does not fit is cut after its last whole paragraph that fits, with a line that names the entry's
   file, which the pull request adds. The size is counted so that it is never under GitHub's count (`enqueue.body_size`).
   `queue` refuses a `--body-file` past the limit with exit 2 before it pushes or opens anything.
   **FIX FIRST (kb/Work PB5483; the owner decision: "we should immediately get the issue fix in the build rather than
   waiting for all preceeding jobs to encounter the same problem").** `enqueue.py land <branch> --fix-first "<cause>"`
   lands a root fix main is waiting on at the FRONT of the queue. The cause is required and names the red (a kb/Work note
   the worktree carries and/or a failed run id, `fix_first_cause`); an unstated one is exit 2 before the landing's lease, and
   every guard above is unchanged. In place of `gh pr merge --auto`, `jump_to_front` reads the pull request's merge-queue
   entry, dequeues one already queued (an enqueue of a queued pull request does not move it; one already first at the
   pushed head is left), and calls GraphQL `enqueuePullRequest(jump: true, expectedHeadOid: <the pushed head>)`, so a
   moved head is GitHub's refusal. A refused jump (most likely a fresh head whose `pull_request` check has not passed) is
   queued at the back with `--auto` like any landing, exit 17 ENQUEUED, NOT JUMPED (exit 9 when that `--auto` is refused
   too: the pull request is open and not queued), and the same command run again jumps it. ⚠ A pull request that was
   ALREADY queued and is dequeued for the jump, then refused it, goes back at the BACK and loses the place it held: the landing is not lost, but a fix-first re-run on a queued pull request whose new head's check is still pending
   can delay it, so run it once that check has passed. The landing lane reads exit 17 as a DONE landing (it is queued),
   follows it in the queue watch, and alerts the operator once that it did not jump (`land_lane.watch_holds`). Each attempt is recorded in the landing record's `fix_first` list (`landing_measure.py`: its cause, notes,
   runs and whether it jumped), and `summary` counts the jumps and the landings that hit the named runs first. **No
   landing is held while a fix-first entry is queued:** a landing queued after the jump joins behind it, and its merge
   group is built on every entry ahead, the fix included, so a hold would only add the fix's CI wall to each of them. A
   jump costs GitHub rebuilding the groups already building behind the new front (up to `max_entries_to_build`, 5),
   whose partial runs `cancel_superseded.py` cancels; that is the price of not letting each of them meet the red.
   That the pull request then
   ENTERS the queue is the landing lane's QUEUE WATCH (DESIGN-orchestrator-loop.md 4.9 step 4): on every tick
   it reads the queue's entries and the head's check-runs (`queue_facts.py`), waits while any runs, and past a
   10-minute grace after their work ended re-runs a stuck check, then closes, reopens and re-queues the pull request, then
   asks the operator. A HOST-I-O group (a file of its set under `src/WiseOwl.Cobol.Runtime/IO/`) runs the Linux unit and
   conformance legs from WSL at its own gate (MANDATORY-PRACTICES I8; `make_dispatch_specs.host_io`).
4. **The merge queue** (kb/Work PB3024): GitHub builds the merge group (several queued pull requests on top of `main`), the
   workflow runs on the `merge_group` event (the matrix of §1.4), `ci-gate` stays the one required check, and main advances in
   order. A red bounces only the pull request that caused it (GitHub re-tests the rest). **The landing lane classifies the red
   before anyone is blamed** (§0 item 6; `land_lane.classify_red`); INFRA and RUNNER are re-queued
   once, and the rest go to a finisher, whose fixed branch is reviewed again at its new tip (step 2) and enqueued again.
   **A check that is not a trx case is still a case.** A red's cases are its trx red cases AND its red
   checks, read from data, never scraped from a log: the run's jobs that failed or were stopped and their steps that
   did not pass, which
   `queue_facts` (GitHub's one reader) keeps beside the results as `JOBS.json` from the run's jobs API
   (`bounce_jobs`), and the self-tests' verdict files (§3.14.10) downloaded with them. A check is named ONE way
   (`probe.check_of`, the spelling the train lane's search names a red gate's checks with:
   DESIGN-landing-pipeline.md section 4): `selftest::<repository path>`, `audit::<the audit's name in gate_audits.AUDITS>`,
   `step::<job>: <step>` for a check only CI runs, and `selftest::<job>` for a failed self-test step whose files could
   not be read. A failed step is MACHINERY or a CHECK, told apart by the workflow it ran under (`land_lane.step_kind`
   over `ci_workflow.py`, the job placed by its shown name): machinery is an action of `MACHINERY_ACTIONS` (checkout,
   cache, the toolchain's setup, the results' upload and download) or its `Post` step, GitHub's own `Set up job` and
   `Complete job`, and the run steps `MACHINERY_STEPS` names per job (a package install, a pinned download, `ci-gate`'s
   Verdict, red because a job it needs is red); every other step is a check, a step or a job the workflow does not have
   included, so an unknown failure is never machinery. `test_red_checks.py` holds the lists against the live workflow. A
   job whose FIRST step that did not pass is machinery, or was STOPPED (`timed_out` or `cancelled`: its time ran out or
   it was cancelled while it ran; a verdict never comes from the clock), died there, and the steps that failed or
   stopped after it are its death's, no check; a step stopped after a check failed is no check either.
   A failed self-test step's red checks are the RED and HANG files of its own job's verdict file, which `red_checks`
   finds under the artifact that job's upload step names: the job's shown name and the artifact's name are matched to
   their templates in the workflow and the matrix values they share must agree, so a half's red never reads the other
   half's file (the runner's name is not used: GitHub does not promise RUNNER_NAME is the jobs API's runner name). The
   record's checks (`land_lane.record_checks`) are its run directories' verdict files and the audits
   `gate_host.Host.audit_commands` runs for its lane, spelled the same way. The classes of a red check: GENUINE when the
   branch adds or changes its file (the self-test file, or the audit's script; `branch_change`, its diff from its
   merge base with main), on every system, a gate's GREEN run of it on Windows included: the branch's own check is its
   finisher's at once; GENUINE when the record lists it but did not run it (the merge group ran it first); RUNNER when
   the record ran it GREEN; MERGE when the record does not have it (a check only CI runs, such as the DEVLOG landing
   check, is one); UNCLASSIFIED when its detail could not be read: a self-test step whose job left no verdict file
   (every run before the file existed), a `dotnet test` step whose run names no red trx case, or a record that ran the
   self-tests and keeps no verdict file of them. A run whose failed jobs were not kept, or whose workflow does not read,
   is UNCLASSIFIED: never INFRA on a guess. A red of several parts takes the first of GENUINE, MERGE, UNCLASSIFIED,
   RUNNER, INFRA one of them has, and its reason names every part (at most `NAMED` cases each), kept whole in the
   watch's record and in `landing_measure.py`'s, so the bounce finisher's brief quotes it entire: only a line the lane
   prints may shorten it. INFRA is left for a
   run with no red trx case and no failed check, a job that died in machinery or was stopped (its reason names the job
   and the step)
   or a run that timed out.
   **One re-run per CAUSE, not per landing.** Re-queuing once per landing re-ran one flake once on every
   pull request it hit. A red's record carries its red
   cases, trx cases and red checks, and a cause's key is a red case (`landing_measure.red_causes`: the failing test or
   check is the same on every pull request).
   An INFRA or RUNNER red whose red case was already re-queued once, on any pull request, while no merged fix-first landing
   names one of that cause's failed runs (`landing_measure.requeued_unfixed`, read through `WatchEffects.held_causes`), is
   HELD: never re-queued, recorded `hold-for-fix`, its watch ended BOUNCED with HELD on its line, and the operator
   alerted. `summary` counts re-queues and holds per cause, by the ONE key the hold uses (`landing_measure.red_causes`:
   each red case, a red check included). An INFRA red has no red case and so no key: it is re-queued once per landing.
   **No hold outlives its cause's fix.** The open causes are read IN TIME ORDER
   (`landing_measure.open_causes`): a release covers only the reds before it, so a red of the same test after the fix is
   a new cause (one re-queue, then a hold). A hold is released by whichever fact comes first: (a) a merged fix-first
   landing that names a failed run of the cause (at its merge time); (b) the kb/Work note the hold names reading
   `status: landed` or `retired` on origin/main (`land_lane.open_causes_now`, recorded in `<coord>/hold-releases.jsonl`),
   which is why the lane names the open note whose text names the failing test when it first holds (`cause_note`), and
   its alert asks the operator to file one when none does; (c) the operator, `land_lane.py release-hold <case> --reason
   "<the fix>"`, recorded, refused for a cause that is not open. Most fixes land the ordinary way, through the fix lane and
   with no fix-first, and (b) and (c) are what release them. A hold older than `landing_measure.HOLD_ALARM_H` (12) hours
   is alerted again once per window (`land_lane.hold_alarms`), so a hold whose fix the lane cannot see is never left
   unseen.
   **What a cause is.** Only a flake-sized red is keyed per case: at most
   `landing_measure.FLAKE_CASES` (3) red cases. A cause is OPENED only by the re-queue of such a red, one per case, so
   the case itself went through the re-run; a later red is held when ANY of its cases is open, and being held opens
   nothing for the tests that merely co-failed. A RUNNER red of more cases is no flake (many tests that ran GREEN at the
   gate failing at once is a Linux, Release or runner difference or a broken runner): `bounce_step` never re-runs or holds
   it, and it goes to a finisher. The hold's note is the ONE open note whose `title:` or `**Sites:**` line names the
   failing test (`cause_note`); a mere mention, a landed note or two claimants is no note, and the alert asks for one. A
   held cause with no note is resolved again on every read of the open causes (`open_causes_now`), so a note filed after
   the hold is attached (`<coord>/hold-notes.jsonl`) and its landing releases the hold; `land_lane.py name-hold <case>
   <note>` attaches one by hand.
   **What the queue stacks (owner decision: "Due to our local testing, we should rarely see
   failures").** A merge group is built ON TOP of every group queued ahead of it, so the tree a group tests is one no branch
   ever checked. THE RULE for every check a landing or a merge group runs: **a check's verdict on a pull request may not depend
   on what else is queued.** A check that holds a branch to a committed record of its own tree fails it, because no such record
   describes the stacked tree; so does one that orders landings by a value fixed before the queue orders them. The two such
   checks were redesigned, never relaxed into a retry: (a) the arch oracle commits nothing: its baseline is the capture of a
   change's own base commit, made on demand by `compare_oracle.py` (a capture is a pure function of its commit,
   DESIGN-architecture-review.md §4.1); (b) the DEVLOG number is STAMP order, not merge order: `devlog.py check` holds a new
   entry above every entry of the tree it was STAMPED on (the first parent of the commit that added its file) and unique on
   the landing's tree, never above the group's base. `devlog.py --self-test` builds the stacked trees in both orders, and
   `landing_rules.py --self-test` keeps the oracle's record out of the tree. The witness-loss audit and the `changes` job's
   docs-only decision read base..head, and a group's `base_sha` is the head of the group ahead of it, so the range is this
   pull request's own change whatever is queued with it; `landing_check.py` reads the in-flight branches on purpose, and only
   locally.
   **Superseded runs are cancelled (owner decision).** When an entry ahead fails or leaves, GitHub rebuilds
   every group behind it with new commits and new runs, and the old runs kept holding runners under the concurrent-job limit.
   A `concurrency` group cannot catch them (each group's ref `gh-readonly-queue/main/pr-<n>-<base sha>` is unique), so every
   merge-group run starts with the `supersede` job (no `needs`): `scripts/orchestrator/cancel_superseded.py` lists the
   unfinished merge-group runs, THEN reads the head commit of every current queue entry (`queue_facts.live_heads`, in that
   order, because a run created after the read would otherwise look superseded), and cancels each run of the queue on main
   whose head commit no entry heads, never its own run and never a live entry's. ⛔ It cancels NOTHING when the queue cannot be
   read whole, reads empty, or does not hold the run's own head commit; each is a warning annotation. Every outcome exits 0 and
   EVERY step is `continue-on-error` (the checkout too): housekeeping never decides a verdict, and the job
   stays a `needs` of `ci-gate` because the drift check wires every job. ⛔ The job checks out only `scripts/orchestrator` and
   `scripts/standard_streams.py` (a sparse checkout), so a module its scripts import that the list leaves out would make it
   cancel nothing while the run stays green: `scripts/sparse_checkout.py` reads the closure of every
   sparse-checkout job and refuses a file it runs, imports or reads by a literal path that the list does not cover (§3.17.8).
5. **On `main`**: the merged commit is the tested merge-group tree. The `push` run keeps only `changes` + `ci-gate` (the record
   the probe reads) and the cache jobs (`toolchain-cache`, `package-cache`); the matrix and the audits run on `merge_group` and
   `workflow_dispatch`. On `pull_request` only the required check runs (`changes` + `ci-gate`), so twenty pull
   requests do not queue twenty full matrices behind the organization's 60-concurrent-job limit (§3.17.6).

The implementer's whole-population gate stays first for every change (the owner's principle); CI is the regression net and
the only run of the merged tree.

#### 3.17.3 The gate driver's ONE mode (kb/Work PB3022)

- **One shape.** The gate has no mode and no scope: the whole-population gate of §3.13–3.14 inside a gate slot, for an
  implementer's commit, a finisher's re-gate and a landing's own-tip gate alike (kb/Work PB3022). Its one order
  in the code lane: the audits beside everything, the slot, the build, the PREFLIGHT (§3.14.15), the
  population, the population check, the verdict.
- **No Linux half.** The Linux half of the targeted leg (kb/Work PB3612) was removed (§3.15): measured against
  78 gate records it cost 167 s a gate, re-ran the leg Windows had just run and was red once, a false red. `LinuxLeg`,
  `Host.runs_linux_leg`/`linux_leg`/`linux_gate_holder`, `plan_leg`, the `linux` field of `verdict.json` and `linux-gate.sh`'s
  `targeted`/`inert` forms are deleted, and `scripts/test_linux_gate.py` holds them gone. The risk accepted is §3.15's.
- **Host-only witnesses and tree-wide sweeps are named by trait** (kb/Work PB3022): every Unit test class that drives the
  file-sharing layer's host types from concurrent workers carries `[Trait("Host", "ReFS")]`, and every drift test that
  `drift_rules.py --sweeps` classifies as a tree-wide sweep carries `[Trait("Sweep", "tree")]`; membership is DERIVED from the
  trait, never listed, and `drift_rules.py --check` (the RENDERED VIEWS audit, in every lane) asserts it over every test
  project's sources, with a planted fixture for each shape in its `--self-test`. The whole-population gate runs them all; CI runs the same
  tests on NTFS, where the race may not reproduce.
- **Audits only when their inputs changed** (§3.14.10): a script self-test, a drift-rules regeneration or a citation check with
  inputs unchanged since a recorded PASS is reused; CI's `audits` and `linux-self-tests` jobs run them all on every merge group.
- **No fixed time limit in any test** (owner rule): the Unit drift tests that re-ran a script self-test hold its
  arms from source (`SelfTestArmSource`); regex match timeouts are `RegexOptions.NonBacktracking` (linear, so no clock); a
  generator's stream wait is unbounded; `NoWallClockAssertionDriftTests.NoTestSetsALiteralTimeLimit` fails on a new literal
  limit in any shape. What remains is the ONE harness budget rule (`ObservationBudget`, §3.10), a hang guard whose expiry is
  a named non-observation, never a value.

#### 3.17.4 Conflict-free landing files — the tree holds SOURCES, views are RENDERED (kb/Work PB3025)

Two queued pull requests that both insert at the top of one file collide, and the second is bounced; the queue is only as
parallel as the files are disjoint. The rule: a landing adds or edits files that are ITS OWN; anything derived is rendered on
demand and not committed.

- **DEVLOG (kb/Work PB3025).** `DEVLOG/NNNN-<slug>.md`, one file per landing, header `## Entry NNNN — YYYY-MM-DD HH:MM TZ — Title`.
  The implementer writes the entry WITHOUT a number, as `DEVLOG/pending-<slug>.md`; the number is stamped AT ENQUEUE
  (`devlog.py stamp`, called by `enqueue.py`: `alloc.py devlog` allocates `NNNN`, the file is renamed and its header
  completed, one commit on the branch before the pull request opens), so number order IS STAMP order (gaps are fine). It is
  not merge order, and the check never asks it to be (§3.17.2 step 4). `python scripts/devlog.py render
  [--since NNNN] [--out <file>]` prints the descending narrative (`DEVLOG/README.md` first, then the entries newest first;
  `DEVLOG.rendered.md` is gitignored). `devlog.py check` is the landing rule: exactly one new, stamped entry file in the pull
  request (new meaning a header the base's history lacks), numbered above every number of the tree it was stamped on, header
  well-formed; a `pending-` file, a stray file, an entry whose header disagrees with its name, two files with one number, a
  deleted entry, or a new entry whose work the base's log already carries (`devlog.carrier_of`: the same body, or either
  is one whole `### <title>` section the other folds, as a train's entry folds its members') is a red. It runs in the landing checks and in CI's `audits` job on every merge group, and its tree half
  (`lint`) runs over the repository's own `DEVLOG/` in `devlog.py --self-test`, so every gate holds the whole log to it.
  A branch that merged an unlanded predecessor lands it THROUGH itself, so `devlog.py stamp` folds every pending file the
  branch carries into its one entry, oldest first, each body under its own title (MANDATORY-PRACTICES L8); a predecessor
  reviewed CLEAN lands on its own instead, a branch is landed ONCE (the survey holds a WAITING TO LAND
  successor behind its predecessor, `enqueue.py land` waits with exit 15 while an open pull request already adds the stamped
  entry of a pending title the branch carries, and `stamp` drops a pending entry whose title is already a stamped entry).
  A branch that already ADDS one stamped entry against origin/main (an earlier landing attempt stamped it and its pull
  request is open) and carries a pending entry (a finisher that continued it in place) folds the pending entry into that
  entry, its number and time kept, each body under its own title: one landing, one entry, never a second number. The
  stamp is all or nothing: its git writes retry on `index.lock`, a failure restores the pending bytes and resets the
  index (exit 3, which `land` maps to exit 2), and an interrupted stamp is completed by the next run.
- **Line endings (kb/Work PB3029; owner decision: "standardize on a single line-ending format"): LF everywhere.** `.gitattributes`
  opens with `* text=auto eol=lf`, and a file that must keep its bytes is declared `-text` there with its reason.
  `scripts/line_endings.py --check` refuses a CR in a tracked text file's blob or checkout, a Python text-mode write that does
  not state `newline=`, and any file whose attributes, as `git check-attr text eol` resolves them, are neither `-text` nor
  text (`auto` or set) with `eol=lf` (a narrower rule such as `*.cob -eol`). The gate's LINE ENDINGS audit
  reads only what the change touches (`--base B --tree T`: the paths the measured tree changes, plus the checkout's modified
  and untracked files; kb/Work PB5225), unless the change edits a file the check classifies by (a `.gitattributes` at any
  level, `line_endings.py` or a module of its directory it imports: `classifiers`), which re-classifies files the change
  does not list and so runs the full sweep. CI's Linux `audits` job runs the one full sweep per merge group,
  the backstop for a commit made through the API; neither the Windows jobs nor the nightly sweep again; `--fix` rewrites a checkout made
  before the rule and re-states the index entry of each file whose cleaned content IS the staged blob (a plain `git update-index`:
  `--refresh` trusts the stale recorded size and answers "needs update" for exactly these files), `--fix-writers` adds
  `newline="\n"` to a new writer, and the PowerShell generators of tracked files write through `scripts/LfText.psm1`
  (`Set-LfContent`). `merge.renormalize` is the documented per-clone setting (CONTRIBUTING.md).
- **Generated indexes leave the tree (kb/Work PB3026):** a derived index is a RENDERED VIEW: gitignored, rendered on demand by its
  generator, never committed. `scripts/rendered_views.py` holds the ONE registry (`VIEWS`): `docs/DRIFT_RULES.md`
  (`drift_rules.py --out`), the conformance statement `docs/CONFORMANCE.md` (`conformance_doc.py --out`, from
  `docs/conformance/`), the `kb/Conformance` burn-down (`gen_conformance_notes.py --out`), `docs/DIAGNOSTICS.md`
  (`gen-diagnostics-doc.ps1`), the `kb/Reference` and `kb/Grammar` vault views, and the ledger page. A new generated index is
  one row there plus a `.gitignore` entry. `rendered_views.py --check` is the gate's `RENDERED VIEWS` audit (it runs before the
  slot) and a step of CI's `audits` job, and enforces per view: not tracked (`git ls-files` ∩ outputs = ∅), gitignored when
  inside the tree, its generator's own `--check` renders it in memory, plus a sweep that no tracked `docs/` or `kb/` markdown
  declares itself generated without a row. Every in-tree FILE view carries a stamp as its first line (`stamp_line`: the
  generator, its sources, the body's sha256 and the remedy), and rule (e) is RED on a file at a view's path with no stamp or
  an edited body, and a render refuses to overwrite one, so a hand edit to a gitignored view is never lost silently.
 The stamp has ONE writer, `write_view`: a generator's `--out` reaches it through `write_rendered`
  (stamped at a view's path, the body alone anywhere else, such as the package's copy under `obj/`), and
  `gen-diagnostics-doc.ps1`, whose render a C# test makes, hands its raw file to `rendered_views.py diagnostics --write`; so
  a generator run directly stamps its view exactly as `rendered_views.py` does, and `render_all` fails a generator that
  exits 0 without leaving a stamped view. A view that is only STALE (sources changed, body untouched) is not RED: the next render replaces it,
  and "absent" is never stale; a reader that needs a view refuses with the render command when it is absent, never reads an empty one as "no
  diagnostics". NOT views, and tracked on purpose: generated SOURCE the build compiles (`*.g.cs`, `*.Table.cs`: a clone must
  build with no pre-step; each has its own drift test), DATA extracted from the licensed standard, and the gating status
  block embedded in `VERSION_CHANGE_REFERENCE.md`.
- **Plan §0 and other shared prose** are edited only by the loop's own `ledger`/§0 refresh pull request, never inside a fix
  pull request; a fix edits its notes, its code, its tests, its goldens and the design doc of its subsystem.
- **The conformance statement** is one source file per entry under `docs/conformance/`, read by one module
  (`conformance_source.py`) and rendered whole as the view above, which the NuGet packages carry (a pack-time target in
  `Directory.Build.props`); a determination is a new file of its section, never an edit of the view
  (DESIGN-orchestrator-loop.md §16.8, kb/Work PB3726).

#### 3.17.5 The loop's units and the fleet (kb/Work PB3023, PB3024, PB3027; DESIGN-orchestrator-loop.md §3, §4.7, §9)

- `enqueue` (`units/enqueue.md`) is the supervisor's **landing lane** (`land_lane.py`, DESIGN-orchestrator-loop.md
  §4.9): beside whatever unit runs, the lane runs `enqueue.py land` for every WAITING TO LAND branch (`prune_worktrees.py`'s
  survey, in harm order) the moment it is ready and retries what a script can see end; the unit reads `land_lane.py status` and
  dispatches ONE `cobol-finisher` (`finisher-brief.md`) for a lane attempt stopped on a conflict, a red gate, a DEVLOG or oracle
  refusal, or a queue bounce the lane did not re-queue (§0 item 6; `prune_worktrees.py` BOUNCED comes from one GraphQL read of
  the open pull requests: in the merge queue → ENQUEUED, removed from it at the branch's tip → BOUNCED with GitHub's reason).
  While the queue is not ACTIVE, `enqueue.py land` refuses before it merges anything (exit 8): main takes only queued pull
  requests (the ruleset binds administrators).
- There is no train, no lander role and no direct-push landing script, landing lease or `ci/**` branch (kb/Work PB3023,
  PB3024; CLAUDE.md rule 4: deleted, never wrapped). `golden-lane-brief.md` is the lane-1 integrator landing through
  `enqueue.py land --lane golden`; `cobol-finisher` resolves a conflict, fixes a red or a bounce, gates and returns DONE
  (turn cap 160), its commits reviewed on the branch before the lane lands the new tip. `wf_rolling_wave.js` starts no lander:
  a wave produces DONE branches reviewed CLEAN, and the lane lands each as it comes back.
- **Measurement** (kb/Work PB3028): `landing_measure.py` keeps one record per pull request in `<coord>/landing-measurements.jsonl`,
  built up by patches because no tool sees a whole landing: `enqueue.py queue` writes the enqueue time, each carried change's
  DONE (`done_times`: the committer time of the HEAD commit its DONE implementer report names, never the report file's time)
  and the stage times (`stage_times`, kb/Work PB3638: `dispatched`, `review_clean`; a time out of order stays null, and a
  re-enqueue after a bounce keeps the first `enqueued`), and the worktree's local gate seconds (the sum of its `verdict.json`
  `timings.wall_s`); `complete` reads `mergedAt`, the FAILED merge-group runs of the pull request (a run GitHub cancelled
  because an earlier entry failed is a ripple, not a bounce), the FAILED `pull_request` runs on its head branch
  (`pre_queue_reds`) and the successful run's wall; and each bounce is recorded with its class (`reds`, `record_red`,
  INFRA and RUNNER also count as the `infrastructure` cause). A field never observed stays null and prints UNMEASURED
  (a missing observation is not a zero); a bounce with no named cause prints UNATTRIBUTED. `summary` prints changes landed per
  hour, median and p90 minutes DONE → on main, bounces per landing and their causes, pull-request reds before the queue,
  merge-group CI wall, local gate minutes and the stages of the owner's fix-cycle bar (kb/Work PB3638: dispatch → enqueued
  against 30 minutes and enqueued → merged against 15, a median over its budget printed OVER). The design is judged by
  changes landed per hour and minutes per landing.

#### 3.17.6 CI and repository settings (kb/Work PB3024)

- `build-and-test.yml`: the `changes` job runs the matrix on `merge_group` (base = the group's `base_sha`, so a group of
  inert-lane pull requests skips it, §3.18) and `workflow_dispatch`, only the required check (`changes`, `ci-gate`) on
  `pull_request`, and on `push` to main the already-verified short-circuit (the merge-queue commit IS the commit main advances
  to: each `push` run finds its merge group's green run on the same sha and skips the matrix). ⛔ The short-circuit counts only
  a successful run of the workflow from an event other than `pull_request`: a pull request's cheap `ci-gate` is attached to
  its HEAD commit, so a check-run lookup would read it as a verdict on the matrix. `push.branches` is `[ main ]`, and the
  DEVLOG-entry check runs only on `merge_group`. `audits` runs `if: github.event_name == 'merge_group' ||
  needs.changes.outputs.run_matrix == 'true'`: every merge group, and any other event only when its matrix runs, never a pull
  request or a verified push. `ci-gate`'s `needs:` and its drift check (every job wired) cover every job; the `supersede` job
  runs on `merge_group` only and is the one job granted `actions: write` (with `contents: read` for its
  sparse checkout and `pull-requests: read` for the queue's entries).
- A **ruleset** on `main` (classic branch protection has no merge queue, and GitHub offers a merge queue only to an
  ORGANIZATION-owned repository, so the repository is `WiseOwlSoftware/COBOL`: owner decision, kb/Work PB3078)
  requires a pull request and the merge queue with merge method **merge commit**: the branch's commits stay ancestors of
  `main`, so the branch lifecycle (`prune_worktrees.py`'s landed test, `carried()`, `git cherry`) keeps working offline and
  `git log --first-parent main` reads one merge commit per landing. GitHub pairs the MERGE_MESSAGE title only with PR_TITLE
  (its three pairs are PR_TITLE+PR_BODY, PR_TITLE+BLANK and MERGE_MESSAGE+PR_TITLE), so the forensic record of a landing is the
  branch's own commits beneath the merge commit and the pull request body; `ruleset.py` refuses any pair outside GitHub's
  three before it calls GitHub. Squash was rejected (a squashed head is never an ancestor of main, so every lifecycle tool
  would key on the merged-PR record instead). Required status check `ci-gate` on the merge group, enforce for administrators
  (the owner's credentials make every push), minimum group size 1, maximum 5, check timeout 60 min.
  `scripts/orchestrator/ruleset-main.json` is the committed ruleset and `ruleset.py check|apply` compares and applies it;
  `enqueue.py queue` refuses (exit 8) before any check, push or pull request unless `ruleset.py check` reports the queue
  ACTIVE, and no other tracked file opens or queues a pull request (`landing_rules.py --self-test`, §3.17.8).
- **The concurrent-job budget and the queue's build width.** The organization is on GitHub Team: standard
  hosted runners run **60 jobs at once**. `max_entries_to_build` stays **5**, measured against 60 over the day's
  60 merge-group runs: a full group is 23 jobs with a peak of 18-19 running at once, an inert-lane group (§3.18) 13 jobs; five
  groups at once peaked at 40 running jobs, every job started within a second of its run's creation, and a full group's wall
  was 13-16 minutes, its unthrottled time. With 8 Windows and 16 Linux shards and the script self-tests in shards (two
  Linux, six Windows, §1.4), a full group is 41-42 jobs with a peak of 35-37 running at once, and one whose Windows shards are
  covered by the local gate's published passes (most of them) 33 jobs with a peak of 29: the job timelines of 30 measured
  merge groups, the self-test jobs' predicted runs in place of the single jobs they replace. So the budget holds two covered
  groups at once, or one full and one covered, not two full ones: at the busiest moment of those 30 groups (three in
  flight) 59 jobs ran, where the sharded self-tests ask for 69, and the nine over 60 wait for the audits' legs and the
  Linux self-test shards to free their runners. Narrow the width to 3 only if a measured day shows full groups waiting
  for runners; `ruleset.py check` binds the committed value.
- `guard` (12.8 min) was the long pole of a merge-group run; it runs in the nightly (owner decision) and divided the merge group's tests into weighted shards (§1.4).

#### 3.17.8 Drift tests that pin the design

`scripts/orchestrator/landing_rules.py --self-test`: the workflow has a `merge_group` trigger, a `pull_request` arm that skips the matrix, and a
short-circuit that never counts a pull request's run; no tracked file outside the narrative paths (docs, kb, history, tests)
opens or queues a pull request except `enqueue.py`, and its queue guard precedes its checks, push and pull-request calls; the
self-test arms of `enqueue.py` and `ruleset.py` are declared; the direct-push landing script (both forms), the landing lease,
the train applier and the landing oracle do not exist, the push trigger is `[ main ]` with no `ci/**`, and no tracked file
outside the history paths names them; no generated index is tracked; `NoTrackedRecord_DescribesOneBranchsTree` (no committed
arch-oracle baseline and `capture_oracle.py` has no `--record`, the rule of §3.17.2 step 4). Beside it:
the ONE SHAPE audit (`gate.py --audit-shape`: no live line names a gate mode), `drift_rules.py --check`'s trait rules (the traits of §3.17.3), `devlog.py
--self-test`'s `lint` arm over the repository's own `DEVLOG/`, `TheMergeGroupRun_CancelsTheRunsTheQueueSuperseded_AndNothingElse`
(the `supersede` job runs on `merge_group` alone with no `needs`, runs `cancel_superseded.py` with the run's id and head
commit, is the only job with `actions: write`, has every step `continue-on-error` and is a `needs` of `ci-gate`; the arms of
`cancel_superseded.py` and `queue_facts.live_heads` are declared) and `scripts/sparse_checkout.py --self-test` (over the workflow's jobs from
the one reader `scripts/ci_workflow.py`): every job whose checkout has a `sparse-checkout` list lists
each repository file its steps name, each file its local action names and each repository module a Python script it runs
imports, transitively (a function body's lazy import is followed), and each file such a script reads by a
literal path outside its own `self_test` (kb/Work PB5230), and sets `sparse-checkout-cone-mode: false`.

### 3.18 THE INERT LANE — a change no test reads runs the audits and nothing else

**Why.** The owner, on a one-change landing that edited a practices file and two briefs: "Should this require a full CI
run? I would think not." Of 300 landings, 137 changed only paths CI's doc-only regex named, and each
still paid a full local gate. And the regex was not a classification: `docs/` and `kb/Work/` are test INPUTS, so CI skipped the
very tests that read them.

**The classification — ONE module, `scripts/lane_classification.py`** (the static reads are `scripts/source_reads.py`, the watch `scripts/inert_watch.py`, the commands `scripts/inert_lane.py`)**.** A path is INERT when NO TEST OF EITHER KIND reads it: it lies under an
`INERT` entry and under no `READ` entry (no compiler test or build reads it, which the watch below proves), and it is not
TOOLING (no script self-test reads it: a tooling tree, a script suffix or a `TOOLING_READS` entry, which the proof of the
tooling flag below holds complete); each entry names who reads it (an audit, a person; a READ entry names the tests that read
it). A change is in the inert lane when its changed paths (`git diff --name-only --no-renames`, so a code file renamed into an inert directory shows
its old name too) are non-empty and all inert. The INERT entries are `DEVLOG/`, `kb/` (the knowledge base, THE work register
`kb/Work/` among it), `docs/` and **every `*.md`** (`MARKDOWN_ENTRY`, a pattern over a file name at any depth: a note, a design,
a brief, a skill, a README), and the READ entries under them are the ISO text (`specs/ISO_COBOL_2023.md`) and the data files a compiler
test reads under `docs/` (the rule catalog, the architecture edges, the census records). NOT inert: the `tools/claude-skills`
pin, which the self-tests initialize, any file under `src/`, `tests/` or `conformance-suite/` that is not Markdown, and every
path under an INERT entry that a script self-test reads: a skill's `SKILL.md`, an agent definition, a loop unit's or a triage
brief (they lie in a tooling tree), a script file anywhere, and the `docs/` data with a `TOOLING_READS` entry (the conformance
pages, this document, which `ci_bounds.py` cites, the fleet-optimization evidence, the reconciliation and lineage records,
`FUZZ-LEDGER.md`). Each of those is a TOOLING-LANE path: the watch still proves no compiler test opens it, so a change to it
needs no build, and the self-tests that read it run.

**Why "either kind".** The watch covers the compiler's `dotnet test` runs and nothing else; the script
self-tests run outside it (CI's self-test jobs, the gate's `SELF-TESTS` audit). A path under an INERT entry is not
inert whoever else read it, and the proof of the flag excused every INERT path, so "no test reads it" meant "no compiler
test". Branch `pb6885-lean-default` changed `.claude/skills/workstream/SKILL.md` (a Markdown file) and notes; the gate said
`GREEN — INERT LANE`, ran no self-test, and merge group 47944097130 was RED on
`scripts/selftests/orchestrator/plan_wave/test_planner.py`, whose overlay cases read that file and hold it under
`check_practices.SKILL_MAX_BYTES`. Measured from the PASS store when it was fixed (the newest pass of every self-test that is not a population
reader): 38 tooling-tree Markdown files (the agent definitions, the skills, the loop units' and the triage briefs, the
pull-request template), 1,102 `docs/` paths and `FUZZ-LEDGER.md` were read by a self-test and classed inert, beside 7,992
corpus notes; and the 1985, 2002 and 2014 texts, READ entries, were read by the spec self-tests with no `TOOLING_READS` entry,
so a change to one did not set `reads_tooling`.

**No compiler test opens a Markdown file (owner decision: "There is no compelling reason a compiler change
needs to read an markdown note").** Until then `docs/` and the Markdown files were code: `SortRuntimeDocShapeDriftTests` read every
doc and some thirty Unit and Conformance classes read CONFORMANCE.md, VERSION_CHANGE_REFERENCE.md, the user manual, the
README and the design docs, so a one-word edit to a document ran the build and the three whole populations (the test phase's
median over 61 gates: 12.7 minutes) to learn nothing about the compiler. A document cannot change what the compiler does; it
can only disagree with a fact it states. Each reader became one of three things:
- **A check over the Markdown alone** (a README against a register, the VCR against `constructs/` and the ISO text, the user
  manual's frontmatter and links, the boolean-store determination carried word for word in three places): the **DOC AUDITS**
  gate audit, `scripts/doc_audits.py --check` with one module per subject under `scripts/docchecks/`, run in every lane and in
  every merge group, each check a pure function of the text it judges and a self-test that plants every violation.
- **A check of a document against a fact the COMPILER holds** (the dynamic-length maximum, the implementor-defined
  exception-names, the command line's options and exit statuses, the dialect-behavior registry, the `CobolSort` members, the
  `OperandPositions` rows): `tests/doc-facts/compiler-facts.json`, written from the compiler by the Unit test
  `DocumentedFactsDriftTests` (regenerate with `WISEOWL_COBOL_WRITE_DOC_FACTS=1`) and held equal to it there; the audit holds
  the Markdown to that FILE. A compiler change that moves a documented fact turns that test red, and the regeneration, a code
  change, is what makes the audit judge the document.
- **A datum a test needs that a document also states**: an EXTRACT the tests read and the audit holds fresh, so a change to the
  datum reaches the tests and a change to the prose around it does not: the register rows
  (`tests/version-matrix/conformance-register.json`, written by `doc_audits.py --write-register`), the complete programs the
  manual prints (`tests/doc-facts/manual-programs/*.cob`, `--write-manual`), the exit-status examples
  (`tests/doc-facts/manual-exit-examples.json`), the declined exception-name sites (`declined-raise-sites.json`) and the
  untyped activation routes (`untyped-host-routes.json`, one pattern for the test sources and the user documents).
Two Unit tests that ran a register audit to read CONFORMANCE.md became gate audits (`ANNEX A.1 REGISTER`, `DERIVATION REGISTER`),
and `r2_subsystems.py --check` the `ARCH SUBSYSTEMS` audit. **The pin:** `inert_lane.py check` (an audit in every lane) holds every
compiler test source to spelling no Markdown path, calling no `TestRepo.Docs()` walk and declaring no `TreeScope` without
`Kinds` (`markdown_readers`); the inotify watch below is its dynamic twin, over the Markdown it can see. The one Markdown file a
test reads is the ISO text itself, the oracle (CLAUDE.md rule 1): a READ entry, ~45 Unit and Conformance classes derive their
expected tables from it, and a change to it is a spec reconciliation that runs the whole population. Two sweeps moved to make
`kb/` inert:
- **The conflict-marker sweep**, which read EVERY tracked file, became an audit (`scripts/conflict_markers.py --check`), which
  also closes the hole that it never ran in CI on a change whose matrix was skipped. Its sibling over the tree's NAMES,
  `scripts/case_collisions.py --check` (the `CASE COLLISIONS` audit), refuses two tracked paths, or two
  directories above them, that differ only in letter case. A case-insensitive checkout folds such a pair into one name and
  Linux keeps two, so a reference spelled one way names different files on each. It reads the index (`git ls-files`), where
  both spellings sit together even on a checkout that holds one, and CI's `audits` job runs it on the merged tree, where two
  branches that each spelled a new directory their own way first meet. A third, `scripts/hook_modes.py --check` (the `HOOK MODES`
  audit), refuses a tracked file under `.githooks/` whose index mode is not 100755: Windows ignores the mode, and Linux git skips
  a hook that is not executable, so the lease commit guard's self-test failed only in the merge group.
- **The register's cross-checks against the inventory** (every defective-verdict row claimed by a live note; every landed
  `kind: defect` note naming the rows it closed, or why none, and every row so named closed in the inventory) are
  `scripts/spec/work_inventory.py`, called by `work.py check`, so the register has ONE reader and the checks are audits: the
  gate's `WORK REGISTER` audit runs them, and CI's `audits` job in every merge group. The tree sweeps of
  `landing_rules.py --self-test`  set `kb/` aside whole, and
  `rendered_views.py --check` (the gate's `RENDERED VIEWS` audit and a step of CI's `audits` job) replaced the Unit test that
  read the vault, so no test reads it.

**Who calls it — every runner, no list of its own.**

| Runner | Inert lane | Full lane |
|---|---|---|
| CI `changes` (`classify --base <group base or before> --head <sha>`) | `run_matrix=false`: `audits` and `linux-self-tests` (merge group) + `ci-gate` | the matrix |
| local gate (`gate.py`, `Host.lane`, over the measured working tree against the base) | the audits, then `… GREEN — INERT LANE: …`, no slot, build or test leg | the ordered gate |
| hand-run Linux tool (`linux-gate.sh`) | classifies nothing: it runs the legs it is asked to | every leg, under the watch |

The audits run in every lane of the local gate (they are where a register note, a citation or a DEVLOG entry is checked); CI's
`audits` and `linux-self-tests` jobs run in every merge group, whatever `changes` decided, and on no pull request and no
verified push.

**The tooling flags (split by the owner decision, kb/Work PB4409).** A full-lane change also says two
things, and `classify` prints both. `reads_tooling=true|false`: it touches a path a script self-test reads
(`Classification.is_tooling`): a path under `scripts/`, `.github/`, `tools/`, `.claude/`, or `.gitattributes` /
`toolchain.env`, ending `.py`, `.ps1` or `.sh` anywhere, or under a `TOOLING_READS` entry (a path outside the scripts that a
script self-test reads as data, each entry naming its readers: `tests/_shared/TestRepo.cs`, the grammar,
`.agent-fleet.json`, `tests/version-matrix/`, the `docs/` data and the three older editions' texts, ...). CI's
`windows-self-tests` job runs only then (`needs.changes.outputs.reads_tooling == 'true'`), so the Windows-only self-tests
(`test_orchestrate_*.ps1`, `test_autostart.ps1`, ...) still run on every change that can turn one red, and the Linux
self-tests of the `linux-self-tests` job run in every merge group. `tooling=true|false`: it touches a SCRIPT
(`Classification.is_script_tree`: the trees and suffixes, never a `TOOLING_READS` entry), and only then do the LOCAL
gate's `SELF-TESTS` audit (`TOOLING_ONLY`) and its post-build self-tests run: owner decision, "I see no reason why a
compiler change should need to run script self-tests" (compiler fixes change those data files routinely, and their
self-tests cost a compiler gate 10 to 38 minutes). A self-test a compiler data file breaks
therefore first goes red in the merge group (class (d) of THE RULE). `tooling` implies `reads_tooling` (`Lane` refuses
the other); the tooling lane sets both, an inert change neither, and an empty or unlistable change both.

**The proof of the tooling flag.** A path prefix alone was refuted by the PASS
store's recorded inputs (§3.14.10): `tests/_shared/TestRepo.cs` is an input of `drift_rules.py`'s self-test and the `.g4` files
of `grammar_source.py`'s. `scripts/self_tests.py` therefore applies `Classification.unclassified_reads` to what every
self-test it RUNS observably read (its trace, not a guess): a self-test that passes but read a tracked path that is not
tooling, under no `TOOLING_READS` entry and under no INERT entry is RED, naming the path, until the path gets an entry naming
its reader; `inert_lane.py check` holds every entry to a tracked path. An INERT path is judged like any other the next document a self-test starts reading is RED in the first run that reads it, and its entry takes it out of
the inert lane, so the classification follows what the self-tests read with no list kept by hand. The accepted residue, named (owner decision: a
merge-group red may be one of five first-run classes): a DECLARED POPULATION reader (`# SELF-TEST-POPULATION: tree — <why>` in
the self-test's first lines) is not judged, since no set of paths bounds it, and the declaration is held to the trace (review
round 2): a self-test that declares it and ran no git command over the whole repository is RED, and one that ran such a
command without declaring it is judged like any other (so a document only a population reader reads is first seen by
CI's `linux-self-tests` job); the `DEVLOG/` and `kb/` corpora (`CORPORA`, the one exemption the proof makes, held by `inert_lane.py
check` under an INERT entry), which every landing grows and `devlog.py check`, `work.py check` and `rendered_views.py
--check` govern in every lane, so a notes-only landing stays the inert lane; and a directory listing, which changes when a file is added and
not when a listed file is edited.

**The script self-tests run on Linux in the inert lane too: in CI.** CI's `linux-self-tests` job runs
`self_tests.py` on Linux, in its shards, in every merge group. Of the inert paths, only the corpora (the register, the DEVLOG) and the
Markdown a population reader walks may be read by one, so a `kb/` or `DEVLOG/` change can still turn one red on Linux. The Windows gate's inert lane ends after its audits and takes no slot, and the merge group is the first
Linux run of a notes-only change. the cases of `scripts/selftests/inert_lane/test_wiring.py` hold the CI job and the local lane's lack of
a Linux step.

**The suite lane (kb/Work PB7097, the local gate's alone).** A change that only ADDS conformance cases is a compiler
test, so `classify` (CI's `changes` job) calls it the full lane and the merge group runs every population. The local gate
reads it again (`gate_host.Host.lane`, `lane_classification.suite_lane`): when at least one path is an ADDED file under
`conformance-suite/cases/` and every other path is an added case file, a `.json` or `.md` file under the records the cases
grow (`SUITE_RECORDS`: the baselines, measurements, points, points inputs and status reads, the NIST crosswalk, `kb/Work/`
and `DEVLOG/pending-`), the expected diagnostics of an added case (`conformance-suite/wiseowl/diagnostics/<id>.json`,
its id an added case file's) or inert, it is the SUITE LANE (`lane=suite`). An edited or deleted case, a harness script,
the compiler or any other test is not, and the full lane's reason then names the first path that keeps the change out
(`suite_refusal`). The gate joins the audits (the generator's refusals, the points records and the coverage
are among them), brings the generated suite up to date, and runs every case of each case folder the change adds a file to
(`lane_classification.suite_case_folders`: an added sidecar beside an existing case, an edition's `.out` or a copybook,
changes that case as much as an added `.cob`) the way the merge group runs it: the Conformance target built, its
in-process suite rows of those cases (`ConformanceSuiteTests` over the generator's `wiseowl` manifest, portable or not,
judged with no baseline, so a FAIL is red whatever a baseline says) picked from its listing (`gate_host.suite_rows`) and
run by its own host through the retry channel (`ONLY_CASES`), handed the generated suite (`Host.suite_cases`). The
per-edition manifests `run.py --suites` reads hold only the portable cases, so the lane never runs through
them. It takes no slot and runs no whole population (`gate.py` `_suite`); its record says `lane: suite` and keeps the
rows' trx (`suite-cases.trx`), which the landing lane reads on a bounce (`land_lane.classify_red`: a red among those rows
is GENUINE, any other red RUNNER).

**The tooling lane (PIPELINE-REVIEW §13, owner decision "Build the approved lane").** A change whose every
non-inert path lies in a tooling tree (`TOOLING_UNDER`: `scripts/`, `.github/`, `tools/`, `.claude/`) and under no
`CODE_READS` entry, or is tooling under an INERT entry and under no READ entry (the watch proves no compiler
test reads it, so a `CODE_READS` directory around it, `.github/` around the pull-request template, does not make it code), is the TOOLING LANE (`lane=tooling`): the gate joins the audits, the script self-tests among them, and ends,
with no corpus fetch, slot, build or test host (`gate.py` `_tooling`), and its record says `lane: tooling`. `CODE_READS` is
the tooling the compiler's build or tests read, each entry naming its readers: the scripts a csproj `Exec` runs, the generators
and extractors whose output a C# test checks (`gen-reserved-words.ps1`, `gen-constructs.ps1`, `scripts/spec/`, ...),
`filter_population.py` (its self-test reads the built assemblies, `SELF-TEST-NEEDS: build`), `.gitattributes` and
`toolchain.env`. A change to one is the code lane with the self-tests beside it. A script file outside the tooling trees
(`conformance-suite/harness/*.py`, a `.sh` under `tests/`) and a `TOOLING_READS` entry outside the INERT entries lie in trees the
compiler reads, so they are never the tooling lane; a `CODE_READS` entry under an INERT entry contradicts the watch and is an
`INERT LANE` finding. The proof is the watch below, which also watches every tooling-lane path, and its static twin, the
`INERT LANE` audit (`inert_lane.py check`, in every gate's audits and CI's `audits` job): every csproj `Exec` of a script,
every build-needing self-test's script, every script or directory a compiler test names through `TestRepo.<dir>(...)` with
literal arguments (or runs by a computed name under a literal directory, `[InlineData("r2_cost.py")]`), every pattern a
compiler test lists a tooling directory by, every path a declaration file names for a compiler test
(`source_reads.PATH_DECLARATIONS`: the pin census opens each pin `tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json` declares, so a
pin declared under a tooling tree is red in the audit on every host, before the Linux watch can see the read),
and every Python module one of those scripts IMPORTS, transitively, lies under a
CODE_READS entry (`conformance-suite/harness/run.py` and the spec extractors import
`scripts/standard_streams.py`, so it is code). The import closure is read statically (`ast`): each module is resolved
against its importer's directory and every directory the importing chain puts on `sys.path`, a lazy import included (the
twin over-reads rather than under-reads; whether a lazy import runs is the watch's to see). A CODE_READS entry may be a
LISTING PATTERN (`scripts/guard*.sh`, CorpusManifestTests' listing), which covers a file added later that it matches. The
residue, named: a Windows-only compiler test that reads a tooling path through a computed name (the watch runs on Linux
only), and tooling DATA a script reads (`model_rules.json`, `tools/rr/rr.war`), which only the watch sees. A whole-tree CODE_READS entry names the pipeline classes still in the
compiler's test assembly that walk it; each moves into the self-test of the script it checks, and the
entry narrows when its last walker leaves. CI runs the whole population for a tooling-lane change (it is the regression net),
and the landing reads a tooling-lane record as it reads an inert one (`land_lane.red_facts`: no compiler test reads the
change, `lane_classification.TEST_FREE_LANES`).

**The proof — the inert watch.** A list of "what no test reads" that nobody proves drifts from the tests, and a test that
starts reading an inert path would let an inert change land untested. So every whole-assembly test run on Linux runs under
`inert_lane.py watch`: an inotify watch (through `ctypes`) of every directory an inert or tooling-lane tracked file lies in and
of every such directory itself (a submodule's whole checked-out tree), so an OPEN of a watched file or a LISTING of a watched
directory, by the test or by any process it starts, is recorded; the run is RED naming each such path (`opened: …`), and an
overflowed event queue is RED too (it proves nothing). A LISTING judges a lane only when every name the directory can list
is watched: an inert directory, or a tooling-lane directory that holds no CODE_READS entry. A directory that holds one
(`scripts/`, which Python's import system lists to resolve `scripts/standard_streams.py`) may be listed for that entry's
name, which the watch cannot tell from any other; the static twin knows which name the lister wants (the import closure's
module, a literal listing's pattern), so it judges those listings. The watched command runs
with a fresh `PYTHONPYCACHEPREFIX`, and so does each test leg of the Linux tool (whose watch runs beside its legs, not
above them), so a script a test imports is opened as source at least once per run, never served unseen from an earlier
run's `__pycache__` (measured: without it the Linux tool's watch missed `scripts/standard_streams.py`).
CI's four Linux `dotnet test` steps run under it, and the hand-run Linux tool runs one watch over its parallel test legs (the
`inert-watch` leg) in a clone that runs those legs and nothing else, with the script self-tests and the guard in a second
clone, built only for the legs that read a build. Windows has no open events, so the Windows runs carry no watch. The answer to a RED
watch is a READ entry naming the reader (the path leaves the inert lane) or making the reader an audit, and for a tooling-lane
path a CODE_READS entry naming it or making the reader a script's self-test, never deleting the watch.

**Drift test.** `scripts/selftests/inert_lane/test_wiring.py` (the real tree; it lives outside the compiler's test
assembly, where `InertLaneDriftTests` held it): the `changes` job classifies through the module and carries no path regex;
every `dotnet test` line of a Linux job runs under the watch; `gate.py` classifies through the module and its inert and
tooling lanes take no slot and build nothing, and `linux-gate.sh` classifies nothing but watches its test legs; CI's `audits`
job runs the self-tests and `inert_lane.py check`. The `INERT LANE` audit (`inert_lane.py check`) holds every entry to a
tracked path, every READ entry under an INERT one and every tooling the build or a compiler test is seen to read under
CODE_READS. The classification's logic and the watch's firing (a read, a listing, a READ path, a tooling-lane import served
from a stale bytecode cache, a CODE_READS read, the command's own exit code) are the case files under `scripts/selftests/inert_lane/` (`test_classification.py`, `test_scratch_repository.py`, `test_static_reads.py`, `test_watch.py`), run by
the self-test runner in every gate that touches tooling and in CI (the inotify arms on Linux).
`self_tests.py --self-test` holds both self-test legs of the Linux tool to the audit clone.

**What the lane covers.** A notes landing changes `DEVLOG/` and `kb/Work/` (107 of the 137 landings above changed only those),
so it is the inert lane: the audits and nothing else. So is a change to `docs/` or to any Markdown file (a
README, a design, the user manual) that no script self-test reads (a skill, a brief or the `docs/` data a
self-test reads is the tooling lane): their readers became audits (§3.18, "No compiler test opens a Markdown
file"). An INERT entry is added only with a GREEN Linux watch run: `bash scripts/linux-gate.sh --nice`, its `inert-watch` leg.

### 3.20 THE WARM COMPILE WORKER — a harness that compiles many programs sends them to one warm process (`cobol serve`; owner decision)

**Why.** A cold `cobol.exe` compile of a 40-line program costs 1.8 s of CPU after ReadyToRun (the cold-start half) and a second compile in the same
process 0.45 s: the cost is the process (JIT of Roslyn, ANTLR and the compiler), not the program. The runner-drift family
(`BothRunnersVerdictDriftTests_P0 … _P31`, §3.11) started one cold process per compile and was 59 % of the measured test time
(`tests/_shared/test-weights.json`: 10,494 s of 17,906 s). The in-process runners (`ConformanceSuiteRunner.Judge`, `NistRunner`) already
compile in a warm host, so `run.py`, which must run any compiler through its adapter, was the cold caller that mattered.

**The worker.** `cobol serve` (`src/WiseOwl.Cobol.Cli/CompileWorker.cs`) reads one JSON request per line on standard input and writes one
answer per line on standard output, in lockstep: request `{"args": [...], "cwd": "...", "env": {...}}`, answer `{"exit": N, "stdout":
"<base64>", "stderr": "<base64>"}`. `args` is what a cold `cobol` would be given after its program name and goes through `Program.Parse`, the
one route of every verb, so the exit status and both streams are the cold command's. Nothing else is shared between requests:

- **The working directory and the environment are the only process-global inputs of a compile**, and the compiler reads them through
  `CompilationInputs` alone (`GetWorkingDirectory`, `GetEnvironmentVariable`). `CompileWorker.Isolation` sets the request's directory and
  EXACTLY its environment before the request and restores the worker's own after it, and requests run one at a time, so no request sees
  another's. Parallelism is more workers, never more threads in one: a compile is CPU-bound, so a thread would only share a core.
  What a request cannot change: the .NET runtime reads some variables once, at process start, and caches them (`TZ` for
  `TimeZoneInfo.Local` on Linux, `LANG` and the other locale variables for the initial culture, the `DOTNET_*` settings such as
  `DOTNET_SYSTEM_GLOBALIZATION_INVARIANT`). A request whose values of these differ from the worker's start environment is not the cold
  command's; run.py starts its workers in, and sends every request, one base environment (its own plus the adapter's `WISEOWL_COBOL_*` and
  per-file names), so the two agree.
- **Output is captured per request**, through `Console.SetOut` and `SetError` to byte buffers in the encoding `StandardStreams.EnsureUtf8`
  gives a redirected process (UTF-8 without a byte-order mark), and travels as bytes.
- **Not served:** `--run` in any spelling the parser reads (the compiled program would inherit the protocol's pipes; a program runs as its own process,
  always), a nested `serve`, a line that is no request, a directory that cannot be entered. Each is answered with status 64 AND a `refused` field, and
  run.py reads the field, never the status: a refusal is NO VERDICT, never a compile's exit.
- **Output is capped per request** at the `limit` the request names (run.py sends its `OUTPUT_LIMIT`, 64 MiB): a compile that prints without end is
  ended by the capture's refusal of the write and answered `overflowed`, as run.py ends a cold process there.

**The harness.** The adapter's optional `compile-server` (`config.CompileServer`) names the worker's command and the operations it serves
(WiseOwl: `{cobol} serve`, `compile` and `flag`, never `run`). `run.py` holds `--compile-workers` of them (default a quarter of `--jobs`, at
least one; 0 is the cold path. A warm worker holds 177 MB after its first compile and 235 MB after 60, so the 32 partitions' two each are about 15 GB,
against the 203 cold `cobol.exe` of 170 MB the family held at once before) and sends each served operation
to an idle worker (`WorkerPool`, `Run.operation`). THE CRASH AND HANG RULE: a worker that ends before it answers (`Step.died`), or does
not answer within the hang guard (`Step.timed_out`), ends THAT request only: the compile is NO VERDICT as a cold crash or hang is, the worker is
killed and reaped, and the next request starts a fresh one. A flagged test's control compile is made once per (edition, control) per run
(`Run.control_compile`); only whether it translated is read of it.

**Proof that no verdict changed.** A differential over every compile the suites make, once as a cold process and once through a worker, in the same working
directory, comparing the exit status, both streams and the SHA-256 of every file written (the listing's compilation instant masked):
15,280 compiles (the 1,981 tests of the four suites, compile and flag operations; the 5,614 refused programs of the wiseowl diagnostics population at each edition they are refused at; the 459 NIST programs through `--nist NAME`), 2,435 emitting an assembly and 12,845 refused with 65: **15,273 identical** and 7 differing, all seven sources that read WHEN-COMPILED, whose generated C# and assembly hold the compilation instant, so two COLD compiles of them differ too (checked); the listing's heading instant is masked. A second pass of 240 compiles on the final binary: 0 differing.

**Measured (Debug, a host loaded by the differential and other agents' gates; CPU, summed over the process tree through a Job
object, is the solid figure).** Two of the family's 32 shares, 62 tests each, `--jobs 8` as `RunPyHarness` runs them, the same `cobol.exe`:

| run.py | share 0 wall / CPU | share 1 wall / CPU |
|---|---|---|
| before: `origin/main`'s harness, a cold compile per program | 59.5 s / 239 s | 40.9 s / 256 s |
| this harness, `--compile-workers 0` (the cold path, with the control memo) | 38.8 s / 244 s | 40.9 s / 253 s |
| this harness, warm workers | 19.8 s / 45.5 s | 22.1 s / 49.4 s |

CPU falls to a fifth (3.9 s to 0.75 s per test; what remains is each program's run, `dotnet prog.dll`, and the workers' own cold start). The
complete test, `BothRunnersVerdictDriftTests_P0` and `_P1` (run.py through workers, then the in-process judge of the same tests), ran 65 s each
on the same loaded host.

**The child budget.** A worker is a LEAF child that lives for the run, and holding a slot for its life would pin a slot
while the worker idles through its test's program run, so the slot is held PER REQUEST: `WorkerPool.request` is the one place a worker is given
work, as `execute` is the one place a program or cold compiler is started, and each wraps its child in one `child_slots().acquire(...)`
whose wait is never charged to the request's hang guard (the guard starts when the slot is held: `WorkerPool.request` calls `worker.request`,
whose answer wait is the guard, inside the slot). An idle worker holds no slot.

**Guards.** `CompileWorkerTests` (Unit): a request is answered as a cold process answers it (exit, streams, assembly bytes), sees its own directory and
environment and no other's, and what the worker cannot serve is refused. `CompileWorkerDriftTests` (RepoDrift): the adapter declares the worker for
`compile` and `flag` and never `run`, `run.py` routes served operations to workers by default and compiles a control once, and no test source
starts the `cobol` command without being named with its reason, so a new harness that starts a cold compile per program is refused. `run.py
--self-test` (a gate audit): the same verdicts through workers as through cold processes, a control compiled once, a worker that dies or hangs ends
one request, and a request holds a child slot for its length and frees it after. `ChildBudgetDriftTests` (RepoDrift) pins the slot's
place in `WorkerPool.request`, before the compile is handed to the worker.

**Not done here.** `scripts/guard-compile.sh`, the CLI guard's per-program `dotnet "$CLI" --nist` loop, still starts a cold process per program.

---

## 4. Standing risks
1. **Snapshot brittleness.** Emitted-C# snapshots (gate 3) diff on almost every emitter refactor. Gate (3) is reviewed, never
   a hard red on its own while gates (1) and (2) are green, but a gate-(3) diff with NO corresponding source change IS a red
   (unexpected drift). The characterization corpus stays small and representative.
2. **A Linux-only compiler red is found in the queue** (§3.15's accepted risk), classified and re-queued or finished by the
   landing lane (§0 item 6).
3. **A merge-group red is one of five first-run classes, a flake, or infrastructure** (§0 item 5). A flake is a kb/Work defect
   fixed at its root, never retried inside the run; 
4. **CI time grows with the suite.** The growth trigger (§3.14.13) fired, and the program differential was built: a local gate carries the Conformance cases byte-identical to a passed case.

### 3.19 THE COMPILER PROCESS IS PRECOMPILED — every `cobol` start runs ReadyToRun assemblies, dynamic PGO off (owner decision)

**Measured (`conformance-suite/cases/A.2.10@1985-COS-FUNCTION/g85_f34_03.cob`, 40 lines, Debug `cobol.exe`, `--std 85 --listing off`, median of 5):**
a cold compile cost **4.1 s CPU** (4.2 s wall quiet); the same program compiled a second time in the same process cost 0.45 s, so
~3.7 s was a per-process cost. Process start (`cobol --version`) is 0.09 s. Sampling the cold process (dotnet-trace, thread-time): the
main thread spent ~2.2 s in Roslyn (JIT of `Microsoft.CodeAnalysis*`, which ship as IL), ~0.8 s in the ANTLR parse (JIT of the
generated parser and the ATN simulator's first-time DFA construction), ~0.9 s binding and validation, with a worker thread's nullable
flow analysis in parallel.

| change (cumulative) | CPU, median of 5 |
|---|---|
| baseline: IL assemblies, Debug | 4.1-4.3 s |
| Release IL (no ReadyToRun) | 4.7 s (no gain: Debug versus Release is not the cost) |
| Roslyn, ANTLR and System.CommandLine ReadyToRun only | 2.8 s |
| the WiseOwl assemblies ReadyToRun as well | 2.2 s |
| `TieredPGO` off | 1.8 s |
| nullable flow analysis off (`#nullable enable annotations`) | 1.8-2.0 s (inside the noise of a loaded host: the pass ran on a worker thread; it is removed, not measured apart) |

- **Mechanism.** `WiseOwl.Cobol.Cli.csproj` target `CobolCliReadyToRunImages` (after Build) runs the SDK's ReadyToRun publish of the
  CLI itself for the host's portable platform (`NETCoreSdkPortableRuntimeIdentifier`; a host outside `RuntimeIdentifiers`, which
  restore fetched, keeps the IL and the build says so) as a nested build (`BuildProjectReferences=false`, as the runtime's images
  are, §3.16) into `obj/r2r/<configuration>/` (one per configuration: each publish copies its own images into it, so a shared one would be rewritten by every build of the other), then copies those assemblies over the IL beside `cobol.exe` in the project's output, by equality (`SkipUnchangedFiles`); crossgen's outputs are under the completion record of §3.16. That directory is the compiler every
  harness (`run.py`, the NIST runner, `TestRepo.CobolCommand`), `run_probe.py` and `dotnet build` users start, at any configuration;
  Debug and Release both. The crossgen step is incremental per assembly, so Roslyn and ANTLR are compiled once per checkout and the
  WiseOwl assemblies when they change. `CobolCliReadyToRun=false` leaves the IL. In-process users (the test hosts) load their own IL
  copies and are unchanged.
- **The references stay portable.** The publish builds no references, so it compiles against the portable assemblies the outer
  build made. A library that names `RuntimeIdentifiers` (the runtime, for its own per-platform publish) is RID-specific to the SDK
  unless it sets `IsRidAgnostic`, and would be handed the publish's RuntimeIdentifier and looked for at
  `obj/<configuration>/<tfm>/<rid>/ref/`, which no build makes (CS0006 on a clean checkout: merge group 47590423133). So the
  runtime sets `IsRidAgnostic=true`, and the guard below requires MSBuild's evaluation of every src library to say `IsRidAgnostic` true.
- **`TieredPGO` is off** in the command's runtime configuration: a process that lives two seconds pays for the instrumentation and
  never reaches the tier that profits from it.
- **Generated code keeps `T?` annotations but no nullable warning context** (`#nullable enable annotations`): `RoslynBackend` sets
  `NullableContextOptions.Disable` because the driver discards the generated code's warnings, but a bare `#nullable enable` overrode
  it and ran Roslyn's nullable flow pass over every program. The emitted assemblies are byte-identical (compared on three programs).
- **Guard: `ReadyToRunCompilerDriftTests`** (RepoDrift) reads the PE headers of every managed assembly beside `cobol.exe` and requires
  zero IL-only ones, requires `System.Runtime.TieredPGO` false in `cobol.runtimeconfig.json`, and requires every src library's evaluated `IsRidAgnostic` true. A count, never a time.
- **Not done here:** a warm compile worker for the harnesses (`cobol serve`), optimizing the Debug src build,
  the remaining ~1.8 s (ANTLR first-time prediction ~0.6 s, Roslyn ~0.8 s), reference-assembly set and runtime copy per compile.
