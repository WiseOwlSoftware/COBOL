## Entry 4135 — 2026-11-29 09:34 PST — PB6418: pin the line of COBOL6862 on a TYPE and a SAME AS copy

Re-probe: main already reports COBOL6862 for a copied item at the entry carrying the TYPE or SAME AS clause (the
pb5073 and pb6074 goldens pin only the message text). No code defect; the gap was test coverage.

Added `ReferenceSitePositionTests.GlobalNameClashOfACopy_IsReportedAtTheEntryThatWroteTheClause` (two rows, TYPE and
SAME AS): the refusal whose message says the item copies in is single, sits on the declaring item's line and not on the
template member's line. The SAME AS template is itself a record clashing with the GLOBAL name in place, so that
second refusal (at its own line) is excluded by selecting the copy-message diagnostic. Verdict:
`dotnet test --filter ReferenceSitePositionTests` Passed 39, Failed 0.

