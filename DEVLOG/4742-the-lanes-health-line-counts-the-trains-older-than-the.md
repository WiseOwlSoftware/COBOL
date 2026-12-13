## Entry 4742 — 2026-12-13 01:15 PST — The lanes' health line counts the trains older than the journals; 72 hours of both lanes measured (PB7104, PB7113, PB7114)

The owner: "we should be already on yesterday's fable designed pipeline, but it doesn't seem to have improved
anything." Measured over the 72 hours to 2026-12-13 08:30Z (kb/Work PB7104): the redesign's two built parts merged at
06:09Z on 12-13 and the checkout the lanes run from moved to them at 08:11Z, so the built pipeline had run for 20
minutes of the window. Of 230 subject-hours between a landed subject's first lane step and its merge, 130 passed with
no lane process running on it.

**The causes, by hours.**

- A lane runs only while a person's session keeps something ticking it. The host restarted itself for a Windows
  update at 01:59 PST on 12-12 and no lane ran for 7 h 23 min, until the owner logged on. Account 1's lanes are
  ticked by a shell loop a session starts by hand: four holes, 13.6 h of 72. The one landing driver was not running
  21.7 h of 72. Not in the design (PB7116).
- A branch the train lane turns back has no lane step that moves it: 8 of 13 never carried again, and 14 unlanded
  subjects of account 1 idle 135.1 h in DECISION. Not in the design (PB7117).
- Conflicts with `main` at the landing: 39 conflict-finisher runs, 34.0 h. Review findings: 40 finisher runs, 27.9 h.
- Red trains: 8.7 of 26.0 gate-hours; six gates bisected one generator red in two trains running.
- One tick lock for two accounts: 640 of account 1's 1,239 ticks did nothing (PB7118).

**The fix landed here (PB7113).** `lane_health.py` printed `mythos 7d: 0 trains` because it read the train journals
alone and the window's trains were in the retired record. It now takes the trains with no journal from
`lane_measure.trains` and adds their count, reds and gate-hours. Same directory, after: `⛔ mythos 7d: 73 trains, 12
red (16 %) · wasted 16.7 of 49.6 gate-h (34 %)`. Replay: `case_040` of the lane_health self-test.

**The order of what is left (PB7114,** `DESIGN-landing-pipeline.md` **section 0.1).** A driver for every account,
started at boot, that acts without a supervisor; a finisher job for a turned-back branch; a bounded wait on the tick
lock; then the workstreams in flight.

**Not done here.** The first three items, and the health line's two other figures that cannot report (PB7119), live
in files a branch in flight is changing (`landing_driver.py`, `land_lane.py`, `review_lane.py`, the same lines of
`lane_health.py`). Each has its open note and is built after that branch merges.

