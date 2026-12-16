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

It builds the solution, runs the Unit and Conformance tests (through `scripts/test_population.py scrubbed`, which
clears the variables that would narrow a run), then the two checks CI's merge queue does not run:
`python scripts/doc_audits.py --check` and `python scripts/spec/work.py check`. The last line says
`=== BUILD-LOCAL: GREEN ===` or `=== BUILD-LOCAL: RED — <steps> ===`.

For a narrow change, a targeted `dotnet test --no-build --filter ...` plus the two checks is enough before the push;
the merge group runs the whole population.

Failure shapes: a stack trace is an emitter or runtime bug; `error CS####` is generated C#; a `COBOL####` diagnostic is
a front-end refusal; a timeout is a loop.

## Landing

A change lands as a pull request: push the branch, `gh pr create --base main …`, then `gh pr merge <n> --auto`. Main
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
