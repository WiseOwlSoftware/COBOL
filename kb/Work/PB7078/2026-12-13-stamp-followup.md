## The READY stamp names a branch RED only on evidence, offers only a READY row, and reads a clean tree as git's

A read-only review of the integration's head `fde9719655` (`acct1-pipeline-all`, which `pb7079-union-rules` fast-forwards
to) found three defects in the READY stamp. Branch `pb7079-union-rules` fixes each with its cases
(DESIGN-landing-pipeline.md sections 5.2, 6.2 and 7.5). Each case below was run on `fde9719655`'s code with the case
added, and fails as said.

**1. A stamp's red turned a branch back with no evidence the red is the branch's.** `ready.stamp` raised `Red` for any
red check, and `ensure_stamp`'s RED arm turned the report back, so a red every tree shares (the WORK REGISTER audit
reads the shared train journals; main itself red on an audit) turned back every READY branch at once and started a paid
finisher on each. The rule: the stamp names a branch RED only on evidence that the branch brought the red. Sites:
`scripts/orchestrator/ready.py` (`attribute`: `train.audit_offenders` over the paths the head changes against its merge
base with `origin/main`, so a TEST_RUNS audit attributes nobody; `Judged`, `Red`, `Unattributed`; `stamp`'s red arm;
`lane_stamp` answers the verdict with `merge_base`); `scripts/orchestrator/train_state.py` (`STAMP_UNATTRIBUTED`,
`stamp-unattributed`, `STAMP_ANSWERS`); `scripts/orchestrator/train_lane.py` (`read_stamp`, `stamp_next` UNATTRIBUTED,
`ensure_stamp` parks it with its why, `ensure_stamps` tells a parked round never told). An UNATTRIBUTED round is PARKED
once with the one notice, naming the red and saying it is not shown to be the branch's; nothing is marked and no stamp
starts again at that head. Case: `scripts/selftests/orchestrator/ready/test_ready.py`
`case_p_a_red_no_branchs_path_explains_turns_no_branch_back`. On `fde9719655`: seven READY branches, one shared red
none of their paths explains, read (marked, turned back, parked, notices, stamps, statuses) `(7, 7, 0, 0, 7, ['SPLIT'])`
for `(0, 0, 7, 7, 7, ['READY'])`, each journal `stamping, stamp-red, marked`; the eighth branch whose own path a finding
names is marked there too. Also `case_i` (the recorded refusal block of train 20261213T013219Z, naming no path:
UNATTRIBUTED; the same block printing the refused case the branch adds: RED; a red preflight and a red self-test:
UNATTRIBUTED) and `case_o`. The lane replay `stamp-red-refused-generation-20261213T013219Z.json` now plants
UNATTRIBUTED answers, the answer its recorded blocks get: each refusing member's round is PARKED and told, no report is
turned back, and the train still rides without them with one GREEN gate.

**2. An abandoned branch was stamped and put on a train.** `train_lane.unheld` dropped only HELD and carried rows, and
`train._readiness` reads no abandon record. ONE test now: `train_lane.offered` offers a train or a stamp only to a branch
whose row in the landing lane's survey reads READY (`SURVEY_READY`); every other reading (HELD, IN FLIGHT in a hand
integration, DECISION for an abandon record or a parked stamp, LANDED, no row) is kept off, said once per tick with the
row's own why. What the survey reads: `prune_worktrees.lifecycle` gives a READY report at its tip state READY whether
stamped or not (the why tells them apart: "READY, waits for a train" against "READY with no ready-check at its HEAD" or
"being stamped"), and the lists themselves split stamped from unstamped (`train.ready_branches`,
`unstamped_branches`), so the one test needs only the state. An abandoned branch reads DECISION
"ABANDONED (<record>): ..." (`hold_rows`). Case: `scripts/selftests/orchestrator/train_lane/test_train_lane.py`
`case_253_an_abandoned_branch_ready_at_its_tip_is_offered_no_train_and_no_stamp`. On `fde9719655`: `fx.ready()` and
`fx.unstamped()` read `(['b-gone-stamped'], ['b-gone-unstamped'], [])` (nothing said) for `([], [], [two lines])`. The
HELD (`case_250`, `landing_states/test_held.py` `case_020`) and carried (`case_252`, now said with the row's own why)
cases still hold; `owner/test_owner.py` `case_030` writes each account's survey.

**3. A worktree whose only change is the harness's settings file was "not clean".** `ready.proved_head` and the check
after the run read `git status --porcelain --untracked-files=all` without `coord.NEVER_WORK_PATHSPECS`, so every
implementer's stamp was refused and fell back to the lane's stamp worktree. Site: `ready.dirt`, the one reading of
both. Case: `test_ready.py` `case_q_a_worktree_whose_only_change_is_the_harness_settings_file_is_stamped_in_place`. On
`fde9719655`: by hand `Unfit` "the tree is not clean (M .claude/settings.local.json ...)"; by the lane WRITTEN in
`lane-stamp-operator` with the own worktree passed over; the CONTROL (a changed README) is refused either way.

**Left, with why.** The BASE CONTROL (the same checks at the branch's merge base, cached, deciding an unattributed red
instead of parking it) is the next task: the answer and the journal carry `merge_base`, and its verdict takes the
UNATTRIBUTED arm's place. The POINTS RECORD audit prints no path for a `generate.py` refusal, so a branch whose own case
is refused is UNATTRIBUTED, not RED, until that audit names the refused file. The WORK REGISTER audit's findings name
notes relative to `kb/Work` (`PB1.md`), which `names_path` cannot match to `kb/Work/PB1.md`, so a register red a branch
brought is UNATTRIBUTED too. An abandoned branch a job still holds (`Row.job`, `jobs.holding`: a job running, or a
`decide` job whose DONE the lane has not closed) keeps its own state in the survey (`hold_rows`), so in that window a
READY one would be offered; the survey reads it DECISION once the job is closed. From the union rules, widened by the one test: `train_lane.ensure_marked` (LOCATED) asks `fx.ready()`, now
the list `offered` passes, whether a named red member is still READY, so a member the survey does not read READY when
the search names it (HELD, carried, abandoned; the members of the train being gated read READY, since the survey
indexes a released train's report alone) is journaled `marked` with the false reason "no longer READY: its newer tip
rides a later train" and is not turned back; its fix (ask the member's own report at the tip the train merged) needs an
effect the lane does not have, and belongs with a note of its own. DESIGN-orchestrator-loop.md section 17.7 still gives
a member dropped under `## Train audits RED` to the planner.
