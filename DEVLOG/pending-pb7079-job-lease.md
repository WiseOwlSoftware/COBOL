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
