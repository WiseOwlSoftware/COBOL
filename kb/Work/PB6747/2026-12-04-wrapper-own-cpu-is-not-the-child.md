## PB6747 addendum (2026-12-04): the ListingCli "0.0 s of CPU" measures `cmd.exe`, not the `cobol` command

Account 1 (mythos lane) took PB6747 from account 2 on 2026-12-04. This addendum tests the lead in the train-071813Z
recurrence addendum: rule out a console or stdin wait in `OemConsoleCli` before blaming the host.

**The 0.0 s figure cannot tell a blocked child from a working one.** `ProcessObserver.OwnProcessorTime`
(`tests/_shared/ProcessObserver.cs`) reports `proc.TotalProcessorTime`, "its children not counted", as its own message
says. For the three ListingCli cases the observed process is `cmd.exe /c probe.cmd` (`OemConsoleCli.Run`,
`tests/WiseOwl.Cobol.Tests.Unit/OemConsoleCli.cs:52-64`). That `cmd.exe` runs `chcp` and then waits for the `cobol`
command, so its own CPU is about 0 whether `cobol` is spinning, blocked or starved. Its doc comment ("near zero that it
was blocked or starved") is true only for a process that does its own work. "A child that never ran" does not follow
from the measurement.

**A stdin wait is ruled out by the code.** `ProcessObserver.Observe` sets `RedirectStandardInput = true` and
`CreateNoWindow = true`, then closes standard input before it waits. `cmd.exe` and the `cobol` command it starts inherit
a closed pipe, which reads as end of file and never blocks. A console wait is ruled out by the record: `OemConsoleCli`
backs `CliDiagnosticEncodingTests` and all of `ListingCliTests`, and those cases pass in every GREEN local gate, which runs
the whole Windows population. A deterministic wait would fail every Windows run.

**What the four recurring cases share.** Each observes a process whose work mostly runs in its descendants. The three
ListingCli formats observe `cmd.exe` → `cobol`. AnalyzerBuildsOnce observes `dotnet build -nodeReuse:false
-p:UseSharedCompilation=false` → MSBuild nodes and `csc`
(`tests/WiseOwl.Cobol.Tests.RepoDrift/AnalyzerBuildsOnceDriftTests.cs:127-132`). On a timeout, these are exactly the cases
whose report cannot say what the real work was doing.

**The fix this points to (the measurement must come first, CLAUDE.md rule 4).** Before the budget kill,
`ProcessObserver` should measure the whole process tree, not just its root: each live descendant's image name, its own
processor time and its age. On Windows that means walking parent ids from a process snapshot; on Linux, `/proc/<pid>/stat`.
The timeout message and `HarnessLog` then name the descendant that held the time. `host_resources.primaries` gets the
tree's CPU instead of the wrapper's, so the STARVED row (PB6643) can match on what the descendants did. Until that lands,
no gate's NON-OBSERVATION row of a wrapper case is evidence either way. This is a harness change
(`tests/_shared/ProcessObserver.cs`, `HostLoad`, the host-resources classifier), process-only, and it is the next step
of PB6747. The open question it answers is whether the `cobol` grandchild was off the processor (the host) or busy (a
slow or hung command).
