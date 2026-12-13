## The lanes' health line counts the trains older than the journals; 72 hours of both lanes measured (PB7104, PB7113, PB7114)

The owner: "we should be already on yesterday's fable designed pipeline, but it doesn't seem to have improved
anything." Measured over the 72 hours to 2026-12-13 08:30Z (kb/Work PB7104): the redesign's two built parts merged at
06:09Z on 12-13 and the checkout the lanes run from moved to them at 08:11Z, so the built pipeline had run for 20
minutes of the window. Of 230 subject-hours between a landed subject's first lane step and its merge, 130 passed with
no lane process running on it.

**The causes, by hours.** Account 1's lanes are ticked by a shell loop a session starts by hand: four holes with no
tick (13.6 h of 72), and the one landing driver stopped 21.7 h of 72. Conflicts with `main` at the landing: 39
conflict-finisher runs, 34.0 h. Review findings: 40 finisher runs, 27.9 h. Red trains: 8.7 of 26.0 gate-hours, 56.1
member-hours between a member's first train and its last. One tick lock for two accounts: 640 of account 1's 1,239
ticks did nothing.

**The fix landed here (PB7113).** `lane_health.py` printed `mythos 7d: 0 trains` because it read the train journals
alone and the window's trains were in the retired record. It now takes the trains with no journal from
`lane_measure.trains` and adds their count, reds and gate-hours. Same directory, after: `⛔ mythos 7d: 73 trains, 12
red (16 %) · wasted 16.7 of 49.6 gate-h (34 %)`. Replay: `case_040` of the lane_health self-test.

**The order of what is left (PB7114,** `DESIGN-landing-pipeline.md` **section 0.1).** A driver for every account that
acts without a supervisor comes first, then a bounded wait on the tick lock; the workstreams in flight follow.

**Not done here.** Items 1 and 2 live in `landing_driver.py`, `land_lane.py` and `review_lane.py`, which the W9 and
W11 branch is changing; they are built after it merges.
