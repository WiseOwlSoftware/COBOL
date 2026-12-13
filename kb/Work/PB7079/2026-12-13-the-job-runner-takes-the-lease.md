## The job runner is the one holder of a job's lease; the review lane's own take is deleted

Built on branch `pb7079-job-lease` (the merge of `pb7080-review-jobs` into `acct1-pipeline-all`, then
DESIGN-landing-pipeline.md section 9.1's job runner take, sections 8.1 to 8.3 and 11 with it):

- **The take** (decisions 1, 2). `scripts/orchestrator/jobs.py` (`WRITES` beside `ROLES`, `take_lease`, `launch`,
  `Job` (`lease`)): every start of a job whose role writes its worktree, the first and each resume, takes a `job` lease
  held by the job's id before anything of the start is written; its heartbeat is a file beside the lock; its id is a
  field of the job record and ends the start's prompt (`lease_line`), so the agent's own dispatches into the worktree
  pass the dispatch guard (decision 8). A reviewer's job takes none.
- **A refusal starts nothing** (decision 3). `jobs.py` (`refuse`, `Job` (`refused`), `due`, `start_registered`,
  `EXIT_REFUSED`): another holder's live lease leaves the job registered and not started, nothing of the start
  written, the refusal said once per holder and asked again each tick; `review_lane.py` (`launch`, `tick`) counts a
  refused start as no failure and gives the waiting job no agent slot.
- **The resume rule** (decision 4). `jobs.py` (`recover`, through `launch` and `worktree_lease.own`): the job's own
  live lease is resumed (same id, nothing journaled); a stale one is taken over, journaled `lease-stolen`, which
  `lane_health.lease_line` prints naming the job; another holder's live lease makes the resume wait, not parked, no
  resume counted. `worktree_lease.py` (`alive`): the take itself is a sign of life, so a job's heartbeat file left by
  its earlier start does not make the lease its resume takes stale at once.
- **The runner** (decision 5). `jobs.py` (`run_job`): the agent's environment presents the job's own lease (an
  inherited one is dropped); each poll beats it wherever it stands (`worktree_lease.beat` walks the lock's stack, so the
  lease under the agent's own gate stays alive); the lease is given back after the agent exits, whatever the end, and a
  runner that dies leaves it to go stale.
- **The close** (decision 6). `jobs.py` (`RealClose.live`, `lock_holder`, `RealClose.gate`): the close waits naming
  another holder's live lease or lock; a stale lease and a dead agent's lock hold nothing; a BUSY gate record at the
  tip reads no verdict (the close gates again), never RED and never a finisher.
- **One holder** (decision 7). `scripts/orchestrator/review_lane.py` (`launch`, `self_test`): the lane's own take,
  release and `run_agent` are deleted; its finishers start through `jobs.start_registered`, and its lease self-test
  runs through that path.
- **The register of arms.** `scripts/self_test_arms.py` (`DECLARED`: the review lane's three lease labels, the new
  cases of `test_job_lease.py`).
- **The design.** `docs/rearchitecture/DESIGN-landing-pipeline.md` sections 8.1 (`lease`, `refused`), 8.2 (DUE, the
  resume rule, an operator's hold), 8.3 (step 1's wait, step 3's BUSY), 9.1 (Exclusion, Alive, the job runner's take, a
  refusal, a job's resume rule, the train's lease and a finisher's) and 11 (the incidents).

**Decisions where the brief was open** (written into section 9.1 and 8.2): one exit code, `EXIT_REFUSED` (3), for both
refusals, the said line naming the cause; the lease line ends the prompt; the runner presents only the job's own lease;
the take counts as the lease's newest sign of life (`worktree_lease.alive`, section 9.1's Alive); the close's wait
names an operator's hold before any lease (`jobs.lock_holder`).

**Witness tests.** `scripts/selftests/orchestrator/jobs/test_job_lease.py` case_010 to case_110 (the drift case; a
reviewer takes no lease; a red gate's finisher and a `decide` job under a lease their prompt names; the two-takers
replay; a dead job resumed under its own lease; its own stale lease taken over; another holder's lease making a resume
wait; the runner's lease for a result, a failure, STALLED, STOPPED and an agent that never started; the TreeMoved
replay of incident `gate-beside-a-finisher-20261212T220115Z`; the close at a leased tip and a BUSY record; the
operator's hold, PB7138); `scripts/selftests/worktree_lease/test_lease.py` case_j and case_k; the lease block of
`review_lane.py --self-test`.

**On the code before** (the same case files over a copy of the scripts with the merge's own `jobs.py`, the incoming
`review_lane.py` and the base's `worktree_lease.py`): `test_job_lease.py` FAIL, 11 of 11 cases. No job takes a lease:
the red gate's finisher and the `decide` job start with none in the lock or on the job (case_030), and case_010, 020
and 040 to 090 raise on the missing `WRITES`, `lease` and `refused`. The close waits on a stale lease too and names no
holder (case_100: `the worktree is locked (<path>)`); its BUSY half passes, `RealClose.gate` reading a BUSY record as
none already. Under an operator's hold two ticks of `recover` read `[resumed, parked]`, `[resumed, finished]`: the
turn-back job resumed twice, the reviewer's parked, the hold said nowhere (case_110). `test_lease.py` FAIL, case_j (the
beat does not reach the lease under its gate, which the gate writes back stale) and case_k (a lease taken beside an
older heartbeat file is stale at once, a job's and an implementer's).

**Closes** PB7080's `2026-12-13-decision-owners.md` item "The worktree lease of section 9.1 (W10) is not built".

**Left, and why.** Nothing of section 9.1. Section 0's W10 row still reads "built but the jobs' take (W9)": that row
is the integration's to write. Outside 9.1: the review lane's narration of a stop's or findings finisher
(`plan_stop`, `plan_findings`, said each tick) reads the job records alone, so a job waiting on a refusal or an
operator's hold is narrated "is running"; nothing starts beside it, and the refusal itself is said once
(`jobs.refuse`).

**Acceptance.** A job of a writing role started or resumed in a worktree another holder's live lease or an operator's
hold holds: 0 (case_040, case_070, case_110); each refusal said once per cause over every tick it waits; a job's own
stale lease taken over with one `lease-stolen` naming the job (case_060); a gate beside a running finisher job is BUSY
and a landing refused, never a TreeMoved red (case_090). Before: neither parent's `jobs.py` refers to
`worktree_lease`, and the base's `review_lane.py` took its own lease beside the runner (`worktree_lease.take`,
`run_agent`).
