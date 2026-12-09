**2026-12-01, lead filed by the enqueue clerk.** Source: `E:/COBOL-coord/scratch/reports/w20262234a-PB6562-report.md`, New leads 1. Same mechanism as this note (a file semgrep cannot read, not named in `WHOLE_FILE_UNREADABLE`), so it is filed beside it and takes no new id.

On base `252629e878`, `scripts/semgrep/verify.py` reads FAIL: three product files are unreadable to semgrep and not named in `WHOLE_FILE_UNREADABLE` (`scripts/semgrep/verify.py`, line 74 at origin/main 70ab1fe2e0). One, `src/WiseOwl.Cobol.Compiler/Binding/DataBinder.cs`, was filed on 2026-11-28 (`2026-11-28-databinder-unreadable.md`). The two new ones:

- `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/IntrinsicBinder.cs`
- `src/WiseOwl.Cobol.Compiler/CodeGen/Roslyn/RuntimeApi.cs`

The report's group changed no `src` file, so the failure is on main's tree, not its diff. The report names no first failing member and no reason for either file; none was measured here (the table and report were read, no scan run). The caution of `2026-11-23-verify-check2-is-nondeterministic.md` applies: re-run each file alone to tell a parse limit from a timeout, find the first failing member, then name the file with a reason only if it is a real parse limit.
