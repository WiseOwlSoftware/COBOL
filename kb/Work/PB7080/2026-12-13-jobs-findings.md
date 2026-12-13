# PB7080 — the review of the jobs branch: three findings answered; the review lane's own runs are left

The lane's reviewer recorded three findings on the jobs branch (review `train-20261213T182238Z`, findings R1-1 to
R1-3). Branch `pb7080-jobs-findings` answers them on the tree that holds the jobs branch, `pb7081-observe-train` and
`pb7080-decision-owners`. The status is `half`: the jobs are built for the lane's own finishers, and the review lane's
runs are not jobs.

- **R1-1. A GREEN record of an ancestor read as GREEN at the tip.** `prune_worktrees.green_at_tip` handed the tip to
  `enqueue.tested_locally` as its own base. No commit lies beyond the tip, so any GREEN record of an ancestor covered
  it, and the rule of evidence (7.5) could rank a branch with ungated code above a branch gated at its tip, and refuse
  the right abandon. `jobs.RealClose.gate` had the same defect where git computed no merge base. The one function is
  `tested_locally` itself: its `base` defaults to origin/main (`git_batch.BASE`), and both readers pass none. Against
  origin/main, the commits main already has are excluded as the merge base excludes them; it costs no git call and
  has no failure arm (an unreadable origin/main covers nothing). The other callers already pass a real base: the
  landing passes origin/main, a train passes its base. Cases: `test_landing_states.py` `case_040` (green, rank,
  abandon, and the close's own reading of the same worktrees; its CONTROL arm makes the old call).
- **R1-2. The close's RED arm.** The arm registers a `red-gate` job with the finisher's command, directory and brief.
  The review lane's START starts it, and the jobs step resumes it once it is dead. `case_110` asserted the
  registration and `start_registered`, but never the start itself. `case_112` drives the review lane's tick: it
  checks the runner, the prompt (the brief), the command, the wait while the runner is alive, and the resume on the
  lane's preamble. Three gaps are fixed at the root, with `case_114`:
  - The close's FINISHER line read "a finisher job takes the reds" whatever the arm did. The arm returns what it
    did, and the line says it.
  - A `decide` job's DONE at a tip whose red-gate job ended BLOCKED parked nothing, so the `decide` job held the branch
    IN FLIGHT with no agent. The close parks the DONE it answers.
  - `RED_GATE_MAX` counted red-gate jobs from before the lane's last close, so after a close a new RED got no finisher
    and the branch was not parked. The count starts at the close (`jobs.red_since_close`).
- **R1-3. Design and register.** Sections 7.4, 7.5, 8.1, 8.2, 8.3, 9.1 and 11 of DESIGN-landing-pipeline.md say
  what is built, and so do `jobs.py`'s module text and `landing_states.STATES`.

**Left.** The review lane's own runs are not jobs, so recovery does not reach a reviewer or a conflict, findings,
bounce or main finisher. They recover by the review lane's rule (8.2), and no lane starts a `main` finisher.
