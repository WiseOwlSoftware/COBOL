## The job runner holds a writing job's worktree lease, and the review lane's own take is gone (PB7079)

Section 9.1 of DESIGN-landing-pipeline.md gave every starter of work in a worktree one lease. The train lane, the gate,
the landing, the probe and the implementer took it; the landing pipeline's jobs did not. A red gate's finisher, a
turned-back branch's, a stop's and a `decide` job started and resumed with no lease, so nothing kept an operator's
agent or another lane out of the worktree while one ran, and the review lane's finishers took a lease of their own
beside the job runner.

**One holder.** `jobs.launch` takes the lease at every start of a job whose role writes its worktree (`jobs.WRITES`,
beside `ROLES`, a drift case holding them to one answer per role): a `job` lease held by the job's id, whose id the job
record keeps (`lease`) and the agent's prompt ends with, so the agent's own dispatches into the worktree pass the
dispatch guard. `jobs.run_job` hands the agent the job's lease (never an inherited one), beats it each poll wherever it
stands in the lock (`worktree_lease.beat` walks the stack, so the lease under the agent's own gate stays alive) and
gives it back when the agent exits, whatever the end. The review lane's take, release and `run_agent` are deleted.

**A refusal starts nothing.** Another holder's live lease leaves the job registered and not started, nothing written,
its refusal recorded (`refused`) and said once per holder; the lane asks again each tick and gives it no agent slot.
A dead job resumes under its own live lease; its own stale lease (another boot's, or quiet past 15 minutes) is taken
over and journaled `lease-stolen`, which the lanes' health line prints naming the job; another holder's live lease
makes the resume wait, unparked, with no resume counted. The take itself counts as a lease's newest sign of life
(`worktree_lease.alive`): a job's heartbeat file outlives its start, and without that the lease a resume took over read
stale until the runner's first beat.

**The close.** `RealClose.live` names another holder's live lease or lock (`jobs.lock_holder`); a stale one holds
nothing; a BUSY gate at the tip reads no verdict, so the close gates again.

**Replays** (`scripts/selftests/orchestrator/jobs/test_job_lease.py`, run on the code before as well): the two-takers
class, a hand lease beside a finisher's start; the TreeMoved red of incident
`gate-beside-a-finisher-20261212T220115Z`, a gate beside a running finisher job (BUSY, naming the job); a dead job
resumed under its own lease; its own stale lease taken over; another holder's lease making a resume wait; the runner's
lease for a result, a failure, STALLED, STOPPED and an agent that never started; a red gate's finisher and a `decide`
job under a lease their prompt names; the close at a leased tip. `test_lease.py` case_j (the beat under a gate) and
case_k (the take is alive).

On the code before, the case file fails all eleven cases (no job takes a lease, and the close waits on a stale lease
naming no holder), and `test_lease.py` fails case_j and case_k.

**The lock's live holder.** A read-only review of the integration's head found the dispatch guard reading only the top
layer of a nested lock: a gate killed over an implementer's live lease left a stale layer on top, the guard read a dead
lease, and a second agent was let into the worktree. The survey's IN FLIGHT rule and its `locked` map, the commit
guard, the close's lock reading, `train.unlease_own`, `show` and the hold listing read the same top layer; only the
take walked down. `worktree_lease.layers` is now the lock's one stack and `worktree_lease.live_holder` the one reading
of who holds a worktree, the stack read through its stale layers to the first live one; every reader goes through
them, and `live_lock`, `_stale_layers` and `_beneath` are deleted. Replays: `test_lease.py` case_l, the dispatch guard's
layered cases, `test_guard.py` case_c, `test_job_lease.py` case_120, `test_train.py` case_026 and the survey's inline
cases; on `fde9719655` each fails (the guard passes the second agent, exit 0; the survey reads the worktree free).

**A train's lease, however its build ends.** `train_lane.real_effects`' `build` and `build_control` gave the lease
back only on `TrainError`; anything else they raised was a fault, and three of them parked the train with `train-<id>`
locked and no `leased` event to give it back from. Both now give it back in a `finally` whenever the build did not end
built, and `ensure_built` journals `leased` before `record_built`. Replays: `test_train_lane.py` case_168 and
case_169.

**A baseline entry's source is its file.** `audit_code_citations.read_baseline` let an entry's own `file` key override
the baseline file it sits in, and the settled-commit test keyed entries by citation and kind alone, so a hand-made
`settle:` commit could move a toleration to another file unreviewed. `audit_code_citations.baseline_entries` is the one
reader of a baseline file's entries: it refuses a key the format does not have, `read_baseline` sets `file` from the
file's own name, and `settle.citation_entries` reads through it. Replays: the audit's inline case and `test_settle.py`
case_g.

**Line endings.** Four Python text-mode writers in the self-tests this branch brought stated no `newline=`
(`line_endings.py --fix-writers`).
