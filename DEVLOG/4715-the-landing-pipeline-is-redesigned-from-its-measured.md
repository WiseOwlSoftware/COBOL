## Entry 4715 — 2026-12-12 12:24 PST — The landing pipeline is redesigned from its measured failures: one design, eleven workstreams

The owner's order: "We have far too many failing train lanes. This, or similar, has been happening for weeks now. Fix it",
then "Why do you keep ignoring such problems?" This landing records the design and files its work; it changes no code.

**What was measured** (`E:/COBOL-coord/scratch/acct1-pre/train-measure/SUMMARY.md`): from 11-29 to 12-12 account 1 built
205 trains and 73 went red; 122 of 276 gates were not green and cost 54.6 of 111.6 gate-hours. Host and harness
non-observation cost 34.3 h (`AnalyzerBuildsOnceDriftTests` alone 14.0 h), shared pins red in unrelated trains 10.4 h, a
member red alone 9.7 h, bisection 25.4 h over 65 subset gates, and the lane itself a 9 h 16 min wedge on 12-12.

**What the design decides** (`docs/rearchitecture/DESIGN-landing-pipeline.md`, decision kb/Work PB7073):

- A verdict needs an observation. A non-observation, a hung host and a dead host are UNJUDGED and observed once more;
  unjudged twice is RED and located; a train that is green only by a second observation waits for the case's defect.
- A red names a member only against a control at the train's base. Probes of the failing cases replace
  whole-population bisection, and a red of `main` stops the line.
- The drift layer runs as a stage before the population; READY is a stamp a script writes; counts that are a pure
  function of the tree are settled after a clean merge; no pin stores a count beside its entries.
- A train's members are chosen by the merge itself before the train exists, so a train with no outcome cannot be built.
- One journal per train is its state, every effect is an `ensure`, and no `SystemExit` leaves a tick. The lane
  supervises, resumes and closes its agents and writes the report's head. One lease per worktree. The choice between two
  finished branches is a rule over recorded evidence, not the `decide` unit's.
- `lane_health.py` puts the lanes' figures in the session probe with ⛔ thresholds.

**The work filed**, in order of gate-hours saved: PB7082 (the health line and the measurement), PB7074 (unjudged
verdicts; 26.7 h), PB7077 (locate by probe; 25.4 h), PB7075 (build-spawning tests; 14.0 h), PB7078 (the drift stage and
the READY stamp; 11.3 h), PB7076 (the process-tree observer; 10.2 h), PB7066 (the train lane's state machine and the
replay harness), PB7083 (settlers and pin shape), PB7080 (jobs and the report's head), PB7079 (the worktree lease), PB7081
(the driver observes while stopped).

**The scope added during the work.** The joint postmortem of the 12-09 tooling review
(`E:/COBOL-coord/scratch/fable-review-postmortem-20261212.md`) found that review never read the landing, review or
enqueue scripts. The design takes that scope, keeps the review's hold deletions (membership by the merge answers them at
the train), takes the abandon choice from the `decide` unit (the a8a2e744f9 case), and reads the two new watches from
`flow_numbers.py`. Account 2 owns PB7069 and PB7070.

**The adversarial review.** One Opus refuter was told to break the design against the measurement and the code. It
returned 14 findings (3 blockers, 8 major, 3 minor). Each, and the answer:

1. BLOCKER. A member that hangs or kills a test host is never named: HUNG and host-died had no "twice" arm, so the train
   parked and its members came back READY. **Fixed:** UNJUDGED TWICE covers a case, a hang in the same test and a dead
   host, and is located.
2. BLOCKER. A settler that resolves a conflict by taking a side can revert a member's ABI bump or drop a judged entry.
   **Fixed:** a settler runs only after a clean merge, on values that are a pure function of the tree; the ABI pin has no
   settler; every conflict stays a finisher's.
3. BLOCKER. "Every drift class is a preflight class" cannot hold: 646 classes weigh 2,786 s against a 16 s budget, and an
   unmeasured class would fail the audit. **Fixed:** the drift layer runs as a stage of its own before the population,
   with no budget.
4. MAJOR. A control probe run alone cannot clear a red that needs the whole population, and a train of one was named
   with no reproduction. **Fixed:** every member is probed alone, a train of one included; a red no probe reproduces gets
   a whole-population control gate of the base.
5. MAJOR. Deadlines parked open trains whenever the driver observed or MAIN RED stood, and a remainder left its parent
   open. **Fixed:** a HELD phase; deadlines count only acting ticks; `finished` ends the parent before the remainder
   opens.
6. MAJOR. A second host-exhausted run both "held" and "parked", so an exhausted host ran gates back to back. **Fixed:**
   a gate with no verdict holds and keeps the train; only a fault parks.
7. MAJOR. The second observation does not always run cases alone: the carry re-runs a whole assembly whose host died.
   **Fixed:** the text states the carry's real rule.
8. MAJOR. The second observation conflicts with "a flake is a defect, never a retry". **Answered and tightened:** no
   failed assertion is observed again and nothing is re-run inside a gate; the release of a train that is green by a
   second observation now requires an open defect naming the case.
9. MAJOR. A lease carried in a process environment cannot work for implementers that share one session. **Fixed:** the
   lease lives in the worktree, exclusion is at the take, the dispatch guard refuses a second dispatch, and the commit
   hooks refuse only a commit under a gate's or a landing's lease.
10. MAJOR. The exclusive stage was exclusive only within one gate. **Fixed:** it takes every gate slot.
11. MAJOR. The lane's READY stamp ran inside the tick. **Fixed:** it is a detached, journaled step in a gate slot.
12. MAJOR. Three workstreams did not land alone. **Fixed:** PB7066 moves the two readers of the history file; PB7074
    says what locates its red before PB7077; PB7075 lists the CI workflow and the weights.
13. MINOR. One figure was mislabeled (23 drift-class gates span A and C). **Fixed.** The other eight recomputed figures
    matched.
14. MINOR. `train.build` and `mark_red` are not idempotent as written. **Fixed:** PB7066 rewrites them to the `ensure`
    contract.

Four attack lines found nothing: the gate's one-shape audit does not catch `probe.py`; `ensure_released` can tell its
train's report from another's; OBSERVE spends no quota; account 2's items 2, 4, 5 and 7 each have a structural remedy.

