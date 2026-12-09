# PB2316: the replay on main 054f7bf97f; 9 code reads re-sited, 63 owe a re-read (wave 20262329 A, 2026-12-04)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**Replay.** `worktree-wf_0b479132-bd7-1` cherry-picks 8441189687 onto main 054f7bf97f (412a702266). `ReportWriter.cs` had
not changed on main since the predecessor's base, so the code merged cleanly. Three conflicts were resolved:
DESIGN-architecture-review §8.3 (main's rows plus the landed CobolReport row), `GR-14.9.49.4-4` and
`2002-GR-13.16.55.3-8` (re-sited by record_verdicts batches to `ReportGroupPresentation.cs#RunBeforeReporting` and
`#LowerLimit`), and `cite-resolve-baseline.json` (rewritten: 1807 to 1800 entries). Main's new
`runtime-message-2023-ratchet.json` moves the file's 14 counted messages to ReportWriter.cs 9, ReportGroupPresentation.cs
2 and SumCounters.cs 3. Build 0/0.

**Code reads.** `python scripts/spec/code_read_landing.py --base 054f7bf97f` counted 72 stored 1985 reads naming moved
members. The 9 pure moves are re-sited (df41052dd1, `code_reads.py resite --edition 1985 --base 054f7bf97f <rule>`, each
"member text the same at the read's pin and now"): 1985-GR-X.5.6.4-1, 1985-GR-XIII.3.7.4-1..4, 1985-GR-XIII.3.19.4-10,
1985-GR-XIII.4.3.4-3, 1985-GR-XIII.4.4.4-1, 1985-GR-XIII.4.6.4-1.

**63 rows owe a RE-READ** (`python scripts/spec/code_reads.py plan --edition 1985` lists them, all "moved since"). Their
members (AdvancePage, PageFeed, PresentBody, BeginGroup, PresentLine, FirstLineTarget, SubsequentTarget,
PresentHeadingFooting, PresentPageHeading, PresentPageFooting, ApplyNextGroup, PlaceAfterSavedNextGroup,
WithPageGroupControlValues, FlushPendingLine, Accumulate, ...) moved with their tokens changed: they now read their state
through the collaborator that owns it (for example `_controls.WithFootingPhasePageGroupValues(...)` where the read saw
`WithPageGroupControlValues(_footingPhaseCurrent, ...)`). Keeping the old token text would need forwarders, which CLAUDE.md
rule 4 forbids. So each row needs a reader and a refuter at this branch's head (the BRIEF-coderead pipeline), imported with
`code_reads.py import --edition 1985 --replace`. One implementer cannot supply an independent refuter. The branch is held
for that fleet step. After the import, `python scripts/gate.py --audits-only` is the remaining check before READY.
