## Entry 4262 — 2026-12-01 22:56 PST — PB6652 recurs in a train gate, and its cache defect reaches the product

`RepositoryRelocateTests.AFileReplacedByABuildThatNoLongerCarriesTheUnit_IsReportedReplaced_NotMalformed` was the only red
of train 20261202T063125Z, whose one member (PB6647/PB6648) touches only the flag pass. The case passes alone. The train's
bisection blamed the member (kb/Work PB6643); the operator restored it to READY. Reading the provider shows the cause is
more than a test race. `MetadataRepositoryProvider.Load` sees a fresh Mvid that differs from the entry's, then re-locates through
`RepositoryLocator.FindInFile`, which answers from a process-wide (length, last-write-time) cache. A same-length replacement
inside one timestamp tick therefore yields the stale entry. Even a rebuild that still carries the unit is then refused with a
COBOL5964 "compile again". The addendum `kb/Work/PB6652/2026-12-01-second-train-red-and-product-path.md` places the fix in the
locator's re-locate, not in the test's timestamps.

