# PB6726 addendum 2026-12-04 - RuntimeApi.cs reported unreadable again (PB6741 group)

Source: `E:/COBOL-coord/scratch/reports/w20262314b-PB6741-report.md` (New defects / leads).

`python scripts/semgrep/verify.py` again reported `src/WiseOwl.Cobol.Compiler/CodeGen/Roslyn/RuntimeApi.cs` as whole-file
unreadable, unnamed in `WHOLE_FILE_UNREADABLE`, on the train base `60e99a1fc69c`. The report calls it pre-existing on that base
and asks that the file be named with a reason. This is the same mechanism as this note and as
`kb/Work/PB5977/2026-12-01-runtimeapi-seen-again-pb6442-pb6453.md`; no new note. It is one more tree where the file reads
unreadable. The caution of `kb/Work/PB5977/2026-11-23-verify-check2-is-nondeterministic.md` still applies before the file is
named: re-run it alone to tell a parse limit from a timeout.
