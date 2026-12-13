# PB5970 addendum (2026-12-12): the console-listing "text" case timed out again; its runner now records stacks and kills the tree

**Source:** gate run `TestResults/build-local/000002-20261213T024147Z` of worktree `train-20261213T014516Z` (review-findings
finisher, round 1), head `adbadd5783`; log `E:\COBOL-coord\scratch\findings-train-20261213T014516Z\gate.log`.

- Conformance `WindowsConsoleDeviceTests.The_cobol_commands_listing_on_the_console_shows_its_characters_as_themselves(format: "text")`:
  `TimeoutException: the pseudoconsole child did not finish within 120000 ms` (`WindowsPseudoConsole.Run`), case directory
  `conlst49b8037ea92f`, then `SCRATCH-LEFT ... being used by another process` for it in `Conformance.observations.log`. The
  other 30,870 Conformance cases, 46,112 Unit and 345 RepoDrift cases passed. The branch's change (suite test headers and
  derived records) reaches no console or listing path; the class re-run alone at the same build: 10/10 passed in 12 s.

**What changed in the runner (this branch).** The two steps the 2026-12-05 addendum named:
1. `WindowsPseudoConsole.Run` records the stacks of the console child's whole tree BEFORE the kill
   (`HungChildStacks.Capture`, as `ProcessObserver` does), logs a `KILLED-STACKS` line and puts the stacks line and the host's
   load in the `TimeoutException`; the next sighting says where the listing run waited.
2. It ends the whole tree (`KillTree`: the descendants read while the child lives, each killed and waited for), where it
   ended only `cmd.exe`: the programs the script started outlived it and held the case directory (every SCRATCH-LEFT after
   a console timeout). Replay test `WindowsPseudoConsoleTests.A_run_past_its_budget_names_the_stacks_and_leaves_no_process_of_its_tree`
   (a script whose child never ends): passes on the fix, fails on the cmd-only kill (`Assert.Null() Failure`, the directory held).

**The stacks, first sighting (run `000005-20261213T035703Z`, head `3d960d491c`).** Both console-listing cases timed out with the
host "100 % busy across the attempt". `text`: the `cobol` child was compiling (`CSharpCompilation+ReferenceManager.CreateAndSetSourceAssemblyFullBind`);
`html`: it was writing the listing (`Interop+Kernel32.WriteConsole`). No deadlock: each was a step that load stretched past
the budget. The cause is the budget: `RunOnConsole`'s script runs FOUR processes one after another (chcp, the code-page probe,
the body's command, the probe again: a `dotnet` start, a compile with Roslyn, a `dotnet` start), and `Run` gave the whole
script `ObservationBudget.OneProcess`, one unit, where the harness's one rule gives a process one unit plus one per serial
child (DESIGN-test-build-ci.md section 3.10). Fixed: `RunOnConsole` passes `ObservationBudget.ForChildren(4, parallel: 1, ...)`
and asserts its body is one command. Sweep: no other test hands a script `OneProcess` (`grep ObservationBudget.OneProcess`
over the tests, the scripts among them: only `WindowsPseudoConsole.cs` and the observer's own drift test).
