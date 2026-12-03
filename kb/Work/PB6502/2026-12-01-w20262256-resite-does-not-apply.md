# PB6502 addendum, 2026-12-01: the extraction is done on a branch; PB6614's re-site does not apply, so 11 re-reads are still owed

Wave 20262256 group C (branch `worktree-wf_57dff069-506-3`, head after this file) did the extraction the note asks for:
`FileEntryFormats.cs` (`EntryClauses`, `RequiredClauses`, `FileControlFormat1985`, `WrittenClause`, the three `...Marker`
readers, `SharedClauseBeyondFormat4`, the three `Specifies...Format` predicates) and `FileControlKeyScreen.cs` (`Screen`,
`ScreenRole`, `KindOf`, `HasApplicableRule`, `Roles`). The bodies are moved by line range and are token-identical (the moved
members reach `RulesFor` and the markers through `using static`, so neither `Screen` nor the `Rules` rows changed a token);
the one caller (`FileControlBinder.Resolve.cs`) and every cref and doc name follow. Build 0/0;
`=== ARCH-ORACLE: IDENTICAL — 24063 cases (baseline 5c6064908bb2, new 5d690b33673e) ===`; the Unit and RepoDrift
`FileControlKeyRuleDriftTests` pass.

**Why it still cannot land.** `code_read_landing.py --rev HEAD --base origin/main` lists 11 rows, every one under RE-READ and
none under the PB6614 re-site: "no member of the files the change touched has the text the read saw". The reads were pinned
before PB6474 rewrote `Screen` (946daf5a4d for 1985-SR-VII.2.3.3-3, whose read still describes the deleted `sortMerge1985`
switch), so the member's text at the pin differs from main's, and a digest-checked re-site cannot prove a pure move. The
rows: 1985-SR-VII.2.3.3-3, 1985-GR-VII.2.8.4-2, 1985-SR-VIII.2.3.3-3, 1985-GR-VIII.2.3.4-5, 1985-SR-VIII.2.4.3-2,
1985-SR-IX.2.3.3-3, 1985-GR-IX.2.3.4-8, 1985-SR-IX.2.5.3-4, 1985-SR-IX.2.7.3-4, 1985-SR-XIII.2.3.3-3, 1985-SR-XIII.2.3.3-4.
An implementer has no subagent tool, so it cannot supply an independent reader and refuter.

**What the branch still owes beside the re-reads.** Eleven inventory rows name `FileControlKeyRules.cs#Screen`,
`#EntryClauses` or `#RequiredClauses` in their code location and take the new sites through record_verdicts batches:
inventory FMT-12.4.5.1; inventory-2002 2002-FMT-12.3.4.1; inventory-1985 1985-FMT-IX.2.3.2, 1985-FMT-VII.2.3.2,
1985-FMT-VIII.2.3.2, 1985-FMT-XI.2.3.2, 1985-SR-IX.2.5.3-2, 1985-SR-IX.2.5.3-3, 1985-SR-IX.2.7.3-2, 1985-SR-IX.2.7.3-3,
1985-SR-XI.2.3.3-2.

**What unblocks it.** A re-read lane over the 11 rows on this branch (`code_reads.py plan --edition 1985`, reader and
refuter, `import --replace`), then the inventory batches, the DEVLOG entry and the note's flip. Those 11 reads describe code
that PB6474 already replaced on main, so they are owed a re-read whether or not this branch lands; the move only makes the
landing check see it (PB6620's lead).

Report: `E:\COBOL-coord\scratch\reports\w20262256c-PB6502-report.md`. Codes COBOL8743-COBOL8745 were not used.
