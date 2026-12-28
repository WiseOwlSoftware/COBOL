---
name: gate
description: Wise Owl COBOL's targeted local checks and CI - what to run before a push, how to land through a pull request set to auto-merge, what CI's merge group runs, and the landing log that shows whether the split still pays.
---

> **Base skill:** `brent-tools:test-gate` (or `tools/claude-skills/skills/test-gate/SKILL.md` when the plugin is not
> loaded) covers gates in general. This overlay carries the Wise Owl COBOL commands and paths, and where the two differ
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

Local checks verify the change; CI's merge group runs the whole population on the merged tree, Debug and Release, on every
back end. Do not repeat that run locally. Before a push, on the built merged tree:

1. **The change's own tests and its area**: `dotnet test <project> --no-build --filter "FullyQualifiedName~X"`, and the changed
   test classes once with `CI=true` (CI has no compile cache) and, for unit tests, `-c Release`. A filter that matches nothing is a red.
2. **Changed suite cases** on `csharp`, `cecil` and `srm` (`WISEOWL_COBOL_BACKEND`), when the change touches code generation,
   the runtime or the cases.
3. **The static checks**, side by side: `python conformance-suite/harness/generate.py --check`, `python scripts/doc_audits.py
   --check`, `python scripts/spec/work.py check`, `python scripts/spec/audit_witness_loss.py --check`. When a file of
   `conformance-suite/harness/` changed, also `python conformance-suite/harness/generate.py --self-test`. CI's merge queue does not
   run `doc_audits.py` or `work.py check`, so these are the only run of those two. `doc_audits.py` also runs the gate audits that
   are scripts of their own (`scripts/docchecks/gates.py` lists them); a new one is added there.

A change that can move many programs at once (the grammar, the preprocessor, a shared lowering) takes a wider filter: every
test class of the areas it feeds. After a parser change that is every test class whose text writes the changed statement
(`grep -l` the statement in `tests/`), not only the classes named after it. Agents run the same checks for their own part on
their sub-branch.

A new or changed suite test can break the classes that read the whole suite, whatever it tests. Run them before the pull
request is queued: every test class that uses `SuiteManifest`, `SuiteObservation` or `ConformanceSuiteRunner`
(`OpeningNamePositionTests`, `RecordedFailureTests`, `EditionCitationNetDriftTests` and the others `grep` finds; about 3 minutes).

`scripts/build-local.ps1` (`.sh`) builds and runs the whole population. It is for reproducing a red merge group whose cause
the log does not show, not a step of landing.

Failure shapes: a stack trace is an emitter or runtime bug; `error CS####` is generated C#; a `COBOL####` diagnostic is
a front-end refusal; a timeout is a loop.

## Landing

**Rounds** (owner's rule, `CLAUDE.md`): green work lands now; all the bugs found are fixed at once, in parallel, and land as
one round; repeat. Agents commit on sub-branches in their own worktrees with targeted checks only (no `build-local`, no
push, no pull request). The lead merges what is ready into one round branch; what is not ready joins the next round. Tooling,
a docs set and an edition's suite keep their own branch, one per conceptual chunk, never mixed. Never a branch or pull request
per small fix, except for a red main or nightly that blocks others.

Queue as soon as the local check above passes, with `scripts/ci_watch.py` running (the `session-start` skill). A red merge group is read (`gh run view <id> --log-failed`), fixed at its root
on the branch, and queued again.

**The landing log**, `E:/COBOL-coord/scratch/landing-rounds.md`, is shared by the sessions: one line per pull request with the
date, what it carried, the minutes from ready to merged, the red merge groups, and for each red whether a full local run would
have caught it. Every fifth line, evaluate: if the reds a full local run would have caught cost more time than those runs would
have, widen the targeted checks where the reds came from first, and restore a full local run only if that does not cure it.

A round or chunk lands as a pull request: push the branch, `gh pr create --base main …`, then `gh pr merge <n> --auto`. Main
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
