# PB5970 addendum (2026-12-05): both console-listing cases timed out in one gate, their directories still held after the kill

**Source:** gate run `TestResults/build-local/000002-20261205T080403Z` of worktree `train-20261205T065414Z` (CONFLICT finisher),
head `ea9a994696`; log `E:\COBOL-coord\scratch\conflict-train-20261205T065414Z\gate.log`.

- Conformance `WindowsConsoleDeviceTests.The_cobol_commands_listing_on_the_console_shows_its_characters_as_themselves`, BOTH
  `format: "text"` (at 27:32 into the run) and `format: "html"` (at 29:34): `TimeoutException: the pseudoconsole child did not
  finish within 120000 ms` (`WindowsPseudoConsole.Run`, `tests/WiseOwl.Cobol.Tests.Conformance/WindowsPseudoConsole.cs:188`, from
  `WindowsConsoleDeviceTests.RunOnConsole` line 97). The other 30,206 Conformance cases passed; Unit, RepoDrift and Characterization GREEN.
- The test host's observations log records `SCRATCH-LEFT` for both case directories (`conlst2da1cafa7e33`, `conlstb7e379e8a75c`):
  "being used by another process" right after each timeout, so the pseudoconsole's child (the `cmd.exe /c call run.cmd` tree)
  still held its directory after the harness gave up: a process still alive, not merely a slow one finishing late.
- The whole class (`FullyQualifiedName~WindowsConsoleDeviceTests`, 10 cases) re-run alone at the same build: 10/10 passed in 11 s.
  The branch's change (the order of `BindDeclaredDataClauses` against `CollectParagraphs` in `StatementBinder.Bind`) reaches no
  console or listing path.

**What this adds.** The first gate with both formats of the console-listing case timing out together, and the first evidence that
the timed-out pseudoconsole child outlives the timeout (the held directory). It points at the root-cause step the earlier addenda
name: dump the child tree before the kill (`WindowsPseudoConsole.Run`), to see whether it waits on console input or output.
