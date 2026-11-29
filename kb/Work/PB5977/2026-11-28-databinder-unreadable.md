**2026-11-28, lead filed by the enqueue clerk.** Source: `E:/COBOL-coord/scratch/reports/w20262194g-PB6280-report.md`, New defects 2. Same mechanism as this note (a file semgrep cannot read, not named in `WHOLE_FILE_UNREADABLE`), so it is filed beside it and takes no new id.

`src/WiseOwl.Cobol.Compiler/Binding/DataBinder.cs` is unreadable to semgrep, and the `WHOLE_FILE_UNREADABLE` table in `scripts/semgrep/verify.py` (line 74, read at origin/main a7267137a7) does not name it, so `verify.py` CHECK 2 FAILs on main's tree and every rule hit in the file is dropped. The report names no other file with this root cause. No full semgrep scan was run for this filing; the table was read.

Caution carried from `2026-11-23-verify-check2-is-nondeterministic.md`: CHECK 2's set varies run to run under host load, so first re-run the file alone to tell a parse limit from a timeout, find the first failing member, then name the file with a reason only if it is a real parse limit.
