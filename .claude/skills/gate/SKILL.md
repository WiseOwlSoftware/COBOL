---
name: gate
description: Use before every commit and before every merge to choose and run the correct test gate - the ONE gate (build-local - the whole population of every test target of scripts/build_targets.json not up to date at its key, inside a gate slot, previous reds first, the same for an implementer's commit and a re-gate after a fix, nothing run on Linux; a landing reads its record and gates nothing; CI's merge group is the first run of the merged tree, Linux and Release), and the comprehensive battery per accumulated batch - and to read the verdict without producing a false green.
---

> ⛔ **BASE SKILL FIRST.** Invoke `brent-tools:test-gate` (Skill tool) before reading on. If the plugin is not loaded
> (a cloud session receives no project marketplace), Read `tools/claude-skills/skills/test-gate/SKILL.md` instead
> (`git submodule update --init tools/claude-skills` if the path is missing). THEN apply this overlay: it carries only
> what is specific to WiseOwl COBOL — commands, paths, CI and the merge queue, the owner's dated decisions — and wins on
> conflict. Pinned: **brent-tools 1.22.0** (`tools/claude-skills`, kb/Work/PB1699).

# Gate

**Self-check first: is this a change's gate, or the batch's pre-merge?** A change's gate has ONE shape (owner
2026-10-11, kb/Work PB3015 Q1a, PB3022): an implementer's commit and a re-gate after a fix run the same command
below, and the landing runs none (kb/Work PB4331). No gate FILTERS: every gate runs the whole population, ORDERED so a likely red comes first (owner,
2026-09-28, kb/Work PB1708: "order, don't skip"; owner decision 1 of PB4323, 2026-10-31, kb/Work PB4328: the population
is the selection); CI's merge group is the first run of the merged tree, Linux, Release and GitHub's runners (THE RULE,
below). What the owner corrected
repeatedly was over-gating per fix with the whole-corpus suites (the battery, the NIST guard); the gate is not that —
its populations take about four minutes on a quiet box, and a gate slot caps how many run at once.

## Always first

```
dotnet build WiseOwl.Cobol.sln -c Debug
```

Build the **solution**, not one project. Building only the compiler project and then running `dotnet test
--no-build` tests whatever compiler was copied into the test bin at its LAST full build — a stale compiler. Local
goes green while CI fails.

## Per change — the one gate (every implementer, every re-gate)

```
pwsh scripts/build-local.ps1 -Priority BelowNormal *> <log>
```

The driver, `scripts/gate.py` (DESIGN-test-build-ci.md §3.13, §3.14; kb/Work PB4328), holds the worktree's GATE LOCK (a
second gate in the same worktree is refused), decides the change's LANE (`python scripts/inert_lane.py classify --base
<rev>`: a change no test reads is the INERT LANE, which runs the audits alone, kb/Work PB2878 — `docs/`, `kb/`, `DEVLOG/` and EVERY `*.md` since kb/Work PB4453, except a path a script self-test reads (kb/Work PB6899: a skill, an agent definition, a brief, the `docs/` data in `TOOLING_READS`): what a document says is the DOC AUDITS audit, never a test; a change whose every other path
is tooling in `scripts/`, `.github/`, `tools/` or `.claude/` (or a self-test's data under an inert entry) that no compiler test or the build reads — not under
`lane_classification.py`'s `CODE_READS` — is the TOOLING LANE, which runs the audits with the script self-tests and no slot, build or
test host, its verdict `TOOLING LANE (kb/Work PB4395)`), starts the audits BESIDE
everything after them (outside the slot; FAIL-FAST: a red audit known before the slot or the hosts ends the gate in
seconds with `NO TEST RAN`, and one found while the hosts run STOPS them, kb/Work PB2523, PB4326 — run `python
scripts/rendered_views.py --check` and the citation audits yourself before gating to avoid the round trip; one audit,
`SELF-TESTS`, is every script self-test, discovered and run in parallel by `scripts/self_tests.py`, kb/Work PB2563, and
runs ONLY WHEN YOUR CHANGE TOUCHES A SCRIPT (a path under `scripts/`, `.github/`, `tools/`, `.claude/`, or a
`.py`/`.ps1`/`.sh` file: the `tooling=` line of `inert_lane.py classify`; a compiler data file a self-test reads, its
`TOOLING_READS` list, starts none, owner 2026-11-01, kb/Work PB4409; CI's merge group runs every Linux self-test
whatever the change, and the Windows ones whenever the `reads_tooling=` line is true: a script or that data) — every gate
passes `--reuse`, so a self-test whose inputs are unchanged since a recorded PASS is REUSED, not run; one still running an
hour after taking its budget place is `SELF-TESTS HANG`, never RED, kb/Work PB2914, DESIGN-test-build-ci.md §3.14.10; a
script's tests live in `<root>/selftests/<path>/<name>/` as `case_` functions, `scripts/selftest_layout.py` is the run's
first step and its refusal is `=== SELF-TESTS: RED — layout: … ===`, and `python scripts/self_tests.py --only <case file>`
runs one by hand, DESIGN-orchestrator-loop.md §16.2, kb/Work PB5428) and
fetches the per-worktree GnuCOBOL corpus when absent, then takes a GATE SLOT (`scripts/gate_slot.py`: at most N gates
build or test at once, repository-wide — `gate-slot: waiting, k ahead` is the cap working), builds the solution, runs
the PREFLIGHT and then the WHOLE population of every test target (`scripts/build_targets.json`) not up to date at its key, one `dotnet test` host each, started on the built dll (no MSBuild evaluation, kb/Work PB6824), at once (Server GC,
kb/Work PB2526), each population then checked by name against its `--list-tests` (`scripts/test_population.py check`).

- ⭐ **THE PREFLIGHT** (owner 2026-11-16, kb/Work PB5872; DESIGN-test-build-ci.md §3.14.15): after the build, inside the
  slot, the gate runs the test classes `scripts/build_targets.json` declares as a target's `preflight` (a red one means a
  derived or pinned file is stale: the Characterization snapshots, the runtime ABI pin, the binder-member readers, the
  documented facts, the architecture edges, the oracle's enrolment), one host per declaring assembly, at once. A red one
  ends the gate `=== BUILD-LOCAL GATE: RED — PREFLIGHT RED: <assembly> <case> … the whole population did NOT run … ===`:
  re-bless the file (or fix the code) and gate again. A green one prints `PREFLIGHT GREEN: n case(s) of k class(es) in s`
  in the verdict line, and the population runs less its cases, the population check reading both trx files (a case in
  both is RAN TWICE). What is declared is chosen by a measurement of the gate records, with the numbers in the file; the
  BUILD TARGETS audit refuses a class no source declares, no weight measures or the budget does not hold. A re-gate of an
  unchanged key after a preflight red carries its passes and retries only its red case. CI's merge group has no preflight:
  it runs every target.

- ⭐ **THE PRINTER LANES** (kb/Work PB6855, PB6838 plan r2 F6; DESIGN-test-build-ci.md §3.14.17; `printer_lanes` of
  `scripts/build_targets.json`, `scripts/printer_lanes.py`): a code-lane gate triggers a lane for each printer whose own code
  the change touches: `cecil` for `src/WiseOwl.Cobol.Backend.Cil*` (explicit cecil over every program admitted at the
  Converted floor), `csharp` for `src/WiseOwl.Cobol.Backend.CSharp/` (csharp over the programs auto prints by IL) and `auto`
  for `src/WiseOwl.Cobol.Lowering/` (the population, which the gate's hosts run under auto). What each selected ends every
  code-lane verdict line: `… · printer lanes: cecil lane: 0 admitted under cecil (no family is converted; …) ===` — zero
  while no family is at the lane's floor, a static fact read from `tests/doc-facts/compiler-facts.json`
  (`emitFamilyStatuses`). An `admitted` lane is also triggered by a change of the families at or above its floor (the
  facts at the base against the tree's), so the branch that flips a status meets the lane itself. Once a family reaches a
  floor, a gate that triggers that lane ends `RED — PRINTER LANE RED — …
  PB6838 P3's …` before the slot until P3 builds the per-program run: never a silently empty lane. Regenerate the facts
  after a status flip (`WISEOWL_COBOL_WRITE_DOC_FACTS=1 dotnet test --filter DocumentedFactsDriftTests`).

- ⭐ **THE POPULATION IS THE SELECTION** (owner decision 1 of PB4323, 2026-10-31; kb/Work PB4328). There is no plan, no
  tier, no impact map and no leg 2: the gate runs every case and is done on `=== BUILD-LOCAL GATE: GREEN — Conformance
  n/n · Unit n/n · Characterization n/n cases ran … ===` (or `RED`). Ordering changes WHEN a case runs, never WHETHER:
  the classes red at the worktree's previous gate, its newest hand-run Linux gate or the merge-group run that bounced its
  pull request (fetched into `TestResults/ci-bounce/`, kb/Work PB3644) go first (`WISEOWL_COBOL_GATE_FIRST`, the test
  framework's `GateOrderer`), then every collection longest first by the committed weights (`tests/_shared/test-weights.json`,
  `scripts/shard_weights.py generate`). Measured for this step (2026-11-01, quiet box, compile cache off): one gate's
  three populations (as of 2026-11-01) 247 s; three gates started together 503 s each; xunit's default thread count (the processor
  count) beat 16 and 8 in both, so no `xunit.runner.json` caps it. A re-gate of an unchanged tree answers from its
  GREEN record (`REUSED`, kb/Work PB3536). Each assembly is a TARGET with declared inputs (scripts/build_targets.json) and its
  own key; a target whose key holds a pass in the ONE store every worktree shares (`<git common dir>/cobol-build-store/`) is
  UP TO DATE and starts no host, and at a target's key a re-gate runs only the cases an earlier run of the worktree did not
  pass (kb/Work PB5218, PB5099: `WISEOWL_COBOL_GATE_ONLY`). The conformance suite's manifests are a GENERATED target
  (`conformance-suite`, kb/Work PB5231): the gate generates them first (traced), keys Conformance on their OUTPUT DIGEST and
  hands the directory to its host (`WISEOWL_COBOL_GATE_SUITE`). So a records-only change re-runs Unit, and Conformance only
  when the generated suite changed; a docs, kb or tooling-lane change re-runs none (`GREEN — EVERY TARGET
  UP TO DATE …`). A pass is keyed to its TARGET'S inputs (`keys_end`, kb/Work PB4333): a commit to a path no target reads,
  made while a gate runs, leaves every pass it measures standing. When Conformance runs, THE PROGRAM DIFFERENTIAL
  (`scripts/gate_differential.py`, kb/Work PB4333, design section 3.14.13) carries each suite case whose program bytes,
  diagnostics, entry and named files equal those of a case that passed on this host at the same harness key (the runtime,
  the harness and every other `everything`-class input unchanged): the line says `Conformance N carried as byte-identical to
  passed cases at harness key …`, and every other case runs. The landing (`python scripts/orchestrator/enqueue.py land <branch>`, kb/Work
  PB3023, MANDATORY-PRACTICES L1, L2) reads this record; CI's merge group is the first run of the merged tree, of Linux
  and of Release (PB4323 §2023:5.1).
- **The cap is ONE shared setting, 3 by default** (owner 2026-10-10 10:20 PDT, kb/Work PB2514: "Cap 3 permanently"):
  `python scripts/gate_slot.py set-cap N [--until ISO] [--why TEXT]` departs from it in the slot directory every
  worktree shares; every gate re-reads it while it waits, so a change reaches the queue at once, and an expired setting
  is the coded default again with no one acting. `gate_slot.py clear` returns it to its coded default at once, and
  `gate_slot.py status` prints the cap, every held slot and the queue. No environment variable sets it. **An inert-lane
  gate takes no slot at all** (kb/Work PB4327).
- **The gate runs nothing on Linux** (owner 2026-10-31, kb/Work PB4327; MANDATORY-PRACTICES I8): CI's merge group runs
  the whole Linux population and every Linux self-test, so a Linux-only red is found in the queue. `bash
  scripts/linux-gate.sh --nice` (CI's whole Linux legs, ~6 min; `--legs unit,conformance,characterization,guard` picks)
  is the tool that reproduces a Linux CI red on this box, run by hand and not a step of any change's gate; its newest
  run's red classes go first at the worktree's next gate.

## Per landing — the landing reads the record; it gates nothing (owner 2026-10-23, kb/Work PB3612, PB4331)

A branch is gated locally ONCE, at its head, by its implementer or finisher: that run is the whole definition of "tested
locally". `enqueue.py land` does not gate the merge with main and does not gate again when main moves: it READS the
worktree's newest `TestResults/build-local/*/verdict.json` runs and refuses (exit 14, UNTESTED) a tip none of them covers
GREEN (a finisher gates the tip). The merge queue's `ci-gate` runs, on the exact merge and before `main` moves, every
target on Linux (Release) and, on Windows (Debug), each target with no pass at the merged tree's key on the store ref
the landing publishes (kb/Work PB5235): it is the FIRST run of the merged tree, a true textual merge in
a shared file included (kb/Work PB4331), and the landing lane classifies every red it bounces against this record
(INFRA and RUNNER re-queued once, MERGE and GENUINE to a finisher, kb/Work PB4271). A gate of the worktree that
runs when the landing would write it is exit 12, GATE BUSY, whatever record exists (kb/Work PB4204).

⛔ **THE RULE (owner 2026-10-31, replacing the CI invariant of 2026-10-04; this skill states it since CLAUDE.md was trimmed,
kb/Work PB6052): every case the merge group runs on Windows already ran green at the pushed head, on this host, under the
same `toolchain.env`, or is byte-identical in every input to a case that ran green on this host** (the program
differential, kb/Work PB4333, `scripts/gate_differential.py`). It asks that each case ran green at that tree, not that all
ran in one run (kb/Work PB5099). The merge group runs the families `tests/_shared/one-leg-families.json` declares on ONE
leg (today the runner-drift family, `BothRunnersVerdictDriftTests_P*`, on Linux: kb/Work PB6591, PB6592), so Windows has
those cases from the local gate at the branch's head alone, which is what the rule already asks of it. CI and every local host run the same tool versions, the latest releases, from the one
manifest `toolchain.env`. The merge
group is the FIRST run of (a) the merged tree, (b) Linux, (c) Release with a cold compile cache, (d) the Windows tooling
self-tests on a tooling change and (e) GitHub's runners; a red there is one of those five, a flake or infrastructure,
never an untested case. A red of class (b), (c) or (e) is also a finding against the pipeline's record of that class,
filed with its rate (`kb/Work/PB1957`); a flake is a kb/Work defect fixed at its root, never retried inside the run.

**Do NOT run per commit:** the battery or the NIST guard (`scripts/guard-fast.sh`).

## Per accumulated batch / pre-merge — comprehensive

- Full greenfield Conformance + full characterization
- The GnuCOBOL external differential, before AND after, diffing PER-CASE verdicts
- `scripts/guard-fast.sh` (the NIST guard: the CLI-level NIST leg through `cobol`, every program in its own directory)

- **CI's own Linux leg — comprehensive is not comprehensive without it.** Everything above runs on ONE host
  (this Windows machine, Debug). The workflow's `ubuntu-26.04` jobs — `guard-fast.sh`'s NIST loop, the Linux
  shards — and the Release build are verified by CI and by nothing else (`guard-fast.sh` is the nightly's, kb/Work
  PB4332), so a test keyed on host ACL or file-lock semantics can be green here and red there. Read the
  verdict for the commit you pushed:
  `gh run list --branch main --commit <sha> --json databaseId,status,conclusion,displayTitle`, then
  `gh run view <id> --log-failed` on a red. `scripts/session_probe.py` prints the latest run's conclusion at
  session start, so a red main is never inferred from silence (`kb/Work/PB796`).
- ⛔ **AND IT IS NO LONGER OPTIONAL TO READ IT: `ci-gate` IS A REQUIRED STATUS CHECK ON `main`.** `ci-gate` is the
  workflow's terminal job — `if: always()`, `needs:` every other job, PASS only when each is `success` or
  `skipped` — and it is the ONE stable check name the protection can require (every matrix job's check name
  carries its shard AND its filter text, and every one of them is skipped on a docs-only push). It is required ON THE
  MERGE GROUP by the ruleset on main (`scripts/orchestrator/ruleset-main.json`, applied on the owner's go, kb/Work
  PB3024): main takes only pull requests GitHub's merge queue has tested, administrators included, so a bare
  `git push origin HEAD:main` is refused by the server (owner decision 2026-09-06, question 23; `kb/Work/PB796`). The
  landing is therefore a SCRIPT, not a habit: **`python scripts/orchestrator/enqueue.py land <branch>`** (kb/Work
  PB3023) merges main in, stamps the DEVLOG entry and ends in one pull request into the queue, gating nothing: no CI wait; the
  merge group runs the matrix and is the CI verdict, and a pull request's own run is the cheap jobs only. It refuses
  (exit 8) before merging anything while `ruleset.py check` does not report the queue ACTIVE. Never run its
  inner `queue` verb by hand: `land` is what merges main in and stamps the DEVLOG entry. There is no other
  landing path: main refuses a direct push (kb/Work PB3024).
- ⚠ **A docs-only push runs `changes` + `ci-gate` and nothing else** — seconds, not a matrix. `paths-ignore` was
  removed because a workflow that declines to START leaves a required per-commit check unsatisfiable; the same
  path list now lives in the `changes` job, one layer down, where it decides whether the MATRIX runs.

`guard-fast.sh` is **not** CI-complete: CI builds Release, local builds Debug. Any change whose semantics differ by
build configuration gets a local `-c Release` leg before push. Better: do not write configuration-divergent
compiler behavior.

SERIAL does not mean comprehensive-per-change. The grammar batch is serial (one shared parser, so implement
constructs one after another) but still gets ONE comprehensive gate for the whole batch.

## Reading the verdict — where false greens come from

The base's "Read the verdict line", "Flakes and attribution" and "A filter that matches nothing" sections apply as
written (full output to a file, no source edits while a gate runs, no flake without the test's name and an isolated
re-run). Here, additionally:

- **Read the verdict LINE, never a shell exit status.** A chain's status is its last command's, so nothing reads one
  as a verdict: a landing reads the gate's record (`enqueue.py land` refuses a tip no GREEN record covers). Chaining
  after a verdict command is therefore not refused (kb/Work PB5234: 1 true refusal of 127, and that one the landing
  refuses itself).
- `scripts/build-local.{ps1,sh}` prints ONE `=== BUILD-LOCAL GATE: ` verdict line — `GREEN`, `RED`, `BUILD
  FAILED`, `HUNG` (exit 1: the hang watchdog killed a test host that made no progress over its weights' window and named
  the test its stacks show, `<run>/<host>.hang-stacks.txt`; no green, and a member is blamed only when a gate holding
  it hangs or reds again, whatever code the stacks name: DESIGN-test-build-ci.md §3.14.16, kb/Work PB6487), `BUSY` (exit 3: another gate holds
  this worktree's gate lock; nothing ran and nothing is red: wait for it, then re-run) or `NOT RUN [<cause>]` (exit
  2: it measured nothing; the cause's class is `gate_verdict.NOT_RUN_CAUSES`' — ENVIRONMENT `[settings]`
  `[interpreter]` `[toolchain]` `[toolchain-unread]` is no defect of yours (`[toolchain-unread]`: a tool's version
  command did not answer, could not start or answered no version; install nothing, and file a recurrence against
  kb/Work PB5616 with its record), BRANCH `[driver]` `[population]` is code your tree carries: fix it;
  `[host-exhausted]`, ENVIRONMENT, kb/Work PB5697: every red was this host running out of commit or memory, the line
  names the resource and the UNJUDGED cases (`<run>/unjudged.txt`): they are neither passed nor your defect, so do not
  hunt them; check `python scripts/gate_slot.py status` (its `commit admission` line), then gate again, which runs only
  what this gate did not pass. A `RED` line that also says `HOST EXHAUSTED` has a test red besides: fix that one, the
  unjudged cases are not it) —
  block on that line, never on the exit code. The run directory it names holds
  every host's full log and trx (`Conformance.trx`, `Unit.trx`, `Characterization.trx`), each listing, the first-classes
  file and `verdict.json` (timings, first red, slot, per-assembly wall and effective concurrency).
- **The gate outlives its caller and is gated once per measured tree** (kb/Work PB3536; DESIGN-test-build-ci.md
  §3.14.12). `build-local` starts the gate DETACHED in its run directory (`gate.log`, `gate.pid`, `verdict.json`) and
  follows it, so killing the caller leaves the gate running to its verdict; `python scripts/gate.py --await
  <run> [--worktree W] [--wait-s N]` reads that verdict (its line and exit code; a process that died with none is
  `NOT RUN [verdict]` exit 2, a gate still running `PENDING` exit 4; a relative `<run>` is W's run). A re-gate of a
  tree an earlier gate in the worktree measured GREEN (the harness's `.claude/settings.local.json` edit, STATUS.md and
  TestResults/ are no part of a measured tree: coord.NEVER_WORK), against the same base and under a scope it covered, answers at
  once `… GREEN — REUSED (kb/Work PB3536): … that gate: …`, naming the run that measured it; a RED is never reused,
  but its passes are: a target whose host was green with its population exact is recorded in the store whatever the
  verdict, and at another target's key the next gate runs only the cases that did not pass and says `N carried from run(s)
  …` (kb/Work PB5099, PB5218; DESIGN-test-build-ci.md section 3.14.12 item 5). A change to a target's inputs, its toolchain
  or its platform runs that target whole.
  An agent at its TURN CAP with its gate running hands it to the wave (status `GATE-PENDING`, MANDATORY-PRACTICES P2).

## Read the failure before diagnosing it

Stack trace = emitter or runtime bug. `error CS####` = generated-code problem. A COBOL#### diagnostic = front-end
reject. Timeout = infinite loop. These are different problems; check which one you have first.
