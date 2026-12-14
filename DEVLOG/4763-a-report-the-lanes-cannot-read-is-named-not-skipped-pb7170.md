## Entry 4763 — 2026-12-14 10:48 PST — A report the lanes cannot read is named, not skipped (PB7170)

`w20261214op25-suite85-pins-report.md` (DONE, awaiting review) had no `PB<lead>` in its name, so `coord.REPORT_NAME`
refused it, every reader skipped it, the survey read its branch DECISION "no fix-lane report names it", no reviewer started,
and the branch idled 10.8 h. The fix is one rule beside `REPORT_NAME`, `coord.REFUSED_REPORT_NAME` (`w<digit>...-report...md`
that `REPORT_NAME` refuses). It was chosen over "ends `-report.md`" and over "has a `Branch:` field" because the real
directory holds 25 non-lane files that match either (clerk, golden and records reports); no other role's file starts
`w<digit>`. `reports.refused_reports` reads it; the survey's row for a branch with no report carries `refused` (the file,
the form `w<wave><letter>-PB<lead note>-report.md`, an example name) and `evidence` prints it instead of "no fix-lane
report names it"; `lane_health.py` (so the session probe) prints one line per file; `alloc.wave_top` keeps reading
`REPORT_NAME` names only (`test_alloc.py` pins that a refused name holds no wave). The lanes still accept only `REPORT_NAME`. Other readers of the directory: `plan_wave --finished`, `owner.py`
and `review_findings.py` already refuse a named file aloud; `load_reports` consumers read branches the survey and the health
line now cover. Tests: the survey's `orphan` row in `prune_worktrees.py --self-test` (its inline arms; the layout rule keeps a
script with `--self-test` from a `selftests/` directory) and lane_health case 100.

