## PB7146 addendum (2026-12-14): the message control system's schedule rows are pinned; a case header can now set an environment variable

**The harness form.** A Wise Owl-only header field, `environment`, maps runtime variables to values:
`environment: {WISEOWL_COBOL_MCS_SCHEDULED: T1}` (DESIGN-conformance-suite.md section 3.1, beside `servers`). Its rules, refused by
`generate.py` with a message that names the field:
- a test of `wiseowl/` only; a `cases/` test is refused, since which variable configures a run unit is the implementor's;
- the map names at least one variable; each name is `WISEOWL_COBOL_` then upper-case letters, digits and `_`, so a blank name,
  a name outside the runtime's own, a lower-case name and the bare prefix are refused;
- a name the runner sets for every program (`WISEOWL_COBOL_MCS`, `WISEOWL_COBOL_USER_LOCALE`, `WISEOWL_COBOL_SYSTEM_LOCALE`) is
  refused, so each test keeps the pinned locales and its own MCS directory (`RUNNER_ENVIRONMENT`, held equal to
  `CutRunner.ProgramPins` by `ConformanceSuiteRunnerDriftTests`);
- a value is a non-empty string (the empty string removes a variable on Windows and keeps it on Linux); a name repeated in one map
  is the header parser's refusal; a test no edition accepts declares none.

Both runners apply it to the program's run alone, in that test's process: the in-process runner through `CutRunner.ProgramPins`
(`RunExit` sets the pins, then the test's variables), `run.py` in its `operation` for a run. A `wiseowl/` test is in no per-edition
suite, so `run.py` reaches the field only through the replay and its own self-test (`env-set`, `env-unset`, `env-compile-blind`).
`generate.py --self-test` holds the acceptance and each refusal (13 arms).

**The pins** (`conformance-suite/wiseowl/cases/XIV.2.2@1985-COMMUNICATION-DESCRIPTION-ENTRY/`, scheduled as T1 over `mcs.json`,
T1 holding ALPHA then BETA and T2 holding OTHER):
- **1985-GR-XIV.2.2.4-25:** `w85_pb7146_pin_mcs_scheduled_first_receive`: the first RECEIVE of the INITIAL CD returns ALPHA, status
  00, data-name-3 T1; the second returns BETA. Run with T2 scheduled instead, it prints OTHER and fails.
- **1985-GR-XIV.2.2.4-30:** `w85_pb7146_pin_mcs_scheduled_terminal_locked`: after the program moves T2 to data-name-3 the RECEIVE
  is status 21 and delivers nothing; restoring T1 returns BETA. Run with no variable, its first RECEIVE is status 21 and it fails.
- **Control:** `w85_pb7146_pin_mcs_unscheduled_control` (row 1985-GR-XIV.2.2.4-28's "all other cases"): the same program with no
  environment gets spaces in data-name-3 and status 21, so it fails if a variable of one test reaches another's run.

Both rows are now in `conformance-suite/implementor-only.json` (26 rows to 28). `obligations.py`: 7 of 2945 observable rows lacked
a cleared test (no-test 5), now 5 of 2943 (no-test 3, implementor-only 28).

Still owed: 1985-GR-VII.4.7.4-14 (a full medium, which no portable test supplies); this note stays open for it. This change touches
no pin of 1985-GR-VI.3.4.4-1 or 1985-GR-VI.6.24.4-3, which need `wiseowl/` tests and no new harness form.

**Sites:** `conformance-suite/harness/generate.py` (`_environment`, `RUNNER_ENVIRONMENT`, `entry_for`), `conformance-suite/harness/run.py#Run.operation`, `tests/_shared/SuiteManifest.cs` (`SuiteTest`, `Test`), `tests/WiseOwl.Cobol.Tests.Conformance/CompilerUnderTest.cs#CutRunner.ProgramPins`, `tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunner.cs` (`Accept`),
`tests/WiseOwl.Cobol.Tests.Conformance/RunnerReplay.cs` (`EnvironmentDifferences`),
`tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunnerDriftTests.cs#ConformanceSuiteRunnerDriftTests.TheGeneratorRefusesAHeaderThatSetsExactlyTheVariablesTheRunnerPins`, `docs/rearchitecture/DESIGN-conformance-suite.md`
(section 3.1), `conformance-suite/README.md`.
