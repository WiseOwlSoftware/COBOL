## Entry 4733 — 2026-12-12 22:41 PST — The suite lane runs changed cases the way the merge group does, and a suite-lane bounce is classified

kb/Work PB7098 fixes the review findings on PB7097's suite lane (b02413372f), forward.

**Non-portable cases.** `Host.suite_cases` handed the added ids to `run.py --suites`, which reads the per-edition
manifests; the generator writes a case there only when it is portable, so a `portable: unverified` case (most cases) made
`run.py` exit 2 and the lane RED on a correct change. The lane now runs the Conformance target's own in-process suite
rows (`ConformanceSuiteTests` over the `wiseowl` manifest, judged with no baseline): it builds the target, lists its
population, picks the rows naming the changed ids (`gate_host.suite_rows`), and runs them on the target's host
(`Host.run_host`) through the gate's retry channel (`ONLY_CASES`), handed the generated suite. Refusal rows run as well,
which `run.py` never did. With no baseline read, a FAIL is RED whatever `conformance-suite/baselines/` says, so the
baselines stay in `SUITE_RECORDS`; a slice edits `baselines/gnucobol.json`.

**Sidecars.** The lane ran only ids of added `.cob` files. It now runs every case of each case folder the change adds a
file to (`lane_classification.suite_case_folders`). A file added beside an existing case (an edition's `.out`, a copybook)
runs that folder's cases, and a sidecar-only change no longer goes RED for want of an id.

**Bounces.** The lane's record now keeps `suite-cases.trx`. `land_lane.red_facts` marks a suite-lane record, and
`classify_red` calls a red among its rows GENUINE and any other red RUNNER, where the old code said UNCLASSIFIED "keeps no
test results". `SUITE_TARGET` (which sat inside gate.py's import block) and `Generations.directory` are gone. Design:
DESIGN-test-build-ci.md §3.18.

**Proof.** The real runner on a sidecar-only change (base = HEAD's tree less
`10.5@2002-COBOL-COMPILATION-GROUP/g2-cg-flag-directives.out`, five `portable: unverified` cases): lane `suite`, folder
`10.5@2002-COBOL-COMPILATION-GROUP`, `SUITE CASES: GREEN - the 5 case(s) of 1 changed case folder(s) ran as 5 Conformance
suite row(s): 5 passed, 0 failed` (2 accepted-test rows and 3 refusal rows; host `Passed! - Failed: 0, Passed: 5`; the
target's cold build took 92 s). Self-tests: `test_lanes.py` case 11 (a `portable: unverified` fixture case's rows are
selected, an id with no row is named), `test_classification.py` case 29 (a sidecar-only change), `test_queue_watch.py`
cases 17 and 19a (a suite-lane record's bounce: GENUINE, RUNNER, and UNCLASSIFIED when its trx is gone). On b02413372f
the land-lane arms fail (`FAIL (25 cases, 29 expectations, 2 failed)`) and the gate and classification arms fail to import.

