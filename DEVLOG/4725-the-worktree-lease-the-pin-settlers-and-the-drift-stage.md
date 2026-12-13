## Entry 4725 — 2026-12-12 18:06 PST — The worktree lease, the pin settlers and the drift stage (PB7079, PB7083, PB7078)

Wave 20262477 group C, three landing-pipeline notes from DESIGN-landing-pipeline.md, each partial with an addendum.

**PB7079, the worktree lease (section 9.1).** `scripts/worktree_lease.py` keeps one lease per worktree in git's own
worktree lock file, its reason `lease ` and percent-encoded fields (JSON was tried first: git's porcelain C-quotes a
reason holding `"`). A take is an atomic exclusive create; a nested take (gate, land inside an implementer's lease)
keeps the outer reason under `under`; a stale lease (its pid dead, its heartbeat files quiet past their window, or taken
before the last boot) is renamed aside and taken over. The gate (`Gate.run`) and the landing (`enqueue.land`) hold one,
`review_lane` jobs take one, a write-capable Agent call naming a leased worktree without the lease is refused by
`dispatch_guard`, and the new `.githooks/pre-commit` and `pre-merge-commit` refuse a commit under a gate or land lease
not presented. `prune_worktrees` reads the lease through the module (its lock constants moved there). Left: the train
lane's own take, group A's rewrite.

**PB7083, settlers (sections 5.3, 5.4).** `scripts/settle.py` runs after every clean merge in `train.build` and
`enqueue.land`: a table of settlers, each a command, the files it may write and why it only shrinks; writes outside its
files or a failed settler are put back, and the rest is one `settle:` commit `prune_worktrees.mechanical` excuses from
review. The branch review (R1-1) found the first excuse read paths alone, so a baseline grown by hand under any subject
passed as settled; `settle.settled_commit` now also requires the `settle:` subject and proves from the commit's blobs that
no file gained an entry (each settler names its entry identity), and a grown `settle:` commit waits for review. The citation baseline is now one file per source (669 files, the same 1705 entries, the migration checked as a
multiset; `--write-baseline` then refreshed 25 sources' lines), so two branches touching different sources never
conflict on it. `RegistryShapeDriftTests.EveryPinAndBaseline_HoldsEntriesOnly` forbids a top-level count, total or ceiling
in any pin (a planted `walkUsesCount` turned it red), and NameTableOwnershipDriftTests lost its two ceilings. The first
migration let the baseline grow to 2456 because the old file was still scanned and the growth guard tested `is_file` on
what is now a directory: both fixed. Left: the edges ratchet's settler (it needs the built tree) and the base-scoped
growth audit.

**PB7078, the drift stage and the READY stamp (sections 5.1, 5.2).** `buildgraph.Graph.drift_stage` takes every listed
`*DriftTests` and `*RatchetTests` class, plus `preflight.drift_stage` additions, by rule. The gate's preflight hosts run
it before the population (`Legs.preflight` joins the listings first), and `preflight.py` runs it in place of the governed
query it removes. `scripts/orchestrator/ready.py stamp` runs the audits and the preflight at a clean report HEAD and
writes the report's `ready-check` line; `Report.stamped` reads it. Left: `Report.ready` requiring the stamp, with the
lane's detached stamp, so no READY branch is stranded. The first preflight with the stage ran 657 classes
GREEN but its Conformance host took 952 s: BothRunnersVerdictDriftTests (the suite's in-process judgement, 1,107 s of
the layer's measured 2,786 s, no pinned file) is now excluded with that reason, beside the build-spawning class.
The gate's audits caught defect-note ids in new comments, tooling-lane reads in the entries-only test, `__main__`
blocks without `ensure_utf8()` and one kb/Work id over the orchestrator's ratchet; each fixed at its line.

**Tests.** Self-tests GREEN: worktree_lease, lease_commit_guard (a real git hook run), dispatch_guard 21/21, gate (all 14
files), enqueue, review_lane, prune_worktrees, settle, train, audit_code_citations, buildgraph, preflight, ready.
`RegistryShapeDriftTests` 3/3, `NameTableOwnershipDriftTests` 9/9. `audit_code_citations.py --check`: 0 findings over the
per-source baseline.

