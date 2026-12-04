## Entry 4344 — 2026-12-03 18:49 PST — Filed PB6748: the host_resources self-test does not read the ReportKilled, OwnProcessorTime or DescribeFlushes texts

A review lead on PB6643 (R1-1) found that case_08 of the host_resources self-test renders the starved-child message from the
C# templates but takes only the argument of `ReportKilled`, not the template that wraps it, and types the processor-time and
flush texts by hand. A reworded template would leave the self-test green while the starved-child regex stops matching real
output. Filed as kb/Work/PB6748 (tooling, low); no code changed.

