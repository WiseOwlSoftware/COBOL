---
name: land-a-fix
description: Use when fixing a kb/Work defect or any spec-derived bug and taking it to main - spec citation, root-cause fix and sibling sweep, the conformance-suite test, the register update, the gate, and the pull request set to auto-merge.
---

> **Generic base:** `brent-tools:engineering-standards`, `brent-tools:dotnet-engineering` and
> `brent-tools:variant-analysis` carry the reusable discipline. This skill is the WiseOwl COBOL application; it wins on
> conflict.

# Land a fix

`python scripts/spec/work.py next` ranks the open notes by harm to a user's program, not by severity label: a wrong
answer outranks a cosmetic defect that is also `[MAJOR]`. Each note's body holds its evidence and candidate fix.

## 1. Derive before you read

Use the `spec-lookup` skill: the §/rule, the expected behavior and the editions it applies to, before you read the
implementation. A note's candidate fix is a lead; check it against the spec text, because some are false positives.
Re-probe the note on your own build first (`python scripts/orchestrator/run_probe.py --root <scratch>/runs --std
<edition> --tree <worktree> <program.cob>`, a new directory per run). A note that no longer reproduces is closed with
the evidence (`git log -S` finds the landing that fixed it).

## 2. Scope it completely

The spec and the subsystem design (`docs/DESIGN.md` §0.5 lists them) set the scope; tests verify it. Implement every
syntax and general rule of the clause, not only the leg a failing test hits. A deferral, or rejecting legal source, is
debt: record it as a `kind: decision` note if you take it.

## 3. Fix the root cause, then sweep

- `python scripts/spec/drift_rules.py <path> …` lists the drift tests that govern a file. Read the rules it prints
  before you edit; the gate enforces them anyway.
- The emit idiom (`docs/rearchitecture/DESIGN-emit-tree.md` section 9): in a Converted or Lowered emit family (listed in
  `src/WiseOwl.Cobol.Lowering/Tree/ConvertedFamilySources.txt`) build nodes with `EmitBuilder`; a `CodeWriter` or
  `CSharpRecorder` call there fails the build with WOCA0006. In an Unconverted family edit the text as before.
- Every bug is a pattern: name the arm of the dispatch you fixed, grep for the others, fix them in the same change.
- Fix what you find in files you have already read, unless it needs a redesign; then file a `kb/Work` note with its
  repro and code site.
- Diagnostic codes: `session_probe.py` prints the next free one; register it in `DiagnosticCatalog`
  (`pwsh scripts/gen-diagnostics-doc.ps1` renders the gitignored `docs/DIAGNOSTICS.md`).

## 4. Cite it in the code

The exact clause and rule (`§2023:14.9.24.4 GR4b`), checked with `python scripts/spec/cite.py --check`.

## 5. The test

- A suite test is `conformance-suite/cases/<ISO clause>-<Name>/<id>.cob` with its metadata header (`id`, `rules`,
  `accept`, `source-format`, `files`; `conformance-suite/README.md`, "Adding a test") and its expected `<id>.out`.
  Expected values come from the spec, never from another compiler's output. No manifest: the runner
  (`ConformanceSuiteTests`) reads the headers.
- A program WiseOwl must refuse names no `accept` edition and has its own file
  `conformance-suite/wiseowl/diagnostics/<test id>.json` = `{"refuse-at": [<editions>], "expect": "<code or message substring>"}`.
- For an edition-gated rule: one test that accepts at the introducing edition, one that is refused below it.
- A test of WiseOwl's own behavior (documented non-support, a WiseOwl option) goes in `conformance-suite/wiseowl/cases/`.
- When the change reaches SORT, MERGE or file I/O (I-O status, declaratives, sharing, locking, the runtime's I/O or
  sort code), test the abnormal and exception paths as fully as the success path: each I-O status the statement can
  answer, EC-I-O with and without a USE declarative and FILE STATUS, AT END and INVALID KEY with and without the
  phrase, lock contention, work-file failures, and refused writes or syncs through the fault-injecting test medium.
- `python conformance-suite/harness/generate.py --check` rejects a malformed header or an undeclared file.
- Parser, emitter and test go in one commit. A new construct also needs the `new-construct` skill's edition-gate sweep.

## 6. The register

In the commit that lands the fix, flip the note's `status: landed` and write `closes_rows:` (the inventory rows the fix
re-verdicted move from `inventory_rows` to `closes_rows`; none is `closes_rows: []` plus a `closes_rows_reason:`).
Inventory changes go through a `record_verdicts` batch (`python scripts/spec/record_verdicts.py --dry-run <batch>`, then
apply), never a hand edit of the JSON. `python scripts/spec/work.py check` must pass. Fix any doc the change makes
untrue in the same commit; a design doc that specified the wrong thing gets corrected.

A `DEVLOG/pending-<slug>.md` entry (first line `## <Title>`) is optional; write one when the story is worth keeping.

## 7. Gate, push, open the pull request

1. Gate with the `gate` skill and read its verdict line.
2. Commit with a message file (`git commit -F <file>`), push the branch, then
   `gh pr create --base main --head <branch> --title "<subject>" --body-file <file>` and `gh pr merge <n> --auto`.
3. The merge queue runs CI (`ci-gate`) on the merged tree; main moves only when it is green. Watch the pull request
   until it merges; a red merge group is fixed on the branch at its root, never retried blind.
