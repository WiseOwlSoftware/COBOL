# PB5977 addendum 2026-12-01 - RuntimeApi.cs reported unreadable again (PB6442, PB6453)

Source: `E:/COBOL-coord/scratch/reports/w20262246g-PB6442-report.md` (NEW DEFECTS); `w20262246f-PB6453-report.md` (item 3).

Two more reports saw `python scripts/semgrep/verify.py` FAIL at 6af5359444 (PB6442: "process_only; a hit there is silently
dropped") because `src/WiseOwl.Cobol.Compiler/CodeGen/Roslyn/RuntimeApi.cs` is whole-file unreadable to semgrep and not named
in `WHOLE_FILE_UNREADABLE` (CHECK 2). Neither group touched that file. This is the `RuntimeApi.cs` half of
`2026-12-01-intrinsicbinder-runtimeapi-unreadable.md`: same mechanism, filed there; no new note. It confirms the file reads
unreadable on a second tree and that the failure is on main, so each landing's audit meets it until it is named with a reason
or made readable. The caution of `2026-11-23-verify-check2-is-nondeterministic.md` still applies before naming it.
