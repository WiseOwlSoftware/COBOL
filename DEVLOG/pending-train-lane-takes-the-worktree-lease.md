## The train lane takes the worktree lease (PB7079)

The worktree lease had five holders: a gate, a landing, the review lane's finishers, an implementer and a hand. The train
lane, which builds, gates and probes in its own worktrees, held none, so a finisher or a hand dispatch could start in a
train's worktree while its gate ran there. This change makes the lease an effect of the train lane's state machine
(DESIGN-landing-pipeline.md sections 7.2, 7.3 and 9.1).

**The holder outlives its processes.** Every other holder is a process, or a runner beating a heartbeat. The train lane's
state is its journal, so its lease is kind `train` with no heartbeat, held by the subject the lane acts for (the train,
a bisection subset, the base's control), and the account's probe worktree, which every train probes in, is held by the
lane itself (`train-lane <account>`). The build creates the worktree born leased (`worktree_lease.mint`, then `git
worktree add --lock --reason`), so it is never unlocked for a moment; the gate and the probe take theirs first; every take
is journaled `leased`; the gate presents the lease and nests its own over it, and the probe gets it as `--lease`.

**Resuming found two holes in the lease itself.** A lane killed after it launched its gate, before it journaled the
launch, would take again and find its gate's lease on top: `own` read only the top lease, so the lane's own gate was
"another holder". `own` now walks down `under` to the holder's own live lease. And a host restart leaves a stack (a
gate's lease over the train's), all of another boot: the take wrote the old stale layer back instead of taking the stack
over. A stale layer over a live lock is now set aside and the live lock read beneath; a stack with nothing live under it
is taken over whole, one `lease-stolen` naming each layer.

**Refused, never stolen.** Another holder's live lease stops the tick (`LeaseWait`) with no fault: the train waits in
its phase, the refusal journaled `lease-refused` once, however many ticks it waits. The release hands the worktree to
the review and landing lanes (`unleased`); every lease an ended train still holds is given back by the planner the step
after, before it reads MAIN RED, so MAIN RED's own probe finds the probe worktree free. The replay sweep found the first
shape wrong: a crash in the give-back at the end of a train left the lease held for good, so the give-back became an
ensure the planner repeats, and the world now ticks on while the lane holds any lease.

**The finisher.** The review lane's finisher on a train's branch works in the train's worktree. The lane holds it from
the build to the release, so a finisher's take before the release is refused; after it, the finisher's `job` lease
holds the worktree and the lane never acts there again. The 12-12 records hold no train-lane gate overlapping a
finisher in time (the TreeMoved red was a commit under a gate running in a finisher's worktree), so the incident
`gate-beside-a-finisher-20261212T220115Z.json` plants a host restart and a finisher onto that train's real timeline: the
regate is refused, journaled once, and run under a new lease once the finisher's ends. `two-takers-of-one-worktree.json`
is the incident section 11 named from the start.

**Seen.** `lane_health` prints each stolen lease of the last 24 hours with its holder and its taker. Its first live
reading shows the steal of 2026-12-13 06:35Z: a gate took over the lease of the gate before it, in the worktree of train
20261213T002418Z, after the earlier gate's process died holding it. The hand takes the lease command journals carried
their time in `at` alone, and `hand_count` read only `t`, so none had ever been counted.

**With the observing tick.** A tick in which the driver does not act (PB7081) takes no lease, hands none over and gives
none back. A lease the train holds when the driver turns to OBSERVE stays the train's, its gate running on under it, and
the first acting tick resumes it. For a train that will be gated again, that tick's words name the take before the
second gate and the wait a refused take makes. In the replay world the host and the second starters move at every
tick, acting or observing.

**With the lane's READY stamp.** The stamp (PB7078) is a second `train` holder of the same lease. It holds the
worktree it stamps in under the branch's name, its process the heartbeat; the lane holds the worktrees it builds and its
probe worktree. Neither asks for a worktree of the other's. The observing tick reads each stamp in flight back and
starts none. The union had left the stamp's fallback worktree uncreated: the lease made the probe's checkout create
nothing, and the stamp created through it. It creates through `probe.create`.

Left: the job runner's take (`jobs.py`, PB7080), built with the job record on another branch.
