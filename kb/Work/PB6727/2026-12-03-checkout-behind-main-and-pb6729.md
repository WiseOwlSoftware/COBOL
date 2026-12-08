# PB6727: the scope widens to a checkout behind main; PB6729 duplicates it (resume unit, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**Wider scope.** The planner reads kb/Work from the working tree of E:\COBOL. When that checkout sits behind origin/main,
the planner also plans notes that have since landed. Wave 20262297 group C (PB6608, report
`w20262297c-PB6608-report.md`) was planned from E:\COBOL at 6481128f6b while main was at e25341c8bc, where PB6608 had
already landed. It was DISCHARGED with no diff. The fix this note names already covers that case: plan from the committed
tree at the adopted sha (origin/main), never from the working tree.

**Duplicate.** `notes-pb6729-plan-untracked-20261203` files PB6729 ("plan_wave.py plans groups from untracked kb/Work
notes in the main checkout"), which is this same defect. This branch lands first, so PB6729 should become `status: duplicate`
of PB6727 when its branch lands, or be dropped from it.

`notes-pb6727-planner-reads-untracked` was a DECISION row in the resume unit of 2026-12-03 (no fix-lane report names
it). The decision is to land it.
