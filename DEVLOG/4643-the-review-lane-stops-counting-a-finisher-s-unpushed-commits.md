## Entry 4643 — 2026-12-10 17:26 PST — The review lane stops counting a finisher's unpushed commits as a resolution (PB7000)

A conflict finisher (run 000669, branch worktree-agent-a3cfdead16a189e60) ended rc 0 with "DONE 7896e4fe71 ... GATE: GREEN" and
never pushed; run 000678 did the same. `review_lane.run_agent` records `end_head` from the LOCAL worktree tip, `judge()` read
`end_head != head` as resolved, the landing attempt was already collected and origin held the old tip: three idle hours, no
signal. `finisher-brief.md` never told a finisher to push (`grep -i push`: only "never git push to main").

Fix, both halves. The brief (step 4) and the `cobol-finisher` role now say DONE means committed AND pushed to the branch, and the
lane's two finisher prompts repeat it. The lane checks: `review_lane.publication` is the one predicate (end head against
`origin/<branch>`: PUSHED, AHEAD, BEHIND, DIVERGED, UNPUBLISHED, UNKNOWN); `judge()` checks every finished finisher that moved its
head, judged before or not, until origin holds it: AHEAD is pushed by the lane (`push_tip`, plain, never forced, never main),
BEHIND, DIVERGED and UNKNOWN are a conflict-kind HOLD naming both heads and mailing the account, and `status_lines` reads the same
predicate ("NOT ON ORIGIN"). A stall detector (`stalled`, `IDLE_ALERT_MIN` 60) says and mails once per head any branch waiting on
the lane with no agent and no hold; its only state is `review-lane/idle/<slug>.json`, the first-read time. The implementer's
brief is unchanged: an implementer's branch is first pushed by the landing (`enqueue.py land`), and UNPUBLISHED needs nothing.

Self-tests (`review_lane.py --self-test`, GREEN): a conflict and a findings finisher ending ahead are pushed, one diverged is held
naming both heads, one pushed changes nothing, a refused push is held with git's words, `publication`/`push_tip` against a real
bare origin for every relation (including that a diverged push is refused), and the stall detector under, over and with an agent
running. Docs: DESIGN-orchestrator-loop.md 4.9.1.

