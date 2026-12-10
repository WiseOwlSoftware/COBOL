# PB2248: wave 20262221 group B BLOCKED on 32 stale 1985 code reads

Wave 20262221 group B replayed the predecessor branch (PB2306, PB2335, PB5528) onto `ecfe312f6d`. It is BLOCKED at
`1fefdd4ac8` on branch `worktree-wf_dd592772-57f-2` (report `E:/COBOL-coord/scratch/reports/w20262221b-PB2248-report.md`).
Unit 43642/43642, Conformance 29763/29763 and RepoDrift 270/270 pass. The one red gate audit is CODE READ LANDING
(`E:/COBOL-coord/scratch/w20262221b/audits.log`): 32 stored 1985 code reads name code that the PB2306 and PB2335 extracts
moved, in `LinageControl.cs`, `RecordArea.cs` and `OpenModeMachine.cs`. The rows are listed in
`E:/COBOL-coord/scratch/w20262221b/rows.txt`, and the re-read slices are built at
`E:/COBOL-coord/scratch/w20262221b/reread/in/1985-cx01..04.json`. An implementer cannot dispatch the independent refuter.

To finish it: a reader and a refuter re-read the 32 rows at the head, then run `code_reads.py import --edition 1985
--replace --pin <head>`. After that, `gate.py --audits-only` must be GREEN. PB2248-PB2256 (the folder = namespace moves) were
not started and stay open under the drain.
