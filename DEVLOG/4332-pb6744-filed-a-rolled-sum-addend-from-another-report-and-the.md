## Entry 4332 — 2026-12-03 12:17 PST — PB6744 filed: a rolled SUM addend from another report and the native-arithmetic decision

The w20262301c report for PB6730 left one edge unprobed. `ReportWriterBinder.BindReportClauses` decides native or standard arithmetic for a SUM clause, rolled addends included, by resolving the rolled-from source operands through `refs.Probe` in the counter's own report scope. A source item visible only in another report's scope may not resolve there, and an unresolved operand counts as not native. kb/Work PB6744 records the question and the two-report probe that would settle it. Nobody has run the probe, and no verdict is recorded.

