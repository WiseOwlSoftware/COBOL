## Entry 4776 — 2026-12-14 20:04 PST — Landing-lane faults: a red train never lands, a branch with nothing to land reads LANDED, an implementer leases its own harness worktree

**PB7181.** Train 20261212T074209Z went RED and was bisected; its subset `-b1` (PB6874) gated GREEN and landed, and a
finisher's live report on the parent train's branch revived the parent, which landed too: PB6874 twice, DEVLOG 4708 and
4709. `train.red_trains` reads every account's train journals; a train whose own gate read RED is over whatever report
names it later (`train.shelved_branches`), so its branch reads SHELVED and its pull request is closed. `devlog.carrier_of`
is the one rule of an entry already carried (the same body, or either is one whole `### <title>` section the other
folds), and `devlog.py check` refuses a new entry the base carries: `check --base e58c07ef6b --rev 7b287bc2e8` (#2731,
#2732) is now REFUSED and was PASS. 4708 and 4709 stay as written.

**PB7184.** A turn-back finisher found main carrying every commit of `worktree-wf_62226f5a-960-1`, merged main and
returned DONE; the close read the survey's row from before the merge, wrote READY, and a train gated an empty diff for
32.8 minutes. `prune_worktrees.nothing_to_land` is the one rule of a branch with nothing to land: its merge leaves main's
tree as it is, or changes only DEVLOG entries main's log carries or a stamped entry it would delete. The survey's
`classify`, the train lane's `train.landed` and the close (`jobs.close_tip`, at the tip it found) read it: such a DONE is
closed as landed, never READY, and a landed branch is never gated or reviewed again. A LANDED row's DONE is now a
subject of the close, as `jobs.subjects` said.

**PB7190.** The stale job lease on `wf_b67b516c-edd-5` was a self-test's: the turn-back replay's fixtures name the
recorded worktrees, and the lane's start took their real locks (its last take dated 400 days ahead, the clock proof's
shift). `selftest_cases.run` sets `worktree_lease.SCRATCH_ONLY_ENV`; in such a process a lock write outside the temporary
directory raises `ScratchOnly`, which turned four replay cases RED until they planted their worktrees in scratch.

**PB7186.** An implementer in a Claude Code `isolation: worktree` worktree was refused its lease by the harness's own lock
on that worktree. `worktree_lease.own_harness_lock` recognizes the taker's own (the lock's agent id is the worktree's git
directory name, its pid is in the taker's process chain, `coord.ancestors`, and the taker works inside the worktree), and
the take nests over it; a sibling subagent of the same session, working in its own worktree, is still refused.

