## Entry 4417 — 2026-12-05 08:02 PST — Notes: file PB6799 and a PB4401 witness from the PB6602 branch's leads

The PB6602 branch (PR #2412) left two leads. kb/Work PB6799 files the review's R1-1/R2-1: `filter_population.py` `self_test` reads any extra DEAD term as `CANNOT RUN ... vstest answered no match`, so a `check` regression that calls a live term DEAD is blamed on vstest instead of reported as a guard FAIL. The PB4401 addendum `2026-12-05-self-test-red-classed-infra-pr2412.md` records a new witness: the landing lane classed a Python self-test red (PR #2412, runs 47522791777 and 47524435566) INFRA because `red_facts` reads only trx files. Notes only; no code changes.

