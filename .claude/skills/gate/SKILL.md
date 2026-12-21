---
name: gate
description: WiseOwl COBOL's local check (build-local) and CI - what to run before a push, how to land through a pull request set to auto-merge, and what CI's merge group runs.
---

> **Base skill:** `brent-tools:test-gate` (or `tools/claude-skills/skills/test-gate/SKILL.md` when the plugin is not
> loaded) covers gates in general. This overlay carries the WiseOwl COBOL commands and paths, and where the two differ
> this one describes the project.

# Gate

## Building

```
dotnet build WiseOwl.Cobol.sln -c Debug
```

`dotnet test --no-build` after building only the compiler tests whatever compiler the test bin holds from its last
full build, so a solution build is what makes a targeted test run meaningful. Every build reports IDE0005 (an
unnecessary using) as an error.

## The local check

```
pwsh scripts/build-local.ps1 [-Priority BelowNormal] [-NoConformance]      # or: bash scripts/build-local.sh
```

It builds the solution, runs the three test projects CI runs, Unit, Characterization and Conformance (through `scripts/test_population.py scrubbed`, which
clears the variables that would narrow a run), then the two checks CI's merge queue does not run:
`python scripts/doc_audits.py --check` and `python scripts/spec/work.py check`. The last line says
`=== BUILD-LOCAL: GREEN ===` or `=== BUILD-LOCAL: RED — <steps> ===`.

A sub-branch agent runs a targeted `dotnet test --no-build --filter ...` plus the two checks and commits; the lead's one
`build-local` on the chunk branch comes before the push;
the merge group runs the whole population.

Failure shapes: a stack trace is an emitter or runtime bug; `error CS####` is generated C#; a `COBOL####` diagnostic is
a front-end refusal; a timeout is a loop.

## Landing

**One integration branch per conceptual chunk** (owner's rule): a suite edition, a defect class (every open
wrong-answer and crash note), a docs set, a tooling change. Never mix chunks in one branch; never a branch or pull
request per small fix. Before creating a branch, ask which open chunk branch the work belongs to; a defect a suite branch
finds is fixed on that suite's chunk. Parallel agents commit on sub-branches in their own worktrees with targeted
checks only (no `build-local`, no push, no pull request); the lead merges them into the chunk branch, runs
`build-local` **once**, and lands the chunk as one pull request at a milestone. An agent's bounded run (a few hours,
a fixed list) is not a milestone: it ends in commits on the chunk branch, and the next run continues that branch. A small pull request of its own is only
for a red main or nightly that blocks others.

The chunk lands as a pull request: push the branch, `gh pr create --base main …`, then `gh pr merge <n> --auto`. Main
takes only pull requests through GitHub's merge queue (main's ruleset on GitHub); a direct push to main is refused
by the server.

## What CI runs

`.github/workflows/build-and-test.yml`. A pull request's own run is `changes` and `ci-gate` only. A merge group runs
the build and the test matrix on the exact merge: Linux (Release, 16 shards, plus the NIST goldens) and Windows (Debug,
8 shards). `ci-gate` is the required check. The merge group is the first run of the merged tree, of Linux, of Release
and of GitHub's runners; a red there is one of those or a flake, and a flake is a defect with a root cause like any
other.

Read a run: `gh run list --branch main --limit 1`, `gh run view <id> --log-failed`. `session_probe.py` prints the latest
verdict on main and the nightly's.

## Wider nets

The NIST guard (`scripts/guard-fast.sh`, also nightly) and the GnuCOBOL differential
(`python scripts/gnucobol_differential.py`, compared per case before and after) are not part of the local check. They
are the nets for a change that could move many programs at once.
