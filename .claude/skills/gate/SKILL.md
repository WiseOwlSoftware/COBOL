---
name: gate
description: WiseOwl COBOL's local gate (build-local) and CI - how to run it, read its verdict line, publish its passes for CI, land through a pull request set to auto-merge, and what CI's merge group runs.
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
full build, so a solution build is what makes a targeted test run meaningful.

## The local gate

```
pwsh scripts/build-local.ps1 -Priority BelowNormal *> <log>
```

What it does (`scripts/gate.py`; `docs/rearchitecture/DESIGN-test-build-ci.md` sections 3.13 and 3.14):

- **Lane.** `scripts/lane_classification.py` decides from the diff whether any build or test reads the change. A docs,
  notes or tooling-only change runs the audits alone.
- **Audits** (`scripts/gate_audits.py`: BUILD TARGETS, CONFORMANCE SUITE, EDITION GATES, RULE CHAINS) run beside the
  build; a red one ends the gate. `python scripts/gate.py --audits-only` runs them alone.
- **Slot.** At most N gates build and test at once on the host (`python scripts/gate_slot.py status`; `set-cap N`,
  `clear`). `gate-slot: waiting, k ahead` is the cap, not a fault.
- **Preflight.** After the build, the test classes `scripts/build_targets.json` declares as `preflight` (the derived and
  pinned files: Characterization snapshots, the runtime ABI pin, documented facts, architecture edges) run first. A red
  one ends the gate with `PREFLIGHT RED`: the pinned file needs re-blessing or the code is wrong.
- **Population.** Then every test target not up to date at its key runs whole, one host per assembly, ordered so the
  classes red last time go first and the rest longest first (`tests/_shared/test-weights.json`). Each population is
  checked by name against its `--list-tests`. There is no filter.
- **Keys and reuse.** Each target has a key over its declared inputs; a pass is stored in
  `<git common dir>/cobol-build-store/`, shared by every worktree. A target whose key holds a pass starts no host. A
  re-gate of a tree already measured GREEN answers `GREEN — REUSED`. After a red, the next gate at the same key runs
  only the cases that did not pass. The program differential (`scripts/gate_differential.py`) carries a suite case
  whose compiled program is byte-identical to one that already passed at the same harness key.
- **Printer lanes** (`printer_lanes` in `scripts/build_targets.json`, `scripts/printer_lanes.py`): a change to a back
  end's own code adds that back end's lane, named on the verdict line.
- **Detached.** The gate runs detached in `TestResults/build-local/<run>/` (`gate.log`, `verdict.json`, each host's
  log and trx), so killing the caller does not kill it. `python scripts/gate.py --await <run>` reads its verdict.

## The verdict line

The exit code does not carry the whole verdict; the line `=== BUILD-LOCAL GATE: … ===` does:

- `GREEN` — every population ran and passed (or `REUSED`, `EVERY TARGET UP TO DATE`).
- `RED` — names each red host and any population that is not exact.
- `BUILD FAILED`.
- `HUNG` — the watchdog killed a host that stopped progressing; `<run>/<host>.hang-stacks.txt` names the test.
- `BUSY` (exit 3) — another gate holds this worktree's lock.
- `NOT RUN [<cause>]` (exit 2) — nothing was measured. `[settings]`, `[interpreter]`, `[toolchain]`,
  `[toolchain-unread]` and `[host-exhausted]` are the host; `[driver]` and `[population]` are the tree.

Failure shapes: a stack trace is an emitter or runtime bug; `error CS####` is generated C#; a `COBOL####` diagnostic is
a front-end refusal; a timeout is a loop.

## Publishing passes and landing

After a GREEN gate, `python scripts/buildgraph.py publish` sends this host's passes to origin's
`refs/cobol-build-store/passes`. The merge group's plan (`scripts/ci_plan.py`) reads that ref and skips each Windows
target whose pass is recorded at the merged tree's key; without a publish the merge group runs every Windows target.

A change lands as a pull request: push the branch, `gh pr create --base main …`, then `gh pr merge <n> --auto`. Main
takes only pull requests through GitHub's merge queue (the ruleset in `scripts/orchestrator/ruleset-main.json`); a
direct push to main is refused by the server and by the guard hook (`scripts/hooks/forbidden_commands.py`).

## What CI runs

`.github/workflows/build-and-test.yml`. A pull request's own run is `changes` and `ci-gate` only. A merge group runs
the build and the test matrix on the exact merge: Linux (Release, 16 shards, plus the NIST goldens) and Windows (Debug,
8 shards, less the targets with a published pass). `ci-gate` is the required check. The merge group is the first run
of the merged tree, of Linux, of Release and of GitHub's runners; a red there is one of those or a flake, and a flake
is a defect with a root cause like any other.

Read a run: `gh run list --branch main --limit 1`, `gh run view <id> --log-failed`. `session_probe.py` prints the latest
verdict on main and the nightly's.

`bash scripts/linux-gate.sh --nice` reproduces CI's Linux legs on this host (WSL), for chasing a Linux-only red
(`--legs unit,conformance,characterization,guard,repo-drift` picks legs).

## Wider nets

The NIST guard (`scripts/guard-fast.sh`, also nightly) and the GnuCOBOL differential
(`python scripts/gnucobol_differential.py`, compared per case before and after) are not part of the local gate. They
are the nets for a change that could move many programs at once.
