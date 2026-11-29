## Entry 4124 — 2026-11-28 21:07 PST — PB6417: READY reports without a HEAD stall in the train

Wave w20262189 returned four READY branches whose reports had no HEAD field, and `train.py plan` refused each as
describing no commit of its branch. They sat unlanded from 2026-11-28 17:55 PST until an enqueue unit stamped the head by
hand on 2026-11-29. The rolling wave receives the head in the implementer's structured return but never checks the report
on disk names it. Filed as kb/Work PB6417 with the fix direction (check or stamp at return, plus a drift test); no code
changed.

