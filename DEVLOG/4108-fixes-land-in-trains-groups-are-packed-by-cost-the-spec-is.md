## Entry 4108 — 2026-11-28 13:48 PST — Fixes land in trains, groups are packed by cost, the spec is the group's own, and the R2 review picks its model per role

PB6357 (owner 2026-11-28). The night of 2026-11-27 sixteen single-mechanism groups each paid a whole-population gate, a review,
a queue run, a DEVLOG entry and a ledger publish, and the reviewer role was 72 % of a day's usage. Five mechanisms, one tooling group:

1. **Trains.** An implementer runs targeted tests and the cheap audits and reports `READY` (`Report.ready`, never `finished`; the survey's new
   `READY` state). `scripts/orchestrator/train.py` plans N pairwise file-disjoint READY branches (the register, `DEVLOG/` and `kb/Work/`, is no
   shared file), builds one `train-<id>` branch with a merge commit per member (a conflicting member drops to the next train) and the train's DONE
   report, bisects a red train by halves, and records it. `enqueue.py land` refuses a solo landing (exit 2) while READY branches it does not
   contain wait; `--lane`, `--fix-first` and the owner's `--solo "<words>"` pass. N is measured: `measured_params.train_n` (20 to start, a quarter
   less when more than half of the trains at it red, a quarter more when the last three passed full); `landing_measure.py` records trains
   (`train-runs.jsonl`) and groups (`group-fixes.jsonl`) and its summary prints gates per fix by train size.
2. **Grouping by cost** (the owner's correction of the same day: not one group per file). `clusters.pack_by_cost`: clusters sharing a file are one
   group, an oversize union splits by member (never by file), related file-unions of one area pack up to a measured cap; `inflight.file_hold`
   holds a group on any shared file of RUNNING work (it replaced the member rule for running work), and `make_dispatch_specs.py` refuses a group
   whose notes or files a running ledger entry holds, after pruning entries older than 7 days.
3. **The standing rules once.** `.claude/agents/cobol-implementer.md` holds them; the rendered spec is the group's notes, report path, scratch,
   codes, stop files and an `orient.py` orientation the renderer computes (deduplicated, capped, an error when it fails); the public skills are
   read by need. `check_practices.py` refuses a template or agent definition that tells an implementer to run the gate.
4. **The R2 review picks the model per role.** Sonnet finders, completeness passes, null examiners and lens skeptics; an Opus refuter only for a
   finding the skeptics split on (`adjudicate-<pair>--c<j>.jsonl`); `--mix new|old|ab` for batch 2a's A/B; `r2_cost.py` records tokens per upheld
   finding per model.

**What the re-probe and self-review showed.** The planner's cases that encoded "a shared file holds nothing" for running work were rewritten to the
owner's new rule (7 expectations); `plan_wave.py` and `make_dispatch_specs.py` gained `--no-orient` (the peek pass and the self-tests render the
placeholder, a real dispatch embeds the orientation). A gap kept honest: the A/B of batch 2a and the measured N and cap have no data until trains
and groups are recorded, so they hold their seeds.

**Tests.** `scripts/selftests/orchestrator/{train,measured_params,clusters,dispatch_ledger}/`, `.claude/selftests/skills/workstream/make_dispatch_specs/`,
the planner's cases, `python scripts/arch/r2_collect.py --self-test`, `python scripts/arch/r2_cost.py --self-test`, `node scripts/arch/test_wf_r2_review.mjs`,
`python .claude/skills/workstream/check_practices.py` GREEN.

### Branch review round 1 (R1-1 to R1-4)
- R1-1: the solo refusal is a wait, not an environment error. `enqueue.py land` now exits 18 (`EXIT_TRAIN_WAITING`, no `BLOCKED:` report line); `land_lane.WAITS` files it with the retry-when-free exits and `train_wait_free` (`train.waiting_for`) says when the wait is over, so a refused DONE branch is relaunched at the same head once no READY branch waits instead of ending STOPPED.
- R1-2: `train.py build` writes the train's report as `*-report.md.pending`, which no reader of reports sees; `train.py release <id>` renames it to a DONE report only when `enqueue.tested_locally` finds a GREEN gate record covering the train worktree's tip. A red train or a bisection subset is never reviewed or landed before its own gate is GREEN.
- R1-3: `plan_wave.py` packs file-unions (`clusters.pack_by_cost`) after it has read the in-flight work, and a union running work holds (`file_hold`) is never packed beside a free one.
- R1-4: `r2_collect.plan_entry` reports no split work for a pair on the `old` mix, which the workflow never adjudicates.

