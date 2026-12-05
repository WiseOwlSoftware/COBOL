## Entry 4336 — 2026-12-03 13:33 PST — PB6417 recurs: two READY reports with no HEAD stalled behind three trains

Wave 20262302 group B (PB6711) and wave 20262306 group A (PB6713) wrote READY reports with no HEAD field. `train.py plan`
listed each only as a waits line, so three trains were built past them over about 13 hours. A resume unit checked each
tree clean, checked each report was written after its tip commit, and stamped `HEAD: <tip>` by hand. The next plan took
both. `kb/Work/PB6417/2026-12-03-recurrence-two-ready-reports.md` records it. The fix, checking the report against the
implementer's returned head, is still open.

