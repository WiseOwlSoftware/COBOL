## Entry 4453 — 2026-12-06 12:31 PST — PB6837 review R3-1: a job's trailing comment stays with its job

`ci_workflow.jobs` had filed a comment written as one job's last line into the next job's banner. Since the PB6837 reset is also read from the banner, a `durations since` reset written there switched the next job's duration check instead, with no error. The reader now keeps comments indented deeper than the job key with the previous job's body. Both real workflows parse identically before and after, and both self-tests gain the case.

