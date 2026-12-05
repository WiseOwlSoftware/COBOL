## Entry 4427 — 2026-12-05 11:21 PST — PB6805: file the PB6448 layout lead (ClauseSubjectRules and EntrySectionWords each need their own file)

The PB6448 review (finding R1-1, low, not blocking) found that the move created two top-level types in files named for other
types: `ClauseSubjectRules` at the end of `DataBinder.ClausePlacement.cs` and `EntrySectionWords` in `Model/DataItem.cs`.
This entry files `kb/Work/PB6805.md`, a MINOR process-only defect in the PB1754 cluster, actionable once PR #2449 merges.
No code changed.

