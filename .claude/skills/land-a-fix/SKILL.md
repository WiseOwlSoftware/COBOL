---
name: land-a-fix
description: Fixing a kb/Work defect or any spec-derived bug in Wise Owl COBOL and taking it to main - the spec citation, the root-cause fix and sibling sweep, the conformance-suite test, the register update, and landing with its chunk's integration branch.
---

> **Generic base:** `brent-tools:engineering-standards`, `brent-tools:dotnet-engineering` and
> `brent-tools:variant-analysis` carry the reusable engineering. This skill is the Wise Owl COBOL application.

# Land a fix

`python scripts/spec/work.py next` ranks the open notes by harm to a user's program, not by severity label: a wrong
answer outranks a cosmetic defect that is also `[MAJOR]`. Each note's body holds its evidence and candidate fix.

## The spec decides

The `spec-lookup` skill gives the §/rule, the expected behavior and the editions it applies to; the expected behavior
comes from the clause, not from reading the implementation. A note's candidate fix is a lead, and some are false
positives. `python scripts/orchestrator/run_probe.py --root <scratch>/runs --std <edition> --tree <worktree>
<program.cob>` runs a probe on a worktree's build (a new directory per run). A note that no longer reproduces is closed
with the evidence (`git log -S` finds the landing that fixed it).

## Scope

The spec and the subsystem design (`docs/DESIGN.md` §0.5 lists them) set the scope; tests verify it. A complete fix
implements every syntax and general rule of the clause, not only the leg a failing test hits. A deferral, or rejecting
legal source, is debt, recorded as a `kind: decision` note.

## Root cause and siblings

- `python scripts/spec/drift_rules.py <path> …` lists the drift tests that govern a file and prints their rules; the
  gate runs them.
- The emit idiom (`docs/rearchitecture/DESIGN-emit-tree.md`): a lowering builds emit-tree nodes with `EmitBuilder` and
  returns its statements as `ImmutableArray<EmitStmt>` (§4; WOCA0009 fails the build when returned statements are
  dropped). There is no text path: the C# printer prints the tree as source, and the IL emitter translates the same tree to IL.
- Every bug is a pattern: the other arms of the dispatch, found by grep, are fixed in the same change.
- A defect that needs a redesign becomes a `kb/Work` note with its repro and code site.
- Diagnostic codes: `session_probe.py` prints the next free one; codes live in `DiagnosticCatalog`
  (`python scripts/rendered_views.py diagnostics` renders the gitignored `docs/DIAGNOSTICS.md`).
- The code cites the exact clause and rule (`§2023:14.9.24.4 GR4b`), checked with `python scripts/spec/cite.py --check`.

## Tests

- `conformance-suite/` is a private submodule. Commit a test there, on the same branch name, and push it to that repository before the
  pull request here, which carries its commit id. Never add a suite file to this public repository.
- A suite test is `conformance-suite/cases/<ISO clause>-<Name>/<id>.cob` with its metadata header (`id`, `rules`,
  `accept`, `source-format`, `files`; `conformance-suite/README.md`, "Adding a test") and its expected `<id>.out`.
  Expected values come from the spec, not from another compiler's output. There is no manifest: the runner
  (`ConformanceSuiteTests`) reads the headers.
- A program Wise Owl refuses names no `accept` edition and has its own file
  `conformance-suite/wiseowl/diagnostics/<test id>.json` = `{"refuse-at": [<editions>], "expect": "<code or message substring>"}`.
- An edition-gated rule is covered by one test that accepts at the introducing edition and one refused below it.
- A test of Wise Owl's own behavior (documented non-support, a Wise Owl option) goes in `conformance-suite/wiseowl/cases/`.
- SORT, MERGE and file I/O (I-O status, declaratives, sharing, locking, the runtime's I/O or sort code) are tested on
  the abnormal and exception paths as fully as the success path: each I-O status the statement can answer, EC-I-O with
  and without a USE declarative and FILE STATUS, AT END and INVALID KEY with and without the phrase, lock contention,
  work-file failures, and refused writes or syncs through the fault-injecting test medium.
- `python conformance-suite/harness/generate.py --check` rejects a malformed header or an undeclared file.
- A new construct also has the `new-construct` skill's edition-gate sweep.

## The register

The change that lands a fix sets the note's `status: landed` and its `closes_rows:` (the inventory rows the fix
re-verdicted move from `inventory_rows` to `closes_rows`; none is `closes_rows: []` plus a `closes_rows_reason:`).
Inventory changes go through a `record_verdicts` batch (`python scripts/spec/record_verdicts.py --dry-run <batch>`,
then apply); the JSON is not hand-edited. `python scripts/spec/work.py check` validates the register. A doc or design
the change makes untrue is corrected in the same change.


## Landing

A fix lands with its round, never as its own pull request: it is committed on a sub-branch the lead merges into the round's
branch (the `gate` skill, "Landing"). Locally the fix's own and related tests and the static checks run; the whole population
is CI's. The round's pull request is
`gh pr create --base main --head <branch> --title "<subject>" --body-file <file>`, then `gh pr merge <n> --auto`. The
merge queue runs CI (`ci-gate`) on the merged tree, and main moves only when it is green. A red merge group has a cause
on the branch, fixed at its root; a blind retry tells nothing.
