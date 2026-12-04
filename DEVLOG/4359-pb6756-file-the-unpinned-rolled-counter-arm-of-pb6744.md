## Entry 4359 — 2026-12-04 12:43 PST — PB6756: file the unpinned rolled-counter arm of PB6744

Review of the PB6744 train found that golden pb6744_sum_rolled_addend_other_report_native pins a SUM over another report's SOURCE entry, not a rolled sum counter of another report as its name and comment say. PB6756 records the mismatch and the fix (re-comment that golden, add a golden for RA SA SUM SRCA / RB SB SUM SA at 2002 and 2014). Notes only; no code changed.

