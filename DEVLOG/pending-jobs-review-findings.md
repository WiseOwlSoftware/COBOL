## The jobs review's findings: a GREEN record covers a tip only through origin/main, and the close's RED arm says what it did

The lane's reviewer recorded three findings on the jobs branch (review `train-20261213T182238Z`).

**A GREEN record of an ancestor read as the tip's.** `prune_worktrees.green_at_tip` called `enqueue.tested_locally`
with the tip as its own base. No commit lay beyond that base, so the rule of evidence read a branch with ungated code as
GREEN at its tip. `jobs.RealClose.gate` used the tip as the base whenever git computed no merge base. `tested_locally`
now defaults its base to origin/main, and both readers pass none. The landing and a train already passed a real base.

**The close's RED arm.** A new case drives the review lane's tick through the red-gate job's start. It checks the
runner, the prompt (the brief), the command and the checkout, then the wait while the runner is alive and the resume
once it is dead. The arm's line now says what became of the reds. It used to claim "a finisher job takes the reds"
even where it had parked a job or done nothing.

Two stalls are fixed at the root. A `decide` job's DONE at a tip whose red-gate job ended BLOCKED parked nothing, so
the branch stayed IN FLIGHT with no agent. The close now parks the DONE it answers. `RED_GATE_MAX` counted red-gate jobs
from before the lane's last close. After a close a new RED got no finisher, and the branch was not parked.

**The design and the note.** DESIGN-landing-pipeline.md (7.4, 7.5, 8.1 to 8.3, 9.1, 11), `jobs.py`'s module text and
`landing_states.STATES` now say what is built. The review lane's reviewer and finishers are runs, not jobs, and they
recover by the review lane's own rule. kb/Work PB7080 reads `half`, with an addendum that names that as the part left.
