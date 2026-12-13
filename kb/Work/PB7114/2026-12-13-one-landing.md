# PB7114 — DECISION: the build that is left lands as integration branches, not branch by branch

**Decision.** The branches of the landing pipeline's build that are built land together: an integration branch made
from `main`, every built branch merged into it, each conflict resolved once, one local gate, one `enqueue.py land` and
one merge-queue run. No branch of the build gets a train of its own. What is not built, or not merged, when an
integration's gate starts lands in the next integration branch, made the same way; it never holds the one before it.
The owner asked for this ("get all this work into main without the hours long serial process") and then cut the first
one where it stood ("nothing is delivering").

**The first integration, `acct1-pipeline-1`,** is the jobs half: the jobs branch with its three review findings
answered, the observing train lane, the decision owners, the driver for every account, the flow figures, the survey's
READY row, the closed pull request of a train that is over, the observer's process tree, and the lone branch's wait.
**The second** takes the pins half (the settlers, the drift stage and the READY stamp, the worktree lease and the train
lane's take of it, the preflight's reading of a lost observation) and the parts still being built (the review lane's
runs as jobs, the job runner's take of the lease, the finisher job for a red `main`).

**Why one landing.**
- The branches change the same files (the lane-health line, the train lane, the survey's states, the design's status
  table). Each landing on `main` makes the next branch's tip stale: it merges `main`, resolves the same conflict again
  and gates again. Measured the day of this decision: five branches of the build reached `main` alone, one after
  another, between 09:22Z and 17:34Z, and fourteen were left.
- A branch that goes alone pays the whole lane each time. The jobs branch waited 41 minutes for a train partner that
  could not come (kb/Work PB7132), gated for 24, and got three review findings 15 minutes later, before any queue.
- A train that ends without merging throws its gate and its review away, and the commits it made (kb/Work PB7104's
  addendum on dissolved GREEN trains; PB7130, PB7131).
- The lanes that would land these branches together (a driver for every account, owners for every state, the
  settlers, the READY stamp) are the code being landed. Until it runs, a person's session is the only thing that moves
  the build, and a serial landing spends that session's hours on waiting.

**What it costs, measured on the first one.** One integration held for the largest merge is one landing held for it:
the first integration waited two and a half hours for branches to finish and for the two halves to be joined, and
nothing reached `main` in that time. The rule that follows is in the decision above: an integration is cut at what is
merged, and the rest goes to the next.

**What the one gate found.** The first gate of the first integration was RED on one Unit case of 46,307: a
witness of the build's own, the observer tree's, that read the scheduler's state of a thread created suspended and
met a host with no processor free (kb/Work PB7076's addendum of this date). It was fixed in the branch, replayed
before and after, and the gate of the fixed head ended GREEN 23 minutes after the first one ended. A red in one
part holds every part of an integration, which a train's probe would have turned back alone; that is the price of
one gate for the whole, and it was paid once, in minutes.

**What it gives up, and what stands in.** An integration lands on the `registrar` lane, which no lane reviewer reads.
What stands in for a review: each branch's replay cases, each shown to fail on the code before it; the findings the
lane's reviewers did record on the jobs and pins trains, answered in the branch; the self-tests of every merge, on
Windows and on Linux; the one local gate; CI's merge group. A finding after the landing is fixed forward.

**How a part is kept from landing twice.** The integration has a report in the reports directory that states no
fix-lane status. The survey reads it as a carrier (`prune_worktrees.contained`): each branch it holds reads "contained
in `acct1-pipeline-1`, which lands it", so no train, reviewer or finisher takes one, and none acts on the integration
branch itself.
