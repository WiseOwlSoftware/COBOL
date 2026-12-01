## Entry 4226 — 2026-12-01 03:04 PST — Notes filed from the PB6229, PB6542, PB3252 and PB6517-review leads (PB6598-PB6600, PB6103 addendum)

Filed three kb/Work defects and one addendum, all open, no code changed. PB6598: INITIALIZE accepts an unsubscripted OCCURS DYNAMIC
element that §2023:8.4.2.3.3 SR5 appears to refuse (needs adjudication; the report's GR10 citation did not check and is dropped).
PB6599: one refused floating literal draws COBOL1661 twice. PB6600: train.py's merge-conflict drop reason names the first git output
line and main instead of the conflicting train member. The Linux selftests red seen by two more branches is the same mechanism as
the open PB6103, so it is an addendum there; lead R2-1 of the PB6517 review and the semgrep RuntimeApi.cs lead were already handled.

