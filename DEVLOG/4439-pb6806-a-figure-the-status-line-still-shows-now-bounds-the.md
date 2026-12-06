## Entry 4439 — 2026-12-05 19:38 PST — PB6806: a figure the status line still shows now bounds the quota estimate

At the end of account 2's week, `budget.py` put the week at 96.9 % while the status line showed 83 %. The operator
stopped starting work about an hour before the 2026-12-05 09:00 reset, and the 17 % left was lost at the reset.

`budget.py` already read the status line's figure through `statusline_tap.py`'s `rate-limits.json`. It anchored the
figure at the time it last changed and then added every telemetry point since, about 14 points over 10 hours that the
meter never showed. The tap also records when each session last saw the figure (`seen_at`); nothing used it.

The meter shows whole percents, so a figure still on screen proves the week has not reached the next percent. The
estimate is now capped at the figure + 1 + the spend after it was last seen, and the budget line says "still shown
<age> ago". The self-test reproduces the defect and the bound, 70/70 checks OK. The design doc's Weekly estimate
paragraph describes the bound.

