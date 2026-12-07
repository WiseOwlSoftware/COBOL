# PB6888 addendum 2026-12-07: groups A, B and C integrated on one branch, and the note flipped to landed

`suite_status --edition 85` read `rows 936` on main at 61669fde12 and reads `rows 788` on this branch after A, B and C merged and
review round 1 (`2026-12-07-review-r1.md`): 148 of the 152 rows the critical-status sweeps withdrew are witnessed again (A 59, B 52,
C 37; each row in exactly one of `2026-12-07-rows-{a,b,c}.md`). The four left (`1985-GR-III.2-p100`, `1985-GR-VII.1.3.5-L2.5`,
`1985-GR-VIII.4.5.4-16`, `1985-GR-XIII.4.5.4-8`) have no portable witness, with the reasons the rows addenda record. Second compiler: 0 of 2086 tests without a gnucobol verdict,
0 failures without a cause. `closes_rows: []`: the tests are witnesses, the inventory verdicts are unchanged.

The 112 new tests (A 54, B 32, C 26) read `use-ends-run` (100) or `none` (12) under `status_reads.py --edition 85 --record`; none reads `continues`.
Test ids key every record, so the three groups' same-named siblings on other organizations were renamed at the merge:
`pb140_close_status-relative-use-85` (B), `pb140_close_status-indexed-use-85`, `pb810_read_46_takes_no_at_end-indexed-use-85` and
`l1c26_rewrite_relative_invalid_key-indexed-use-85` (C).
