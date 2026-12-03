## Entry 4311 — 2026-12-03 02:20 PST — PB5685: goldens for the CANCEL implicit-CLOSE paths that raise nothing, and the declarative paths

Train 20261203T043632Z carried wave 20262277 A's work, which main had already landed through train 20261203T041156Z
(DEVLOG 4301). What this branch adds on top of it is the answer to its review's finding R1-1 (kb/Work PB5685): only the
raised, no-declarative path of EC-REPORT-NOT-TERMINATED at a CANCEL's implicit CLOSE was pinned.

**Goldens** (`conformance-suite/cases/14.9.5-CANCEL/pb5685_cancel_report_close_*`, 2002 and 2023): `_checking_off`
(checking not enabled), `_callee_checking` (the TURN only in the cancelled program, so the CANCEL statement is not
enabled), `_terminated` (the report TERMINATEd first), `_declarative` (a USE declarative over two active reports runs once
per implicit CLOSE) and `_resume` (RESUME NEXT STATEMENT leaves the CANCEL after the first condition,
`§2023:14.9.33.4 GR2a`).

**Doc comment.** `ProgramTable.RaiseReportsNotTerminated` claimed a RESUME NEXT STATEMENT lets the next noted close be
raised; the code drops the notes still owed, as GR2a requires, and the comment now says so.

**Merge.** The finisher's merge of main resolved the PB5686 golden and `OoEmitter.AcceptsGroupArgumentByName` to main's
review fix R1-1 (a JUSTIFIED formal takes the fixed-image group carrier), kept this branch's PB5685 note text and comment,
and removed the branch's six pending DEVLOG entries, which DEVLOG 4301 already records.

Also filed: addenda to kb/Work PB6641 and PB5970 (two harness non-observations of one gate at 100 % host load).

