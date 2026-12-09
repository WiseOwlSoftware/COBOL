# PB6602 - a second arm of the same hole: a live term read DEAD under load (2026-12-05)

**Seen.** Fix gate run `000003-20261205T082345Z` of `notes-pb6769-plan-landed-note` (host 32 processors 99 % busy):
`filter_population.py --self-test` ran 2,156 s and failed ONE case, `a live term is silent`: `rc=1 (want 0), names DEAD
FILTER TERM` for `FullyQualifiedName~AbbreviatedConditionDifferentialTests`, "matches nothing in
WiseOwl.Cobol.Tests.Conformance, WiseOwl.Cobol.Tests.Unit". Five later cases of the same run discovered that class live
(the OR'd, exclusion, grouped and INERT cases all PASSED), so the first discovery observed nothing and `discover` read it
as a count of zero. The branch's own change was a Python tool and one C# test body; nothing it touched is read by this
self-test except the rebuilt assemblies (which is why the `--built` self-test re-ran).

**Not reproduced at rest.** 24 discoveries of that term, 12 at a time, on the same build an hour later: every one rc 0,
15 tests listed, 38-43 s each (probe `E:\COBOL-coord\scratch\finish-notes-pb6769-plan-landed-note\probe_discover.py`).
At rest, vstest's two legal answers both exit 0 and both print `The following Tests are available:`; a dead term adds
`No test matches the given testcase filter`.

**What the fix needs (the same hole as the note's: a missing observation read as a finding).** `discover` keeps no
output of a zero count, so the gate's log cannot say what vstest printed. The fix records the raw output of every zero
count (and of every non-zero exit, which it should read as a failed discovery, -1), and the self-test treats a live
class discovered empty as `SELF-TEST CANNOT RUN` naming that output, never as DEAD.
