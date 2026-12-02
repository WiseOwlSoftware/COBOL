# PB6641 addendum (2026-12-02, operator): a starved output drain is a likely part of this hang; fixed by PB6706

PB6706 found that `ProcessObserver` read a child's output through the thread pool, which a test host keeps blocked. A child
that writes more than a pipe holds then blocks in its write and is killed at its budget. AnalyzerBuildsOnce observes
`dotnet build ... -v:detailed`, which writes about 1.7 MB (its KILLED-TAIL of gate run 000003-20261202T143849Z counted
1,727,047 chars). So the slow or blocked builds this note records may be MSBuild waiting on a console write that nobody was
reading.

PB6706 moves every harness read onto threads of its own (`tests/_shared/StreamPump.cs`). This note stays open until gates on
a busy host show AnalyzerBuildsOnce without a non-observation, or a KILLED-TAIL names another cause.
