## Entry 4376 — 2026-12-04 18:06 PST — PB6755: at COBOL-85 a MERGE GIVING write failure no longer ends the MERGE; the file is written on and closed

Re-probe of the 1985 re-read's observation (indexed GIVING file, duplicate key, no USE procedure: MERGE answers 21, then
SORT GIVING and OPEN answer 41). The first round called it determination (d) of D-SORT-IMPLICIT-TRANSFERS at every
edition and pinned that at 85. Review round 1 (R1-1) found the 1985 claim false: the sentence the determination rests on,
"otherwise the MERGE statement is terminated", is §2002:14.8.23.3 GR12b and has no counterpart in §1985:XI.4.1.4 GR11.

Judged on the 1985 text alone, the MERGE writes the remaining records (GR11b), the failed write leaves the file unaffected
(§1985:IX.1.3.5), and GR11c closes the file as if by CLOSE. Root cause: `SortEmitter.RuleFor`, the one table of
implicit-transfer dispositions, had no edition axis. It now asks the new `DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer`
(changed in 2002, VCR row 7.139), so at 85 the MERGE GIVING WRITE and MERGE USING OPEN cells continue on a nonfatal status.
Critical statuses keep the later editions' cells as the implementor's choice (§1985:IX.1.3.4), recorded as
D-SORT-IMPLICIT-TRANSFERS (e). SORT GIVING, the sibling, already continued at every edition.

The first round's 85 golden expected CLOSE 00 and was re-derived as
`XI.4.1@1985-MERGE-STATEMENT/pb6755-merge-giving-failed-write-closes-85` (MERGE and SORT legs: CLOSE 42, F3 holds AA01 and
BB02). `pb6755-merge-giving-failed-write-use-85` adds the USE-procedure path. The `-2002` golden (2002, 2014, 2023:
terminated, left open) stays, with its citations corrected (R1-2). `SortTransferRuleDriftTests` pins every cell at every
edition. Note PB6755 records the revised verdict.

