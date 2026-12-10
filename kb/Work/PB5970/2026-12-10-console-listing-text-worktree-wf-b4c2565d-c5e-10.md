# PB5970 addendum (2026-12-10): the console-listing "text" case timed out in one gate; the branch reaches no console path

**Source:** gate run `TestResults/build-local/000011-20261210T051143Z` of worktree `worktree-wf_b4c2565d-c5e-10` (finisher after a
merge of origin/main), head `9d8ff9004b`.

- Conformance `WindowsConsoleDeviceTests.The_cobol_commands_listing_on_the_console_shows_its_characters_as_themselves(format: "text")`:
  `TimeoutException: the pseudoconsole child did not finish within 120000 ms` (`WindowsPseudoConsole.Run`, line 188), at
  `conlsta495de4b7834`. The other 30,546 Conformance cases, 45,981 Unit, 332 RepoDrift and 39 Characterization cases passed.
- The gate ran Conformance, Unit and RepoDrift concurrently (three hosts); the same case re-run alone at the same build:
  2/2 passed in 18 s (`dotnet test --no-build --filter FullyQualifiedName~WindowsConsoleDeviceTests.The_cobol_commands_listing...`).
- The branch's change (condition-binder failure construction and the subscript position binder) reaches no console or listing path.

Same signature as the 2026-12-05 addendum; the open root cause stays PB5970's.
