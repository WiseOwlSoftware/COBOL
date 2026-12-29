# PB7120: the first branch is abandoned

Branch `pb7120-refused-train-stays` ABANDONED: its successor `pb7120-stop-finishers` supersedes it and landed as merge d2becc6f4e (merged 2026-12-13T12:55:27Z, d2becc6f4e). `git cherry origin/main pb7120-refused-train-stays` finds equivalents on main for 4 of its 7 commits. The other three are main's work in a later form:
- 7059422798 (a refused train is a STOPPED row the review lane finishes): main has no `land_lane.refuse_train` and no `train.refuse`; `train.park_released` is present, `review_lane` has the `REFUSAL` kind with `STATE_OF[REFUSAL] == "STOPPED"`, and the STOPPED row of `landing_states.STATES` names exit 6. The replay `scripts/selftests/orchestrator/land_lane/test_refused_train.py` is on main.
- 1a629a4a5c (a merge-group red that ends a queue watch goes to the BOUNCE finisher): main has `land_lane.bounce_stop`, `review_lane.BOUNCE` and `test_bounced_train.py`.
- d1efc1f38a (notes and DEVLOG): main has `kb/Work/PB7120/2026-12-13-built.md`, `kb/Work/PB7104/2026-12-13-dissolved-green-trains.md`, `kb/Work/PB7122.md`, and the 305 GREEN gate-minutes figure in DESIGN-landing-pipeline.md section 6.

Nothing on the branch is missing from main.
