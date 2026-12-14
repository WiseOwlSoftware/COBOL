## A carried row is its carrier's: no lane step makes a subject of it (PB7139)

kb/Work PB7139, built from docs/rearchitecture/DESIGN-landing-pipeline.md sections 6.2, 7.4 and 8.3. It follows the
hand integration's carry by name, which landed with the second integration.

**What was left.** The survey computes carriage into the row (IN FLIGHT, its `carrier` named), and the train lane and the
planner read it. The landing lane's `close_tip` read no carrier: `jobs.subjects` skipped a foreign row, a HELD row, an
unfinished report and a job that ended short, so a carried part whose tip was past its finished report's head was
published, gated and written at the tip, a gate for a branch the carrier lands.

**The rule.** A row the survey reads carried is owned by its carrier, whoever the carrier is (a train, a hand
integration, a branch a report names, a branch an enqueued pull request contains): no lane step makes a subject of it.
`landing_states.carried` is the one reader of carriage; `landing_states.integration_carried` is that reading's carriers
that are integrations, which the planner and a red train's mark ask.

- `jobs.subjects` makes no subject of a carried row and says so once per tick with the row's own why. The DONE of a
  carried part's job stays as it is until the carrier lands: the part then reads LANDED and the close marks the DONE
  closed as landed (`Subject.landed`), with nothing published, gated or written. If the carrier is abandoned first, the
  close goes on as before. Any LANDED row's unclosed DONE is closed the same way, so a later branch of the same name
  never reads it as its answer.
- The sweep of the steps that start a gate, an agent or a write found two more that read no state: the review lane's
  start of a registered job (`due_starts`) and the jobs step's resume of a dead one. The review lane's tick keeps the
  carried rows off every arm beside the HELD ones, and the jobs step resumes no dead job of a carried row, as of a HELD
  one. `train.possible_partners` reads carriage through the same reader.
- The train lane needed no new rule: `train_lane.offered` offers a train or a stamp only to a row that reads READY, and
  a carried row reads IN FLIGHT.
- Every other consumer of the survey's rows that starts something reads a state a carried row never has: WAITING FOR
  REVIEW, STOPPED, BOUNCED, a FINDINGS DECISION, WAITING TO LAND, NOT QUEUED, or a parked row. `landing_states.held`
  stays the rule of evidence between two branches that carry one note.
- `jobs.close_step` is the jobs step's close over its effects, which the main finisher's subjects join
  (`jobs.main_subjects`).

**The replays.** `test_jobs.py` case_066 closes nothing of a part carried by an integration or by a reported carrier,
with one line each, while its uncarried control is gated; case_067 leaves the DONE of a carried part's job unclosed,
then closes it as landed once the part reads LANDED, or writes and closes it as before once the carrier is abandoned.
`test_review_lane_jobs.py` case_060 starts no registered job and resumes no dead one of a carried part, while its
uncarried control starts and resumes both. `test_train_lane.py` case_254 replays the stamp for a READY branch a reported
carrier carries.

**Left.** The idle integration's own DECISION is read as any DECISION. The jobs step's resume reads no terminal state: a
dead job of a LANDED or abandoned branch is resumed, a sibling of this rule for the terminal states that needs its own
decision on what ends such a job.
