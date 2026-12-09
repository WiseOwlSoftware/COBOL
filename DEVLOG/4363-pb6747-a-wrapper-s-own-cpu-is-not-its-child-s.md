## Entry 4363 — 2026-12-04 13:30 PST — PB6747: a wrapper's own CPU is not its child's

Account 1 took PB6747 (gate NON-OBSERVATIONs of ListingCli and AnalyzerBuildsOnce) from account 2. The addendum
`kb/Work/PB6747/2026-12-04-wrapper-own-cpu-is-not-the-child.md` rules out the suspected stdin or console wait in
`OemConsoleCli`: standard input is a closed pipe, and the same probe passes in every green Windows gate. The "0.0 s of CPU"
that pointed at a child that never ran is the `cmd.exe` wrapper's own time, since `ProcessObserver` does not count
children. All four recurring cases observe a wrapper (`cmd.exe` → `cobol`, `dotnet build` → MSBuild nodes and `csc`).
Next step: measure the whole process tree before the budget kill, so a timeout names the descendant that held the time.

