# PB6641 addendum (2026-12-02, operator): the starved output drain (PB6706) is NOT this hang's cause

PB6706 found that `ProcessObserver` read a child's output through the thread pool, which a test host keeps blocked, and moved
every harness read onto threads of its own (`tests/_shared/StreamPump.cs`). AnalyzerBuildsOnce observes `dotnet build ...
-v:detailed`, about 1.7 MB of output, so a starved drain looked like a possible cause here.

It is not. Branch `pb6641-drain-on-own-threads` (PB6706, with `StreamPump`) gated at run 000003-20261202T182515Z, and
AnalyzerBuildsOnce was killed twice at 360 s with 11.8 s and 11.4 s of its own processor time, on a host 99-100 % busy. Its
KILLED-TAILs (8,261 and 10,849 lines) end inside `Csc` and the analyzer project's build. The drain kept up, and the build was
slow, not blocked. This note stays open on host load (kb/Work PB3412).
