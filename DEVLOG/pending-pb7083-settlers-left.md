## PB7083 W8: the edges settler runs in the gate, PIN GROWTH reads every pin's growth, and each points record carries its own inputs

The rest of W8 (DESIGN-landing-pipeline.md sections 5.3 and 5.4) and the registries behind the landing conflicts of
the 72 hours measured.

**The built settler.** `scripts/settle.py`'s table gains the edges ratchet's row: `ArchitectureEdgesDriftTests`'
`RatchetCommand` word for word, over the RepoDrift build, its entries every row, plan, remover, pair and counted use.
The settlers that read the tree alone stay where they ran (`train.build`, `enqueue.land`); a built one runs in the gate
(`Gate._settle`), right after the build and before the tracked-file list and the exclusive stage, when its target is
not up to date. The gate settles before it fixes the head
it measures: when the settler changed something it waits for the audits begun at the first head (a RED one puts the
writes back and ends the gate RED at the tree as merged), commits `settle: architecture-edges`, fixes the head, the
trees and every key again at the settle commit, tests a target whose key moved, runs the audits again, and records
`head` (the settle commit) and `settled_from`. `train_lane.launch_record` and `Report.gate_state` find a launch's
record by either (`gate_runs.GATED_HEADS`). The ratchet writes its file only when the text changes, whole.
`settle.run` starts every settler from `test_population.scrubbed_env`, so no caller's VSTest or gate-channel variable
narrows it, and a settler whose command is a filtered `dotnet test` first asks the population guard
(`filter_population.check`) whether its filter names a test: vstest answers a dead filter with a passing run of no
test, which would read as nothing to settle. The gate's own audits found both holes (`test_population.py`, RED at
9caebdadbd). The real settler over this tree, guard included: "settle: nothing to settle (architecture-edges)", 6.2 s.

**The review excuse of a settle commit.** The branch review (R1-1) found that `prune_worktrees.mechanical` excused a
settle commit by its paths alone, so a baseline grown by hand under any subject passed as settled.
`settle.settled_commit` also requires the `settle:` subject and proves from the commit's own blobs that no file gained
an entry (each settler names its entry identity); a grown `settle:` commit waits for review.

**PIN GROWTH.** "The file only shrinks" is a gate audit (`scripts/pin_growth.py`, base-scoped) over the one
declaration `tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json`, which `RegistryShapeDriftTests` also reads: each declared
file the change touches is read at the merge base and at the head, and each entry the change adds must carry its
decision. At this branch: 1705 entries added in 669 pin files, each with its decision.

**The points record.** `conformance-suite/wiseowl/points-inputs.json`, named in 4 of the 22 landing conflicts, held
every test's text digest beside the catalog's and the reading's. In all four the two sides touched disjoint tests under
one catalog. Each `wiseowl/points/<test>.json` now carries its own inputs, `{"85": {"points", "text", "catalog",
"reading"}}`, so two slices recording different tests write different files, and a test recorded under an older
catalog is refused by name however it merged. The 2839 records moved mechanically; `--record` on the build then wrote
the same 2839 files byte for byte; `--check` and `--verify` read CURRENT.

**The crosswalk's step log.** DESIGN-conformance-suite.md, named in 3 of the 22, held a Stage 4 log whose steps two
branches numbered alike and closed on counts from one base. Each step is named by what it adjudicated; the counts are
`crosswalk.py`'s and `suite_status.py --edition 85`'s, and the status line's snapshot is the command that prints it.

The inventory row `GR-13.18.24.4-2.json` (2 of the 22) is a planning matter: the facility field's seed met a branch
rewriting the row's notes. Siblings filed: kb/Work PB7124 (the semgrep baseline's count per rule) and PB7125 (three
single-file records every 1985 slice writes). Kb/Work PB7083.

Verdicts: the self-tests of settle, the gate (14), train_lane and plan_wave, train and prune_worktrees, pin_growth and
the gate's driver, audits-only, tree-audits, lanes and inert-lane wiring, coverage, suite_slices, suite_status and
inert-lane classification GREEN; RepoDrift `ArchitectureEdgesDriftTests` and `RegistryShapeDriftTests` 12 of 12 passed, and
`RegistryShapeDriftTests` 4 of 4 with the declaration's own fact;
`buildgraph.py check`, `inert_lane.py check`, `script_layering.py --check`, `scratch_repo.py --audit` GREEN.
