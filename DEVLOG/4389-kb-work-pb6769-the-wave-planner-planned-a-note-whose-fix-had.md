## Entry 4389 — 2026-12-04 22:35 PST — kb/Work PB6769: the wave planner planned a note whose fix had just merged

Wave 20262325 planned PB6755 from a checkout at b53a87e252, three minutes after pull request #2399 landed its fix on origin/main. The one implementer found the fix already present and returned DISCHARGED. PB6769 records the gap: the planner reads note status from the checkout, and its staleness check compares the checkout with the commit the supervisor adopted, not with origin/main.


**The merge-queue bounce, root-fixed here (kb/Work PB6776).** Pull request #2412 left the queue on merge-group run
47489961478: `audits (views)` could not render the ledger, its traceback ending in `BrokenPipeError` from
`code_location.PinnedTree.close`. The branch's notes were not the cause. CI's audits checkout is a `blob:none` partial
clone, and the code reads' pin reader fetched each of 608 absent blobs by itself; one fetch failed, git ended, and the
reader read the closed output as "no such file" before its close masked the cause. `code_reads.reread` now reads every
pin ahead (`PinnedTrees.read_ahead`: `git ls-tree` ids, one `git_batch.blobs`, one fetch), a pin reader whose git has
ended raises `GitError`, and `git_batch.path_ids` cuts long path lists into runs.

**The fix gate's red, root-fixed here (kb/Work PB6707).** The first gate of that fix went RED on
`Observe_ReportsATimeoutWithoutThrowing` alone (`SurvivedKill`, a host 88-96 % busy). The observer was right; the one
test that kills a real child asserted that its exit is seen within the observer's 5 s kill wait. It now accepts either
killed outcome and requires a survivor to exit within the retry's own survivor wait.

**The second fix gate's red, root-fixed here (kb/Work PB6602).** The fix gate of PB6707 went RED on
`filter_population.py --self-test` alone: on a host 99 % busy its first discovery of a live class answered nothing,
and the guard read that as `DEAD FILTER TERM`, while the next cases found the same class live. The guard read a
missing observation as a finding, on both sides of the self-test and in the gate's own DEAD check. A discovery now
counts zero only when vstest says `No test matches` with exit 0; anything else is a failed discovery (exit 2, naming
the project and quoting vstest), a failed unfiltered discovery is no longer "not here", a term is DEAD only in an
assembly that lists tests, and the self-test answers `SELF-TEST CANNOT RUN` (exit 2) for every observation it could
not make. Offline cases prove each refusal without a build.
