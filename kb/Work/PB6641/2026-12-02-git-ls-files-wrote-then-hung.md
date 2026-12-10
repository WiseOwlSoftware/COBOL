# PB6641 addendum (2026-12-02, operator): the first KILLED-TAIL names a `git ls-files` that wrote its output and did not exit

Gate run 000002-20261202T140035Z of branch pb-resite-grammar-rules (PB6683) was RED in RepoDrift only: 56 tests failed with one
non-observation, `TrackedTree.List()`'s `git ls-files -z`, killed twice at 120 s with 0.1 s and 0.0 s of its own processor
time, the host 100 % busy (Conformance 29,947/29,947, Unit 43,879/43,879 and Characterization passed). The observation log
`RepoDrift.observations.log` holds the first KILLED-TAIL this instrument has recorded (14:07:27Z and 14:09:40Z):

    KILLED-TAIL  git ls-files -z :: stdout (last 1 of 1 line(s)): .agent-fleet.json .claude/agents/cobol-adjudicator.md ... || stderr: (nothing written)

**What it shows.** git had written output (the start of the tracked list) and was blocked, not starved: 0.1 s of processor
time in 120 s, so it was not computing. `Observe` waits on the process handle (`Process.WaitForExit(int)` with our own drain
tasks, no `BeginOutputReadLine`), so the process itself, not a stream held open by a grandchild, did not exit. The config
holds `core.fscache true` (system gitconfig) and no fsmonitor.

**What it cannot show, and the fix.** `-z` writes the whole list as one line, and `KilledTail` kept a long line's FIRST 400
characters, so whether git had written the WHOLE list (and hung at exit) or part of it (and hung mid-write) is not in the
record. Fixed on the same branch: a long line keeps its END, and each stream reports its character count
(`ProcessObserver.KilledTail`; unit test `AKilledProcesssTail_KeepsTheLastLinesOfEachStream_Counted_AndKeepsALongLinesEnd`).
The next hang names its last path and length, to compare with the full listing.

PB6641 stays open: the cause is narrowed (a process that blocks after it starts writing, under a 100 %-busy host) but not named.

**Second record, same branch (gate run 000003-20261202T143849Z, GREEN after one retry).** The AnalyzerBuildsOnce `dotnet build
... -v:detailed -p:UseSharedCompilation=false` was killed once: `stdout (1727047 char(s); last 40 of 10850 line(s))`, its tail inside
a `Csc` command line (the `-r:` references of the linux-x64 runtime pack). That build was mid-compile, so it was slow under
load rather than blocked: a different case from the git one above, which wrote and then stopped.
