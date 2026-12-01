## The landing driver owns the lanes' cadence (PB6580, first mechanism)

PB6579 decided that each path to main runs sequentially. The lanes already hold the path's state (train cycle.json, attempt
records, review runs) and advance one step per tick, so the wait between steps was the supervisor's 300 s timer. New
`scripts/orchestrator/landing_driver.py`: one detached driver per coordination directory, held by an OS lock a dead process
releases, runs the landing lane's tick then the review lane's tick as processes of its own, again after 30 s while a path is
in flight and after 300 s when none is, and ends under any stop. `run.json` names its step before it runs; `steps.jsonl`
records each step's start and end; `gaps` prints a wait above a minute between a cycle's steps as a defect. The supervisor's
`Ensure-LandingDriver` starts it when the lock is free, so a killed driver costs one step. The supervisor's ticks stay as the
slow backstop (each lane's tick lock turns a tick that meets the driver's step into a no-op).

Not done, recorded in the PB6580 addendum: per-path driver records, the rolling wave starting a driver in place of its in-wave
review, `landing_measure.py summary` printing the gaps, DESIGN 4.9 and 17.6 rewritten around the driver.

Self-test: `landing_driver/test_landing_driver.py`, 7 cases, GREEN; `train_lane` self-test GREEN.
