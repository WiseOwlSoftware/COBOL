## The loop's endless waits: a dead agent's group, an owner hold, a refused train and a report-less refusal (PB6495, PB6496, PB6500, PB6501)

The owner, 2026-11-29: "Ensure there are not other reports that will never come. I don't want more work blocked like this."
Four waits had no end, each because a reader took a record for a live owner.

**PB6495, a group with a dead agent read as running.** The re-probe found wave 20262203's six agents in account 2's Workflow
run `wf_9e122fdb-920`: every one `failed` in the run's `journal.jsonl` (the first transcript ends "API Error: Connection
refused"), five of the six worktrees removed. Each group had made its scratch directory, so `progress.py` counted it
running and mailed STALLs for two hours. The new `agent_evidence.py` reads every account's subagent transcripts, binds one to
its group by the dispatch spec name its prompt carries (`msg-w<wave>-<letter>.txt`), and takes how it ended from the
journal and its worktree from the meta file. `progress.py` now has two more states. ENDED: the newest agent ended more than
10 minutes ago and left no report. NOT STARTED: no transcript, act or report 30 minutes after dispatch, in a wave where
nothing runs. Neither counts as a STALL, and each is mailed once to the dispatching lane with its `plan_wave.py --release`
command. A release now tells every lane that no report will come. The scan of 213 groups' transcripts over seven days takes
0.6 s.

**PB6496, an owner hold read as a live agent.** `prune_worktrees.lock_kind` tells four kinds of lock apart: a hold (the
reason begins `HELD`), a live agent, a dead agent and a lock placed by hand. The survey and the planner name a hold with its
setter, its age and its reason, and a hold is re-asked on its `re-ask <date>` (default: seven days after the day it was
set). `prune_worktrees.py --holds` lists every hold and marks each one past its date as the owner's question;
`session_probe.py` prints that list. On this tree it lists four holds, and two of them are past their date.

**PB6501, a refused train carried its members for ever.** A train refused with exit 6 (now `enqueue.EXIT_REFUSED`) is
shelved by the landing lane's runner (`train.refuse`). Each member goes back to READY, except a member already refused at
the same tip, which turns SPLIT with the refusal. `live_trains` no longer carries a member whose tip moved past the tip the
train merged. Item 4, the landing checks in the implementer's audits, is PB6401's mechanism and `scripts/gate.py` belongs
to another group of this wave, so it is recorded on PB6401.

**PB6500, a report-less branch refused with no retrier.** Step 0b now lets an inert change (notes and the DEVLOG, whose gate
is the audits alone) land on its own. A refusal now names who will retry the branch, and when no lane will, it says so and
gives the command.

Self-review found that `locked()` returned a bare set, which loses the lock reason the planner must show; it is now
{branch: reason}, and the three planner tests that passed sets were updated. Targeted tests: progress, agent_evidence,
planner, prune_worktrees, session_probe, train, train_lane, land_lane (detached runner, tick, source shape) and enqueue
self-tests are all GREEN; `work.py check` reports 5525 items, all well-formed; `script_layering.py --check` PASS.
