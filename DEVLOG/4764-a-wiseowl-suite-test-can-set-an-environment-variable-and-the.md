## Entry 4764 — 2026-12-14 11:01 PST — A WiseOwl suite test can set an environment variable, and the message control system's schedule rows are pinned

kb/Work PB7146. Account 2, 1985 content.

**The harness form.** The two rows 1985-GR-XIV.2.2.4-25 and -30 apply only to a program the message control system scheduled,
and WiseOwl's MCS learns which program from the variable `WISEOWL_COBOL_MCS_SCHEDULED`, which no case header could set. A
`wiseowl/` test now declares `environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}`, a map from a runtime variable to its value. The
generator accepts it only in the `wiseowl/` tree, only for names of the form `WISEOWL_COBOL_` then upper-case letters, digits and
`_`, and with a non-empty value (the empty string removes a variable on Windows and keeps it on Linux). It refuses an empty map, a
blank, foreign, lower-case or repeated name, a test no edition accepts, and a name the runner sets itself: the MCS directory and the
two default locales (`RUNNER_ENVIRONMENT`). `generate.py --self-test` holds the acceptance and twelve refusals.

Both runners set the variables in the program's run and nowhere else. The in-process runner takes them through
`CutRunner.ProgramPins(workDir, env)`, which `RunExit` already used for the pins and now uses for the test's variables as well
(one overlay where there were two loops). `run.py` adds them to the environment of its `run` operation, never a compile's; its
self-test has three arms (`env-set`, `env-unset`, `env-compile-blind`). A `wiseowl/` test is in no per-edition suite, so `run.py`
meets the field only through that self-test and the replay. `ConformanceSuiteRunnerDriftTests` holds `RUNNER_ENVIRONMENT` equal to
the names of `ProgramPins`, and `RunnerReplay` now compares the whole environment of each replayed run with its test's variables
included. The field is in DESIGN-conformance-suite.md section 3.1 and the suite README.

**The pins.** In `wiseowl/cases/XIV.2.2@1985-COMMUNICATION-DESCRIPTION-ENTRY/`, a program with an INITIAL input-output CD runs
scheduled as T1 over an `mcs.json` in which T1 holds ALPHA then BETA and T2 holds OTHER:
- `w85_pb7146_pin_mcs_scheduled_first_receive` (GR25): the first RECEIVE returns ALPHA with status 00 and T1 in data-name-3, the
  second returns BETA. With T2 scheduled instead it printed OTHER, so the pin fails.
- `w85_pb7146_pin_mcs_scheduled_terminal_locked` (GR30): after the program moves T2 to data-name-3 the RECEIVE is status 21 and
  delivers nothing; restoring T1 returns BETA. With the variable removed the first RECEIVE was status 21, so the pin fails.
- `w85_pb7146_pin_mcs_unscheduled_control`: the same program with no environment gets spaces and status 21. It fails if a variable
  of one test reaches another's run.

Both rows joined `conformance-suite/implementor-only.json` (26 rows to 28), each with the refuter's record of kb/Work PB7024.
`obligations.py` went from 7 of 2945 observable rows lacking a cleared test (no-test 5, implementor-only 26) to 5 of 2943 (no-test 3,
implementor-only 28). Row 1985-GR-VII.4.7.4-14 (a full medium) stays owed. kb/Work PB7146 stays open for it.

