## Entry 4115 — 2026-11-28 16:21 PST — kb/Work: wave 20262186's leads (PB6398-PB6400) and the PB5900/PB6183 addenda

Files three leads from wave 20262186's reports as notes and two addenda. PB6398: no loop unit runs `train.py build` or `release`, so a READY branch
waits forever and `enqueue.py land` exit 18 holds every non-train DONE branch. PB6399: COBOL1660 applies the 2014/2023 IN-ARITHMETIC-RANGE rule at
`--std 2002` (suspected rejects_legal_source; 2002 work, frozen under the 2002 plan). PB6400: the PB5744 fix cites §2002:8.8.4.2.4 item 1 where the
case is item 2 (citations checked with `cite.py`; the DEVLOG entry is not rewritten). The addenda record the fifth BLOCKED dispatch of PB5900 and the
fifth recurrence of PB6183's mechanism. No code changes.

