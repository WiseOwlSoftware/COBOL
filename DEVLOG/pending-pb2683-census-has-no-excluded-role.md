## The census has no excluded role: a project outside census and reader is refused (PB2683)

The architecture census's scope rule (`scripts/arch/census.py`, THE SCOPE RULE) had a third role, `excluded`, for the
legacy `Legacy.*` engine, justified as "leaving it out changes no number about the product". That was false for
reachability: census `79a4b6c58` counted members as used whose only callers were legacy (PB2194 found 187 dead
`DiagnosticDescriptors` members where that census named 46). Re-probe: `git grep -n "Descriptors.CBL0901" 79a4b6c58`
still shows the legacy-only caller; the current solution has no `Legacy.*` project, so the arm partitioned nothing.

Fix: the arm is deleted from the script (`LEGACY_PREFIX`, the `excluded` key of `scope_of`) and from the Roslyn host
(`CensusScope.Excluded`, `LoadedSolution.ExcludedRole` and its skip, the `OriginOf` comment). A project in neither role
is now refused like any unclassified project. A new self-test arm plants `Legacy.Compiler` and requires the refusal,
and `ArchCensusDriftTests` holds the arm by name.

The note's other item, re-measuring open Delete notes pinned to `79a4b6c58`, found none: every pinned Delete note is
landed or retired, and the open Delete notes (PB2290, PB6305, PB6344, PB6396) cite no ids from that census.

Self-review: the sibling sweep (`git grep -n -i "excluded\|LEGACY_PREFIX"` over scripts, tools/ArchCensus and tests)
found no other reader of the scope's `excluded` key; `member_index.py` calls `walk_scope` and reads only census and
readers. The older records' `"excluded": []` stay as frozen evidence.

Tests: `census.py --self-test` PASS (31 arms); `ArchCensus --self-test` PASS (5 arms); `ArchCensusDriftTests` Passed 5,
Failed 0; `self_tests.py --only scripts/arch/census.py` and `--only scripts/arch/member_index.py` GREEN.
