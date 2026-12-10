# PB6773 addendum (2026-12-10): three process timeouts red a finisher's fix gate; all three pass in isolation

**Source:** gate run `TestResults/build-local/000002-20261210T055313Z` of worktree `train-20261210T050305Z` (review-findings
finisher), head `0ed738ccee`; log `E:\COBOL-coord\scratch\findings-train-20261210T050305Z\gate.log`. The branch's diff since the
reviewed head changes the Format-4 exception-object selector's type patterns (BASE), one design-doc sentence and one
conformance case. None of the three reaches a USE AFTER EXCEPTION OBJECT selector.

- `OptionalWordSubsetDriftTests_P6.EveryOptionalWordSubset_CompilesAndRunsIdentically(name: "lock-mode-words", mask: 4)`:
  `HarnessNonObservationException`. Both attempts of `OPWP04.dll` hit TimedOut at 120000 ms after using 0.0 s and then 0.1 s of
  processor time. The host was 56 % and then 66 % busy. The stack capture ran out of time (0 processes). The observations log
  records the same TimedOut RETRY for `OPWE10.dll` at the same second (06:23:58Z), and that one passed on its retry.
- `WindowsConsoleDeviceTests.The_cobol_commands_listing_on_the_console_shows_its_characters_as_themselves(format: "text")`:
  `TimeoutException: the pseudoconsole child did not finish within 120000 ms` (PB5970's console-listing pattern).
- `MessagingProcessTests.AProcessStartedWithAServerLog_WritesItsConsoleToTheLog_NotToItsOwnStandardOutput`: "READY never reached
  the server log" after 3 m 25 s (`MessagingProcessTests.cs:901`).

Unit, RepoDrift and the other 11,107 Conformance cases passed. Unit had one red of its own (the register entry this branch's
`CarrierTypes.OfClass` move left stale), which was fixed in the branch. The three cases, run alone on the same build
(`dotnet test tests/WiseOwl.Cobol.Tests.Conformance --no-build --filter` over the three), gave: `Passed! - Failed: 0, Passed: 11`.

So this is the open defect again: a child process that gets almost no CPU within its budget while the host is well under saturation.
That fits a start that stalls, not a slow program. The root cause is still PB6773's and PB5970's open work.
